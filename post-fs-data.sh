#!/system/bin/sh
# iOS Emoji — post-fs-data (v26.4.2+)
# Pre-boot: remove downloadable emoji font update directories under
# /data/fonts/files/~~…/ so the module's systemless iOS font overlay wins.
# Android 17 can receive Noto 3D emoji updates through Google Play services
# into /data/fonts/files/~~…/; those files override /system/fonts/NotoColorEmoji.ttf.
# This script removes only downloaded emoji font update directories — it never
# removes /data/fonts itself, its config, or non-emoji fonts.

# ---------------------------------------------------------------------------
# Remove downloaded emoji font update directories under /data/fonts/files
# ---------------------------------------------------------------------------
for target in /data/fonts/files/*/*[Ee]moji*.ttf; do
    [ -f "$target" ] && umount "$target" 2>/dev/null || rm -rf "${target%/*}" 2>/dev/null
done

# Also clean any half-empty emoji update directories that the font service
# might have partially written during a previous boot. These would contain
# only a font file without its matching font.fsv_sig, which would cause the
# font manager to wipe all updatable fonts.
for emoji_dir in /data/fonts/files/~~*/; do
    [ -d "$emoji_dir" ] || continue
    font_file=$(ls "$emoji_dir"/NotoColorEmoji*.ttf 2>/dev/null | head -1)
    sig_file="$emoji_dir/font.fsv_sig"
    if [ -z "$font_file" ] || [ ! -f "$sig_file" ]; then
        rm -rf "$emoji_dir" 2>/dev/null && ui_print "  - Cleaned half-empty emoji update dir $emoji_dir"
    fi
done

ui_print "- Android 17 downloadable emoji font cleanup finished"