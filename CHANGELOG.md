# Changelog

## v26.4.2 — 2026-12-24 (WITHDRAWN — breaks keyboard on Android 17)

**Withdrawn immediately. Do not install.** A user on a Moto G54 5G running Android 17 (FolkPatch) reported that after installing v26.4.2 the emoji font visibly changed, but **the keyboard disappeared**.

- **Do not install any current iOS Emoji module on Android 17.**
- The `iOS-Emoji-v26.4.2.zip` release asset has been removed and the release is marked withdrawn / pre-release.
- `v26.4.1` uses the same system font overlay and is also withdrawn for Android 17; its module ZIP asset has been removed too.
- `updater.json` is now a kill switch (version code below every published build) so root managers do not offer a broken release.
- Only the font-free Cleanup recovery module remains available: **[iOS-Emoji-Repair-v1.1.zip](https://github.com/notankit404-dev/ios-emoji/releases/download/v26.4.1/iOS-Emoji-Repair-v1.1.zip)**.
- A new build will only be published after the keyboard failure is understood, fixed and confirmed working on a real device.

<details>
<summary>What v26.4.2 attempted (kept for reference — none of it prevented the keyboard failure)</summary>

- **Android 17 downloadable emoji fonts:** Android 17 can receive Noto 3D emoji updates through Google Play services into `/data/fonts/files/~~…/`. Those files override `/system/fonts/NotoColorEmoji.ttf`. A new `post-fs-data.sh` removes **only downloaded emoji font update directories** before Android's font service loads them, so the module's systemless iOS font overlay is used. It never removes `/data/fonts` itself, its config, or non-emoji fonts.
- **Late-boot fallback:** if an emoji font update appears in `/data/fonts/files` after `post-fs-data`, `service.sh` bind-mounts the module font over the existing file. The uninstall script releases those mounts.
- **Flags / legacy aliases:** `NotoColorEmojiFlags.ttf` and `NotoColorEmojiLegacy.ttf` stay linked to the overlaid iOS font on Android 17, so flag and legacy emoji lookups use iOS flags too.
- **OEM product fonts:** install-time alias discovery now also checks `/product/etc/fonts_customization.xml` and mirrors matching `/product/fonts/*emoji*.ttf` names to the overlaid iOS font (useful for HyperOS and other OEM customizations).
- **Still non-destructive:** no Google Play services disabling, no app-data overwrites or deletions, no cache clearing, no `chmod 000`, and no `/data/fonts` deletion.
- If Google Play services downloads a brand-new emoji font while the phone is already running, tap the module's **Action** button and reopen the app, or reboot.

</details>

## v26.4.1 — 2026-12-24 (module build withdrawn for Android 17; Cleanup v1.1 stays available)

**Do not use the v26.4.1 emoji module on Android 17.** It uses the same `NotoColorEmoji.ttf` overlay as v26.4.2 and is not confirmed safe there. Its module ZIP asset has been removed; only the Cleanup recovery ZIP remains available from this release.

The v26.4.1 rebuild remains the safety baseline that removed v26.4's invasive steps. Also added **`iOS-Emoji-Repair-v1.1.zip`**, a font-free one-boot repair module for phones that are still broken after removing an iOS Emoji module (for example when the keyboard is missing and you cannot type cleanup commands).