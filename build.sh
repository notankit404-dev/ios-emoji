#!/bin/sh
# Build the flashable module zip.
# Usage: ./build.sh   ->   dist/iOS-Emoji-v26.4.2.zip

set -eu

cd "$(dirname "$0")"

FONT="system/fonts/NotoColorEmoji.ttf"
FILES="META-INF module.prop customize.sh post-fs-data.sh service.sh uninstall.sh action.sh system"

die() { echo "build.sh: $*" >&2; exit 1; }

for f in $FILES; do
    [ -e "$f" ] || die "missing required file: $f"
done

# Verify the font is a TrueType font
magic=$(head -c 4 "$FONT" | od -An -tx1 | tr -d ' \n')
[ "$magic" = "00010000" ] || die "$FONT is not a TrueType font (magic: $magic)"

# Build the ZIP (simple: cd into dir and zip)
cd "$(dirname "$0")"
rm -f dist/iOS-Emoji-v26.4.2.zip
zip -r dist/iOS-Emoji-v26.4.2.zip META-INF module.prop customize.sh post-fs-data.sh service.sh uninstall.sh action.sh system
ui_print "Built dist/iOS-Emoji-v26.4.2.zip"