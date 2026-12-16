#!/usr/bin/env python3
"""Instantiate static weights of Markazi Text from its variable font.

Markazi Text (Marco's chosen font, OFL 1.1, google/fonts
ofl/markazitext) ships upstream only as a variable font
(MarkaziText[wght].ttf, wght 400-700). Flutter's fontWeight does not
reliably select a variable-font weight on every platform, so CI
instantiates four static weights (400/500/600/700) with fontTools and
the app declares those in pubspec.yaml like any static family.

Usage: instantiate_markazi.py <variable.ttf> <output-dir>
Writes MarkaziText-Regular/Medium/SemiBold/Bold.ttf into output-dir.
Exits non-zero on any failure so CI never builds with missing fonts.
"""

import os
import sys

WEIGHTS = [
    (400, "Regular"),
    (500, "Medium"),
    (600, "SemiBold"),
    (700, "Bold"),
]
FAMILY = "Markazi Text"


def set_names(font, style):
    """Rename an instantiated instance to its static family/style."""
    name = font["name"]
    full = f"{FAMILY} {style}"
    postscript = f"MarkaziText-{style}"
    records = {
        1: FAMILY,          # family
        2: style,           # subfamily
        3: f"{postscript};instantiated",  # unique ID
        4: full,            # full name
        6: postscript,      # PostScript name
        16: FAMILY,         # preferred family
        17: style,          # preferred subfamily
    }
    # Drop existing records for these IDs, then set Windows + Mac names.
    name.names = [n for n in name.names if n.nameID not in records]
    for name_id, value in records.items():
        name.setName(value, name_id, 3, 1, 0x409)  # Windows, Unicode BMP
        name.setName(value, name_id, 1, 0, 0)      # Macintosh, Roman


def main():
    if len(sys.argv) != 3:
        print(__doc__, file=sys.stderr)
        return 2
    source, out_dir = sys.argv[1], sys.argv[2]
    try:
        from fontTools.ttLib import TTFont
        from fontTools.varLib.instancer import instantiateVariableFont
    except ImportError as exc:
        print(f"ERROR: fontTools is required: {exc}", file=sys.stderr)
        return 1

    os.makedirs(out_dir, exist_ok=True)
    for weight, style in WEIGHTS:
        font = TTFont(source)
        instantiateVariableFont(font, {"wght": weight}, inplace=True)
        set_names(font, style)
        font["OS/2"].usWeightClass = weight
        # macStyle bold bit only for the Bold instance.
        font["head"].macStyle = 0x0001 if weight >= 700 else 0x0000
        if "STAT" in font:
            del font["STAT"]
        dest = os.path.join(out_dir, f"MarkaziText-{style}.ttf")
        font.save(dest)
        font.close()
        size = os.path.getsize(dest)
        if size < 50000:
            print(f"ERROR: {dest} is only {size} bytes.", file=sys.stderr)
            return 1
        print(f"OK: MarkaziText-{style}.ttf ({size} bytes, wght {weight})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
