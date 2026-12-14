# App Store submission audit — MahjongGPT

Audited 2026-12-12 · 0 HARD BLOCK · 0 LIKELY REJECTION (code) · 5 manual items
Guidelines current as of this date — re-verify at
https://developer.apple.com/app-store/review/guidelines/

Scope: iPhone-only (`TARGETED_DEVICE_FAMILY = 1`), deployment target iOS 17,
built with Xcode 26.6 / iOS 26 SDK. Bundle id `com.mahjonggpt.MahjongGPT`,
version 1.0 (1).

---

## Live reviewer tests performed (iPhone 17 Pro simulator, clean device)

| Test | Result |
|---|---|
| Release build compiles | **pass** |
| `builtin-validationUtility -validate-for-store` | **pass** |
| Erase device → install → cold launch | **pass**, pid alive, UI rendered |
| Terminate → relaunch (stability + persistence) | **pass**, no crash |
| Dark appearance render | **pass** (fixed red brand theme by design) |
| Crash reports after full session | **none** |
| Engine checks (Swift `Checks` target) | **26/26 pass** |
| Scoring suite (`test-scoring.mjs`) | **27/27 pass** |
| Coach suite (`test-coach.mjs`) | **pass** |
| iOS ↔ web engine key parity (`test-sync.mjs`) | **pass** |

Not performed here: tap-through of every screen. The sandbox has no Simulator
GUI-automation bridge (`idb` absent, System Events blocked), so interactive
navigation must be driven by a human in the open Simulator or by an added
XCUITest target. All non-interactive reviewer checks above did run.

---

## HARD BLOCK
None found.

Note — the automated scan raised one (ITMS-90683, microphone purpose string).
**Refuted:** `Engine/Sound.swift` synthesises tile clacks with `AVAudioEngine` /
`AVAudioPlayerNode` on an `.ambient` (playback-only) session. No
`AVAudioRecorder`, no `requestRecordPermission`, no input node — the microphone
is never touched, so no `NSMicrophoneUsageDescription` is required.

## LIKELY REJECTION
None found in code.

Two scan findings were refuted:
- **1.2 UGC moderation (report/block/filter).** The in-app "chat" is the
  on-device `Coach` engine, not an LLM and not user-to-user. No user-generated
  content exists to moderate. Not applicable.
- **5.1.1 forced login.** The app is fully playable signed-out; accounts are
  optional and currently dark (`Account.configured == false`). Content is
  reachable without an account.

## RISK FLAG
All remaining flags are **App Store Connect / backend**, not code:

1. **Privacy policy URL (5.1.1(i))** — required because sign-in collects an email
   address. Must be a live public URL, and linked in-app, *once accounts ship*.
   Dark in a local-only v1.
2. **Demo credentials (2.1)** — only if accounts ship: App Review Information →
   Sign-in required must carry a working permanent account reaching every
   feature. A reviewer who cannot sign in rejects under 2.1.
3. **Support URL (1.5)** — live page with a real contact method.
4. **Age-rating questionnaire** — answer under the 5-tier system. No gambling for
   real money, no UGC → expected 4+.
5. **Price tier = $2.99** — set in Pricing and Availability. A paid-upfront app
   needs **no** StoreKit / in-app-purchase code (and this app has none — correct).

6. **`UIRequiresFullScreen` is deprecated as of iPadOS 26** — it still works, and
   App Review *requires* it of an app that does not support all four orientations
   (2.4.1), so it stays. Both devices are landscape-only by design. On iPhone that
   never letterboxes: the app simply renders sideways however the phone is held.
   On iPad, held in portrait, the system letterboxes the landscape window with
   black bars above and below — verified on an iPad Pro 13-inch. Those bars are
   the system's compatibility frame, outside the app's window, so nothing in the
   app can colour them; it is the accepted cost of landscape-only here. Apps built
   against the iOS 27 SDK lose the opt-out and are resized instead, so a later
   version has to cope with a resizable window.

7. **The opening card runs on launch, not on sign-in** — five seconds of a
   turn-your-screen glyph before the hero. Accounts are unconfigured in this
   build, so launch is the only way in; if accounts ship, decide then whether the
   card belongs after authentication instead.

## RESOLVED

| Item | How |
|---|---|
| Export compliance (ITSAppUsesNonExemptEncryption) | **Fixed** — set to `NO` in both build configs; verified `false` in built Info.plist |
| Account deletion (5.1.1(v)) | Verified — `deleteAccount()` → server RPC `/rest/v1/rpc/delete_account` |
| Version identifiers (2.1) | Verified — `MARKETING_VERSION 1.0`, `CURRENT_PROJECT_VERSION 1` via build settings |
| Terms of Use / EULA link (3.1.2) | N/A — no subscription/IAP; Apple standard EULA applies |
| Required-reason API manifest (ITMS-91053) | Clean — UserDefaults declared (CA92.1) |
| Third-party SDK manifests (ITMS-91061) | Clean — no listed SDKs |
| App icon / launch (ITMS-90022) | Present |
| Privacy manifest accuracy | Email + gameplay content, linked, not tracking — matches code |

## SUBMISSION ARTIFACTS (live in App Store Connect, not code)

| Item | Status |
|---|---|
| Price tier $2.99 | **To set** in Pricing and Availability (console only) |
| Privacy policy URL live + linked in-app | Needed only if accounts ship |
| Support URL with contact method | Unverified — set before submitting |
| Demo credentials | Needed only if accounts ship |
| Age rating questionnaire | To answer (expected 4+) |
| Screenshots match build | To upload (iPhone sizes only) |
| Export compliance answered | Covered by Info.plist flag; TestFlight will not stall |

## Open decision (gates two items above)

Accounts in v1, or local-only v1? `Account.project` / `Account.publishable` are
empty and the Supabase migration (`supabase/migrations/…accounts.sql`) is not
deployed. Local-only ships now with the account UI hidden; cloud sync can follow
in 1.1.

## Manual checklist (static analysis cannot verify)

- [ ] Screenshots and description match the shipped build (2.3)
- [ ] Price tier set to $2.99 in Pricing and Availability
- [ ] If accounts ship: demo account in App Review notes, tested cold-install (2.1)
- [ ] Age-rating questionnaire answered (5-tier system)
- [ ] App Privacy labels match data flows and `PrivacyInfo.xcprivacy` (5.1.1)
- [ ] Support URL live with a real contact method (1.5)
- [ ] If accounts ship: privacy policy URL live and linked in-app (5.1.1(i))
- [ ] Icon and name use no other developer's brand (4.1(c))
- [ ] Tested on a physical device, cold install, Airplane Mode
- [ ] Human tap-through of every screen (or add an XCUITest)

---

*Not legal advice. Apple's guidelines change; re-verify against the live page
before submitting.*
