#!/system/bin/sh
# iOS Emoji — late_start service (v26.4.1+)
#
# Non-destructive by design. The system emoji font is replaced by the module
# overlay; this service only bind-mounts the module font over a few known files
# that apps / Google Play services download or bundle:
#   - Google Play services' downloaded emoji fonts (used by Chrome / Google app)
#   - Android 17+ downloadable emoji fonts under /data/fonts/files
#   - Facebook / Messenger bundled emoji fonts (only if the file already exists)
#
# It never deletes app data, never clears caches, never changes app file
# permissions and never disables Google Play services. (It also re-enables the
# Google font services and restores the Messenger directory permission if an
# older version of this module changed them.)

MODDIR=${0%/*}
FONT="$MODDIR/system/fonts/NotoColorEmoji.ttf"
LOGFILE="$MODDIR/service.log"
LOCKDIR=/dev/ios_emoji_service.lock
DATA_FONTS_DIR="${IOS_EMOJI_DATA_FONTS_DIR:-/data/fonts/files}"

MAX_LOG_SIZE=$((2 * 1024 * 1024))
MAX_LOG_AGE_DAYS=7

MANUAL=0
[ "${1:-}" = "--manual" ] && MANUAL=1

GMS_PROVIDER="com.google.android.gms/com.google.android.gms.fonts.provider.FontsProvider"
GMS_UPDATER="com.google.android.gms/com.google.android.gms.fonts.update.UpdateSchedulerService"
FB_PKGS="com.facebook.orca com.facebook.katana com.facebook.lite com.facebook.mlite"
RELOAD_APPS="com.google.android.inputmethod.latin com.samsung.android.honeyboard com.sec.android.inputmethod com.android.chrome com.chrome.beta com.chrome.dev com.chrome.canary com.brave.browser org.mozilla.firefox org.mozilla.firefox_beta org.mozilla.fenix com.google.android.googlequicksearchbox com.facebook.orca com.facebook.katana com.facebook.lite com.facebook.mlite"

# ---------------------------------------------------------------------------
# Logging
# ---------------------------------------------------------------------------
if [ -f "$LOGFILE" ]; then
    log_size=$(wc -c < "$LOGFILE" 2>/dev/null)
    if [ "${log_size:-0}" -gt "$MAX_LOG_SIZE" ]; then
        mv -f "$LOGFILE" "$LOGFILE.1" 2>/dev/null
    fi
fi
find "$MODDIR" -maxdepth 1 -name 'service.log.*' -type f -mtime +$MAX_LOG_AGE_DAYS \
    -exec rm -f {} + 2>/dev/null

logf() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$LOGFILE" 2>/dev/null
}

say() {
    logf "$*"
    [ "$MANUAL" = "1" ] && echo "$*"
    return 0
}

# ---------------------------------------------------------------------------
# Single instance (boot service and Action button must not overlap)
# ---------------------------------------------------------------------------
if ! mkdir "$LOCKDIR" 2>/dev/null; then
    [ "$MANUAL" = "1" ] && echo "Emoji refresh is already running. Try again shortly."
    exit 0
fi
trap 'rmdir "$LOCKDIR" 2>/dev/null' EXIT

if [ ! -f "$FONT" ]; then
    logf "ERROR: module font not found at $FONT"
    [ "$MANUAL" = "1" ] && echo "ERROR: module font is missing. Reinstall the module."
    exit 1
fi

MOD_VERSION=$(sed -n 's/^version=//p' "$MODDIR/module.prop" 2>/dev/null)
logf "iOS Emoji ${MOD_VERSION:-module} service started (manual=$MANUAL)"
logf "Device: $(getprop ro.product.brand) $(getprop ro.product.model), Android $(getprop ro.build.version.release) (API $(getprop ro.build.version.sdk))"

# ---------------------------------------------------------------------------
# Wait for Android to finish booting (bounded)
# ---------------------------------------------------------------------------
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 90 ]; do
    sleep 2
    i=$((i + 1))
done
if [ "$(getprop sys.boot_completed)" != "1" ]; then
    logf "Android did not finish booting in time; exiting"
    [ "$MANUAL" = "1" ] && echo "Android is still booting. Try again once the home screen is ready."
    exit 1
fi

# ---------------------------------------------------------------------------
# Wait for credential-encrypted app storage (bounded, file-based encryption)
# ---------------------------------------------------------------------------
if [ "$(getprop ro.crypto.type)" = "file" ]; then
    i=0
    while [ "$(getprop sys.user.0.ce_available)" != "true" ] && [ "$i" -lt 60 ]; do
        sleep 2
        i=$((i + 1))
    done
    if [ "$(getprop sys.user.0.ce_available)" != "true" ]; then
        logf "App storage is still locked; use the Action button after unlocking"
    fi
fi

# ---------------------------------------------------------------------------
# Undo side effects of older versions of this module (v26.4 and below).
# These calls are harmless when the components are already in their default
# state, so they are safe to run on every boot.
# ---------------------------------------------------------------------------
for userdir in /data/user/*; do
    [ -d "$userdir" ] || continue
    uid=${userdir##*/}
    case "$uid" in ''|*[!0-9]*) continue ;; esac
    pm enable --user "$uid" "$GMS_PROVIDER" >/dev/null 2>&1
    pm enable --user "$uid" "$GMS_UPDATER" >/dev/null 2>&1
done

for appdir in /data/user/*/com.facebook.orca; do
    [ -d "$appdir" ] || continue
    [ -d "$appdir/files/fonts" ] && chmod 700 "$appdir/files/fonts" 2>/dev/null
done

# ---------------------------------------------------------------------------
# Bind the module font over known app-managed emoji font files
# ---------------------------------------------------------------------------
bound=0
failed=0
google_bound=0

bind_font() {
    target="$1"
    [ -f "$target" ] || return 0
    # Already bound (same inode as the module font)? Nothing to do.
    if [ "$FONT" -ef "$target" ]; then
        return 0
    fi
    if mount -o bind "$FONT" "$target" 2>/dev/null; then
        logf "Bound module font over $target"
        return 0
    fi
    logf "WARN: could not bind module font over $target"
    return 1
}

for userdir in /data/user/*; do
    [ -d "$userdir" ] || continue
    uid=${userdir##*/}
    case "$uid" in ''|*[!0-9]*) continue ;; esac

    # Google Play services downloaded emoji fonts (Chrome, Google app, ...)
    for target in \
        "$userdir"/com.google.android.gms/files/fonts/*[Ee]moji*.ttf \
        "$userdir"/com.google.android.gms/files/fonts/opentype/*[Ee]moji*.ttf \
        "$userdir"/com.google.android.gms/files/fonts/opentype/*/*[Ee]moji*.ttf; do
        [ -f "$target" ] || continue
        if [ "$FONT" -ef "$target" ]; then
            continue
        fi
        if bind_font "$target"; then
            bound=$((bound + 1))
            google_bound=1
        else
            failed=$((failed + 1))
        fi
    done

    # Facebook / Messenger bundled emoji fonts (only when the file exists;
    # the module never creates or overwrites files inside app data).
    for app in $FB_PKGS; do
        for target in \
            "$userdir/$app/app_ras_blobs/FacebookEmoji.ttf" \
            "$userdir/$app/files/emoji_font.ttf"; do
            [ -f "$target" ] || continue
            if bind_font "$target"; then
                bound=$((bound + 1))
            else
                failed=$((failed + 1))
            fi
        done
    done
done

# Android 17+ downloadable emoji fonts that appeared after post-fs-data
# (for example if Google Play services downloaded a new 3D emoji update
# during boot). Bind the module font over the existing file; never delete
# anything after FontManagerService has read the font directory.
for target in "$DATA_FONTS_DIR"/*/*[Ee]moji*.ttf; do
    [ -f "$target" ] || continue
    if [ "$FONT" -ef "$target" ]; then
        continue
    fi
    if bind_font "$target"; then
        bound=$((bound + 1))
    else
        failed=$((failed + 1))
    fi
done

logf "Mount pass finished: bound=$bound failed=$failed"

# ---------------------------------------------------------------------------
# Manual Action: restart apps so they reload the fonts
# ---------------------------------------------------------------------------
if [ "$MANUAL" = "1" ]; then
    for app in $RELOAD_APPS; do
        am force-stop --user 0 "$app" >/dev/null 2>&1
    done
    say "iOS Emoji ${MOD_VERSION:-}: refreshed $bound font target(s), $failed failed."
    say "Keyboard and messaging apps were restarted. Reopen them to see iOS emojis."
    if [ "$failed" -gt 0 ]; then
        logf "Manual refresh finished with $failed failure(s)"
        exit 1
    fi
    logf "Manual refresh finished successfully"
    exit 0
fi

logf "Boot refresh finished"
exit 0
