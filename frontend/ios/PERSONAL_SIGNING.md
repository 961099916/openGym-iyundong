# Personal free Apple ID: run openGym on your iPhone

This branch (`local/ios-personal-signing`) is for installing the iPhone app with a **free
Personal Team**. Bundle ID is `com.zhangjiahao.opengym`. Do not merge these personal IDs into
upstream without intent.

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
