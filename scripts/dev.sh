#!/usr/bin/env bash
# Live-preview dev loop.
#
# Runs `latexmk -pvc` to auto-rebuild the PDF on save, plus a small
# Python server that serves an auto-reloading wrapper page. Open the
# URL in a browser and the PDF refreshes automatically when you save.
#
# Usage: scripts/dev.sh [PORT]    (default port: 8765)
#
# Then open:   http://<this-host>:PORT/
set -euo pipefail

port="${1:-8765}"
cd "$(dirname "$0")/.."

cleanup() {
  jobs -p | xargs -r kill 2>/dev/null || true
}
trap cleanup EXIT INT TERM

echo "watching article.tex..."
latexmk -pdf -pvc -view=none -interaction=nonstopmode -halt-on-error article.tex &

exec python3 scripts/serve.py "$port"
