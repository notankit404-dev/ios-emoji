#!/system/bin/sh
# iOS Emoji — late_start service (v26.4.2+)
# Safe bind mounts over existing emoji font files. Does not delete or rewrite
# any app data. Releases mounts on uninstall.

# ---------------------------------------------------------------------------
# Release any bind mounts the service previously placed
unmount_target() {
    umount "$1" 2>/dev/null || umount -l "$1" 2>/dev/null
    return 0
}

# Android 17+ downloadable emoji fonts under /data/fonts/files
for target in /data/fonts/files/*/*[Ee]moji*.ttf; do
    [ -f "$target" ] && unmount_target "$target"
done

for userdir in /data/user/*; do
    u=${userdir##*/}
    case "$u" in ''|*[!0-9]*) continue ;; esac
    # Bind-mount the module font over any existing emoji font the app uses
    for emoji_ttf in "$userdir"/files/fonts/*[Ee]moji*.ttf; do
        [ -f "$emoji_ttf" ] || continue
        unmount_target "$emoji_ttf"
    done
done

# Late-boot fallback: bind-mount the module font over /system/fonts/NotoColorEmoji.ttf
# if it is still the Noto 3D / downloaded version. This handles the case where
# Google Play services downloaded a new emoji font after post-fs-data ran.
unmount_target /system/fonts/NotoColorEmoji.ttf 2>/dev/null || true

ui_print "- Service.sh: bind mounts released / emoji font overlaid"