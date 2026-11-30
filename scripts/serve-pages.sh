#!/usr/bin/env bash
# Serve the built pages/ locally as GitHub Pages will, under
# /X_eTaL-FBP/: http://127.0.0.1:PORT/X_eTaL-FBP/ (default 8487, this
# repository's port).
#   scripts/serve-pages.sh [PORT]
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
port="${1:-8487}"
[ -f "$root/pages/index.html" ] || { echo "serve-pages: no pages/ (just pages first)" >&2; exit 1; }
site="$root/target/serve-pages"
mkdir -p "$site"
ln -sfn "$root/pages" "$site/X_eTaL-FBP"
echo "serving http://127.0.0.1:$port/X_eTaL-FBP/ (Ctrl-C stops)"
exec uv run --no-project python3 -m http.server "$port" --bind 127.0.0.1 --directory "$site"
