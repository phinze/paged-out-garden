#!/usr/bin/env bash
# Process a scanned line drawing into a transparent-bg PNG for Typst.
#
# Usage: scripts/process-scan.sh [--threshold NN%] INPUT OUTPUT
#
# Defaults are tuned for the "photocopied zine" look:
#   - pure B&W (no grayscale)
#   - white background knocked out to transparent
#   - light imperfections preserved (don't over-clean)
#
# If the threshold eats thin lines, lower it (e.g. 45%).
# If paper grain shows through, raise it (e.g. 65%).
set -euo pipefail

threshold="55%"

while [[ "${1:-}" == --* ]]; do
  case "$1" in
    --threshold) threshold="$2"; shift 2 ;;
    --help|-h)
      sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) echo "unknown flag: $1" >&2; exit 2 ;;
  esac
done

input="${1:?usage: process-scan.sh [--threshold NN%] INPUT OUTPUT}"
output="${2:?usage: process-scan.sh [--threshold NN%] INPUT OUTPUT}"

magick "$input" \
  -colorspace gray \
  -threshold "$threshold" \
  -transparent white \
  -trim +repage \
  "$output"

echo "wrote $output (threshold $threshold)"
