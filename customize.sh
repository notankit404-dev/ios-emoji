#!/system/bin/sh
##########################################################################################
# iOS Emoji — installation script
# Works with Magisk, KernelSU, KernelSU Next, APatch and FolkPatch
##########################################################################################

SKIPMOUNT=false
PROPFILE=false
POSTFSDATA=false
LATESTARTSERVICE=true

# Fallbacks for managers that do not provide every helper function.
if ! command -v ui_print >/dev/null 2>&1; then
    ui_print() { echo "$1"; }
fi

# ---------------------------------------------------------------------------
if [ -n "$ZIPFILE" ] && [ -f "$ZIPFILE" ] && command -v unzip >/dev/null 2>&1; then
    unzip -o "$ZIPFILE" 'system/*' -d "$MODPATH" >/dev/null 2>&1
fi

FONT_DIR="$MODPATH/system/fonts"
FONT_SRC="$FONT_DIR/NotoColorEmoji.ttf"
[ -f "$FONT_SRC" ] || abort "! Emoji font is missing from the module package."

# ---------------------------------------------------------------------------
# Overlay device-specific emoji font names (Samsung, LG, HTC, ...).
# Relative symlinks keep the module small and resolve to the overlaid
# /system/fonts/NotoColorEmoji.ttf at runtime.
# ---------------------------------------------------------------------------
# If an older version of this module left device-specific copies behind,
# remove them; aliases are relative symlinks now.
for f in "$FONT_DIR"/*; do
    [ "$f" = "$FONT_SRC" ] && continue
    rm -f "$f" 2>/dev/null
done

# ---------------------------------------------------------------------------
# Create relative symlinks for known OEM emoji font names.
# These resolve to /system/fonts/NotoColorEmoji.ttf at runtime.
# ---------------------------------------------------------------------------
ALIASES="SamsungColorEmoji.ttf LGNotoColorEmoji.ttf HTC_ColorEmoji.ttf AndroidEmoji-htc.ttf ColorUniEmoji.ttf DcmColorEmoji.ttf CombinedColorEmoji.ttf NotoColorEmojiLegacy.ttf NotoColorEmojiFlags.ttf"
FONT_DIR="$MODPATH/system/fonts"
for font in $ALIASES; do
    if [ -e "/system/fonts/$font" ] || [ -L "/system/fonts/$font" ]; then
        if [ -L "$FONT_DIR/$font" ] && [ "$(readlink "$FONT_DIR/$font")" = "NotoColorEmoji.ttf" ]; then
            : # already correct
        else
            rm -f "$FONT_DIR/$font" 2>/dev/null
            ln -s NotoColorEmoji.ttf "$FONT_DIR/$font" && ui_print "  - Alias $font"
        fi
    fi
done

# Pick up any extra emoji font filename referenced by the system font configs.
# Only names that contain "moji" are ever considered, so a non-emoji font can
# never be aliased by mistake.
for xml in /system/etc/fonts.xml /system/etc/font_fallback.xml \
           /product/etc/fonts.xml /product/etc/font_fallback.xml \
           /product/etc/fonts_customization.xml \
           /system/product/etc/fonts_customization.xml \
           /system_ext/etc/fonts.xml /system_ext/etc/font_fallback.xml \
           /system_ext/etc/fonts_base.xml; do
    [ -f "$xml" ] || continue
    names=$(grep -oE '[A-Za-z0-9_.-]*[Mm]oji[A-Za-z0-9_.-]*\.ttf' "$xml" 2>/dev/null)
    for font in $names; do
        if [ -e "/system/fonts/$font" ] || [ -L "/system/fonts/$font" ]; then
            if [ -L "$FONT_DIR/$font" ] && [ "$(readlink "$FONT_DIR/$font")" = "NotoColorEmoji.ttf" ]; then
                : # already correct
            else
                rm -f "$FONT_DIR/$font" 2>/dev/null
                ln -s NotoColorEmoji.ttf "$FONT_DIR/$font" && ui_print "  - Alias $font"
            fi
        fi
        # Also mirror to /product/fonts when the directory exists.
        PRODUCT_FONT_DIR="$MODPATH/product/fonts"
        PRODUCT_ALIAS_TARGET="../../system/fonts/NotoColorEmoji.ttf"
        mkdir -p "$PRODUCT_FONT_DIR" 2>/dev/null || continue
        if [ -L "$PRODUCT_FONT_DIR/$font" ] && [ "$(readlink "$PRODUCT_FONT_DIR/$font")" = "$PRODUCT_ALIAS_TARGET" ]; then
            : # already correct
        else
            rm -f "$PRODUCT_FONT_DIR/$font" 2>/dev/null
            ln -s "$PRODUCT_ALIAS_TARGET" "$PRODUCT_FONT_DIR/$font" 2>/dev/null && ui_print "  - Product alias $font"
        fi
    done
done

# ---------------------------------------------------------------------------
# Android 17 / 17 QPR1+ downloadable emoji fonts
# post-fs-data.sh will handle removal of downloadable emoji update directories
# before Android's font service starts. Nothing to do here at install time.
# ---------------------------------------------------------------------------

ui_print "- Android 17 downloadable emoji handling enabled"