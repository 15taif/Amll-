#!/usr/bin/env python3
"""Generate the app's calm nature sounds locally. No music, no samples.

Uses only the Python standard library:
- rain.wav : filtered noise that resembles soft rain (6 s, loopable)
- wind.wav : deeply filtered noise with slow swells, like gentle wind (8 s)
- click.wav: a very soft short tap for navigation (0.09 s)

Loopable files are made seamless by crossfading the tail into the head.
Output: assets/audio/*.wav (mono, 22050 Hz, 16-bit PCM).
Run from the project root:  python3 scripts/generate_audio.py
"""

import math
import random
import struct
import wave
from pathlib import Path

SAMPLE_RATE = 22050
OUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "audio"


def lowpass(samples, alpha):
    """One-pole low-pass filter; smaller alpha = darker/softer sound."""
    out = []
    state = 0.0
    for sample in samples:
        state += alpha * (sample - state)
        out.append(state)
    return out


def make_loopable(samples, fade_seconds=0.8):
    """Crossfade the end into the beginning so looping has no click."""
    fade = int(SAMPLE_RATE * fade_seconds)
    result = list(samples)
    for i in range(fade):
        t = i / fade
        result[i] = samples[i] * t + samples[-fade + i] * (1 - t)
    return result[:-fade]


def normalize(samples, peak=0.55):
    loudest = max(abs(s) for s in samples) or 1.0
    gain = peak / loudest
    return [s * gain for s in samples]


def write_wav(name, samples):
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    path = OUT_DIR / name
    frames = b"".join(
        struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples
    )
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(SAMPLE_RATE)
        wav.writeframes(frames)
    print(f"{path.name}: {len(samples) / SAMPLE_RATE:.2f}s, {path.stat().st_size} bytes")


def rain():
    rng = random.Random(42)
    seconds = 6.0
    noise = [rng.uniform(-1, 1) for _ in range(int(SAMPLE_RATE * seconds))]
    # Two passes: soft hiss body + a little low rumble underneath.
    body = lowpass(noise, 0.18)
    rumble = lowpass(noise, 0.015)
    mixed = [b * 0.8 + r * 1.6 for b, r in zip(body, rumble)]
    # Gentle slow breathing of intensity.
    mixed = [
        s * (0.85 + 0.15 * math.sin(2 * math.pi * i / SAMPLE_RATE / seconds))
        for i, s in enumerate(mixed)
    ]
    return normalize(make_loopable(mixed), peak=0.5)


def wind():
    rng = random.Random(7)
    seconds = 8.0
    noise = [rng.uniform(-1, 1) for _ in range(int(SAMPLE_RATE * seconds))]
    soft = lowpass(lowpass(noise, 0.04), 0.04)
    # Slow swells like passing air.
    mixed = [
        s
        * (
            0.55
            + 0.45
            * math.sin(2 * math.pi * i / SAMPLE_RATE / seconds - math.pi / 2)
            ** 2
        )
        for i, s in enumerate(soft)
    ]
    return normalize(make_loopable(mixed), peak=0.45)


def click():
    seconds = 0.09
    samples = []
    for i in range(int(SAMPLE_RATE * seconds)):
        t = i / SAMPLE_RATE
        envelope = math.exp(-t * 55)
        tone = math.sin(2 * math.pi * 520 * t) * 0.7
        samples.append(tone * envelope)
    return normalize(samples, peak=0.4)


if __name__ == "__main__":
    write_wav("rain.wav", rain())
    write_wav("wind.wav", wind())
    write_wav("click.wav", click())
