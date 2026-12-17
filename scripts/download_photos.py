#!/usr/bin/env python3
"""Download real nature backdrop photos into assets/images/ (phase 12).

Marco asked for real nature backgrounds, not generated/drawn ones
(«وخلفيات طبيعية ليش خلفيات مولدة»). Seven freely licensed
photographs from Wikimedia Commons — night sea, starry sky, rocky
coast at sunset, lavender field, dawn lake mountains, desert dunes
and a coral reef — one per scene backdrop key. Full credits and
licenses live in assets/images/CREDITS.md (also bundled in the app)
and in README/SPEC.

Why a script: photo files are binary and never committed (snapshot
pushes are text-only), exactly like the font and the app icon. CI
runs this via scripts/generate_platforms.sh BEFORE flutter pub get
and any build, so the photos declared in pubspec.yaml exist when
Flutter bundles assets. No workflow change is needed.

Each photo is fetched at 1600px wide through the Commons API
(imageinfo thumburl), which keeps the bundle reasonable while
staying sharp on a phone. If a download fails after retries the
script warns and continues WITHOUT that photo: the app then falls
back to the drawn scene for that backdrop (Image.asset
errorBuilder), so neither the build nor the app ever breaks.
"""
import json
import sys
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "images"
API = "https://commons.wikimedia.org/w/api.php"
WIDTH = 1600

# backdrop key -> (Commons file title, local filename)
PHOTOS = {
    "sea": ("File:Stars Over La Palma (262622955).jpeg", "sea.jpg"),
    "sky": ("File:Glowing stars (babak 1250).jpg", "sky.jpg"),
    "coast": (
        "File:Indian Point, Ecola State Park, Cannon Beach, Pacific Ocean"
        " - DPLA - 0e82cc84a53fb74df1e6768797a8bba1.jpg",
        "coast.jpg",
    ),
    "flowers": (
        "File:Coucher-de-soleil-plateau-Valensole-Provence-France.jpg",
        "flowers.jpg",
    ),
    "hill": (
        "File:Early dawn on Cheow Lan Lake, Surat Thani, Thailand.jpg",
        "hill.jpg",
    ),
    "oasis": (
        "File:Sand dunes, Libyan Desert, Dakhla Oasis, Egypt.jpg",
        "oasis.jpg",
    ),
    "underwater": (
        "File:Colorful underwater landscape of a coral reef.jpg",
        "underwater.jpg",
    ),
}

UA = {"User-Agent": "DiscoverIslamApp/1.2 (photo backdrop fetch in CI)"}


def fetch(url, timeout=30):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()


def thumb_url(title):
    query = urllib.parse.urlencode({
        "action": "query",
        "titles": title,
        "prop": "imageinfo",
        "iiprop": "url|size|mime",
        "iiurlwidth": WIDTH,
        "format": "json",
    })
    data = json.loads(fetch(f"{API}?{query}"))
    pages = data.get("query", {}).get("pages", {})
    for page in pages.values():
        info = (page.get("imageinfo") or [{}])[0]
        if info.get("thumburl"):
            return info["thumburl"]
    raise RuntimeError(f"no thumburl for {title}")


def valid_jpeg(data):
    return len(data) > 30000 and data[:2] == b"\xff\xd8"


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    ok, missing = [], []
    for key, (title, filename) in PHOTOS.items():
        dest = OUT / filename
        if dest.exists() and valid_jpeg(dest.read_bytes()):
            ok.append(key)
            continue
        last_error = None
        for _attempt in range(3):
            try:
                data = fetch(thumb_url(title), timeout=60)
                if not valid_jpeg(data):
                    raise RuntimeError(f"{filename}: not a real JPEG")
                dest.write_bytes(data)
                ok.append(key)
                last_error = None
                break
            except Exception as exc:  # noqa: BLE001 - warn, never break build
                last_error = exc
        if last_error is not None:
            missing.append(key)
            print(f"WARNING: could not download {key} ({title}): "
                  f"{last_error}. The drawn scene will be used instead.",
                  file=sys.stderr)
    print(f"Nature photos ready: {', '.join(ok) or 'none'}"
          + (f"; missing (drawn fallback): {', '.join(missing)}"
             if missing else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
