#version 460 core
#include <flutter/runtime_effect.glsl>

// Liquid-glass edge approximation (phase 12, tuned thin). Flutter 3.24 cannot run a
// fragment shader over the backdrop, so this paints the part iOS
// glass is most recognisable by: a bright refracting rim that bends
// light near the edge, faint chromatic fringing, and a specular sweep
// that travels slowly and flares under the finger (uPress). The real
// backdrop blur underneath stays BackdropFilter. This is a visual
// approximation, not native iOS Liquid Glass.
uniform vec2 uSize;
uniform float uTime;
uniform float uRadius;
uniform float uIntensity;
uniform float uPress;
uniform vec4 uTint;

out vec4 fragColor;

float roundedBoxSdf(vec2 p, vec2 halfSize, float radius) {
  vec2 q = abs(p) - (halfSize - radius);
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / uSize;
  vec2 centred = frag - uSize * 0.5;
  float radius = min(uRadius, min(uSize.x, uSize.y) * 0.5);
  float d = roundedBoxSdf(centred, uSize * 0.5, radius);

  // Rim band: strongest right at the edge, fading inward like light
  // bending through thick glass; nothing outside the shape.
  float rim = smoothstep(-16.0, -1.0, d) * smoothstep(1.0, -1.0, d);
  float innerGlow = smoothstep(-42.0, -6.0, d) * smoothstep(-2.0, -10.0, d);

  // Direction from centre gives a cheap surface normal; the specular
  // sweep travels diagonally and brightens where the rim faces it.
  vec2 surfNormal = centred / max(uSize, vec2(1.0));
  float sweepPos = fract(uTime * 0.028 + uPress * 0.18);
  float sweepCoord = uv.x * 0.72 + uv.y * 0.28;
  float sweep = pow(max(0.0, 1.0 - abs(sweepCoord - sweepPos) * 2.6), 3.0);
  float facing = 0.55 + 0.45 * max(0.0, -surfNormal.y + surfNormal.x * 0.4);

  // Faint chromatic fringing at the very edge (teal one side, warm
  // gold the other), the hallmark of real refraction.
  float fringe = smoothstep(-5.0, -0.5, d) * smoothstep(0.75, -0.75, d);
  vec3 fringeColour = mix(vec3(0.55, 0.95, 0.90), vec3(1.0, 0.85, 0.55),
      clamp(0.5 + surfNormal.x * 0.9, 0.0, 1.0));

  float pressFlare = 1.0 + uPress * 0.45;
  float alpha = (rim * 0.34 * facing + innerGlow * 0.06
      + sweep * rim * 0.20 + fringe * 0.15) * uIntensity * pressFlare;
  vec3 colour = mix(uTint.rgb, vec3(1.0), 0.65);
  colour = mix(colour, fringeColour, fringe * 0.55);
  colour += sweep * rim * 0.16;

  float outAlpha = clamp(alpha, 0.0, 0.92) * uTint.a;
  fragColor = vec4(colour * outAlpha, outAlpha);
}
