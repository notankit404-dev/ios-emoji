#!/system/bin/sh
# iOS Emoji — Action button script (v26.4.2+)
# Re-applies bind mounts and restarts keyboard, browser and messaging apps.

. "$(dirname "$0")/service.sh --manual"

# Force-stop apps so they reload the font from the bind mount
am force-stop com.google.android.inputmethod.latin 2>/dev/null
am force-stop com.facebook.orca 2>/dev/null
am force-stop com.facebook.messenger 2>/dev/null
am force-stop com.google.android.gms 2>/dev/null

ui_print "- Action: keyboard and apps reloaded"