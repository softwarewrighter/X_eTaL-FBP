#!/usr/bin/env bash
# Build the live demo into pages/ (not tracked; the gate builds it
# too). just publish makes it the gh-pages branch, which GitHub Pages
# serves at https://softwarewrighter.github.io/X_eTaL-FBP/. The site
# (site/, a Yew app in WebAssembly) embeds every library here, and the
# X_eTaL-libraries sources they may import, at build time;
# pages/INPUTS records what it was built from, so a stale build is not
# published. Needs trunk and the wasm32-unknown-unknown target.
#   scripts/build-pages.sh
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
base="/X_eTaL-FBP/"
dist="$root/target/pages-dist"
"$root/scripts/xetal.sh" >/dev/null 2>&1 || { "$root/scripts/xetal.sh"; exit 1; }
[ -d "$root/work/libraries/libs" ] || "$root/scripts/libraries.sh" >/dev/null
command -v trunk >/dev/null || { echo "build-pages: trunk not found (cargo install trunk)" >&2; exit 127; }
(cd "$root/site" && trunk build --release --public-url "$base" --dist "$dist")
mkdir -p "$root/pages"
rsync -a --delete --exclude .nojekyll --exclude INPUTS "$dist/" "$root/pages/"
touch "$root/pages/.nojekyll"
"$root/scripts/pages-inputs.sh" > "$root/pages/INPUTS"
echo "pages/ built; just serve-pages to preview, just publish to publish it."
