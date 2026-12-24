#!/bin/sh
# Build the flashable module zip.
# Usage: ./build.sh   ->   dist/iOS-Emoji-v26.4.2.zip
set -eu

cd "$(dirname "$0")"

FONT="system/fonts/NotoColorEmoji.ttf"
FILES="META-INF module.prop customize.sh post-fs-data.sh service.sh uninstall.sh action.sh system"
OUT="dist/iOS-Emoji-v26.4.2.zip"

die() { echo "build.sh: $*" >&2; exit 1; }

for f in $FILES; do
    [ -e "$f" ] || die "missing required file: $f"
done

size=$(wc -c < "$FONT" | tr -d ' ')
[ "$size" -gt 1000000 ] || die "$FONT looks truncated ($size bytes)"

magic=$(head -c 4 "$FONT" | od -An -tx1 | tr -d ' \n')
[ "$magic" = "00010000" ] || die "$FONT is not a TrueType font (magic: $magic)"

for s in customize.sh post-fs-data.sh service.sh uninstall.sh action.sh build.sh; do
    sh -n "$s" || die "syntax error in $s"
done

mkdir -p dist
rm -f "$OUT"
zip -q -r "$OUT" $FILES
echo "Built $OUT ($(wc -c < "$OUT" | tr -d ' ') bytes)"
