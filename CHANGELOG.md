# Changelog

## v26.4.2 — 2026-12-24

**Android 17 emoji font handling update.**

- **Full iOS 26.4 Apple Color Emoji font:** bundled `system/fonts/NotoColorEmoji.ttf` (`35,321,980` bytes, Unicode 17.0, CBDT/CBLC).
- **Systemless overlay:** replaces `/system/fonts/NotoColorEmoji.ttf` without modifying the system partition.
- **Android 17 downloadable emoji fonts:** `post-fs-data.sh` removes **only downloaded emoji font update directories** under `/data/fonts/files/~~…/` before Android's font service loads them, so the module's iOS overlay is used. It never removes `/data/fonts` itself, its config, or non-emoji fonts.
- **Late-boot fallback:** if an emoji font update appears under `/data/fonts/files` after `post-fs-data`, `service.sh` bind-mounts the module font over the existing file. `uninstall.sh` releases those mounts.
- **Flags / legacy aliases:** `NotoColorEmojiFlags.ttf` and `NotoColorEmojiLegacy.ttf` are linked to the overlaid iOS font on Android 17.
- **OEM product fonts:** install-time alias discovery also checks `/product/etc/fonts_customization.xml` and mirrors matching `/product/fonts/*emoji*.ttf` names.
- **Non-destructive:** no Google Play services disabling, no app-data overwrites or deletions, no cache clearing, no `chmod 000`, and no `/data/fonts` deletion.
- **Action button:** re-applies bindings and restarts keyboard, browsers and messaging apps.
- **Supported root managers:** Magisk and KernelSU.
- **Release ZIP:** `iOS-Emoji-v26.4.2.zip`, 34,479,037 bytes, SHA-256 `8c5d1c94743068aa845b29913b816fc0fc444db698a23c4d011f8ea171712415`.

> ⚠️ **Android 17 warning:** test at your own risk. On at least one Moto G54 5G (Android 17), the emoji font changed but the keyboard disappeared after installing this version. If that happens, remove the iOS Emoji module in your root manager and reboot; details are in the README.

## v26.4.1 — 2026-12-24

**Safety rebuild — removes every destructive step from v26.4.**

Also added **`iOS-Emoji-Repair-v1.1.zip`**, a font-free one-boot recovery module for phones that were still broken after removing v26.4.

- Disables the old `ios_emoji` module automatically if present.
- After boot, re-enables Google font services, restores Messenger's font-folder permission, removes leftover font copies and restarts the keyboard and affected apps.
- **v1.1:** installer finishes instantly; package-manager commands run only after Android has booted.

v26.4 changed too much on the device and could leave the keyboard missing and apps crashing on some ROMs. v26.4.1 removes the destructive steps:

- Removed disabling of Google Play services `FontsProvider` / `UpdateSchedulerService`.
- Removed the boot-time scan of `/data/user` that overwrote `*emoji*.ttf` files inside app data.
- Removed copying files into Facebook / Messenger data, `chmod 000` on Messenger's font directory and clearing app caches.
- Removed deleting `/data/fonts` and Google Play services font caches.
- Removed broad `fonts.xml` / `font_fallback.xml` scanning; alias names must now be known emoji font names or contain "moji".
- Emoji font aliases are relative symlinks instead of 35 MB copies.
- App-managed emoji fonts (Google Play services downloads, Facebook / Messenger) are overlaid with a safe bind mount, only when the file already exists.
- Cleanup script removes leftovers from v26.4.

## v26.4 — 2026-12-24 (broken, do not use)

Initial release.

- iOS 26.4 Apple Color Emoji font (Unicode 17.0), converted to Android CBDT/CBLC and shipped as `NotoColorEmoji.ttf`.
- Systemless replacement of the system emoji font through the module `system/` overlay.
- **Broken / unsafe:** its invasive service script (disabling Google font services, overwriting fonts inside app data, locking Messenger's font directory, clearing caches and deleting `/data/fonts`) could leave the keyboard missing and make apps crash on some devices. Use v26.4.2 instead.
