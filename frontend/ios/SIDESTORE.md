# SideStore: install openGym (Personal Team / free Apple ID)

IPA (unsigned; SideStore re-signs with your free Apple ID):

- **CI Artifact** (preferred): GitHub Actions workflow
  `iOS personal SideStore IPA` (`.github/workflows/ios-personal-sidestore.yml`)
  uploads `openGym-personal-unsigned.ipa` as artifact
  `openGym-personal-sidestore-ipa`.
- **Local:** `dist/ios-personal/openGym-personal-unsigned.ipa` (gitignored; built by
  `scripts/ios/package-personal-unsigned-ipa.sh`).

Bundle ID: `com.zhangjiahao.opengym`  
Branch: `local/ios-personal-signing` (paid entitlements stripped; App target only).

## Limits (unchanged by SideStore)

- Free Personal Team profiles still expire after about **7 days**. SideStore refresh
  renews another ~7 days; it does not extend Apple's official limit.
- Free accounts: about **3 apps per device**. **SideStore itself uses one slot**.
- First install of SideStore needs a **computer** (pairing / anisette / initial
  sideload). Later refreshes are mostly on-device (WireGuard VPN that SideStore sets up).

## Download from Actions → import into SideStore

1. On GitHub (`961099916/openGym-iyundong`): Actions → **iOS personal SideStore IPA** →
   Run workflow (branch `local/ios-personal-signing`), or wait for a push to that branch.
2. Open the finished run → Artifacts → download `openGym-personal-sidestore-ipa` → unzip
   if needed → you want `openGym-personal-unsigned.ipa`.
3. Get the IPA onto the phone (AirDrop, Files, iCloud Drive, or Finder).
4. SideStore → My Apps → **+** → import the IPA → Install.
5. If iOS asks, trust the developer under Settings → General → VPN & Device Management.
6. Before the ~7 day expiry, open SideStore and **Refresh** (or leave background refresh on).

CI never signs with your Apple ID. The runner builds with `CODE_SIGNING_ALLOWED=NO`;
SideStore performs the free Personal Team re-sign on device.

## First-time SideStore (computer once)

1. On a Mac or PC, follow https://sidestore.io (SideStore IPA + pairing file /
   Jitterbugpair or the current official pairing steps).
2. Install SideStore onto the iPhone with the free Apple ID.
3. On the phone: open SideStore, sign in with the **same** free Apple ID you use for
   Personal Team.
4. Enable the SideStore VPN / WireGuard profile when asked.
5. Then import `openGym-personal-unsigned.ipa` as above.

## This IPA intentionally omits

- HealthKit, Associated Domains, NFC, App Groups (Personal Team cannot provision them)
- Watch / Widgets / AnimationPacksDownloader targets
- Native Google ML Kit barcode pod on this personal path; in-app camera QR via jsqr
  still works

## Optional: Xcode Run with Personal Team

When the Apple ID works in Xcode → Accounts, Automatic Signing + Personal Team → Run on
the phone also renews the 7-day profile without SideStore. See
[PERSONAL_SIGNING.md](./PERSONAL_SIGNING.md).
