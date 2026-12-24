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
if ! command -v abort >/dev/null 2>&1; then
    abort() { ui_print "$1"; exit 1; }
fi
if ! command -v set_perm_recursive >/dev/null 2>&1; then
    set_perm_recursive() {
        chown -R "$2:$3" "$1" 2>/dev/null
        find "$1" -type d -exec chmod "$4" {} + 2>/dev/null
        find "$1" -type f -exec chmod "$5" {} + 2>/dev/null
    }
fi

ui_print "**********************************************"
ui_print "  iOS Emoji 26.4.2 — systemless emoji font"
ui_print "**********************************************"

# ---------------------------------------------------------------------------
# Android version check
# ---------------------------------------------------------------------------
SDK=$(getprop ro.build.version.sdk 2>/dev/null)
case "$SDK" in
    ''|*[!0-9]*) SDK="" ;;
esac
if [ -n "$SDK" ]; then
    if [ "$SDK" -lt 26 ]; then
        abort "! Android 8.0 or newer is required (detected API $SDK)."
    elif [ "$SDK" -lt 29 ]; then
        ui_print "! Android 10+ is recommended (detected API $SDK). Continuing anyway."
    else
        ui_print "- Android API $SDK detected"
    fi
fi

# ---------------------------------------------------------------------------
# Mount backend check
# KernelSU / APatch need a meta module to mount module files. FolkPatch can
# either use a meta module or its built-in Magic Mount.
# ---------------------------------------------------------------------------
has_mount_backend() {
    [ -d /data/adb/metamodule ] && return 0
    [ -f /data/adb/.magic_mount_enable ] && return 0
    grep -qiE '^[[:space:]]*metamodule[[:space:]]*=[[:space:]]*(1|true)[[:space:]]*$' \
        /data/adb/modules/*/module.prop 2>/dev/null && return 0
    return 1
}

if [ "$KSU" = "true" ] || [ "$APATCH" = "true" ]; then
    if ! has_mount_backend; then
        if [ -e /data/adb/ios_emoji_no_metamodule_ok ]; then
            ui_print "- No mount backend found; continuing because the opt-out file exists."
        else
            ui_print "! No meta module / mount backend detected."
            ui_print "! KernelSU, KernelSU Next and APatch need a meta module to"
            ui_print "  mount module files (for example Meta OverlayFS, Magic Mount"
            ui_print "  or meta-hybrid-mount)."
            ui_print "! FolkPatch users can enable 'Settings > General > Enable"
            ui_print "  Mount System' instead."
            ui_print "! Install / enable one, reboot, then flash this module again."
            ui_print "! If your setup already mounts modules, create the file"
            ui_print "  /data/adb/ios_emoji_no_metamodule_ok and flash again."
            abort "! Installation stopped: no mount backend detected."
        fi
    else
        ui_print "- Mount backend detected"
    fi
fi

# ---------------------------------------------------------------------------
# Extract module files (already extracted by most managers; this is a fallback)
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
    [ -f "$f" ] && [ ! -L "$f" ] || continue
    [ "$f" = "$FONT_SRC" ] && continue
    rm -f "$f"
done

add_alias() {
    font="$1"
    case "$font" in
        ''|*/*|NotoColorEmoji.ttf) return 0 ;;
    esac
    if [ -L "$FONT_DIR/$font" ] && [ "$(readlink "$FONT_DIR/$font")" = "NotoColorEmoji.ttf" ]; then
        return 0
    fi
    rm -f "$FONT_DIR/$font" 2>/dev/null
    ln -s NotoColorEmoji.ttf "$FONT_DIR/$font" && ui_print "  - Alias $font"
}

# Some OEM ROMs (and HyperOS) reference an emoji font from /product/fonts via
# fonts_customization.xml. Mirror those names as relative symlinks to the
# overlaid system emoji font so custom product fonts cannot win.
PRODUCT_FONT_DIR="$MODPATH/product/fonts"
PRODUCT_ALIAS_TARGET="../../system/fonts/NotoColorEmoji.ttf"

add_product_alias() {
    font="$1"
    case "$font" in
        ''|*/*) return 0 ;;
        *.ttf) ;;
        *) return 0 ;;
    esac
    if [ ! -e "/product/fonts/$font" ] && [ ! -L "/product/fonts/$font" ]; then
        return 0
    fi
    mkdir -p "$PRODUCT_FONT_DIR" 2>/dev/null || return 0
    if [ -L "$PRODUCT_FONT_DIR/$font" ] && [ "$(readlink "$PRODUCT_FONT_DIR/$font")" = "$PRODUCT_ALIAS_TARGET" ]; then
        return 0
    fi
    rm -f "$PRODUCT_FONT_DIR/$font" 2>/dev/null
    ln -s "$PRODUCT_ALIAS_TARGET" "$PRODUCT_FONT_DIR/$font" && ui_print "  - Product alias $font"
}

ui_print "- Preparing iOS emoji font aliases"
ALIASES="SamsungColorEmoji.ttf LGNotoColorEmoji.ttf HTC_ColorEmoji.ttf AndroidEmoji-htc.ttf ColorUniEmoji.ttf DcmColorEmoji.ttf CombinedColorEmoji.ttf NotoColorEmojiLegacy.ttf NotoColorEmojiFlags.ttf"
for font in $ALIASES; do
    if [ -e "/system/fonts/$font" ] || [ -L "/system/fonts/$font" ]; then
        add_alias "$font"
    fi
    add_product_alias "$font"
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
            add_alias "$font"
        fi
        add_product_alias "$font"
    done
done

# ---------------------------------------------------------------------------
# Permissions
# ---------------------------------------------------------------------------
set_perm_recursive "$MODPATH" 0 0 0755 0644
for s in customize.sh post-fs-data.sh service.sh uninstall.sh action.sh; do
    [ -f "$MODPATH/$s" ] && chmod 0755 "$MODPATH/$s"
done

# OverlayFS support (for the legacy Magisk_OverlayFS module)
if [ -f "/data/adb/modules/magisk_overlayfs/util_functions.sh" ] && \
   /data/adb/modules/magisk_overlayfs/overlayfs_system --test 2>/dev/null; then
    ui_print "- Configuring for OverlayFS"
    . /data/adb/modules/magisk_overlayfs/util_functions.sh
    support_overlayfs && rm -rf "$MODPATH/system"
fi

ui_print "- Done! Reboot to apply iOS emojis."
ui_print "- If an app still shows old emojis, open the module's Action button."
