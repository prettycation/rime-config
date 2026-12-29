#!/usr/bin/env bash
set -euo pipefail

tracked=$(git ls-files -- 'themes/backgrounds/nekocat/*/*.9.png')
if [[ -n "$tracked" ]]; then
  echo "::error::Commit only the drawing source, not generated nine-patches."
  printf '%s\n' "$tracked"
  exit 1
fi

node .github/scripts/generate_bamboo_keycaps.mjs
find themes/lib -name '*.lua' -print0 | xargs -0 -n1 luac5.4 -p
lua5.4 .github/scripts/test_bamboo_theme.lua
