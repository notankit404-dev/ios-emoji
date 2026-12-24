# iOS Emoji for Android

**Systemlessly replaces the emoji font with iOS Emoji.**

[![Stars](https://img.shields.io/github/stars/notankit404-dev/ios-emoji?style=flat&logo=github&label=Stars&color=333)](https://github.com/notankit404-dev/ios-emoji/stargazers)
[![Release](https://img.shields.io/github/v/release/notankit404-dev/ios-emoji?style=flat&logo=github&label=Release&color=blue)](https://github.com/notankit404-dev/ios-emoji/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/notankit404-dev/ios-emoji/total?style=flat&logo=github&label=Downloads&color=brightgreen)](https://github.com/notankit404-dev/ios-emoji/releases)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Android](https://img.shields.io/badge/Android-10%2B-brightgreen)](#requirements)

Bring the **iOS 26.4 Apple Color Emoji** set to any rooted Android device — with support for **Magisk, KernelSU, KernelSU Next, APatch and FolkPatch**.

## What has been done

- **iOS 26.4 emojis (Unicode 17.0):** bundled the full Apple Color Emoji font as Android CBDT/CBLC `NotoColorEmoji.ttf` (`35,321,980` bytes).
- **Systemless overlay:** replaces `/system/fonts/NotoColorEmoji.ttf` without modifying the system partition.
- **Android 17 downloadable emoji handling:** `post-fs-data.sh` removes only downloaded emoji font update directories under `/data/fonts/files/~~…/` before Android's font service starts. `/data/fonts` itself, its config and non-emoji fonts are left alone.
- **Late-boot fallback:** `service.sh` bind-mounts the module font over existing downloadable emoji font files and app-managed emoji font files. `uninstall.sh` releases those mounts.
- **Android 17 / OEM aliases:** `NotoColorEmojiFlags.ttf`, `NotoColorEmojiLegacy.ttf` and OEM emoji font names are linked to the overlaid iOS font. Matching `/product/fonts/*emoji*.ttf` names are mirrored too.
- **Non-destructive:** does **not** disable Google Play services, overwrite fonts in app data, clear caches, run `chmod 000`, or delete `/data/fonts`.
- **Action button:** re-applies the bindings and restarts the keyboard, browsers and messaging apps so they reload the font without rebooting.
- **One ZIP for every root manager:** Magisk, KernelSU, KernelSU Next, APatch and FolkPatch.

## ⚠️ Android 17 warning — test at your own risk

**Test this module on Android 17 at your own risk.** Android 17 downloadable-font handling is included, but compatibility is not guaranteed on every Android 17 ROM or device.

On at least one **Moto G54 5G running Android 17 / FolkPatch**, installing v26.4.2 changed the emoji font but made the keyboard disappear immediately. Keep a recovery method ready before installing.

If the keyboard or an app breaks after installing:

1. Open **FolkPatch / Magisk / KernelSU / APatch → Modules**.
2. Find **iOS Emoji** and choose **Remove / Uninstall** — not just **Disable**.
3. **Reboot** the phone.

If the root manager cannot be opened:

- **Custom recovery (TWRP / OrangeFox):** mount `/data`, delete `/data/adb/modules/ios_emoji`, then reboot.
- **Safe mode:**
  - **Magisk:** press **Volume Down** repeatedly during the boot animation until modules are disabled, remove the module in the Magisk app and reboot.
  - **KernelSU / KernelSU Next:** hold **Volume Down** while booting until modules are disabled, remove the module and reboot.
  - **FolkPatch:** quickly press and release **Volume Down** three times while booting. Safe Mode disables modules; remove the module in FolkPatch and reboot.

Removing the module restores stock fonts. The module does not modify app data.

## Download

Download **[iOS-Emoji-v26.4.2.zip](https://github.com/notankit404-dev/ios-emoji/releases/download/v26.4.2/iOS-Emoji-v26.4.2.zip)**.

- **Size:** 34,469,232 bytes (34.47 MB)
- **SHA-256:** `38835e65aeaf34baf5dc984a4e8e631c4b15f2ea72cf75cd5f106996ca3bb974`
- **Flash the ZIP as-is — do not extract it.**

## Requirements

| | |
|---|---|
| **Android** | Android 10 or newer recommended (Android 8–9 may work, untested). Android 17: test at your own risk. |
| **Root manager** | Magisk v24.0+, KernelSU, KernelSU Next, APatch or FolkPatch |
| **KernelSU / KernelSU Next** | A meta module is required to mount module files (e.g. *Meta OverlayFS*, *Magic Mount*, *meta-hybrid-mount*) |
| **APatch** | A meta module is required to mount module files |
| **FolkPatch** | Enable **Settings → General → Enable Mount System** (built-in Magic Mount), or use a meta module |
| **Magisk** | Nothing extra needed |

## Installation

### Magisk

1. Open **Magisk → Modules → Install from storage**.
2. Pick `iOS-Emoji-v26.4.2.zip`.
3. Reboot.
4. If an app still shows old emojis, open the module list, tap **Action**, then reopen that app.

### KernelSU / KernelSU Next

1. Install a meta module first (for example **Meta OverlayFS**, **Magic Mount** or **meta-hybrid-mount**) and reboot.
2. Open **KernelSU Manager → Modules → Install from storage** and pick `iOS-Emoji-v26.4.2.zip`.
3. Reboot.
4. If the installer warns that no mount backend was detected, enable the meta module and flash this module again.

### APatch

1. Install a meta module.
2. Go to **APatch → Modules → Install** and select `iOS-Emoji-v26.4.2.zip`.
3. Reboot.

### FolkPatch

1. Open **FolkPatch → Settings → General → Enable Mount System** and reboot (or install a meta module).
2. Go to **FolkPatch → Modules → Install** and select `iOS-Emoji-v26.4.2.zip`.
3. Reboot.

## After installation

- Emojis should change across Android and apps after the reboot.
- The module's **Action** button re-applies bind mounts and force-stops Gboard, Chrome, Facebook/Messenger and Google Play services so they reload the font.
- Some apps use their own emoji set regardless of the system font (WhatsApp's emoji style setting, Telegram's built-in emojis, X/Twitter, Snapchat, etc.).
- Do not flash two emoji/font replacement modules at the same time.

## Tested On

- **Motorola Moto G54 5G** — Android 17 *(emoji font changes; see the Android 17 warning above and test at your own risk)*
- **Poco F1**

## Troubleshooting

| Problem | What to do |
|---|---|
| Emojis did not change | Check that the module is enabled, the mount backend is active and reboot. |
| Installer warns no mount backend | Enable a meta module (or FolkPatch's built-in Magic Mount), reboot and flash again. |
| Keyboard missing or apps crashing after install | Remove the module and reboot (see the Android 17 warning above). |
| Chrome / Google app shows Google emojis | Tap **Action**, then reopen the app. |
| Facebook / Messenger shows its own emojis | Tap **Action**, then reopen the app. |
| Android 17 still shows Noto 3D emojis | Reboot once and check `/data/adb/modules/ios_emoji/service.log`; if Google downloaded a new emoji font while running, tap **Action** and reopen the app. |
| Logs | Service output is written to `/data/adb/modules/ios_emoji/service.log`. |

### Old v26.4 leftovers

Only needed if you previously installed the old v26.4 build and removed it manually. Run this once in Termux or an adb root shell:

```sh
su

# Re-enable Google Play services font components for every user
for d in /data/user/*; do
  u=${d##*/}
  case "$u" in ''|*[!0-9]*) continue ;; esac
  pm enable --user "$u" com.google.android.gms/com.google.android.gms.fonts.provider.FontsProvider >/dev/null 2>&1
  pm enable --user "$u" com.google.android.gms/com.google.android.gms.fonts.update.UpdateSchedulerService >/dev/null 2>&1
done

# Restore Messenger's font directory permission
chmod 700 /data/user/0/com.facebook.orca/files/fonts 2>/dev/null

# Delete copies of the iOS font that v26.4 placed inside app data (35,321,980 bytes each)
find /data/user -type f -iname '*emoji*.ttf' -size 35321980c -exec rm -f {} + 2>/dev/null

am force-stop com.google.android.inputmethod.latin
am force-stop com.facebook.orca
reboot
```

## Project layout

```
ios-emoji/
├── META-INF/…/update-binary     # installer entry point
├── module.prop                  # module metadata + update checker URL
├── customize.sh                 # install-time alias/backend setup
├── post-fs-data.sh              # pre-boot downloadable emoji update cleanup
├── service.sh                   # late_start service: bind mounts + old-version repair
├── action.sh                    # Action button: re-apply bindings + restart apps
├── uninstall.sh                 # release bind mounts + cleanup
├── system/fonts/NotoColorEmoji.ttf  # iOS 26.4 Apple Color Emoji (CBDT/CBLC TTF)
├── updater.json                 # update metadata
├── build.sh                     # builds dist/iOS-Emoji-v26.4.2.zip
└── .github/workflows/release.yml
```

## Build from source

```sh
git clone https://github.com/notankit404-dev/ios-emoji.git
cd ios-emoji
sh build.sh
# -> dist/iOS-Emoji-v26.4.2.zip
```

Requires `zip` and `sh`. The built ZIP contains the full 35 MB font and all module scripts.

## Credits

See [CREDITS.md](CREDITS.md). In short:

- Apple Color Emoji artwork © Apple Inc.
- iOS 26.4 Android font from **mistu01 / MEEMEmoji**.
- **Keinta15/Magisk-iOS-Emoji** (MIT) — original reference module for iOS emojis on Android.
- **dtingley11/KernelSU-iOS-Emoji** — safer bind-mount approach, known app emoji font targets and keyboard refresh ideas used as a reference.
- Thanks to **samuelngs** for his Apple Color Emoji TTF projects and to the Magisk, KernelSU, APatch and FolkPatch teams.

## License

The module scripts and build files are [MIT licensed](LICENSE). The bundled Apple Color Emoji font is **not** covered by the MIT license (see [NOTICE.md](NOTICE.md)) — it is Apple's proprietary artwork, included for personal, non-commercial system customization only. This project is not affiliated with or endorsed by Apple Inc.
