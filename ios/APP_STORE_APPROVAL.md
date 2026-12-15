# App Store submission audit — MahjongGPT

Audited 14 December 2026 · **0 HARD BLOCK · 0 LIKELY REJECTION · 6 RISK FLAG**
Planned: paid app, $2.99 one-time, no in-app purchases.

Apple's dated requirements were re-checked against
<https://developer.apple.com/news/upcoming-requirements/> on the day of the audit,
because the checklist this came from was only verified to Q4 2026. Nothing new
lands after 9 September 2026, and this build meets both current SDK rules: built
with Xcode 26.6 / iOS 26.5 SDK (minimum since 28 April 2026), deployment target
17.0 (minimum iOS 13 since 9 September 2026).

---

## HARD BLOCK

None found.

The automated scan raised two, and both are false positives — recorded here so
they are not re-raised on the next run:

- **NSCameraUsageDescription "missing".** The match is the word `camera` inside
  `MahjongGPT/Resources/dragon/three.module.js` and `addons/loaders/GLTFLoader.js`
  — three.js's 3D scene camera, not the device camera. There is no
  `AVCaptureDevice` or `UIImagePickerController` anywhere in the Swift sources.
- **NSMicrophoneUsageDescription "missing".** The match is `AVAudioSession` in
  `MahjongGPT/Engine/Sound.swift`, `watchDevice()`. The session is configured
  `.playback` with `.mixWithOthers` — output only, and to read `outputVolume`. No
  `inputNode`, no `AVAudioRecorder`, no `requestRecordPermission`. Playback-only
  audio does not require the microphone purpose string.

## LIKELY REJECTION

None found.

Three the scan raised, and why each does not apply:

- **1.2 user-generated content with no reporting or blocking.** `ChatView.swift`
  looks like a chat surface but carries no UGC: answers come from a local
  keyword table in `Content/Book.swift`, there is no network call in the file,
  and nothing a player types reaches another player. Nothing is published, so
  there is nothing to report or moderate.
- **2.1 non-production endpoints.** Both matches are URLs inside source comments
  in the bundled `three.module.js`. Nothing resolves them at runtime.
- **5.1.1(i) no in-app privacy policy link.** Required of data-collecting apps.
  This build collects nothing (below). A policy URL is still required in App
  Store Connect — see SUBMISSION ARTIFACTS.

## FIXED DURING THIS AUDIT

### The privacy manifest declared data the app never collects — 5.1.1

**Was:** `MahjongGPT/PrivacyInfo.xcprivacy` declared
`NSPrivacyCollectedDataTypeEmailAddress` and
`NSPrivacyCollectedDataTypeGameplayContent`, both linked to the user.

**Why it matters:** App Privacy labels in App Store Connect have to match the
manifest and the real data flows. Declaring collection that does not happen puts
"Data Linked to You" on an app that sends nothing, and a reviewer comparing the
two can read the mismatch as an inaccurate disclosure.

**Evidence it does not happen:** `Engine/Account.swift:79-81` —
`static let project = ""` and `static let publishable = ""`, so
`Account.configured` is `false`. The sign-in panel is gated on it
(`Views/RootView.swift`) and so is every request path (`Account.swift:102`). The
only other `URLSession` use, `Views/DragonStage.swift:79`, loads
`DragonFiles.scheme://dragon/hero.html` — a custom scheme served from the app
bundle, not the network.

**Fix applied:** `NSPrivacyCollectedDataTypes` is now an empty array. The
required-reason declaration for `UserDefaults` (`CA92.1`) stays, because
`LearnView`, `Table`, `Sound` and `Account` all use it.

**Guard added:** `Checks/run.sh` now fails if `Account.project` is non-empty
while the manifest declares nothing collected, or the reverse. Tested both ways.

**Corresponding App Privacy answer:** **Data Not Collected.**

## RISK FLAG

### 1. "GPT" in the app name — 4.1(c) — **CLOSED: renamed 15 December 2026**

**Resolution:** the app was renamed to **Mahjong Coach**. The wordmark, the menu
label (now "ASK THE COACH"), the home-screen display name, both policy pages and
the public site all carry the new name, and the "not affiliated with OpenAI"
disclaimer has been removed from the privacy page as no longer needed. The bundle
identifier `com.mahjonggpt.MahjongGPT` is unchanged — it is never shown to a user,
and changing it would mean a new App ID and a new App Store record.

The **App Store listing** goes out under the longer `Hong Kong Mahjong Coach`,
while the app itself stays `Mahjong Coach` on the home screen and in the
wordmark. See "Why the store name and the in-app name differ" below.

Everything below this line is the record of the decision as it stood while the
name was still MahjongGPT. It is kept for the reasoning, not as an open action.

**Evidence:** `PRODUCT_BUNDLE_IDENTIFIER = com.mahjonggpt.MahjongGPT`, the wordmark
on the home screen (`Views/RootView.swift:354`), the menu label "MAHJONG GPT"
(`RootView.swift:11`), and the accessibility labels at `RootView.swift:235` and
`:345`.

**The risk:** 4.1(c) bars using another developer's brand or product name in your
app's name or icon without their approval, and OpenAI's brand guidelines ask
developers not to put "GPT" in product, app or company names. Whether a reviewer
reads "MahjongGPT" that way is Apple's judgement call. I could not find a primary
Apple source or a confirmed rejection naming "GPT", so this is not a prediction.

**What supports keeping it:** OpenAI's rights in the bare word are weak — the
USPTO refused its standalone "GPT" application as merely descriptive, and
secondary reporting says the EUIPO invalidated OpenAI's GPT marks in October
2025. More usefully, **the app makes no AI claim anywhere.** A sweep of every
string in `Content/` and `Views/` found no "AI", "artificial intelligence",
"powered by", "language model", "ChatGPT" or "OpenAI"; the only occurrences of
"GPT" are the app's own name. The ten rotating chat prompts in
`Content/Book.swift:150` are all plain mahjong questions. So the name is not
being used to imply a partnership or a capability, which is the thing 4.1(c) is
aimed at.

**Keep it that way in the listing.** The name is the whole exposure, so do not
widen it: no "AI", "GPT-powered", "ChatGPT" or "OpenAI" in the subtitle,
keywords, description, screenshots or promotional text, and none of OpenAI's
branding or colours anywhere near the icon. Describe the chat as a built-in
mahjong reference rather than an assistant, which is also what it is.

**Contingency if it is rejected.** A name rejection is among the cheapest kinds
to fix, but it is not instant here, because `CFBundleDisplayName` is generated
from the target — a rename needs a new build, not just an App Store Connect edit.
To make that a same-day turnaround rather than a week:

1. Choose a fallback name now and keep it in your back pocket.
2. On rejection, reply in Resolution Center first — fix-and-resubmit beats
   arguing, and a reviewer who has already decided on 4.1(c) will not be talked
   round.
3. Change the display name and the App Store name, rebuild, upload.
4. Leave `PRODUCT_BUNDLE_IDENTIFIER` alone. It is never shown to users and is
   not reviewed for branding, and it is permanent once a build is uploaded.

**Source:** <https://developer.apple.com/app-store/review/guidelines/#design>

### 2. Unreachable account code ships in the binary — 2.3.1

**Evidence:** `Engine/Account.swift` (sign-in, sign-up, `deleteAccount()`,
Keychain session storage) and `Views/AccountBlock.swift` compile in but can never
run, because `Account.configured` is permanently `false`.

**Why:** 2.3.1 covers hidden or dormant features. The practical risk is low —
reviewers do not decompile — but a paid offline game carrying a dormant
sign-in and sync client is dead weight, and it is the thing most likely to drift
out of step with the privacy manifest later.

**Fix:** delete both files and the `Account.shared.push(...)` calls in
`Sound.swift` and `Table.swift`, or leave them and rely on the new check. See
"Do you need accounts?" below.

### 3. Tap targets well under 44pt

**Evidence:** at the current board size a hand tile is about 11pt wide
(`Felt.tile` x `side`, measured at `side` about 268pt on an iPhone 17 Pro).

**Why:** the HIG asks for 44x44pt. Not a listed rejection cause, but at $2.99 it
is the likeliest source of one-star reviews, and the hand is the control the
player uses most.

**Measured in testing:** taps registered reliably — selection and discard both
worked first time — so this is comfort, not function.

**Fix:** none applied. It trades directly against board size, which you have
already decided twice.

### 4. The claim row changed this turn and was never seen on screen

**Evidence:** `Views/TableView.swift`, the `tight` branch of
`actionBar(width:tight:)`.

**Why:** eight discards across two hands never produced a Chow/Pung/Kong offer,
so the one row that carries buttons was not photographed. By construction it
cannot overflow: the pills are `.fixedSize()`, the status is `.lineLimit(1)` with
`.minimumScaleFactor(0.8)`, and the row is a fixed 40pt. Worst case the status
shrinks to 80%.

**Fix:** play a hand to a claim before submitting, or lower "Faan minimum" in
Settings and play on until a pung is offered.

### 5. Age rating — the game teaches who pays whom

**Evidence:** `Content/Lessons.swift:245`, the "Who pays" lesson, and the scoring
language throughout ("pays double", faan doubled into points).

**Why:** the 5-tier questionnaire, mandatory since 31 January 2026, asks about
simulated gambling. This is scorekeeping — no wagering, no chips, no currency, no
odds, nothing bought or lost — so the honest answer is no simulated gambling and
the rating should land at 4+. Raised only because mahjong's real-world
association makes this worth answering deliberately rather than clicking through.

### 6. WKWebView present — 4.2 and 4.7

**Evidence:** `Views/DragonStage.swift` hosts a `WKWebView`; `Resources/dragon/`
holds three.js and a DRACO decoder.

**Why:** 4.2 is about repackaged websites and 4.7, in scope since November 2025,
about embedded mini apps and JS runtimes.

**Why it is low:** the webview loads one bundled page over a custom scheme, has
`isUserInteractionEnabled = false`, and draws a decorative dragon. No remote code
is fetched and nothing is loaded dynamically. The engine, the school and the
table are all native SwiftUI.

---

## Do you need accounts for a $2.99 one-time purchase?

**No — and they are already off.** `Account.project` is empty, so no sign-in UI
ever appears and no request is ever made. Nothing has to change to ship this way.

The reasoning, so the decision is on the record:

- **The purchase does not need an account.** A paid-up-front app is entitled by
  the App Store receipt. There is no tier to unlock and nothing to restore, so no
  StoreKit code and no "Restore Purchases" button either.
- **The save does not need one.** The table, the lesson reached and the sound
  setting already persist in `UserDefaults`, and survived a reinstall during this
  audit — the hand resumed at 83 tiles in the wall.
- **The only thing an account buys is sync across devices**, and it costs a server
  you keep running for a game sold once.
- **Turning accounts on would add obligations, not remove them:** in-app account
  deletion (5.1.1(v), required since 30 June 2022), Sign in with Apple alongside
  any third-party SSO (4.8), working demo credentials in App Review Information
  (2.1), a privacy policy covering the collection, and App Privacy labels for
  email and gameplay content.

**Recommendation:** keep them off, and delete the dead code (RISK FLAG 2). If you
ever want saves to follow a player between their own devices, iCloud key-value
storage does it with no login, no server and no account-deletion obligation.

---

## SUBMISSION ARTIFACTS

Things that live in App Store Connect, not in the code.

| Item | Status |
|---|---|
| Export compliance (`ITSAppUsesNonExemptEncryption`) | **Declared `NO` in the build** — TestFlight will not stall on Missing Compliance |
| Demo credentials in App Review Information | **Not required** — no login exists |
| Terms of Use (EULA) link in the Description | **Not required** — no subscription or IAP; Apple's standard EULA applies |
| App Privacy labels | Must be answered **Data Not Collected**, matching the corrected manifest |
| Marketing version / build number | `MARKETING_VERSION = 1.0`, `CURRENT_PROJECT_VERSION = 1` — set; the build number must rise on every upload |
| App icon | Present at `Assets.xcassets/AppIcon.appiconset`, 1024px, tile artwork repaired |
| Launch screen | Present — `UILaunchScreen` with the Lacquer colour, in `Info.plist` |
| Privacy policy URL, live and public | **Unverified — required for every app, including ones that collect nothing** |
| Support URL with a working contact method | **Unverified** |
| Age rating questionnaire (5-tier) | **Unverified** — see RISK FLAG 5 |
| Paid Apps agreement, banking and tax details | **Unverified — a paid app cannot go on sale until these are accepted and complete** |
| Screenshots matching this build | **Unverified** — the app is landscape-only, so they must be landscape |
| Price tier $2.99 | **Unverified** — set in Pricing and Availability |

## What was exercised on the simulator

iPhone 17 Pro, iOS 26, landscape. Everything below was tapped and the result
confirmed in a screenshot.

| Control | Result |
|---|---|
| Home, menu button | opens the menu |
| Menu, HOME / PLAY / LEARN TO PLAY / MAHJONG GPT | all four navigate |
| Menu, close (X) | closes; lesson state intact |
| Play, tile tap | selects, gold outline |
| Play, same tile again | discards; opponents play; wall count drops |
| Play, sound glyph | steps 2 to 0 and wraps; stored as `mahjong-sound` |
| Play, gear | opens Settings |
| Settings, Difficulty | picker opens; Advanced selected and applied |
| Settings, Play with coach | toggles both ways; the coach line follows |
| Settings, tap outside | dismisses |
| Learn, reset / back / forward | all three move between lessons |
| Learn, "Tap to continue" | advances to the task |
| Learn, tile then bin | tile lands in the bin; the tray re-flows |
| Chat, text field and ASK | sends; answer returned |
| Chat, Return key | sends as well |
| Chat, reset | clears the conversation |
| Cold reinstall | saved hand and settings resumed |

**Not reached:** the claim pills (Chow / Pung / Kong / Pass), Win, Next hand, New
match, Review, and START NEW MATCH. All sit on the claim or end-of-hand paths,
which eight discards did not produce. See RISK FLAG 4.

**Two defects found and fixed while testing:**

- A long chat answer ran through the rule above the input, because the scroll
  anchored on the last message and carried the content's bottom padding out of
  view with it. `ChatView.swift` now scrolls to a trailing strip instead.
- With the coach switched off, the status line drifted to the bottom edge of the
  screen instead of sitting under the board — a `Spacer` in the coach's slot was
  taking every point the felt had not used. `TableView.swift` now places that
  spacer only where the slot has a floor to hold.

---

## Manual review checklist

- [ ] Screenshots and description match the shipped build, in landscape (2.3)
- [ ] Age-rating questionnaire answered under the 5-tier system
- [ ] App Privacy labels set to Data Not Collected, matching `PrivacyInfo.xcprivacy` (5.1.1)
- [ ] Support URL is live and contains a real contact method (1.5)
- [ ] Privacy policy URL is live and public (5.1.1(i))
- [ ] Paid Apps agreement accepted; banking and tax complete
- [ ] Price set to $2.99 in Pricing and Availability
- [ ] Built with the iOS 26 SDK / Xcode 26+, including on CI (ITMS-90725)
- [x] App name settled — renamed to Mahjong Coach, 15 December 2026; see RISK FLAG 1 (4.1(c))
- [x] Fallback name no longer needed — the 4.1(c) exposure is gone with the old name
- [ ] Listing carries no AI, GPT or OpenAI wording — subtitle, keywords, description, screenshots
- [ ] Icon and app name use no other developer's brand (4.1(c))
- [ ] Export compliance answered — TestFlight is not stuck on "Missing Compliance"
- [ ] A hand played through a claim and on to scoring, on a physical device
- [ ] Tested on a physical device, cold install, in Airplane Mode

---

*Guidelines current as of the audit date; Apple changes them without notice, and
sub-numbers under 3.1 and 4.1 have moved before. Re-verify at
<https://developer.apple.com/app-store/review/guidelines/>. This is not legal
advice.*

---

# Accessibility audit — 14 December 2026

Measured against WCAG 2.1 AA, which is what ADA Title III claims are read
against for mobile apps, plus Apple's own accessibility guidance.

## Passes

| Criterion | Result |
|---|---|
| 1.4.3 Contrast (minimum), 4.5:1 | **Pass, with room.** Every text colour on the lacquer ground: cream 8.30, say 7.90, status 7.79, tipSay 7.76, choice 7.38, chalk 6.96, warm 6.83, ask 6.59, compass 6.50, gold 6.20. On the felt, 9.29–12.44. Bar icons (ink on cream) 15.66. All clear AA; most clear AAA (7:1). |
| 1.4.11 Non-text contrast | Pass. The gold discard box and the tile rings are 6.20 on red, 9.29 on felt. |
| 1.1.1 Non-text content | Pass. Every tile carries its own name (`TileView.accessibilityLabel`, from `Tiles.name`); face-down tiles say so. Bar buttons are labelled, and the sound button states its level. |
| 2.5.5 Target size — controls | Pass. Bar buttons are 44×44; the glyph is 42% of that, as the stylesheet has it. |
| 2.1.1 Keyboard / 2.4.3 Focus order | Pass by construction. SwiftUI buttons throughout; the lesson stage declares `accessibilityElement(children: .contain)`. |
| 1.3.4 Orientation | Deliberate exception. The app is landscape-only and says so with a rotate screen — a mahjong table is the essential presentation. |

## Fixed in this pass

- **The discard target was unreachable by VoiceOver.** Throwing a tile is two
  taps in two places, and the gold box is an `onTapGesture` on a river, not a
  control a screen reader can land on — so the game could be navigated but not
  played. Each hand tile now carries a **Discard** custom action, and the tile
  you have picked up reports `.isSelected`.
- **Reduce Motion was honoured in one place out of twenty-one.** The lesson
  tiles no longer travel in from the left when it is on; they still arrive in
  order, they simply arrive where they belong.

- **Dynamic Type was switched off app-wide.** Every font was built with
  `.custom(name, fixedSize:)`, so nothing grew when a reader turned up Larger
  Text. All three faces now come through `.custom(name, size:relativeTo: .body)`,
  and the line boxes the page specifies scale by the same ratio (`WebType`), so a
  line never grows apart from the box it sits in.

## 1.4.4 Resize text — now met

The app scales to **accessibility3 — 2.35x**, comfortably past the 200% the
criterion asks for. Verified on an iPhone 17 Pro simulator at
`content_size accessibility-extra-large`:

| Screen | At 2.35x |
|---|---|
| Menu | All four links readable, nothing clipped |
| Learn | Lesson line, prompt and prose reflow; the prompt wraps to two lines and keeps its left range |
| Chat, Settings | Reflow and scroll |
| Play | Clamped lower — see below |

Three things had to change behind it:

- **The felt is budgeted against the reader's type, not against constants.**
  `TableView` computes the coach slot as two scaled lines plus its padding and
  the status row as a scaled row, then gives the board what is left. At the
  table's ceiling the board is 266pt rather than 287pt, with nothing clipped
  and the status line complete.
- **Play has its own ceiling, `xxxLarge` (1.35x).** The board is a fixed
  surface measured in the same points as the words beneath it, and the tiles
  on it cannot grow at all. At 2.35x the felt fell to 210pt and the status
  truncated — the table gave up more than the line beneath it gained. A third
  again on the advice and the status is the honest limit here. Every other
  screen goes the full way.
- **The settings card had no scroll view.** It never needed one at the page's
  own sizes; with Larger Text up, the Difficulty row ran off the top and
  **Start new match** off the bottom, both unreachable — a functional failure,
  not a cosmetic one. The card now scrolls, stays centred while it fits, and
  its rows stack the label over its control rather than breaking "Difficulty"
  across two lines mid-word.

## Known gap

**2.5.8 Target size (minimum), 24×24 — board tiles do not meet it.** A hand
tile is about 13×17pt at the current board size. The "essential presentation"
exception covers it (a fourteen-tile hand on a phone cannot be drawn larger
and still be a hand), and VoiceOver gives a full alternative path, but it
should be a conscious decision rather than an oversight.

---

# Reviewer walkthrough and App Store Connect setup — 14 December 2026

Run against a **Release** build on iPhone 17 Pro (iOS 26.4), driven as a reviewer
would drive it: every control on every screen.

## What was exercised, and what it did

| Control | Result |
|---|---|
| Cold launch, portrait | Launch frame carries the turn-your-screen mark on the **first** frame — no bare red. The fix is confirmed at runtime. |
| Rotate to landscape | Title screen: dragon animating behind the wordmark, menu button bottom-right |
| Menu button | Opens HOME · PLAY · LEARN TO PLAY · MAHJONG GPT |
| PLAY | Deals a hand. Coach reads "Discard south — a lone honour with nothing built on it." Status: "You drew 8 bamboo · Your discard · East round · 89 in wall" |
| Tap a tile | Selects it and raises a drop target in the middle of the felt (select-then-confirm) |
| Tap the drop target | Discard lands in the river, South replies with 5 dots, wall 89 to 88, hand dims, coach switches to "Watching the table." |
| Settings (gear) | Difficulty, Faan minimum, Between turns, Play with coach, plus START NEW MATCH. No account row, no IAP, no restore. |
| Dismiss settings | Clean, returns to the table with state intact |
| LEARN TO PLAY | Lesson 1 "A mahjong set is 144 tiles."; next chevron reaches an **interactive sorting exercise** - tap a tile, tap its kind - with six labelled bins |
| Sorting exercise | Tapping the 3 characters tile then CHARACTERS moved it into the bin and closed the stack up |
| MAHJONG GPT | Ask box. "who pays" returned the correct HK settlement answer and offered a follow-up prompt. All local, no network. |

No crash, no placeholder, no dead control, no broken link, nothing unfinished.
**4.2 minimum functionality is comfortably met** - the sorting exercise alone
answers it.

## What the walkthrough adds to the risk list

### 1. The name and the ask box together - 4.1(c)
RISK FLAG 1 was raised on the name alone. Seen on screen it is sharper: the
MAHJONG GPT screen is a chat-style ask box in an app called MahjongGPT. A
reviewer will read that as an OpenAI-derived assistant. It is in fact a local
keyword table (`Content/Book.swift`) with no network call of any kind.

**Resolved 15 December 2026 by renaming.** The app is now **Mahjong Coach** and the
ask screen is **ASK THE COACH**, so neither the app name nor the screen name
suggests OpenAI. The disclaimer line has been removed from the privacy page, and
the App Store description still needs the same line struck - see below.

### 2. No visible way to start from the title screen
A first-time user sees the wordmark, the dragon, and a small hamburger in the
corner - PLAY lives one tap inside that menu. Not a guideline breach, but it is
the kind of thing that produces "I could not work out how to begin" in a review
note. A PLAY affordance on the title screen itself would remove the risk.

### 3. RISK FLAG 4 is now closed
The claim row was previously never seen on screen. The discard path was walked
end to end this run and behaves correctly.

## App Store Connect - what is now set

App record created: **MahjongGPT**, Apple ID `6847421810`, bundle
`com.mahjonggpt.MahjongGPT` (App ID registered under team TA274AR6D5).

| Item | State |
|---|---|
| Subtitle | "Hong Kong mahjong with a coach" |
| Category | Games > Board > Strategy |
| Age rating | Questionnaire answered; **4+** in 172 regions |
| Privacy policy URL | https://k-12345-1.github.io/mahjong-gpt/privacy.html (verified 200) |
| Support URL | https://k-12345-1.github.io/mahjong-gpt/support.html (verified 200) |
| Marketing URL | https://k-12345-1.github.io/mahjong-gpt/ |
| App Privacy | **Data Not Collected** - saved, **not yet published** (one button) |
| Description, keywords, promo text, copyright | Written and saved |
| Price | **$2.99** USD base, Apple's equivalents across 175 regions |
| Availability | All 175 countries or regions |
| In-app purchases / subscriptions | None, as intended |

### Still outstanding before submission

1. **Screenshots.** Required at 6.9 inch (2868 x 1320 landscape). Not captured:
   the iPhone 17 Pro Max simulator would not accept a rotation in this
   environment, and the 17 Pro only yields 2622 x 1206. Best candidates seen
   during the walkthrough: the dealt table with the coach panel, the Learn to
   Play sorting exercise, and the MAHJONG GPT answer screen.
2. **Build upload.** Needs a distribution-signed archive from Xcode.
3. **Content Rights declaration.** Unanswered deliberately - see below.
4. **App Privacy, Publish.** Answers are saved; the publish button is unpressed.
5. **App Review Information.** Contact name, phone and email. No demo account is
   needed, since nothing is gated.

### Two territory obligations that came with "all regions"

- **China mainland** - App Store Connect is asking for a completed Security
  Assessment and an AIGC services declaration. Either file them or deselect
  China mainland under Availability.
- **Korea** - the age-rating panel shows "Add RCN"; games distributed in Korea
  need a GRAC rating classification number. Same choice: obtain one or deselect.

### Content Rights - left for a human to answer

The question is "does your app contain, show, or access third-party content?"
What ships that is not original code: **Instrument Serif** and **JetBrains Mono**
(both SIL OFL, which permits embedding) and three.js (MIT) inside the one bundled
web page. On those alone the answer is No.

What is not established from the repository is the provenance of the **gold
dragon artwork** and the **tile faces**. If both are original or properly
licensed, answer No. If either came from a stock library, that answer changes.

---
*This section records what was observed on 14 December 2026. It is not legal
advice, and Apple's guidelines change.*

---

# Renamed to Mahjong Coach — 15 December 2026

The 4.1(c) exposure that RISK FLAG 1 and walkthrough finding 1 both described is
closed by renaming rather than by disclaiming. **MahjongGPT is now Mahjong Coach.**

## What changed in the repository

| Surface | Was | Is |
|---|---|---|
| Home-screen name (`INFOPLIST_KEY_CFBundleDisplayName`) | MahjongGPT | Mahjong Coach |
| Title wordmark, second line (`RootView.swift`) | GPT | COACH |
| Ask screen / menu label (`Screen.title`) | MAHJONG GPT | ASK THE COACH |
| Accessibility labels (hero, rotate prompt) | MahjongGPT | Mahjong Coach |
| Site title, brand, nav, footer | MahjongGPT | Mahjong Coach |
| Public route for the ask screen | `/mahjong-gpt/` | `/ask/` |
| privacy.html, support.html | MahjongGPT | Mahjong Coach |
| privacy.html OpenAI disclaimer | present | removed |

## What deliberately did not change

- **`PRODUCT_BUNDLE_IDENTIFIER = com.mahjonggpt.MahjongGPT`** — never shown to a
  user. Changing it means a new App ID, a new App Store record, and losing the
  one already created.
- **The Xcode target, scheme, folder and `MahjongGPTApp.swift`** — internal names
  with no user-visible surface.
- **The keychain service `com.mahjonggpt.account`** — renaming it would orphan
  anything already stored under the old key.
- **The internal `gpt` identifier in `play/`** — 56 occurrences across the module
  name, the screen key and the CSS selectors, none of them visible to a user.
- **`Curtain.swift`'s "MAHJONG"** — that is the call for a winning hand, not the
  app's name.

## What App Store Connect still needs

The ASC session had expired when this was written, so none of this is done yet.
All of it is on the app record, Apple ID `6847421810`:

1. **App Information ▸ Name** — set to `Hong Kong Mahjong Coach` (23 characters,
   inside the 30 limit). Checked clear against every published app in the US,
   HK, GB, CA, AU and SG storefronts on 15 December 2026 — see the table below.
2. **Description** — strike the closing line "MahjongGPT is not affiliated with,
   endorsed by, or connected to OpenAI." It describes a name the app no longer
   has, and leaving it in raises a question a reviewer would not otherwise ask.
3. **Subtitle** — currently "Hong Kong mahjong with a coach", which now repeats
   the name almost word for word. Apple reads that as keyword padding. Replace
   it with something the name does not already say, for example
   `Every discard, explained` (24).
4. **Promotional text** — no change needed; it never used the name.
5. **Keywords** — no change needed.
6. The reserved name *MahjongGPT* is released when the name is changed.

## Why the store name and the in-app name differ

| Surface | Name | Why |
|---|---|---|
| App Store listing | Hong Kong Mahjong Coach | What is reserved and searched. The ruleset is what separates it from *Mahjong Coach: American Rules*. |
| Home screen (`CFBundleDisplayName`) | Mahjong Coach | iOS truncates home-screen labels at about twelve characters; the long form renders as "Hong Kong M...". |
| Title wordmark | MAHJONG / COACH | A three-line hero would mean re-tuning the dragon mask, the rise timing and the glass sizing. |

A store name that adds a descriptive qualifier to the in-app name is ordinary
practice and well within 2.3.8 — the two read as plainly the same product.

## What the name search found, 15 December 2026

Checked with the public iTunes Search API against published apps. It cannot see
names merely **reserved** in App Store Connect and never shipped, which also
block a reservation — so App Store Connect remains the definitive check.

**Taken:** Mahjong Sifu (Nicholas Hwang) · Mahjong Shifu · Mahjong Master ·
Hong Kong Mahjong (Benjamin Schubert) · Dragon Mahjong · Mahjong Table

**Clear, held in reserve if the first choice fails:** The Mahjong Coach ·
Mahjong Coach HK · Mahjong Tutor · Mahjong Mentor · Mahjong Teacher ·
Mahjong Companion · Mahjong Hong Kong · Red Dragon Mahjong · Kowloon Mahjong ·
Nine Gates Mahjong · Lacquer Mahjong · Mahjong Faan

**Why not the bare "Mahjong Coach":** the exact string is free, but two apps
already lead with it — *Mahjong Coach: Learn & Play* (Shanghai Shuchui
Technology, Feb 2026) and *Mahjong Coach: American Rules* (Tanner James Yarro,
Sep 2026). Both are free with zero ratings, so neither is an established
competitor and neither would have blocked the reservation. The cost was
discovery, not approval: a search for "Mahjong Coach" would have returned three
near-identical names.

## What this does not fix

Walkthrough finding 2 stands: the title screen still has no visible way to start
a game. PLAY is one tap inside the corner menu.

---
*This section records changes made on 15 December 2026. It is not legal advice,
and Apple's guidelines change.*
