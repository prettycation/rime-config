#!/usr/bin/env bash
set -euo pipefail

release_zip=${1:-BambooIME-nightly.zip}
# Only package configuration, never cache, workflow, credentials or repository data.
python3 .github/scripts/sync_fonts.py --verify-only
for dir in shared wanxiang yoemin themes; do
  test -d "$dir"
done
test -f wanxiang/wanxiang_pro.schema.yaml
test -f yoemin/wanxiang_yoemin.schema.yaml
test -s shared/wanxiang-lts-zh-hans.gram
rm -f "$release_zip" "${release_zip}.sha256"
zip -qr "$release_zip" shared wanxiang yoemin themes README.md
for image in themes/backgrounds/nekocat/*/*.9.png; do
  unzip -p "$release_zip" "$image" | cmp - "$image"
done
python3 .github/scripts/sync_fonts.py --verify-zip "$release_zip"
sha256sum "$release_zip" > "${release_zip}.sha256"
