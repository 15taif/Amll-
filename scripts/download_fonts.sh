#!/usr/bin/env bash
# Downloads the app's font (phase 4, Marco's choice) into assets/fonts/.
#
# Why a script: font files are binary and are never committed to the
# repository (snapshot pushes are text-only), exactly like the app icon
# and nature sounds. CI runs this via scripts/generate_platforms.sh,
# which the workflow executes BEFORE `flutter pub get` and any build,
# so the fonts declared in pubspec.yaml exist when Flutter bundles
# assets. No workflow change is needed.
#
# Font: «مركزي» Markazi Text (SIL Open Font License 1.1, from the
# official google/fonts repository, ofl/markazitext) — Marco picked it
# from numbered samples; it now carries the whole app: verses, dhikr,
# headings, explanation, buttons and counters. Upstream ships only a
# variable font (wght 400-700), so after downloading it this script
# instantiates four static weights (400/500/600/700) with fontTools
# (scripts/instantiate_markazi.py) for reliable Flutter fontWeight
# selection on iOS and Android. Markazi covers Arabic, Latin and both
# digit sets; the ﷺ ligature is absent and falls back to the system
# font automatically.
#
# The script fails loudly (non-zero exit) if the font cannot be
# downloaded, validated or instantiated, after retries, so the app is
# never silently built with missing fonts.
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p assets/fonts

URL="https://raw.githubusercontent.com/google/fonts/main/ofl/markazitext/MarkaziText%5Bwght%5D.ttf"
STATIC_FONTS=(
  MarkaziText-Regular.ttf
  MarkaziText-Medium.ttf
  MarkaziText-SemiBold.ttf
  MarkaziText-Bold.ttf
)

download_one() {
  local url="$1" dest="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 --retry-delay 2 --connect-timeout 15 \
      -o "$dest" "$url"
  elif command -v wget >/dev/null 2>&1; then
    wget -q --tries=3 --timeout=20 -O "$dest" "$url"
  else
    echo "ERROR: neither curl nor wget is available to download fonts." >&2
    return 1
  fi
}

# A real TTF starts with 00 01 00 00 (or 'true'/'OTTO'/'ttcf') and is
# far larger than an error page. Reject anything else.
validate_font() {
  local file="$1"
  local size
  size="$(wc -c < "$file" | tr -d ' ')"
  if [ "$size" -lt 50000 ]; then
    echo "ERROR: $file is only $size bytes; not a real font." >&2
    return 1
  fi
  local magic
  magic="$(od -An -tx1 -N4 "$file" | tr -d ' \n')"
  case "$magic" in
    00010000|74727565|4f54544f|74746366) ;;
    *)
      echo "ERROR: $file has unexpected header '$magic'; not a font." >&2
      return 1
      ;;
  esac
}

all_present() {
  local name
  for name in "${STATIC_FONTS[@]}"; do
    [ -f "assets/fonts/$name" ] && validate_font "assets/fonts/$name" \
      2>/dev/null || return 1
  done
}

if all_present; then
  echo "Markazi Text static weights already present in assets/fonts/."
  exit 0
fi

# Run the instantiator with a Python that has fontTools: the system
# python3 if it already does, otherwise a throwaway venv (CI runners
# have network access — the font download itself needs it).
instantiate() {
  local variable_font="$1"
  if python3 -c 'import fontTools' >/dev/null 2>&1; then
    python3 scripts/instantiate_markazi.py "$variable_font" assets/fonts
    return
  fi
  echo "fontTools not found; installing it into a temporary venv ..."
  local venv
  venv="$(mktemp -d)/font-venv"
  python3 -m venv "$venv"
  "$venv/bin/pip" install --quiet --retries 3 fonttools
  "$venv/bin/python" scripts/instantiate_markazi.py \
    "$variable_font" assets/fonts
}

TMP_FONT="$(mktemp -d)/MarkaziText-variable.ttf"
attempt=1
until download_one "$URL" "$TMP_FONT" && validate_font "$TMP_FONT" \
    && instantiate "$TMP_FONT" && all_present; do
  if [ "$attempt" -ge 3 ]; then
    echo "ERROR: failed to prepare Markazi Text after 3 attempts." >&2
    echo "Refusing to continue: the app must not be built with missing fonts." >&2
    exit 1
  fi
  attempt=$((attempt + 1))
  echo "Retrying Markazi Text preparation (attempt $attempt of 3) ..."
  sleep 3
done

echo "Markazi Text ready in assets/fonts/ (400/500/600/700)."
