#!/system/bin/sh
# iOS Emoji — Action button
# Re-applies the font bindings without a reboot and restarts keyboard / browser /
# messaging apps so they reload the emoji font.

MODPATH="${0%/*}"

set +o standalone 2>/dev/null
unset ASH_STANDALONE 2>/dev/null

if [ ! -f "$MODPATH/service.sh" ]; then
    echo "ERROR: service.sh is missing. Reinstall the module."
    exit 1
fi
if [ ! -f "$MODPATH/system/fonts/NotoColorEmoji.ttf" ]; then
    echo "ERROR: module font is missing. Reinstall the module."
    exit 1
fi
if [ "$(getprop sys.boot_completed)" != "1" ]; then
    echo "Android is still booting. Try again once the home screen is ready."
    exit 1
fi

sh "$MODPATH/service.sh" --manual
status=$?

if [ "$status" -ne 0 ]; then
    echo "Refresh failed (exit $status). Check /data/adb/modules/ios_emoji/service.log"
    exit "$status"
fi

echo "Operation completed successfully."
exit 0
