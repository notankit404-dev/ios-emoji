#!/system/bin/sh
# iOS Emoji — post-fs-data (v26.4.2+)
#
# Android 17 QPR1+ can receive Noto 3D emoji fonts through Google Play
# services. Android stores those downloads below /data/fonts/files/~~<random>/
# and FontManagerService loads them after post-fs-data. They take precedence
# over /system/fonts/NotoColorEmoji.ttf, so the module's systemless overlay
# would be ignored while they exist.
#
# Remove only downloaded emoji font updates here, before FontManagerService
# reads them. Non-emoji fonts, /data/fonts itself and its config are untouched.

MODDIR=${0%/*}
LOGFILE="$MODDIR/service.log"
DATA_FONTS_DIR="${IOS_EMOJI_DATA_FONTS_DIR:-/data/fonts/files}"

logf() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [post-fs-data] $*" >> "$LOGFILE" 2>/dev/null
}

[ -d "$DATA_FONTS_DIR" ] || exit 0

removed_any=0
for dir in "$DATA_FONTS_DIR"/*; do
    [ -d "$dir" ] || continue
    case "${dir##*/}" in
        '~~'*) ;;
        *) continue ;;
    esac

    removed_here=0
    for font in "$dir"/*[Ee]moji*.ttf; do
        [ -f "$font" ] || continue
        if rm -f "$font" 2>/dev/null; then
            removed_here=$((removed_here + 1))
            logf "Removed downloaded emoji font $font"
        else
            logf "WARN: could not remove downloaded emoji font $font"
        fi
    done

    [ "$removed_here" -gt 0 ] || continue
    removed_any=1

    # UpdatableFontDir expects exactly two files (font + font.fsv_sig).
    # If no font remains, remove this whole update directory so Android never
    # sees a half-empty updatable-font directory (which makes it wipe all
    # downloadable fonts).
    remaining=0
    for font in "$dir"/*.ttf "$dir"/*.otf "$dir"/*.ttc "$dir"/*.otc; do
        [ -f "$font" ] || continue
        remaining=$((remaining + 1))
    done
    if [ "$remaining" -eq 0 ]; then
        rm -rf "$dir" 2>/dev/null
        logf "Removed empty emoji update directory $dir"
    fi
done

[ "$removed_any" -eq 1 ] && logf "Downloadable emoji font cleanup finished"
exit 0
