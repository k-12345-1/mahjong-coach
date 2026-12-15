# Hong Kong Mahjong Coach for iOS

The same game as the web app, written again in Swift and SwiftUI so it can be shipped
through the App Store. No web view anywhere: the rules, the scoring and the coach are
Swift, and the screens are SwiftUI.

It is also meant to *look* like the web app on a phone, and not approximately. Every
size, colour, weight and gap in `Views/` was read off the running site at 402x874 with
`getComputedStyle` rather than guessed from the stylesheet, and the two faces the site
serves -- Instrument Serif and JetBrains Mono -- are the same woff2 files, converted to
TTF and carried in `Fonts/` with their OFL licences. Where the CSS scales with the
viewport the Swift scales with it; where it pins a pixel, so does the Swift. Safari hands
a page a viewport that already clears the status bar and the toolbars, so the app treats
its safe area as that viewport, which is what keeps the two in step.

## Running it

```sh
open "ios/Hong Kong Mahjong Coach.xcodeproj"
```

Pick a simulator and press run. From the command line:

```sh
xcodebuild -project "ios/Hong Kong Mahjong Coach.xcodeproj" -scheme "Hong Kong Mahjong Coach" \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

Deployment target is iOS 17. The brief is how the site looks on a phone, so the app is an
iPhone app in portrait -- an iPad would get a stretched phone layout, which is both wrong
and a known reason for rejection.

Signing in is optional and off until a project is set: with `Engine/Account.swift` left
blank the app reaches the network not at all, no account appears in the menu, and the
table and the school sit in UserDefaults on the phone. Set it, and the same three values
follow you to the web app and back -- `supabase/README.md` in the repo root has the
whole of it, including what the App Store needs (an account you can delete from inside
the app, and a privacy manifest that now declares the address and the saved game).

## The engine's own check

```sh
./ios/Checks/run.sh
```

It compiles the five pure-Swift engine files and runs the assertions in `Checks/main.swift`
— the counterpart of `test-scoring.mjs` and `test-coach.mjs` on the web side, and the
reason the port can be trusted to count a hand the same way.

## Layout

| path | what it is |
| --- | --- |
| `Hong Kong Mahjong Coach/Engine/Tiles.swift` | the 42 faces, and what each one is called |
| `Hong Kong Mahjong Coach/Engine/Hand.swift` | four sets and a pair: winning, partitioning, distance from ready |
| `Hong Kong Mahjong Coach/Engine/Scoring.swift` | `faanFor` — the Hong Kong "new chapter" faan table |
| `Hong Kong Mahjong Coach/Engine/Coach.swift` | what to throw, what the hand could still be worth, which hand it is becoming |
| `Hong Kong Mahjong Coach/Engine/Deal.swift` | how the deal and the round pass round the table |
| `Hong Kong Mahjong Coach/Engine/Table.swift` | the table itself: the wall, the turns, the claims, the match |
| `Hong Kong Mahjong Coach/Engine/Sound.swift` | the tiles, synthesised rather than recorded, and the calls spoken |
| `Hong Kong Mahjong Coach/Engine/Account.swift` | signing in and carrying the saves -- URLSession, no package, session in the keychain |
| `Hong Kong Mahjong Coach/Views/Theme.swift` | the colours, the two faces, and the ground -- the numbers read off the page |
| `Hong Kong Mahjong Coach/Views/Icons.swift` | the site's own SVG paths, parsed and stroked, so a button is the button on the page |
| `Hong Kong Mahjong Coach/Views/AccountBlock.swift` | signing in — what the menu's SETTINGS opens, as on the web |
| `Hong Kong Mahjong Coach/Views/` | the four screens and the tile |
| `Hong Kong Mahjong Coach/Fonts/` | Instrument Serif and JetBrains Mono, converted from the woff2 the site serves, with their licences |
| `Hong Kong Mahjong Coach/Content/Lessons.swift` | the school: 16 lessons, tapped rather than dragged |
| `Hong Kong Mahjong Coach/Content/Book.swift` | the coach's offline book, generated from the web app's own `gpt.mjs` |
| `Hong Kong Mahjong Coach/Assets.xcassets` | the rendered tiles, the felt, and the app icon |

## Before it can go to the App Store

Everything in the project that does not need an Apple account is already set: the icon,
the launch screen, the orientations, the privacy manifest (`PrivacyInfo.xcprivacy`,
declaring UserDefaults and no tracking at all), the version and build number.

What is left needs the account, and so needs you:

1. **Signing.** Open the target's Signing & Capabilities tab and pick your team. The
   bundle identifier is `com.mahjonggpt.MahjongGPT` — change it to one you own.
2. **App Store Connect.** Make the app record, then Product ▸ Archive ▸ Distribute.
3. **Screenshots** for a 6.9" iPhone. No iPad set is needed while the target is iPhone only.
4. **The privacy questionnaire.** With accounts off, the honest answers are "no data
   collected" and "no tracking". With a project set, it is the address you sign in with
   and the saved game, both linked to you, both for app functionality, neither used for
   tracking -- which is what `PrivacyInfo.xcprivacy` now declares.
5. **The name.** The app is called **Mahjong Coach**, and it is listed on the App Store
   as **Hong Kong Mahjong Coach** — the longer form is what is reserved and searched, the
   shorter one is what fits a home-screen label. It was MahjongGPT until 15 December
   2026, renamed because "GPT" is OpenAI's trademark and Apple has rejected app names that
   use it. The display name is set in one place — `INFOPLIST_KEY_CFBundleDisplayName` in the
   project. The Xcode project, its target and its scheme carry the listed name, so what
   Xcode shows and what the App Store shows are the same words. The bundle identifier
   still reads `com.mahjonggpt.MahjongGPT`, and stays that way: it is never shown to a
   user, and the App ID and the App Store record are both registered against it, so
   changing it would mean a new record rather than a rename.

## What is not here yet

The chat answers from the offline book, the same one the published web app uses; the
model-backed version only ever ran in the Claude artifact. Giving the app a real model
would mean a small server of your own to hold the key, since a key shipped inside an app
is a key you have given away.

The dragon on the hero is a still. On the site it is a three.js sculpt swimming behind the
letters; the frame in `Assets.xcassets/hero-dragon` was captured straight out of that
canvas with its alpha, so it is the same creature in the same place at the same size, but
it does not move. Making it swim again means a 3D port, not a styling pass.
