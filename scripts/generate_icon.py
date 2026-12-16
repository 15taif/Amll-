#!/usr/bin/env python3
"""Generate the app icon with the Python standard library only (no PIL).

Design (phase 9 identity): a gradient eight-point star (khatam) inside an
aurora orbit ring with a coral satellite, over a living mesh of ink,
aurora, violet and coral blobs. No text, no depictions of prophets, readable at small
sizes. The PNGs are binary, so they are NOT committed: CI generates them
into the freshly generated ios/ and android/ folders (see
scripts/generate_platforms.sh), exactly like the calm audio assets.

Usage:
    python3 scripts/generate_icon.py [project_root]
        Populate ios/Runner/Assets.xcassets/AppIcon.appiconset and the
        Android mipmap/adaptive-icon resources under project_root
        (default: the repository root, i.e. this script's parent folder).

    python3 scripts/generate_icon.py --preview-dir DIR
        Write preview PNGs (1024/180/48 and the adaptive foreground)
        into DIR for visual inspection, without touching the project.
"""

import json
import math
import struct
import sys
import zlib
from pathlib import Path

# Brand palette: deep teal -> teal gradient, warm gold star.
TEAL_DARK = (8, 74, 64)       # #084A40
TEAL = (14, 107, 92)          # #0E6B5C (theme seed colour)
TEAL_LIGHT = (23, 140, 117)   # #178C75
GOLD_DARK = (176, 132, 52)    # #B08434
GOLD = (212, 168, 83)         # #D4A853
GOLD_LIGHT = (238, 205, 138)  # #EECD8A
CREAM = (247, 243, 234)       # #F7F3EA
INK = (4, 16, 30)            # #04101E
AURORA = (31, 214, 164)      # #1FD6A4
VIOLET = (124, 108, 240)     # #7C6CF0
CORAL = (255, 138, 102)      # #FF8A66


def _lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def _blend(base, over, alpha):
    """Alpha-blend RGBA `over` onto RGB `base`; returns RGB."""
    if alpha <= 0:
        return base
    if alpha >= 1:
        return over[:3]
    return tuple(round(base[i] * (1 - alpha) + over[i] * alpha) for i in range(3))


def _coverage(distance, pixel):
    """Antialiased coverage for a signed distance (negative = inside)."""
    return max(0.0, min(1.0, 0.5 - distance / pixel))


def _star_distance(x, y, half_side):
    """Signed distance (approx.) to an eight-point star: the union of two
    squares, one axis-aligned and one rotated 45 degrees."""
    d_axis = max(abs(x), abs(y)) - half_side
    u = (x + y) * 0.7071067811865476
    v = (x - y) * 0.7071067811865476
    d_rot = max(abs(u), abs(v)) - half_side
    return min(d_axis, d_rot)


def _icon_pixel(x, y, pixel, foreground_only=False):
    """Colour at normalised coords x, y in [-1, 1]. Returns RGBA."""
    if foreground_only:
        # Adaptive-icon foreground: transparent background, star inside the
        # central safe zone (about 66% of the canvas).
        rgba = (0, 0, 0, 0)
        star = _coverage(_star_distance(x, y, 0.40), pixel)
        if star > 0:
            gold = _lerp(GOLD_DARK, GOLD_LIGHT, (x - y + 2) / 4)
            rgba = (*gold, round(255 * star))
        centre = _coverage(math.hypot(x, y) - 0.20, pixel)
        if centre > 0:
            base = _blend(rgba[:3], TEAL_DARK, centre * (rgba[3] / 255))
            rgba = (*base, max(rgba[3], round(255 * centre)))
        dot = _coverage(math.hypot(x, y) - 0.075, pixel)
        if dot > 0:
            rgba = (*_blend(rgba[:3], GOLD_LIGHT, dot), 255)
        return rgba

    # Living mesh: ink base with aurora/violet/coral/gold blobs.
    t = max(0.0, min(1.0, (x - y + 2) / 4))
    colour = _lerp(INK, (10, 27, 51), t)
    for (bx, by, br, bc, ba) in (
        (0.85, 0.85, 0.95, AURORA, 0.55),
        (-0.9, 0.55, 0.9, VIOLET, 0.5),
        (0.95, -0.85, 0.8, CORAL, 0.42),
        (-0.75, -0.95, 0.85, GOLD, 0.34),
    ):
        d = math.hypot(x - bx, y - by) / br
        glow = max(0.0, 1.0 - d) ** 2
        colour = _blend(colour, bc, glow * ba)

    # Aurora orbit ring + coral satellite around the star.
    ring_d = abs(math.hypot(x, y) - 0.86)
    colour = _blend(colour, AURORA, _coverage(ring_d - 0.018, pixel) * 0.85)
    sat = _coverage(math.hypot(x - 0.61, y - 0.61) - 0.085, pixel)
    colour = _blend(colour, CORAL, sat)

    # Main gold eight-point star with a soft darker outline.
    outline = _coverage(_star_distance(x, y, 0.555), pixel)
    colour = _blend(colour, GOLD_DARK, outline)
    star = _coverage(_star_distance(x, y, 0.52), pixel)
    gold = _lerp(GOLD_DARK, GOLD_LIGHT, t)
    colour = _blend(colour, gold, star)

    # Deep-teal centre disc with a thin gold ring.
    ring = _coverage(math.hypot(x, y) - 0.26, pixel)
    colour = _blend(colour, GOLD_LIGHT, ring)
    disc = _coverage(math.hypot(x, y) - 0.24, pixel)
    colour = _blend(colour, _lerp(INK, TEAL_DARK, t), disc)

    # Small gold star + centre dot inside the disc.
    inner = _coverage(_star_distance(x, y, 0.13), pixel)
    colour = _blend(colour, gold, inner)
    dot = _coverage(math.hypot(x, y) - 0.055, pixel)
    colour = _blend(colour, CREAM, dot)
    return (*colour, 255)


def render(size, foreground_only=False):
    """Render an RGBA PNG of `size` x `size` pixels; returns bytes."""
    rows = []
    pixel = 2.0 / size
    for row in range(size):
        y = 1.0 - (row + 0.5) * pixel
        line = bytearray()
        line.append(0)  # PNG filter: none
        for col in range(size):
            x = -1.0 + (col + 0.5) * pixel
            line.extend(_icon_pixel(x, y, pixel, foreground_only))
        rows.append(bytes(line))
    raw = b"".join(rows)

    def chunk(tag, data):
        return (
            struct.pack(">I", len(data))
            + tag
            + data
            + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    ihdr = struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0)  # 8-bit RGBA
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(raw, 9))
        + chunk(b"IEND", b"")
    )


# iOS AppIcon set: (filename, point size, scale, idiom)
IOS_ICONS = [
    ("Icon-App-20x20@2x.png", "20x20", "2x", "iphone"),
    ("Icon-App-20x20@3x.png", "20x20", "3x", "iphone"),
    ("Icon-App-29x29@2x.png", "29x29", "2x", "iphone"),
    ("Icon-App-29x29@3x.png", "29x29", "3x", "iphone"),
    ("Icon-App-40x40@2x.png", "40x40", "2x", "iphone"),
    ("Icon-App-40x40@3x.png", "40x40", "3x", "iphone"),
    ("Icon-App-60x60@2x.png", "60x60", "2x", "iphone"),
    ("Icon-App-60x60@3x.png", "60x60", "3x", "iphone"),
    ("Icon-App-20x20@1x.png", "20x20", "1x", "ipad"),
    ("Icon-App-20x20@2x.png", "20x20", "2x", "ipad"),
    ("Icon-App-29x29@1x.png", "29x29", "1x", "ipad"),
    ("Icon-App-29x29@2x.png", "29x29", "2x", "ipad"),
    ("Icon-App-40x40@1x.png", "40x40", "1x", "ipad"),
    ("Icon-App-40x40@2x.png", "40x40", "2x", "ipad"),
    ("Icon-App-76x76@1x.png", "76x76", "1x", "ipad"),
    ("Icon-App-76x76@2x.png", "76x76", "2x", "ipad"),
    ("Icon-App-83.5x83.5@2x.png", "83.5x83.5", "2x", "ipad"),
    ("Icon-App-1024x1024@1x.png", "1024x1024", "1x", "ios-marketing"),
]

# Android launcher sizes per density bucket.
ANDROID_MIPMAP = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}
ANDROID_FOREGROUND = {
    "drawable-mdpi": 108,
    "drawable-hdpi": 162,
    "drawable-xhdpi": 216,
    "drawable-xxhdpi": 324,
    "drawable-xxxhdpi": 432,
}

_cache = {}


def _render_cached(size, foreground_only=False):
    key = (size, foreground_only)
    if key not in _cache:
        _cache[key] = render(size, foreground_only)
    return _cache[key]


def write_ios_icons(root):
    iconset = root / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    iconset.mkdir(parents=True, exist_ok=True)
    images = []
    for filename, points, scale, idiom in IOS_ICONS:
        point_size = float(points.split("x")[0])
        pixels = round(point_size * int(scale[0]))
        (iconset / filename).write_bytes(_render_cached(pixels))
        images.append(
            {
                "filename": filename,
                "idiom": idiom,
                "scale": scale,
                "size": points,
            }
        )
    contents = {"images": images, "info": {"author": "xcode", "version": 1}}
    (iconset / "Contents.json").write_text(
        json.dumps(contents, indent=2) + "\n", encoding="utf-8"
    )
    return len(images)


def write_android_icons(root):
    res = root / "android/app/src/main/res"
    count = 0
    for folder, size in ANDROID_MIPMAP.items():
        path = res / folder
        path.mkdir(parents=True, exist_ok=True)
        (path / "ic_launcher.png").write_bytes(_render_cached(size))
        # PNG fallback for android:roundIcon on pre-API-26 devices; the
        # adaptive version lives in mipmap-anydpi-v26 (written below).
        (path / "ic_launcher_round.png").write_bytes(_render_cached(size))
        count += 2
    for folder, size in ANDROID_FOREGROUND.items():
        path = res / folder
        path.mkdir(parents=True, exist_ok=True)
        (path / "ic_launcher_foreground.png").write_bytes(
            _render_cached(size, foreground_only=True)
        )
        count += 1
    values = res / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "ic_launcher_colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        '    <color name="ic_launcher_background">#0B5A4C</color>\n'
        "</resources>\n",
        encoding="utf-8",
    )
    anydpi = res / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    adaptive = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
        "</adaptive-icon>\n"
    )
    (anydpi / "ic_launcher.xml").write_text(adaptive, encoding="utf-8")
    (anydpi / "ic_launcher_round.xml").write_text(adaptive, encoding="utf-8")
    return count


def main(argv):
    if "--preview-dir" in argv:
        out = Path(argv[argv.index("--preview-dir") + 1])
        out.mkdir(parents=True, exist_ok=True)
        for size in (1024, 180, 48):
            (out / f"icon-{size}.png").write_bytes(_render_cached(size))
        (out / "icon-foreground-432.png").write_bytes(
            _render_cached(432, foreground_only=True)
        )
        print(f"Preview icons written to {out}")
        return 0

    root = Path(argv[1]) if len(argv) > 1 else Path(__file__).resolve().parent.parent
    written = []
    if (root / "ios").is_dir():
        written.append(f"iOS AppIcon ({write_ios_icons(root)} entries)")
    if (root / "android").is_dir():
        written.append(f"Android mipmap/adaptive ({write_android_icons(root)} PNGs)")
    if not written:
        print(
            "No ios/ or android/ folder found; run scripts/generate_platforms.sh first.",
            file=sys.stderr,
        )
        return 1
    print("Generated app icon: " + ", ".join(written))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
