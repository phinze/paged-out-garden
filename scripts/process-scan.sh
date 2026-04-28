#!/usr/bin/env bash
# Turn a scanned line drawing into a flat solid-ink PNG for the article.
#
# Usage: scripts/process-scan.sh [flags] INPUT OUTPUT
#
# Flags:
#   --ink HEX         ink color (default #2e1e75, deep indigo)
#   --bg HEX|none     background (default white, or 'none' for transparent)
#   --threshold N%    luminance cutoff (default 65%; raise to keep more strokes,
#                     lower if paper grain leaks through)
#   --crop WxH+X+Y    crop region in pixels (applied after rasterizing)
#   --density DPI     PDF rasterization DPI (default 300)
#   --despeckle N     drop connected-component blobs smaller than N pixels
#                     after thresholding. Use to kill dot-grid paper artifacts
#                     while preserving longer ink strokes (try 400 for dots).
#   --trim            auto-trim to ink bbox (smart: kills hairline artifacts via
#                     a morphological close before trimming, then pads back out)
#   --pad N           pixels of padding around content when trimming (default 30)
#
# Pipeline (the "photocopied zine" recipe):
#   1. Rasterize PDFs at --density via Ghostscript
#   2. Optional crop
#   3. Greyscale + binary threshold. Dots are lighter than ink, so a pure
#      luminance cutoff cleanly separates them. No saturation gymnastics.
#   4. Recolor: black -> ink color, white -> background
#
# Examples:
#   scripts/process-scan.sh scan.pdf drawings/pot.png
#   scripts/process-scan.sh --crop 803x922+536+32 scan.pdf drawings/pot.png
#   scripts/process-scan.sh --ink black --bg none in.png out.png   # legacy mode
set -euo pipefail

ink="#2e1e75"
bg="white"
threshold="65%"
density="300"
crop=""
trim=""
pad="30"
despeckle=""

while [[ "${1:-}" == --* ]]; do
  case "$1" in
    --ink)       ink="$2"; shift 2 ;;
    --bg)        bg="$2"; shift 2 ;;
    --threshold) threshold="$2"; shift 2 ;;
    --crop)      crop="$2"; shift 2 ;;
    --density)   density="$2"; shift 2 ;;
    --despeckle) despeckle="$2"; shift 2 ;;
    --trim)      trim="1"; shift ;;
    --pad)       pad="$2"; shift 2 ;;
    --help|-h)
      sed -n '2,30p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) echo "unknown flag: $1" >&2; exit 2 ;;
  esac
done

input="${1:?usage: process-scan.sh [flags] INPUT OUTPUT}"
output="${2:?usage: process-scan.sh [flags] INPUT OUTPUT}"

cmd=(magick)
case "$input" in
  *.pdf|*.PDF) cmd+=(-density "$density") ;;
esac
cmd+=("$input")

[[ -n "$crop" ]] && cmd+=(-crop "$crop" +repage)

cmd+=(
  -colorspace Gray
  -threshold "$threshold"
)

if [[ -n "$despeckle" ]]; then
  # Connected-components with mean-color paints each kept blob by its mean
  # luminance and drops blobs smaller than the area threshold. The re-threshold
  # snaps the result back to clean black/white before recoloring.
  cmd+=(
    -define "connected-components:area-threshold=$despeckle"
    -define "connected-components:mean-color=true"
    -connected-components 8
    -threshold 50%
  )
fi

cmd+=(
  -colorspace sRGB -type TrueColor
  -fuzz 50% -fill "$ink" -opaque black
)

if [[ "$bg" == "none" || "$bg" == "transparent" ]]; then
  cmd+=(-transparent white)
elif [[ "$bg" != "white" ]]; then
  cmd+=(-fuzz 5% -fill "$bg" -opaque white)
fi

if [[ -n "$trim" ]]; then
  # Close removes thin (1-2px) artifacts like hairlines from scan edges so they
  # don't anchor the bbox. The actual ink strokes are thicker and survive.
  cmd+=(-morphology Close Octagon:5 -trim +repage)
  cmd+=(-bordercolor "$bg" -border "${pad}x${pad}")
fi

cmd+=("$output")

"${cmd[@]}"
echo "wrote $output (threshold $threshold, ink $ink, bg $bg${crop:+, crop $crop}${despeckle:+, despeckle $despeckle})"
