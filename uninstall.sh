#!/system/bin/sh
# iOS Emoji — cleanup script, runs when the module is uninstalled.
# Releases the service's bind mounts and cleans up leftovers from older versions
# (v26.4 copied fonts into app data, disabled Google font components and locked
# Messenger's font directory). v26.4.1+ does not modify app data.

MODDIR=${0%/*}
LISTFILE="$MODDIR/installed.list"
FONT="$MODDIR/system/fonts/NotoColorEmoji.ttf"

GMS_PROVIDER="com.google.android.gms/com.google.android.gms.fonts.provider.FontsProvider"
GMS_UPDATER="com.google.android.gms/com.google.android.gms.fonts.update.UpdateSchedulerService"
FB_PKGS="com.facebook.orca com.facebook.katana com.facebook.lite com.facebook.mlite"
GBOARD="com.google.android.inputmethod.latin"

CHATTR=""
if command -v chattr >/dev/null 2>&1; then
    CHATTR="chattr"
else
    for bb in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
        if [ -x "$bb" ] && "$bb" --list 2>/dev/null | grep -qx chattr; then
            CHATTR="$bb chattr"
            break
        fi
    done
fi

remove_file() {
    [ -f "$1" ] || return 0
    [ -n "$CHATTR" ] && $CHATTR -i "$1" 2>/dev/null
    rm -f "$1" 2>/dev/null
}

# 0. Release the bind mounts the service placed over app-managed fonts
unmount_target() {
    umount "$1" 2>/dev/null || umount -l "$1" 2>/dev/null
    return 0
}

# Android 17+ downloadable emoji fonts under /data/fonts/files
for target in /data/fonts/files/*/*[Ee]moji*.ttf; do
    [ -f "$target" ] && unmount_target "$target"
done

for userdir in /data/user/*; do
    [ -d "$userdir" ] || continue
    uid=${userdir##*/}
    case "$uid" in ''|*[!0-9]*) continue ;; esac
    for target in \
        "$userdir"/com.google.android.gms/files/fonts/*[Ee]moji*.ttf \
        "$userdir"/com.google.android.gms/files/fonts/opentype/*[Ee]moji*.ttf \
        "$userdir"/com.google.android.gms/files/fonts/opentype/*/*[Ee]moji*.ttf; do
        [ -f "$target" ] && unmount_target "$target"
    done
    for app in com.facebook.orca com.facebook.katana com.facebook.lite com.facebook.mlite; do
        for target in \
            "$userdir/$app/app_ras_blobs/FacebookEmoji.ttf" \
            "$userdir/$app/files/emoji_font.ttf"; do
            [ -f "$target" ] && unmount_target "$target"
        done
    done
done

# 1. Remove every font copy recorded by service.sh
if [ -f "$LISTFILE" ]; then
    while IFS= read -r f; do
        [ -n "$f" ] && remove_file "$f"
    done < "$LISTFILE"
fi

# 2. Fallback for copies that were not recorded: same size as our font
if [ -f "$FONT" ]; then
    FONT_SIZE=$(stat -c %s "$FONT" 2>/dev/null)
    if [ -n "$FONT_SIZE" ] && [ "$FONT_SIZE" -gt 1000000 ]; then
        MATCHES=$(find /data/user -type f -iname '*emoji*.ttf' -size "${FONT_SIZE}c" 2>/dev/null)
        for f in $MATCHES; do
            remove_file "$f"
        done
    fi
fi

# 3. Restore Messenger's font cache directory permissions
for appdir in /data/user/*/com.facebook.orca; do
    [ -d "$appdir" ] || continue
    if [ -d "$appdir/files/fonts" ]; then
        owner=$(stat -c %u:%g "$appdir" 2>/dev/null)
        [ -n "$owner" ] && chown "$owner" "$appdir/files/fonts" 2>/dev/null
        chmod 700 "$appdir/files/fonts" 2>/dev/null
        if command -v restorecon >/dev/null 2>&1; then
            restorecon "$appdir/files/fonts" 2>/dev/null
        fi
    fi
done

# 4. Re-enable Google Play services font components for every user
for userdir in /data/user/*; do
    [ -d "$userdir" ] || continue
    uid=${userdir##*/}
    case "$uid" in ''|*[!0-9]*) continue ;; esac
    pm enable --user "$uid" "$GMS_PROVIDER" >/dev/null 2>&1
    pm enable --user "$uid" "$GMS_UPDATER" >/dev/null 2>&1
done

# 5. Restart affected apps so they drop the replaced fonts
for pkg in $FB_PKGS; do
    am force-stop "$pkg" >/dev/null 2>&1
done
am force-stop "$GBOARD" >/dev/null 2>&1

# 6. Remove module logs
rm -f "$MODDIR/service.log" "$MODDIR/service.log.1" "$MODDIR/installed.list" 2>/dev/null

exit 0
