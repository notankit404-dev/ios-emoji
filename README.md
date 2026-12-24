# iOS Emoji for Android

**Systemlessly replaces emoji font with iOS Emoji.**

[![Stars](https://img.shields.io/github/stars/notankit404-dev/ios-emoji?label=Stars&color=blue&logo=github)](https://github.com/notankit404-dev/ios-emoji)
[![Release](https://img.shields.io/github/v/release/notankit404-dev/ios-emoji?label=Release&logo=github)](https://github.com/notankit404-dev/ios-emoji/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/notankit404-dev/ios-emoji/total?label=Downloads&logo=github)](https://github.com/notankit404-dev/ios-emoji/releases)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Android](https://img.shields.io/badge/Android-10%2B-brightgreen)](#compatibility)

> [!TIP]
> Contributions are welcome! If you'd like to help improve this module, feel free to submit a pull request. Check out the [Contributing](#contributing) section for more details.

## What has been done

- **Full iOS 26.4 Apple Color Emoji font (Unicode 17.0):** bundled as Android CBDT/CBLC `NotoColorEmoji.ttf` (`35,321,980` bytes).
- **Systemless overlay:** replaces `/system/fonts/NotoColorEmoji.ttf` without modifying the system partition.
- **Android 17 downloadable emoji handling:** `post-fs-data.sh` removes only downloaded emoji font update directories under `/data/fonts/files/~~…/` before Android's font service starts. `/data/fonts` itself, its config and non-emoji fonts are left alone.
- **Late-boot fallback:** `service.sh` bind-mounts the module font over existing downloadable emoji font files and app-managed emoji font files. `uninstall.sh` releases those mounts.
- **Android 17 / OEM aliases:** `NotoColorEmojiFlags.ttf`, `NotoColorEmojiLegacy.ttf` and OEM emoji font names are linked to the overlaid iOS font. Matching `/product/fonts/*emoji*.ttf` names are mirrored too.
- **Non-destructive:** does **not** disable Google Play services, overwrite fonts in app data, clear caches, run `chmod 000`, or delete `/data/fonts`.
- **Action button:** re-applies bindings and restarts the keyboard, browsers and messaging apps so they reload the font without rebooting.
- **One ZIP for Magisk and KernelSU.**

## ⚠️ Android 17 warning — test at your own risk

**Test this module on Android 17 at your own risk.** Android 17 downloadable-font handling is included, but compatibility is not guaranteed on every Android 17 ROM or device.

On at least one **Moto G54 5G running Android 17**, installing v26.4.2 changed the emoji font but made the keyboard disappear immediately. Keep a recovery method ready before installing.

If the keyboard or an app breaks after installing:

1. Open **Magisk or KernelSU Manager → Modules**.
2. Find **iOS Emoji** and choose **Remove / Uninstall** — not just **Disable**.
3. **Reboot** the phone.

If the root manager cannot be opened:

- **Custom recovery (TWRP / OrangeFox):** mount `/data`, delete `/data/adb/modules/ios_emoji`, then reboot.
- **Safe mode:**
  - **Magisk:** press **Volume Down** repeatedly during the boot animation until modules are disabled, remove the module in the Magisk app and reboot.
  - **KernelSU:** hold **Volume Down** while booting until modules are disabled, remove the module and reboot.

Removing the module restores stock fonts. The module does not modify app data.

## Download

Download the latest release from the [Releases page](https://github.com/notankit404-dev/ios-emoji/releases/latest), or grab **[iOS-Emoji-v26.4.2.zip](https://github.com/notankit404-dev/ios-emoji/releases/download/v26.4.2/iOS-Emoji-v26.4.2.zip)** directly.

- **Size:** 34,479,037 bytes (34.48 MB)
- **SHA-256:** `8c5d1c94743068aa845b29913b816fc0fc444db698a23c4d011f8ea171712415`
- **Flash the ZIP as-is — do not extract it.**

## Installation

### Magisk

1. Download the latest release from the [Releases page](https://github.com/notankit404-dev/ios-emoji/releases/latest).
2. Open the Magisk app.
3. Go to **Modules** → **Install from storage** and select the downloaded ZIP file.
4. Reboot your device.
5. Enjoy iOS emojis system-wide!
6. If an app still shows old emojis, open the module list, tap **Action**, then reopen the app.

### KernelSU

1. Install a meta module first (for example **Meta OverlayFS**, **Magic Mount** or **meta-hybrid-mount**) and reboot.
2. Open **KernelSU Manager** → **Modules** → **Install from storage** and select the downloaded ZIP file.
3. Reboot your device.
4. If the installer warns that no mount backend was detected, enable the meta module and flash this module again.

## Compatibility

- **Magisk Version:** Requires Magisk v24.0 or higher. No extra modules are needed.
- **KernelSU:** Requires a meta module (for example **Meta OverlayFS**, **Magic Mount** or **meta-hybrid-mount**) to mount module files.
- **Android Version:** Android 10 or newer recommended. Android 8–9 may work, but is untested. On Android 17, test at your own risk.
- **Root managers:** Magisk and KernelSU.
- **Devices:** Works on most rooted devices. Check the [Tested On](#tested-on) section for more details.

## Screenshot

<a href="iOS_Emoji_Screenshot.jpg"><img src="https://github.com/notankit404-dev/ios-emoji/raw/main/iOS_Emoji_Screenshot.jpg" alt="iOS Emojis on Android" width="400" /></a>

*Example of iOS 26.4 emojis displayed on Android, rendered with the bundled Apple Color Emoji font.*

## Changelog

### v26.4.2

- Added full iOS 26.4 Apple Color Emoji font (Unicode 17.0) as `NotoColorEmoji.ttf` (`35,321,980` bytes).
- Added systemless overlay, Android 17 downloadable emoji font handling, late-boot fallback and aliases for flags / legacy / OEM emoji font names.
- Added **Action** button to re-apply bindings and restart keyboard, browsers and messaging apps.
- Non-destructive scripts: no Google Play services disabling, app-data font overwrites, cache clearing, `chmod 000`, or `/data/fonts` deletion.
- Rebuilt release ZIP with support for **Magisk and KernelSU** only.
- Release ZIP: `iOS-Emoji-v26.4.2.zip` — 34,479,037 bytes, SHA-256 `8c5d1c94743068aa845b29913b816fc0fc444db698a23c4d011f8ea171712415`.
- ⚠️ On at least one Moto G54 5G running Android 17, the emoji font changed but the keyboard disappeared after installing. Test at your own risk — see the warning above.

### v26.4.1

- Safety rebuild that removed every destructive step from v26.4.
- Added `iOS-Emoji-Repair-v1.1.zip`, a font-free one-boot recovery module for phones still broken after removing v26.4.
- Disables the old `ios_emoji` module if present, then after boot re-enables Google font services, restores Messenger's font-folder permission, removes leftover font copies and restarts affected apps.

### v26.4

- Initial release with iOS 26.4 Apple Color Emoji font (Unicode 17.0), converted to Android CBDT/CBLC.
- **Broken / unsafe, do not use:** its invasive script disabled Google font services, overwrote fonts inside app data, locked Messenger's font directory, cleared caches and deleted `/data/fonts`. Use v26.4.2 instead.

Full changelog: [CHANGELOG.md](CHANGELOG.md)

## Changelog for Emojis

- [26.4 New Emojis](https://blog.emojipedia.org/apple-ios-26-4-emoji-changelog/)
- [18.4 New Emojis](https://blog.emojipedia.org/apple-ios-18-4-emoji-changelog/)
- [17.4 New Emojis](https://blog.emojipedia.org/ios-17-4-emoji-changelog/)
- [16.4 New Emojis](https://blog.emojipedia.org/apple-ios-16-4-emoji-changelog/)
- [15.4 New Emojis](https://blog.emojipedia.org/apple-ios-15-4-emoji-changelog/)
- [14.6 New Emojis](https://blog.emojipedia.org/apple-ios-14-6-emoji-changelog/)
- [14.2 New Emojis](https://blog.emojipedia.org/apple-ios-14-2-emoji-changelog/)

## FAQ

### Q: Why aren't the emojis changing after installation?

A: Ensure that the module is enabled, the mount backend is active (KernelSU needs a meta module) and reboot your device. If the issue persists, tap the module's **Action** button and reopen the app.

### Q: Does this work with third-party keyboards?

A: Yes. The module replaces the system emoji font, so keyboards that use system emojis (such as Gboard) should show iOS emojis. Some keyboards with built-in emoji sets may not change.

### Q: Can I use this alongside other Magisk modules?

A: Yes, but conflicts may arise if another module modifies system fonts or emoji fonts. Disable conflicting modules if issues occur.

### Q: Does this work on Android 17?

A: Android 17 downloadable-font handling is included, but compatibility is not guaranteed. On at least one Moto G54 5G running Android 17, the emoji font changed but the keyboard disappeared. Test at your own risk and keep a recovery method ready.

### Q: Does this work with KernelSU?

A: Yes. KernelSU needs a meta module (for example **Meta OverlayFS**, **Magic Mount** or **meta-hybrid-mount**) to mount module files.

### Q: Why do some apps still show their own emojis?

A: Some apps use their own emoji set regardless of the system font (WhatsApp's emoji style setting, Telegram's built-in emojis, X/Twitter, Snapchat, etc.). Tap **Action** and reopen the app first.

### Q: How do I restore the stock emojis?

A: Remove/uninstall the **iOS Emoji** module in Magisk or KernelSU, then reboot. Do not just disable it. The module does not modify app data.

## Tested On

- **Motorola Moto G54 5G** — Android 17 *(emoji font changes; keyboard issue reported; test at your own risk)*
- **Poco F1**

Tested on another device? Open an issue with your device name, Android version and root manager.

## Troubleshooting

| Problem | What to do |
|---|---|
| Emojis did not change | Check that the module is enabled, the mount backend is active and reboot. |
| Installer warns no mount backend | Enable a meta module, reboot and flash again. |
| Keyboard missing or apps crashing after install | Remove the module and reboot (see the Android 17 warning above). |
| Chrome / Google app shows Google emojis | Tap **Action**, then reopen the app. |
| Facebook / Messenger shows its own emojis | Tap **Action**, then reopen the app. |
| Android 17 still shows Noto 3D emojis | Reboot once and check `/data/adb/modules/ios_emoji/service.log`; if Google downloaded a new emoji font while running, tap **Action** and reopen the app. |
| Logs | Service output is written to `/data/adb/modules/ios_emoji/service.log`. |

<details>
<summary>Old v26.4 leftovers</summary>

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

</details>

## Contributing

Contributions are welcome! If you'd like to contribute, please:

1. Fork the repository.
2. Create a new branch for your changes.
3. Submit a pull request with a detailed description of your changes.

Please ensure your code includes relevant documentation. Never include destructive steps (disabling Google Play services, modifying app data, clearing caches, `chmod 000`, or deleting `/data/fonts`). Test on your own device and mention your device, Android version and root manager in the pull request.

<details>
<summary>Project layout and build from source</summary>

```text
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
├── iOS_Emoji_Screenshot.jpg     # README preview image
├── CHANGELOG.md
├── CREDITS.md
├── NOTICE.md
└── LICENSE
```

```sh
git clone https://github.com/notankit404-dev/ios-emoji.git
cd ios-emoji
sh build.sh
# -> dist/iOS-Emoji-v26.4.2.zip
```

Requires `zip` and `sh`. The built ZIP contains the full 35 MB font and all module scripts.

</details>

## Credits

- **Apple Color Emoji** artwork © Apple Inc.
- iOS 26.4 Android font from **mistu01 / MFFMEmoji**.
- **Keinta15/Magisk-iOS-Emoji** (MIT) — original reference module and repository style inspiration.
- **dtingley11/KernelSU-iOS-Emoji** — safer bind-mount approach, known app emoji font targets and keyboard refresh ideas used as a reference.
- **samuelngs** — Apple Color Emoji TTF projects.
- Thanks to the **Magisk** and **KernelSU** teams.

See [CREDITS.md](CREDITS.md) for details.

## License

This project is licensed under the [MIT License](LICENSE). The bundled Apple Color Emoji font is **not** covered by the MIT License — see [NOTICE.md](NOTICE.md). This project is not affiliated with or endorsed by Apple Inc.
