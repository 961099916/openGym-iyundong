# Personal free Apple ID: run openGym on your iPhone

This branch (`local/ios-personal-signing`) is for installing the iPhone app with a **free
Personal Team**, plus the local **i运动** branding. Bundle ID is `com.zhangjiahao.opengym`.
Do not merge these personal IDs into upstream without intent.

## Git remotes (private fork)

- `origin` stays the public fork: `https://github.com/961099916/openGym.git` (do not push
  personal Bundle ID / i运动 onto its `main`).
- `personal` is the private working copy for this branch:
  `https://github.com/961099916/openGym-iyundong.git`.

## What was changed

- App Bundle ID: `ch.opengym.app` → `com.zhangjiahao.opengym`
- Entitlements emptied (free accounts cannot provision them): HealthKit, Associated Domains,
  NFC tag reading, App Groups
- App Group string updated to `group.com.zhangjiahao.opengym` in code (inactive without the
  capability)
- `capacitor.config.json` / Android left alone (`ch.duartesantos.opengym`)

## Targets excluded from the default Xcode project

The committed project only has the **App** target. These stay out unless you run the CI ruby
scripts (do **not** run them for free signing):

| Target | Script | Why excluded |
| --- | --- | --- |
| OpenGymWidgets | `ios/ci/add-widgets.rb` | App Groups + extension signing |
| AnimationPacksDownloader | `ios/ci/add-asset-downloader.rb` | App Groups / ExtensionKit |
| OpenGymWatch + WatchWidgets | `ios/ci/add-watch-app.rb` | HealthKit + App Groups |
| AppUITests | `ios/ci/add-ui-tests.rb` | CI only |

## Features disabled (runtime)

Without those entitlements / targets:

- Apple Health read/write and phone Live Workout session (HealthKit)
- Universal Links (`applinks:opengym.ch`); custom schemes `opengym://` and `opengym-ciq://` still work
- NFC sticker writing
- Home/Lock Screen widgets, Live Activity shared container, Apple-hosted animation packs
- Apple Watch companion app and its complications

## Xcode steps (after you log in)

1. Open `frontend/ios/App/App.xcworkspace` (workspace, not the `.xcodeproj`, so CocoaPods link).
2. Xcode → Settings → Accounts → add your free Apple ID.
3. Select the **App** target → **Signing & Capabilities**.
4. Team: pick your **Personal Team**. Leave **Automatically manage signing** on.
   Do not invent a Development Team ID in the project; Xcode fills it when you pick the team.
5. Plug in the iPhone, trust this computer if asked, select the phone as the run destination.
6. Product → Run. On the phone: Settings → General → VPN & Device Management → trust the
   developer app if iOS asks.
7. Free provisioning profiles **expire after 7 days**. Re-open the project and Run again to
   renew (or use AltStore / Sideloadly).

If Signing shows an error about a capability you did not add, confirm `App/App.entitlements` is
still an empty dict and that you did not run the `ios/ci/add-*.rb` scripts.

## SideStore IPA (less weekly cable)

Prefer CI: on the private repo `961099916/openGym-iyundong`, run Actions workflow
**iOS personal SideStore IPA** (`.github/workflows/ios-personal-sidestore.yml`) via
**workflow_dispatch**, or push to `local/ios-personal-signing`. Download artifact
`openGym-personal-sidestore-ipa` → `openGym-personal-unsigned.ipa` → import into
SideStore (My Apps → +). Full install / refresh steps:
[SIDESTORE.md](./SIDESTORE.md).

The runner builds with **`CODE_SIGNING_ALLOWED=NO`**. It does **not** use your Apple ID
or fake a free Personal Team. SideStore re-signs on the phone. Free profiles still last
about **~7 days**; SideStore uses **one** of the ~3 free app slots; first SideStore
install needs a **computer**.

Local build (same script CI runs):

```bash
cd frontend && npm ci
cd .. && scripts/ios/package-personal-unsigned-ipa.sh
```

Output (gitignored — never commit the ~200MB IPA):

`dist/ios-personal/openGym-personal-unsigned.ipa`

## Local Podfile notes for this machine

CocoaPods CDN (jsDelivr) was unreliable here, so the packaging script pins
`KeychainSwift` from `frontend/ios/App/Vendor/KeychainSwift` and omits
`CapacitorMlkitBarcodeScanning` (GoogleMLKit) after `cap sync`. Camera QR still uses
the web jsqr path. Do not merge those Podfile shortcuts upstream unless you mean to.
