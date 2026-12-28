#!/usr/bin/env bash
# Makes assets/fonts/ResowEmoji.ttf: Noto Color Emoji with only the pictures that
# Resow offers itself, in lib/core/theme/emoji.dart. Run it after changing them.
# Needs Python with fonttools.
set -euo pipefail
cd "$(dirname "$0")/.."

commit=d50d12f162efc7bde4ce60f64b03949c56c9f317
work=$(mktemp -d)
trap 'rm -r "$work"' EXIT
curl -fsSL -o "$work/full.ttf" \
  "https://raw.githubusercontent.com/google/fonts/$commit/ofl/notocoloremoji/NotoColorEmoji-Regular.ttf"
sed -n "s/^const offeredEmoji = '\(.*\)';/\1/p" lib/core/theme/emoji.dart >"$work/wanted.txt"
test -s "$work/wanted.txt"
python3 -m fontTools.subset "$work/full.ttf" --text-file="$work/wanted.txt" \
  --layout-features='*' --drop-tables+='SVG ' --no-recalc-timestamp \
  --output-file=assets/fonts/ResowEmoji.ttf
