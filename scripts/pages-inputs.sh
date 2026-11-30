#!/usr/bin/env bash
# The fingerprint of what pages/ is built from: the libraries, the site,
# the images, the known-good X_eTaL and X_eTaL-libraries commits.
# pages/INPUTS records it at build time, and scripts/publish-pages.sh
# compares, so a stale pages/ is not published.
#   scripts/pages-inputs.sh
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
{
  cat XETAL_COMMIT LIBRARIES_COMMIT
  git ls-files -co --exclude-standard libs site images \
    | grep -v '\.tdb' | sort | while read -r f; do shasum "$f"; done
} | shasum | cut -d' ' -f1
