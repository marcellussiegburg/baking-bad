#!/bin/sh

# Rasterise the SVG sprites into 32-bit RGBA bitmaps that Gloss can load.

set -eu

src=${1:?usage: convert-sprites.sh <svg-dir> <bmp-dir>}
out=${2:?usage: convert-sprites.sh <svg-dir> <bmp-dir>}

# ImageMagick 7 is `magick`, older distro packages only ship `convert`.
if command -v magick >/dev/null 2>&1; then
  im=magick
elif command -v convert >/dev/null 2>&1; then
  im=convert
else
  im=''
fi

mkdir -p "$out"

for svg in "$src"/*.svg; do
  [ -e "$svg" ] || continue

  bmp="$out/$(basename "$svg" .svg).bmp"

  # Skip the ones that are already up to date.
  if [ -f "$bmp" ] && [ "$svg" -ot "$bmp" ]; then continue; fi

  if [ -z "$im" ]; then
    echo "convert-sprites.sh: $bmp is missing or outdated, and no ImageMagick" >&2
    echo "(magick/convert) is on PATH. Install it, or build with Nix." >&2
    exit 1
  fi

  "$im" -background none "$svg" -type TrueColorAlpha "$bmp"
done
