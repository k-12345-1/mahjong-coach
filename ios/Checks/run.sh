#!/bin/sh
# The engine's own check. Pure Swift, no simulator: the four engine files plus the deal.
set -e
cd "$(dirname "$0")/.."
out=$(mktemp -d)
swiftc -O -o "$out/checks" \
  MahjongGPT/Engine/Tiles.swift \
  MahjongGPT/Engine/Hand.swift \
  MahjongGPT/Engine/Scoring.swift \
  MahjongGPT/Engine/Coach.swift \
  MahjongGPT/Engine/Deal.swift \
  MahjongGPT/Engine/Felt.swift \
  MahjongGPT/Engine/Knock.swift \
  Checks/main.swift
"$out/checks"

# An arc's three flags are three numbers. Packed the way an export writes them, 010, the
# path reader takes the run for ten and the arc is never drawn -- which is how the
# speaker lost its soundwaves and nothing said so.
if grep -nE '"[^"]*[0-9] 0[0-9]' MahjongGPT/Views/Icons.swift; then
  echo "FAIL: the glyph above packs an arc's flags; write them 0 1 0"
  exit 1
fi
echo "every arc spells its flags out"

# The privacy manifest has to describe the build that ships. Accounts are the only thing
# that sends anything anywhere, so the switch that turns them on and the file that
# declares what is collected have to agree -- filling a project in and leaving this file
# alone would upload a false privacy declaration, which is the 5.1.1 Apple rejects for.
collects=$(grep -c "NSPrivacyCollectedDataType<" MahjongGPT/PrivacyInfo.xcprivacy || true)
if grep -q 'static let project = ""' MahjongGPT/Engine/Account.swift; then
  if [ "$collects" -gt 0 ]; then
    echo "FAIL: no account is configured, so nothing is collected, but the manifest says it is"
    exit 1
  fi
  echo "accounts are off and the manifest collects nothing"
else
  if [ "$collects" -eq 0 ]; then
    echo "FAIL: an account project is configured but the manifest declares nothing collected"
    exit 1
  fi
  echo "accounts are on and the manifest says what they carry"
fi

# Tiles going down on the table belong to the deal, not to one button. Every way into a
# new hand goes through reset(), and a restored game is the one case that deals nothing
# -- so the sound has to sit in reset() and be hushed for the restore, or the table goes
# quiet again at a new match and nobody notices until they hear the silence.
if ! grep -q 'if sounding { Sound.wash' MahjongGPT/Engine/Table.swift; then
  echo "FAIL: the deal is silent -- reset() no longer plays the tiles going down"
  exit 1
fi
if ! grep -q 'reset(sounding: false)' MahjongGPT/Engine/Table.swift; then
  echo "FAIL: a restored game would wash its tiles as though it were being dealt"
  exit 1
fi
if grep -q 'Sound.wash(); table.nextHand()' MahjongGPT/Views/TableView.swift; then
  echo "FAIL: Next hand washes on its own as well as through the deal -- doubled"
  exit 1
fi
echo "the deal sounds once, and a restored game does not"

# start() is what builds the buffers, so nothing may read one before start() has run.
# Unwrapping first is a deadlock that makes no noise and raises no error: the first
# clack finds nil, returns before starting the engine, and so does every clack after it.
# The whole table goes mute and nothing says so.
if grep -q 'guard level > 0, let buffer' MahjongGPT/Engine/Sound.swift; then
  echo "FAIL: a buffer is read before start() builds it -- the table will be silent"
  exit 1
fi
if ! grep -q 'guard let buffer = pick()' MahjongGPT/Engine/Sound.swift; then
  echo "FAIL: play() no longer picks its buffer up after start()"
  exit 1
fi
echo "the engine starts before a tile is reached for"

# The table must not play on behind your back. Every wait it takes goes through after(),
# which keeps the move as well as the clock, so a cancelled timer can be picked up again
# -- a bare Task with a sleep in it would lose the move and the hand would stall.
if awk '/turnTask = Task \{/ { if (prev !~ /pending = step/) bad=1 } { prev=$0 } END { exit !bad }' \
     MahjongGPT/Engine/Table.swift; then
  echo "FAIL: a turn is timed outside after() -- pausing the table would lose that move"; exit 1; fi
if ! grep -q 'func pause()' MahjongGPT/Engine/Table.swift \
   || ! grep -q 'func resume()' MahjongGPT/Engine/Table.swift; then
  echo "FAIL: the table can no longer be put down and picked up"; exit 1; fi
if ! grep -q 'table.pause()' MahjongGPT/Views/RootView.swift; then
  echo "FAIL: leaving the Play screen no longer stops the table"; exit 1; fi
echo "the table stands still while you are not at it"

if ! grep -q 'orientation.isPortrait' MahjongGPT/Views/RootView.swift; then
  echo "FAIL: the card no longer stays up for a phone held upright"; exit 1; fi
echo "the rotate card stays up past its five seconds for a phone held upright"

# A win is called the way it is called across a table, not named after the button.
if grep -q "string: word)" MahjongGPT/Engine/Sound.swift; then
  echo "FAIL: say() speaks the bare word again -- a win would announce 'Win'"; exit 1; fi
if ! grep -q 'Mahjong' MahjongGPT/Engine/Sound.swift; then
  echo "FAIL: nothing announces mahjong"; exit 1; fi
echo "a win is called as mahjong"

# The hand is closed out the way the page closes it: the felt darkens, the win is called
# once over the board, and then each hand is lifted into one row with its wind and faan.
if ! grep -q 'struct Curtain' MahjongGPT/Views/Curtain.swift \
   || ! grep -q 'Curtain(table:' MahjongGPT/Views/TableView.swift; then
  echo "FAIL: the end of a hand is no longer played out on the table"; exit 1; fi
if ! grep -q 'r.mark' MahjongGPT/Views/Curtain.swift \
   || ! grep -q 'faan' MahjongGPT/Views/Curtain.swift; then
  echo "FAIL: a lifted hand no longer says whose wind it is or what it was worth"; exit 1; fi
echo "a hand is closed out as the page closes it"

# A hand ends with the table face down -- your hand, the discards and everything on show
# turn over, and the green is what is left. The counts that used to stand beside each
# seat are gone: the curtain says whose hand it is and what it was worth.
if ! grep -q 'over: !down' MahjongGPT/Views/TableView.swift; then
  echo "FAIL: the table no longer turns itself face down at the end of a hand"; exit 1; fi
if grep -q 'match.wins\[p\]' MahjongGPT/Views/TableView.swift; then
  echo "FAIL: the win counts are back beside the hands"; exit 1; fi
echo "the table goes green side up when a hand ends"

# The claim row has to fit above the foot of the glass: sized off its quiet height, Pung
# and Pass grew down onto the home indicator.
if ! grep -q 'let quietBar = 40' MahjongGPT/Views/TableView.swift; then
  echo "FAIL: the claim row is budgeted short again and will run off the bottom"; exit 1; fi
echo "a claim's buttons stay clear of the foot of the glass"

# The way in: the screen is asked to turn for five seconds before the name rises, and
# the name is held down behind it rather than standing there already up.
if ! grep -q 'var opening = true' MahjongGPT/Views/RootView.swift \
   || ! grep -q 'if opening || upright { opener' MahjongGPT/Views/RootView.swift \
   || ! grep -q 'hold: opening || upright' MahjongGPT/Views/RootView.swift; then
  echo "FAIL: the screen is no longer asked to turn before the name"; exit 1; fi
echo "the screen turns before the name"

# A hand is lifted off its seat and put back on it: it turns green where it stands, then
# goes home, and only then is the next one raised. One flag for each or the row fades
# out before anybody sees it come over.
if ! grep -q 'var home = true' MahjongGPT/Views/Curtain.swift \
   || ! grep -q 'func onTable' MahjongGPT/Views/Curtain.swift \
   || ! grep -q 'func turning' MahjongGPT/Views/Curtain.swift; then
  echo "FAIL: a hand is no longer put back on its own seat"; exit 1; fi
echo "a hand is lifted off its seat and put back on it"

# And it comes off the real place it was lying, not off a guess: the board tells the
# curtain where it is, the two work the seat out from one piece of arithmetic, and the
# board stops drawing the hand the curtain has hold of.
if ! grep -q 'static func hand(_ p: Int, side S: CGFloat' MahjongGPT/Engine/Felt.swift \
   || ! grep -q 'func seatFit' MahjongGPT/Engine/Table.swift; then
  echo "FAIL: the board and the curtain no longer agree where a seat's hand lies"; exit 1; fi
if ! grep -q 'FeltFrame.self' MahjongGPT/Views/TableView.swift \
   || ! grep -q 'lifted == p ? 0 : 1' MahjongGPT/Views/TableView.swift; then
  echo "FAIL: a lifted hand is drawn twice, or comes off nowhere"; exit 1; fi
echo "a hand comes off the place on the felt it was lying"

# The tiles are mixed on the table between hands, the way they are at a table, and the
# wash is played over the mixing rather than after it.
if ! grep -q 'struct Wash' MahjongGPT/Views/Wash.swift \
   || ! grep -q 'if washing { Wash(side:' MahjongGPT/Views/TableView.swift \
   || ! grep -q 'table.nextHand(sounding: false)' MahjongGPT/Views/TableView.swift; then
  echo "FAIL: the tiles are no longer washed before a hand is dealt"; exit 1; fi
echo "the tiles are washed between one hand and the next"

# The launch frame carries the turn-your-screen mark, so the first frame iOS puts up is
# already the card the app shows. Left as bare colour it is plain red for as long as the
# app takes to draw, which from cold ran past three seconds.
if ! grep -q '<string>rotate-mark</string>' Info.plist \
   || ! grep -q 'UIImageName' Info.plist \
   || [ ! -f MahjongGPT/Assets.xcassets/rotate-mark.imageset/rotate-mark.png ]; then
  echo "FAIL: the launch frame is back to bare red with nothing on it"; exit 1; fi
echo "the launch frame opens on the turn-your-screen mark"
