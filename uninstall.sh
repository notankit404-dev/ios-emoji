#!/system/bin/sh
# iOS Emoji — uninstall script (v26.4.2+)
# Undo bind mounts and clean up any v26.4 leftovers.

# ---------------------------------------------------------------------------
# Release bind mounts the service placed over app-managed fonts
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
    for emoji_ttf in "$userdir"/files/fonts/*[Ee]moji*.ttf; do
        [ -f "$emoji_ttf" ] || continue
        unmount_target "$emoji_ttf"
    done
done

# Unmount the module font from /system/fonts
unmount_target /system/fonts/NotoColorEmoji.ttf 2>/dev/null || true

# Remove the module folder if it still exists
rm -rf /data/adb/modules/ios_emoji 2>/dev/null || true

ui_print "- Uninstall complete: all bind mounts released"