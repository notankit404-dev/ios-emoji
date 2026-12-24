# iOS Emoji for Android

Bring the **iOS 26.4 Apple Color Emoji** set to any rooted Android device — systemlessly, with support for **Magisk, KernelSU, KernelSU Next, APatch and FolkPatch**.

[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Android](https://img.shields.io/badge/Android-10%2B-brightgreen)](#requirements)

> [!CAUTION]
> ## All iOS Emoji module builds are currently withdrawn
> **Do not install any iOS Emoji build on Android 17.**
>
> - **v26.4.2 broke the keyboard on Android 17.** The emoji font visibly changed, but the keyboard disappeared right after installing the module on a Moto G54 5G running Android 17. This is the same critical symptom that caused v26.4 to be withdrawn.
> - **v26.4.1 uses the same system font overlay** and is **not confirmed safe on Android 17**, so its module ZIP has been withdrawn as well.
> - **v26.4 was already withdrawn** for disabling Google font services, overwriting app-data fonts, clearing caches, changing permissions and deleting `/data/fonts`.
> - The `iOS-Emoji-v26.4.2.zip` and `iOS-Emoji-v26.4.1.zip` release assets have been removed. The v26.4.2 release is marked **withdrawn**, and the latest release currently offers **only the Cleanup recovery module**.
> - **Only the Cleanup module below is safe to flash right now.** A new iOS Emoji release will be published only after a fixed build is tested and the keyboard and apps are confirmed working.

## If an iOS Emoji module broke your phone

**Goal: remove the `ios_emoji` module so Android boots with its stock fonts and keyboard again.**

### 1. Root manager still opens (easiest)

1. Open **FolkPatch / Magisk / KernelSU / APatch → Modules**.
2. Find **iOS Emoji** and choose **Remove / Uninstall** — not just **Disable**.
3. **Reboot** the phone.
4. If the keyboard works again, stop here. **Do not reinstall any iOS Emoji ZIP.**

### 2. Keyboard still missing, or apps still broken: flash Cleanup v1.1

Download **[iOS-Emoji-Repair-v1.1.zip](https://github.com/notankit404-dev/ios-emoji/releases/download/v26.4.1/iOS-Emoji-Repair-v1.1.zip)** on the phone (or copy it from a computer).

1. Open the root manager → **Modules / Install** → select `iOS-Emoji-Repair-v1.1.zip`.
2. **Reboot** the phone and wait **2–3 minutes** after the home screen appears.
3. The Cleanup module automatically:
   - disables the old `ios_emoji` module (its font overlay and service), even if you could not remove it;
   - re-enables Google Play services' font provider and updater;
   - restores Messenger's font-folder permission;
   - removes font copies that v26.4 wrote into app data;
   - restarts the keyboard and affected apps.
4. Once the keyboard and apps work, **remove the Cleanup module** and reboot.

The Cleanup module installs **no font** and its installer finishes in a second. If installing v1.0 hung at “Repairing Google font services and app files…”, install **v1.1** above instead.

### 3. You cannot open the root manager

Pick whichever method you can access:

- **Custom recovery (TWRP / OrangeFox) with a file manager:** mount `/data` (enter your lock-screen password if asked), open `/data/adb/modules/`, delete the folder **`ios_emoji`** (or rename it to `ios_emoji.old`), then reboot.
- **Safe mode:**
  - **Magisk:** press **Volume Down** repeatedly during the boot animation until modules are disabled; remove the module in the Magisk app and reboot.
  - **KernelSU / KernelSU Next:** hold **Volume Down** while booting until modules are disabled; remove the module and reboot.
  - **FolkPatch:** quickly press and release **Volume Down** three times while booting. FolkPatch Safe Mode disables all modules and reboots normally. Once booted, remove the module in FolkPatch and reboot.
- **Computer with adb (USB debugging enabled):**

```sh
adb shell
su
rm -rf /data/adb/modules/ios_emoji
reboot
```

If `su` is not available in `adb shell`, try `adb root` first (works on some ROMs).

### 4. Old v26.4 leftovers (usually handled automatically by Cleanup v1.1)

Run this once in Termux or an adb root shell only if you removed an old module manually and the Cleanup ZIP is not available:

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

## Current status

The project is **not releasing an iOS Emoji module until the Android 17 keyboard failure is fixed and verified on a real device**.

What is known:

- A Moto G54 5G (`XT2343-5`) running Android 17 / FolkPatch installed v26.4.2. The emoji font visibly changed, but **the keyboard disappeared immediately after installing the module**.
- v26.4.2 added Android 17 downloadable emoji handling (`post-fs-data.sh` removing emoji update directories under `/data/fonts/files/~~…/`), late-boot bind mounts and `NotoColorEmojiFlags.ttf` / `NotoColorEmojiLegacy.ttf` / OEM `/product/fonts` aliases. Those changes did **not** prevent the keyboard failure.
- Because the font really does change before the keyboard breaks, the mount backend is working. The fault is now narrowed to the font overlay/aliases or the converted iOS CBDT/CBLC font on Android 17's font stack — not the old v26.4 app-data/GMS changes, which v26.4.1+ removed.
- Likely areas being investigated:
  - whether Android 17 / Gboard rejects or crashes on the converted iOS CBDT/CBLC `NotoColorEmoji.ttf`;
  - whether aliasing `NotoColorEmojiFlags.ttf` / `NotoColorEmojiLegacy.ttf` to the same full iOS font (or duplicate PostScript names) confuses the font service or keyboard;
  - how Android 17's Noto 3D downloadable fonts and `/data/fonts/files` interact with the overlay.

To help fix this, open an issue with: **phone model, ROM name/version, exact Android build number, root manager, whether the keyboard disappears only after reboot, and `/data/adb/modules/ios_emoji/service.log` if it exists**.

## Project layout

```
ios-emoji/
├── META-INF/…/update-binary     # Magisk recovery/app installer entry point
├── module.prop                  # module metadata + update checker URL
├── customize.sh                 # install-time alias/backend setup
├── post-fs-data.sh              # pre-boot downloadable emoji update handling
├── service.sh                   # late_start service: bind mounts + old-version repair
├── action.sh                    # Action button: re-apply bindings + restart apps
├── uninstall.sh                 # undo bindings and v26.4 leftovers
├── system/fonts/NotoColorEmoji.ttf  # iOS 26.4 Apple Color Emoji (CBDT/CBLC TTF)
├── updater.json                 # update metadata — currently a withdrawal kill switch
├── build.sh                     # builds dist/iOS-Emoji-v26.4.2.zip
└── .github/workflows/release.yml
```

## Build from source (development only)

> **Do not flash builds from this repository right now.** They are unverified and known to break the keyboard on Android 17.

```sh
git clone https://github.com/notankit404-dev/ios-emoji.git
cd ios-emoji
sh build.sh
```

Requires `zip` (or `python3`) and `sh`. The update checker (`updater.json`) is intentionally set to a low version code so root managers do not offer any broken release as an update.

## Credits

See [CREDITS.md](CREDITS.md). In short:

- Apple Color Emoji artwork © Apple Inc.
- iOS 26.4 Android font from **mistu01 / MEEMEmoji**.
- **Keinta15/Magisk-iOS-Emoji** (MIT) — the original reference module for iOS emojis on Android.
- **dtingley11/KernelSU-iOS-Emoji** — the safer bind-mount approach, known app emoji font targets and keyboard refresh ideas used as a reference.
- Thanks to **samuelngs** for his Apple Color Emoji TTF projects and to the Magisk, KernelSU, APatch and FolkPatch teams.

## License

The module scripts and build files are [MIT licensed](LICENSE). The bundled Apple Color Emoji font is **not** covered by the MIT license (see [NOTICE.md](NOTICE.md)) — it is Apple's proprietary artwork, included for personal, non-commercial system customization only. This project is not affiliated with or endorsed by Apple Inc.