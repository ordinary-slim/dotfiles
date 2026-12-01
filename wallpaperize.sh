#!/usr/bin/env bash
# Crop and compress images to 1920x1080 JPEG wallpapers.
# Usage: wallpaperize.sh image1 [image2 ...]
# Output: <name>-1080p.jpg next to the original.
set -euo pipefail

WIDTH=1920
HEIGHT=1080
QUALITY=${QUALITY:-85}

command -v magick >/dev/null || { echo "ImageMagick (magick) is required" >&2; exit 1; }
[[ $# -gt 0 ]] || { echo "Usage: $(basename "$0") image [image ...]" >&2; exit 1; }

human() { numfmt --to=iec --suffix=B "$1"; }

for in in "$@"; do
    if [[ ! -f $in ]]; then
        echo "Skipping '$in': not a file" >&2
        continue
    fi

    out="${in%.*}-1080p.jpg"
    if [[ $in == "$out" ]]; then
        echo "Skipping '$in': already a 1080p output" >&2
        continue
    fi

    # Fill 1920x1080 (scale so the smaller side fits), then center-crop the overflow.
    # [0] takes the first frame for animated/multi-page inputs.
    magick "${in}[0]" -auto-orient \
        -resize "${WIDTH}x${HEIGHT}^" -gravity center -extent "${WIDTH}x${HEIGHT}" \
        -strip -colorspace sRGB -sampling-factor 4:2:0 -interlace JPEG \
        -quality "$QUALITY" "$out"

    orig_size=$(stat -c %s "$in")
    new_size=$(stat -c %s "$out")
    orig_dim=$(magick identify -format '%wx%h' "${in}[0]")
    echo "$in ($orig_dim, $(human "$orig_size")) -> $out (${WIDTH}x${HEIGHT}, $(human "$new_size"))"

    read -rp "Delete original '$in'? [y/N] " answer </dev/tty
    if [[ $answer =~ ^[Yy]$ ]]; then
        rm -- "$in"
        echo "Deleted '$in'"
    else
        echo "Kept '$in'"
    fi
done
