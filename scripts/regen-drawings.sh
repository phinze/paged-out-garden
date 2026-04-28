#!/usr/bin/env bash
# Regenerate the article's drawings from source scans.
#
# Each line below is a living recipe: the crop region locates a drawing within
# its scan, the threshold is tuned by eye for that drawing's ink density.
#
# To re-tune a single drawing, run its line directly with different flags;
# once it looks right, update this script so the recipe sticks.
#
# Source scans live in drawings/source/. To swap in a new scan, replace the
# PDF (or update the path here) and re-run this script.
set -euo pipefail
cd "$(dirname "$0")/.."

scripts/process-scan.sh --threshold 75% --crop 803x922+536+32     --trim drawings/source/pot-planter.pdf drawings/pot.png
scripts/process-scan.sh --threshold 65% --crop 1600x1921+678+2226 --trim drawings/source/pot-planter.pdf drawings/planter.png
scripts/process-scan.sh --threshold 75%                            --trim drawings/source/header.pdf      drawings/title.png

# footer.png is the original ink scan, untouched (link box is overlaid in
# article.tex via TikZ so the URL stays clickable). Skip in regen.
