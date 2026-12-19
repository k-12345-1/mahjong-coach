#!/bin/sh
# The engine's own check. Pure Swift, no simulator: the four engine files plus the deal.
set -e
cd "$(dirname "$0")/.."
SRC="Hong Kong Mahjong Coach"   # the source folder, named once
WEB=..                          # the web app, one up from ios/, for app-and-page parity
out=$(mktemp -d)
swiftc -O -o "$out/checks" \
  "$SRC/Engine/Tiles.swift" \
  "$SRC/Engine/Hand.swift" \
  "$SRC/Engine/Scoring.swift" \
  "$SRC/Engine/Coach.swift" \
  "$SRC/Engine/Review.swift" \
  "$SRC/Engine/Deal.swift" \
  "$SRC/Engine/Felt.swift" \
  "$SRC/Engine/Knock.swift" \
  Checks/main.swift
"$out/checks"

# An arc's three flags are three numbers. Packed the way an export writes them, 010, the
# path reader takes the run for ten and the arc is never drawn -- which is how the
# speaker lost its soundwaves and nothing said so.
if grep -nE '"[^"]*[0-9] 0[0-9]' "$SRC/Views/Icons.swift"; then
  echo "FAIL: the glyph above packs an arc's flags; write them 0 1 0"
  exit 1
fi
echo "every arc spells its flags out"

# The privacy manifest has to describe the build that ships. Accounts are the only thing
# that sends anything anywhere, so the switch that turns them on and the file that
# declares what is collected have to agree -- filling a project in and leaving this file
# alone would upload a false privacy declaration, which is the 5.1.1 Apple rejects for.
collects=$(grep -c "NSPrivacyCollectedDataType<" "$SRC/PrivacyInfo.xcprivacy" || true)
if grep -q 'static let project = ""' "$SRC/Engine/Account.swift"; then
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
if ! grep -q 'if sounding { Sound.wash' "$SRC/Engine/Table.swift"; then
  echo "FAIL: the deal is silent -- reset() no longer plays the tiles going down"
  exit 1
fi
if ! grep -q 'reset(sounding: false)' "$SRC/Engine/Table.swift"; then
  echo "FAIL: a restored game would wash its tiles as though it were being dealt"
  exit 1
fi
if grep -q 'Sound.wash(); table.nextHand()' "$SRC/Views/TableView.swift"; then
  echo "FAIL: Next hand washes on its own as well as through the deal -- doubled"
  exit 1
fi
echo "the deal sounds once, and a restored game does not"

# start() is what builds the buffers, so nothing may read one before start() has run.
# Unwrapping first is a deadlock that makes no noise and raises no error: the first
# clack finds nil, returns before starting the engine, and so does every clack after it.
# The whole table goes mute and nothing says so.
if grep -q 'guard level > 0, let buffer' "$SRC/Engine/Sound.swift"; then
  echo "FAIL: a buffer is read before start() builds it -- the table will be silent"
  exit 1
fi
if ! grep -q 'guard let buffer = pick()' "$SRC/Engine/Sound.swift"; then
  echo "FAIL: play() no longer picks its buffer up after start()"
  exit 1
fi
echo "the engine starts before a tile is reached for"

# The table must not play on behind your back. Every wait it takes goes through after(),
# which keeps the move as well as the clock, so a cancelled timer can be picked up again
# -- a bare Task with a sleep in it would lose the move and the hand would stall.
if awk '/turnTask = Task \{/ { if (prev !~ /pending = step/) bad=1 } { prev=$0 } END { exit !bad }' \
     "$SRC/Engine/Table.swift"; then
  echo "FAIL: a turn is timed outside after() -- pausing the table would lose that move"; exit 1; fi
if ! grep -q 'func pause()' "$SRC/Engine/Table.swift" \
   || ! grep -q 'func resume()' "$SRC/Engine/Table.swift"; then
  echo "FAIL: the table can no longer be put down and picked up"; exit 1; fi
if ! grep -q 'table.pause()' "$SRC/Views/RootView.swift"; then
  echo "FAIL: leaving the Play screen no longer stops the table"; exit 1; fi
echo "the table stands still while you are not at it"

# The game opens either way up. It stood sideways only, and a card asked for the turn --
# first for five seconds on every launch, then for as long as the device reported itself
# upright. Both are gone, so what is guarded is that the window may stand upright at all
# and that nothing has started asking for a turn again.
if ! grep -q 'UIInterfaceOrientationPortrait ' "Hong Kong Mahjong Coach.xcodeproj/project.pbxproj"; then
  echo "FAIL: the app is landscape only again"; exit 1; fi
if grep -q 'orientation.isPortrait' "$SRC/Views/RootView.swift"; then
  echo "FAIL: something is asking for the screen to be turned again"; exit 1; fi
echo "the game opens either way up"

# The faan that is not in the tiles is handed to the count by the table, which is the only
# thing that knows it. The run of replacement draws a kong starts has to end when the seat
# throws, or a win two turns later would still be paid as a kong's.
if ! grep -q 'finish: finishState(player, selfDraw:' "$SRC/Engine/Table.swift"; then
  echo "FAIL: the count is no longer told how the hand ended"; exit 1; fi
if ! grep -q 'if player == kongSeat { kongRun = 0; kongSeat = -1 }' "$SRC/Engine/Table.swift"; then
  echo "FAIL: a kong's run no longer ends when the seat throws"; exit 1; fi
echo "the table tells the count how the hand ended"

# A win is called the way it is called across a table, not named after the button.
if grep -q "string: word)" "$SRC/Engine/Sound.swift"; then
  echo "FAIL: say() speaks the bare word again -- a win would announce 'Win'"; exit 1; fi
if ! grep -q 'Mahjong' "$SRC/Engine/Sound.swift"; then
  echo "FAIL: nothing announces mahjong"; exit 1; fi
echo "a win is called as mahjong"

# The hand is closed out the way the page closes it: the felt darkens, the win is called
# once over the board, and then each hand is lifted into one row with its wind and faan.
if ! grep -q 'struct Curtain' "$SRC/Views/Curtain.swift" \
   || ! grep -q 'Curtain(table:' "$SRC/Views/TableView.swift"; then
  echo "FAIL: the end of a hand is no longer played out on the table"; exit 1; fi
if ! grep -q 'r.mark' "$SRC/Views/Curtain.swift" \
   || ! grep -q 'faan' "$SRC/Views/Curtain.swift"; then
  echo "FAIL: a lifted hand no longer says whose wind it is or what it was worth"; exit 1; fi
echo "a hand is closed out as the page closes it"

# A hand ends with nothing moving: every tile stays where it was laid, the felt goes
# dark, and one hand at a time is turned face up where it lies, the winner first.
if ! grep -q 'Turn(tile: n, width: tile, over: opened == p)' "$SRC/Views/TableView.swift"; then
  echo "FAIL: the app no longer turns the line over after it has formed"; exit 1; fi
# It is carried there off its own seat and carried back, rather than appearing.
if ! grep -q 'func middleLine' "$SRC/Views/TableView.swift" \
   || ! grep -q 'drawn ? CGPoint(x: S / 2, y: S / 2) : home' "$SRC/Views/TableView.swift"; then
  echo "FAIL: the hand no longer travels between its seat and the middle"; exit 1; fi
# One tile size on the felt, and one tile size for every line read in the middle.
if ! grep -q 'scaleEffect(table.tableFit(side: S))' "$SRC/Views/TableView.swift"; then
  echo "FAIL: the discards no longer shrink with the hands"; exit 1; fi
if ! grep -q 'func lineScale' "$SRC/Views/TableView.swift" \
   || ! grep -q 'const longest = Math.max' "$WEB/play/curtain.mjs"; then
  echo "FAIL: one side sizes each line by its own length"; exit 1; fi
# The review is asked for, and carries no small print.
if [ "$(grep -c 'reviewOpen = true' "$SRC/Views/TableView.swift")" != "1" ]; then
  echo "FAIL: the review opens by itself again"; exit 1; fi
if grep -q 'The coach measures' "$SRC/Views/Sheets.swift" \
   || grep -q 'The coach measures' "$WEB/play/practice.mjs"; then
  echo "FAIL: the practice small print is back in the review"; exit 1; fi
if ! grep -q 'await turn(tiles, false);' "$WEB/play/curtain.mjs"; then
  echo "FAIL: the page leaves a hand face up after it has been read"; exit 1; fi
# The hand being read comes away from its seat into the middle of the board.
if ! grep -q 'private var middling' "$SRC/Views/TableView.swift" \
   || ! grep -q 'bring(tiles);' "$WEB/play/curtain.mjs"; then
  echo "FAIL: one side no longer brings the hand being read into the middle"; exit 1; fi
if ! grep -q 'curtain-tile' "$WEB/play/curtain.mjs" || grep -q 'const lift' "$WEB/play/curtain.mjs"; then
  echo "FAIL: the page still lifts a hand off the table instead of reading it in place"; exit 1; fi
if ! grep -q 'func faanRing' "$SRC/Views/TableView.swift" \
   || ! grep -q 'curtain-ring' "$WEB/play/curtain.mjs"; then
  echo "FAIL: one side does not ring the tiles a faan was counted on"; exit 1; fi
if grep -q 'match.wins\[p\]' "$SRC/Views/TableView.swift"; then
  echo "FAIL: the win counts are back beside the hands"; exit 1; fi
echo "the table goes green side up when a hand ends"

# The claim row has to fit above the foot of the glass: sized off its quiet height, Pung
# and Pass grew down onto the home indicator.
if ! grep -q 'let quietBar = 40' "$SRC/Views/TableView.swift"; then
  echo "FAIL: the claim row is budgeted short again and will run off the bottom"; exit 1; fi
echo "a claim's buttons stay clear of the foot of the glass"

# The way in: a beat of flat lacquer covers the launch, which is the beat the dragon is
# drawn in, and the name is held down behind it rather than standing there already up.
# It is the cover alone now -- the five seconds and the turning phone on them went with
# the sideways-only window.
if ! grep -q 'var opening = true' "$SRC/Views/RootView.swift" \
   || ! grep -q 'if opening { opener' "$SRC/Views/RootView.swift" \
   || ! grep -q 'hold: opening)' "$SRC/Views/RootView.swift"; then
  echo "FAIL: the name is no longer held down behind the opening frame"; exit 1; fi
echo "the name rises as the opening frame goes"

# A hand is read where it lies, a faan at a time: a tap moves to the next reason and
# only then to the next seat, on both sides.
if ! grep -q 'func advance' "$SRC/Views/Curtain.swift" \
   || ! grep -q 'Binding var why' "$SRC/Views/Curtain.swift"; then
  echo "FAIL: the app no longer steps through a hand's faan one at a time"; exit 1; fi
if ! grep -q 'for (const why of reasons)' "$WEB/play/curtain.mjs"; then
  echo "FAIL: the page no longer steps through a hand's faan one at a time"; exit 1; fi
echo "a hand is lifted off its seat and put back on it"

# And it comes off the real place it was lying, not off a guess: the board tells the
# curtain where it is, the two work the seat out from one piece of arithmetic, and the
# board stops drawing the hand the curtain has hold of.
if ! grep -q 'static func hand(_ p: Int, side S: CGFloat' "$SRC/Engine/Felt.swift" \
   || ! grep -q 'func tableFit' "$SRC/Engine/Table.swift"; then
  echo "FAIL: the board and the curtain no longer agree where a seat's hand lies"; exit 1; fi

# One scale for the whole felt, not one per seat: fitted seat by seat, the one holding
# sets and flowers drew its tiles smaller than the three beside it, and the felt showed
# tiles at four sizes at once. The curtain lands a tile on the felt and takes the same.
if grep -q 'seatFit' "$SRC/Views/TableView.swift" "$SRC/Views/Curtain.swift"; then
  echo "FAIL: a seat is fitted on its own again, so the felt has tiles of two sizes"; exit 1; fi
if ! grep -q 'static func fit(hands:' "$SRC/Engine/Felt.swift"; then
  echo "FAIL: there is no one scale for the felt to be drawn at"; exit 1; fi
echo "every tile on the felt is the one size"

# Each row of the set of 144 is laid out from its own left edge so that it stands in the
# middle of the stage. Placed off the middle kind's edge instead, the bottom row -- where
# the winds and the flowers are four tiles against a suit's three -- reached further one
# way than the other and the whole set sat off centre.
if ! grep -q 'let full = row.reduce(0)' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: a row of the set is hung off its middle again, so the set sits off centre"; exit 1; fi
echo "every row of the set of 144 stands in the middle of the stage"
# Nothing is lifted off the felt: the hand being read is the one on the table, lit,
# and the others are dimmed where they lie.
if ! grep -q 'FeltFrame.self' "$SRC/Views/TableView.swift" \
   || ! grep -q 'lit == p ? 1 : 0.34' "$SRC/Views/TableView.swift"; then
  echo "FAIL: the hand being read is not the one lit on the table"; exit 1; fi
echo "a hand comes off the place on the felt it was lying"

# The tiles are mixed on the table between hands, the way they are at a table, and the
# wash is played over the mixing rather than after it.
if ! grep -q 'struct Wash' "$SRC/Views/Wash.swift" \
   || ! grep -q 'if washing { Wash(side:' "$SRC/Views/TableView.swift" \
   || ! grep -q 'table.nextHand(sounding: false)' "$SRC/Views/TableView.swift"; then
  echo "FAIL: the tiles are no longer washed before a hand is dealt"; exit 1; fi
echo "the tiles are washed between one hand and the next"

# The launch frame and the app's own opening frame are the same picture, so the handover
# between them is not seen. Both are flat lacquer: the mark the launch frame used to carry
# was the turn-your-screen card, and the game no longer asks for the turn.
if ! grep -q '<string>Lacquer</string>' Info.plist; then
  echo "FAIL: the launch frame is no longer the lacquer and will flash before the window"; exit 1; fi
if grep -q 'UIImageName' Info.plist; then
  echo "FAIL: the launch frame carries a mark the app's first frame does not"; exit 1; fi
echo "the launch frame is the same lacquer the app opens on"

# The letters are drawn by the app and wanted by a page of some megabytes, and the two are
# never ready at the same moment. The page answers the handover with `__heroMaskSet &&`, so
# a picture that arrives before the page has loaded is not an error but a quiet nothing --
# and fired once, it never went again and the dragon swam in front of the name all run.
if ! grep -q 'func webView(_ web: WKWebView, didFinish' "$SRC/Views/DragonStage.swift"; then
  echo "FAIL: the mask is not handed over again when the page finishes loading"; exit 1; fi
if ! grep -q 'var held: String?' "$SRC/Views/DragonStage.swift"; then
  echo "FAIL: the mask is not held, so there is nothing to hand over a second time"; exit 1; fi
echo "the dragon is given the letters once the page can take them"

# What stands in the middle of the glass, and stopped standing there once: a stack that is
# not given a height grows a spacer to fill it, and the menu's frame hangs its words on
# whichever corner the stack around it names.
if ! grep -q 'coachLine(width: side, centred: true)' "$SRC/Views/TableView.swift"; then
  echo "FAIL: the coach's slot grows a spacer again and strands the status"; exit 1; fi
if ! grep -q 'frame(maxWidth: .infinity, alignment: .center)' "$SRC/Views/RootView.swift"; then
  echo "FAIL: a page of words stands against one edge again"; exit 1; fi
echo "the pages stand in the middle of the glass"

# Every tile in the school is one size, set by what fourteen across a phone leaves --
# the longest row here. Cut lesson by lesson instead, bamboo's nine stood half as big
# again as chow's thirteen and the school changed size as you walked through it.
if ! grep -q 'private var schoolTile: CGFloat' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: the school is sized lesson by lesson again, so its pages disagree"; exit 1; fi
if grep -q 'showTile\|taskTile\|lessonTile\|finishTile' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: the school has more than one size of tile again"; exit 1; fi
# The menu's longest word is ASK THE COACH, and it must not run to the edge of the glass.
if grep -q 'w \* 0.21)' "$SRC/Views/RootView.swift"; then
  echo "FAIL: the menu is set to the width again, so its longest word touches the edge"; exit 1; fi
echo "a lesson is one size throughout and the menu keeps its margin"

# The coach is a thread with a field under it, so the field sits at the foot of the
# glass. Given the page-of-words margin at the bottom as well, and that margin being
# the indicator counted a second time, it stood a good inch clear of the screen.
if ! grep -q 'let foot: CGFloat = screen == .chat ? 0' "$SRC/Views/RootView.swift"; then
  echo "FAIL: the coach's field is held off the foot of the glass again"; exit 1; fi
if grep -q 'width \* 0.0522' "$SRC/Views/ChatView.swift"; then
  echo "FAIL: the field's rest is a share of the width again, so it rides highest sideways"; exit 1; fi
echo "the coach's field sits at the foot of the glass"

# The claim row carried three chows and a pass -- some 420 points -- in a row 386 wide,
# and an HStack given more than it has draws over both edges rather than shrinking. It
# wraps now, so a longer hand can never put a button off the side of the glass.
if grep -q 'private var pills: some View' "$SRC/Views/TableView.swift" \
   && ! grep -A 2 'private var pills: some View' "$SRC/Views/TableView.swift" | grep -q 'FlowRow'; then
  echo "FAIL: the claim row cannot wrap, so a long offer runs off both edges"; exit 1; fi
# A row's tile size is solved against the gap it will be drawn with. Where the two
# disagreed, a hand of fourteen was sized for a two-point gap, drawn with a three-point
# one, and the fourteenth tile dropped onto a line of its own.
if ! grep -q 'faces.count > 9 ? 2' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: a long row is drawn at a gap its tile size was not solved for"; exit 1; fi
if grep -qE 'FlowRow\(spacing: (row.count > 9 \? )?max\(3, 0.005' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: a hand's row kept the old gap and will not fit the line"; exit 1; fi
echo "no row of tiles or buttons can run off the glass"

# Sideways the tallest lessons fill the glass within a few points. Anything laid on
# top of the page's own height -- air, or the nudge that used to sit it below centre
# -- sends chow, pung, kong, flowers and mahjong past the foot, and each has to be
# scrolled to be finished.
if grep -q 'padding(.top, screen.width > screen.height ? 28' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: the sideways nudge is back, so the long lessons scroll again"; exit 1; fi
if ! grep -q 'screen.width > screen.height ? 6 : 30' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: the sideways air is not the figure the lessons were measured to fit"; exit 1; fi
echo "a lesson held sideways comes to rest on the glass"

# Sideways the narration was handed the coach card's measure -- four hundred and twenty
# points -- held to one line and allowed to shrink to seven tenths. Some forty-six
# characters fit at that width, sixty-six at the floor, and the long sentence runs to
# better than eighty: it was cut off with half the glass empty either side of it.
if ! grep -q 'actionBar(width: measure, tight: true)' "$SRC/Views/TableView.swift"; then
  echo "FAIL: the sideways narration is back inside the card and will be cut off"; exit 1; fi
# A right answer is told so by the view, so every task gives it. Five of the notes used
# to say it themselves and the rest said nothing at all.
if ! grep -q 'Correct · Tap to continue' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: a right answer is not told so"; exit 1; fi
if grep -q 'Tap to continue' "$SRC/Content/Lessons.swift"; then
  echo "FAIL: a note says the way on itself, so the lesson says it twice"; exit 1; fi
echo "the narration is whole and a right answer is told so"

# Upright the school is one size and the figure is what a suit of NINE leaves across the
# phone, not what fourteen leaves: three example tiles are the size of the hand under
# them and the hand is the size of the suit two lessons back. A hand of thirteen or
# fourteen wraps onto a second line rather than shrink to fit one.
if ! grep -q 'if tall { return fillRow(9, gap: 5' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: the school is not one size, or is solved to the wrong row"; exit 1; fi
# Five, not three: a lesson's own row stands nine at three points apart and a task's at
# five, and solved against three a task's nine ran eight points past the line and the
# ninth tile dropped onto a line of its own.
if grep -q 'if tall { return fillRow(9, gap: 3' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: solved against the narrow gap, so a task's row of nine wraps"; exit 1; fi
# Sideways it is the height that binds and the tall lessons sit within a few points of
# the foot: a tile grown there puts chow, pung, kong, flowers and mahjong back to scrolling.
if ! grep -q 'min(fitTile(14, gap: 2, plate: false), (measure - 8 - 13 \* 2) / 14)' "$SRC/Views/LearnView.swift"; then
  echo "FAIL: sideways no longer takes the figure the tall lessons were measured to fit"; exit 1; fi
echo "one size upright, set by nine across, and sideways nothing moved"

# Sitting down, breaking the wall and taking a turn are about things that HAPPEN, and
# prose is the wrong instrument for a sequence. All three are played out on a felt, a
# beat at a time, in the app and on the page alike -- and the paragraphs they replaced
# must be gone, or the lesson says everything twice.
for KIND in seating wall turn; do
  if ! grep -q "stage: .$KIND," "$SRC/Content/Lessons.swift"; then
    echo "FAIL: the $KIND lesson is not played out in the app"; exit 1; fi
  if ! grep -q "felt: '$KIND'," "$WEB/play/learn.mjs"; then
    echo "FAIL: the $KIND lesson is not played out on the page"; exit 1; fi
done
# A phrase the old paragraph had and the beat that replaced it does not, so this
# catches the prose coming back without tripping over the felt's own wording.
if grep -q "until everyone holds twelve" "$SRC/Content/Lessons.swift" \
  || grep -q "until everyone holds twelve" "$WEB/play/learn.mjs"; then
  echo "FAIL: the wall's old paragraphs are still read under the felt that replaced them"
  exit 1; fi
# The table large and in the middle with its line under it, sideways as much as upright,
# which is how Play plays sideways. Beside its line the square was cut to the height of a
# sentence, with the rest of the width standing empty.
if grep -q 'HStackLayout' "$SRC/Views/SchoolStage.swift"; then
  echo "FAIL: sideways the felt is back beside its line instead of over it"; exit 1; fi
if ! grep -q 'wide ? min(min(width, 520), max(170, height - 180)) : width' \
     "$SRC/Views/SchoolStage.swift"; then
  echo "FAIL: sideways the app's felt is not cut to the height left over"; exit 1; fi
if ! grep -q 'display:flex;flex-direction:column;align-items:center' "$WEB/play/style.css"; then
  echo "FAIL: the page's felt is back beside its line instead of over it"; exit 1; fi
if ! grep -q -- '--fs:min(470px,92vw,calc(100vh - 300px))' "$WEB/play/style.css"; then
  echo "FAIL: the page's square is back to a share of the glass"; exit 1; fi
# The page's lesson sits below the middle, and the fifty-six it comes down by is the
# same fifty-six taken off the square, so the question keeps its room underneath.
if ! grep -q '.learn-inner:has(.felt-stage){padding-top:56px}' "$WEB/play/style.css"; then
  echo "FAIL: the page's lesson is back at the top of the page"; exit 1; fi
# Sideways every stack sits a little below the middle, or it reads as high under the bar
# in the corner. One figure, and the felt lessons pay for it out of their square.
if ! grep -q 'static let sideDrop' "$SRC/Views/Theme.swift" \
  || ! grep -q 'wide ? 2 \* MG.sideDrop : 0' "$SRC/Views/LearnView.swift" \
  || ! grep -q 'width > height ? MG.sideDrop : 0' "$SRC/Views/RootView.swift"; then
  echo "FAIL: sideways a stack is back in the middle, high under the corner bar"; exit 1; fi
if ! grep -q '.learn-inner:has(.felt-stage){padding-top:20px}' "$WEB/play/style.css"; then
  echo "FAIL: the page's sideways lesson is back in the middle"; exit 1; fi
# The bar in the corner comes down with the rest of it, or it reads as pinned to the top
# of a glass that is only four hundred points tall.
if ! grep -q 'near + (full.width > full.height ? MG.sideDrop : 0)' "$SRC/Views/RootView.swift" \
  || ! grep -q 'env(safe-area-inset-top,0px)) + 10px)' "$WEB/play/style.css"; then
  echo "FAIL: sideways the bar is back at the very top"; exit 1; fi
# Sideways the page has no room for the question under a table that size, so there the
# lesson scrolls as the app's does. Without this the line and the dots are clipped.
if ! grep -q '.learn-body:has(.felt-stage){overflow-y:auto' "$WEB/play/style.css"; then
  echo "FAIL: sideways the page cannot reach the question under the felt"; exit 1; fi
# The school's felt is Play's board: a bare square, because the wooden rail is in the
# picture. A rounded corner and a black outline made it a different table from the one
# the lesson teaches you to sit down at.
if grep -q 'strokeBorder(Color.black' "$SRC/Views/SchoolStage.swift" \
  || grep -q 'clipShape(RoundedRectangle' "$SRC/Views/SchoolStage.swift"; then
  echo "FAIL: the school's felt has a border Play's board does not"; exit 1; fi
if grep -qE '\.felt-board\{[^}]*border-radius:calc' "$WEB/play/style.css"; then
  echo "FAIL: the page's school felt is rounded and Play's board is not"; exit 1; fi
# Four rows turned a quarter from each other make a ring, and a row longer than the ring
# runs over its neighbours. Every row's width is capped by that, never set by eye.
# (The wall is kept off its neighbours by the pinwheel instead -- see below.)
if ! grep -qE "var seatTile: CGFloat \{ min\(.*fits\(" "$SRC/Views/SchoolStage.swift"; then
  echo "FAIL: seatTile is set by eye and can outgrow the ring it sits in"; exit 1; fi
# The wall lesson deals its own hands at the seats, so it must not also carry the shared
# seat rows: the two sat one on the other and the felt showed a ring that was really two.
if ! grep -q "kind === 'wall' ? '' : \[0, 1, 2, 3\].map(p => row(p, 13, 'felt-seat'," \
  "$WEB/play/learn.mjs"; then
  echo "FAIL: the page's wall lesson draws seat rows under the hands it deals"; exit 1; fi
echo "the school's felt is Play's board, and no row outgrows its ring"

# The question is asked only once the felt has finished its run: the seating lesson
# asks which seat follows yours and names the seats on its second beat.
grep -q '@Binding var played' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the school's felt cannot tell the lesson it has finished"; exit 1; }
grep -q 'lesson.stage != nil && !played' "$SRC/Views/LearnView.swift" \
  || { echo "FAIL: the question is shown under a stage that is still playing"; exit 1; }
grep -q "card.classList.add('felt-hold')" "$WEB/play/learn.mjs" \
  || { echo "FAIL: the page asks its question before the felt has played"; exit 1; }
grep -q 'felt-hold .learn-ask' "$WEB/play/style.css" \
  || { echo "FAIL: the page has nothing that hides a question it is holding"; exit 1; }

# Three dice, and they are thrown: a still picture of dice is a diagram of a roll.
grep -q 'ForEach(0..<3, id: \\.self) { i in die(dice\[i\], i) }' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's school does not throw three dice"; exit 1; }
grep -q 'func throwDice' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's dice are laid out rather than rolled"; exit 1; }
grep -q "'<i></i><i></i><i></i>'" "$WEB/play/learn.mjs" \
  || { echo "FAIL: the page's school does not throw three dice"; exit 1; }
grep -q 'const roll = settle =>' "$WEB/play/learn.mjs" \
  || { echo "FAIL: the page's dice are laid out rather than rolled"; exit 1; }
# The wall's beats are counted on seven, so the throw has to come to rest on it.
for F in "$SRC/Views/SchoolStage.swift" "$WEB/play/learn.mjs"; do
  grep -qE '\[1, ?2, ?4\]' "$F" \
    || { echo "FAIL: the wall's dice do not settle on the seven its beats count"; exit 1; }
done

# Four rows turned a quarter from each other close into a square only when each row's
# half-length equals its own distance from the middle, with the row slid back half a
# tile's depth. Both sides read the distance off the row rather than picking it.
grep -q 'var wallOut: CGFloat {' "$SRC/Views/SchoolStage.swift" \
  && grep -q 'CGFloat(wallStacks) \* wallTile' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's walls stand at a distance picked by eye, so the corners gap"; exit 1; }
grep -q 'var wallShift: CGFloat { -wallTile \* Felt.aspect / 2 }' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's walls are pushed straight in and meet corner to corner"; exit 1; }
grep -q 'wall-shift' "$WEB/play/style.css" \
  || { echo "FAIL: the page's walls are pushed straight in and meet corner to corner"; exit 1; }
# A term CSS cannot resolve drops the whole transform, and an unclassed row has no --turn.
grep -q 'var(--turn))' "$WEB/play/style.css" \
  && { echo "FAIL: a --turn with no fallback drops a row's transform entirely"; exit 1; }
# Play's own tile, so a hand in the lesson is the hand you sit down to.
grep -q 'var wallTile: CGFloat { side \* Felt.tile }' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's school deals a tile Play does not"; exit 1; }
grep -q -- '--seat-tile:calc(var(--fs)\*.044865)' "$WEB/play/style.css" \
  || { echo "FAIL: the page's school deals a tile Play does not"; exit 1; }
# The break is a hole where a stack stood, not a wedge that lengthens the wall -- and
# so is every tile taken after it: tiles are taken from a wall, so the wall goes down
# as the hands fill, hidden where they stood rather than lifted out of the row.
grep -q 'opacity(i >= live - taken ? 0 : 1)' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's break lengthens the wall it opens"; exit 1; }
grep -q 'felt-wall.p2 > img{opacity:0}' "$WEB/play/style.css" \
  || { echo "FAIL: the page deals four hands without taking a tile off the wall"; exit 1; }
grep -q 'felt-wall.p2 .felt-break{opacity:0}' "$WEB/play/style.css" \
  || { echo "FAIL: the page's break lengthens the wall it opens"; exit 1; }
# What the beat says is what the walls do.
for F in "$SRC/Views/SchoolStage.swift" "$WEB/play/learn.mjs"; do
  grep -q 'pushed in at an angle' "$F" \
    || { echo "FAIL: the wall lesson still says the walls are pushed straight together"; exit 1; }
done
echo "the question waits for the felt, three dice are thrown, and the square shuts"
echo "three lessons are played out, in the app and on the page"

# A die is thrown beside the tiles, so it has to read as smaller than one. Both figures
# are read out of the source and compared, rather than trusting a number typed twice.
DIE=$(grep -o 'let d = side \* 0\.[0-9]*' "$SRC/Views/SchoolStage.swift" | grep -o '0\.[0-9]*')
WDIE=$(grep -o 'width:calc(var(--fs)\*\.[0-9]*);height' "$WEB/play/style.css" | head -1 \
  | grep -o '\.[0-9]*' | head -1)
TILE=$(grep -o 'static let tile: CGFloat = 0\.[0-9]*' "$SRC/Engine/Felt.swift" | grep -o '0\.[0-9]*')
awk -v d="$DIE" -v w="0$WDIE" -v t="$TILE" 'BEGIN{exit !(d>0 && w>0 && d<t && w<t)}' \
  || { echo "FAIL: a die is drawn as wide as the tiles it is thrown beside ($DIE/$WDIE vs $TILE)"; exit 1; }

# The walls are never straightened: they are pushed in at an angle and stay there, both
# while they are built and once they are in. A row turned by A swings its leading end
# wall-out * sin A along itself, so each stand's slide back has to beat that or the
# corners cross. Both stands are read out of the source and the arithmetic done on them.
REST=$(grep -o '(wallOut, side \* 0\.[0-9]*, -[0-9.]*)' "$SRC/Views/SchoolStage.swift")
BUILT=$(grep -o '(wallOut + side \* 0\.[0-9]*, side \* 0\.[0-9]*, -[0-9.]*)' \
  "$SRC/Views/SchoolStage.swift")
RS=$(echo "$REST" | grep -o 'side \* 0\.[0-9]*' | grep -o '0\.[0-9]*')
RA=$(echo "$REST" | grep -o '\-[0-9.]*)' | sed 's/[-)]//g')
BO=$(echo "$BUILT" | grep -o 'side \* 0\.[0-9]*' | head -1 | grep -o '0\.[0-9]*')
BS=$(echo "$BUILT" | grep -o 'side \* 0\.[0-9]*' | tail -1 | grep -o '0\.[0-9]*')
BA=$(echo "$BUILT" | grep -o '\-[0-9.]*)' | sed 's/[-)]//g')
# At rest the slide has a floor and a ceiling. Nothing at all opens the corners the
# push is there to shut; too much runs the row's trailing end (wall-out + half a tile's
# depth + the slide) into the hand lying along the next edge, which starts half a tile
# inside Play's own seat distance. Probing the page put the window at .008 to .013.
awk -v rs="$RS" -v ra="$RA" -v ba="$BA" \
  'BEGIN{d=0.044865*1.3077/2; exit !(ra>0 && ba>0 && rs>=0.008 \
                                     && 0.313188+d+rs < 0.413638-d-0.003)}' \
  || { echo "FAIL: the angled walls do not clear the hands and each other ($REST)"; exit 1; }
grep -q 'var(--wall-shift) - var(--fs)\*\.01)' "$WEB/play/style.css" \
  || { echo "FAIL: the page's walls rest at a different slide from the app's"; exit 1; }
grep -q 'rotate(-3deg);' "$WEB/play/style.css" \
  || { echo "FAIL: the page straightens the walls once they are pushed in"; exit 1; }

# The turn lesson draws no wall of its own: a full row of backs inside the far seat's
# hand read as a second hand dealt to West.
grep -q 'felt-wallbar' "$WEB/play/learn.mjs" "$WEB/play/style.css" \
  && { echo "FAIL: the turn lesson still draws a second row at the far seat"; exit 1; }
grep -q 'tiles(2, count: wallStacks' "$SRC/Views/SchoolStage.swift" \
  && { echo "FAIL: the app's turn lesson still draws a second row at the far seat"; exit 1; }

# A felt played again starts over rather than alongside: every timer the stage already
# has out is cleared, and the tap that plays it is hung once rather than once a play.
grep -q 'el.__clock = \[\];' "$WEB/play/learn.mjs" \
  || { echo "FAIL: a replayed felt runs the lesson twice at once"; exit 1; }
grep -q 'if (!el.__tap) {' "$WEB/play/learn.mjs" \
  || { echo "FAIL: the page hangs a fresh tap on the felt every time it plays"; exit 1; }

# The dead end is named while the wall it belongs to still stands: said after the walls
# have gone, it points at three tiles lying on bare felt and part of nothing.
grep -q 'the dead wall.", hold: 2.8),' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app names the dead wall after the walls have gone"; exit 1; }
node -e '
  const s = require("fs").readFileSync(process.argv[1], "utf8");
  const b = s.match(/wall: \{[\s\S]*?beats: \[([\s\S]*?)\n    \]/)[1];
  const say = [...b.matchAll(/\[\x27([^\x27]*)\x27/g)].map(m => m[1]);
  const dead = say.findIndex(t => t.includes("dead wall"));
  const deal = say.findIndex(t => t.includes("Dealing starts"));
  if (!(dead >= 0 && deal >= 0 && dead < deal)) {
    console.log("FAIL: the page names the dead wall after the walls have gone"); process.exit(1);
  }
' "$WEB/play/learn.mjs" || exit 1

# Once every hand is dealt the walls go, the dead end with them: what is left to say
# is about the fourteen and the thirteens in front of the players. The dead wall gets
# its own beat before that, with the whole wall standing behind it.
grep -q 'opacity(beat >= 6 ? 0 : 1)' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app leaves walls standing over the dealt hands"; exit 1; }
grep -q 'Text("DEAD WALL")' "$SRC/Views/SchoolStage.swift" \
  && ! grep -q '.opacity(beat == 5 ? 1 : 0)' "$SRC/Views/SchoolStage.swift" \
  && { echo "FAIL: the app's DEAD WALL label outlives the tiles it names"; exit 1; }
grep -q '  .felt-wall{opacity:0}' "$WEB/play/style.css" \
  || { echo "FAIL: the page leaves walls standing over the dealt hands"; exit 1; }
grep -q '\[data-beat="5"\] .felt-deadcap{opacity:1}' "$WEB/play/style.css" \
  || { echo "FAIL: the page's DEAD WALL label outlives the tiles it names"; exit 1; }
# A row that fades needs opacity in its own transition: the wall's overrides the shared one.
grep -q 'transition:transform .7s cubic-bezier(.2,.75,.2,1),opacity .5s ease;' "$WEB/play/style.css" \
  || { echo "FAIL: the page's walls vanish rather than fade"; exit 1; }

# The counting goes round once, comes to rest where it started, on East, and goes out.
grep -q 'for n in 0...4' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's counting ring never comes to rest on East"; exit 1; }
grep -q "mode === 'round' && n >= 4" "$WEB/play/learn.mjs" \
  || { echo "FAIL: the page's counting ring never comes to rest on East"; exit 1; }
grep -q 'ringOut' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's ring does not go out once it has come round"; exit 1; }
grep -q 'ring-out .felt-ring' "$WEB/play/style.css" \
  || { echo "FAIL: the page's ring does not go out once it has come round"; exit 1; }
# Its gap is what points at the seat, so it sits square on that seat's name: the gap's
# middle is 334.8 degrees clockwise of three o'clock, the near seat's name is at 90.
grep -q -- '\* -90 + 115.2' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's ring does not sit square on the seat it counts"; exit 1; }
grep -q "(90 - 90 \* n)" "$WEB/play/learn.mjs" \
  || { echo "FAIL: the page's ring does not sit square on the seat it counts"; exit 1; }

# Thirteen is what a hand is, and the near seat's own hand lies face up, as in Play.
grep -q 'static let hand = \[8, 11, 12, 13, 15, 16, 17, 19, 20, 21, 25, 31, 31\]' \
  "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's school hand is not the thirteen tiles a hand is"; exit 1; }
grep -q 'tile: p == 0 ? Self.held(i, list) : nil' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app lays the near seat's own hand face down"; exit 1; }
grep -q "p === 0 ? HAND.slice(0, n).map(front).join('') : back().repeat(n)" "$WEB/play/learn.mjs" \
  || { echo "FAIL: the page lays the near seat's own hand face down"; exit 1; }
node -e 'const s=require("fs").readFileSync("'"$WEB"'/play/learn.mjs","utf8");
  const m=s.match(/const HAND = \[([^\]]*)\]/)[1].split(",").length;
  if (m !== 13) { console.log("FAIL: the page\x27s school hand holds " + m); process.exit(1); }'
# A tile in flight is one of Play's tiles, not a tile of its own size.
grep -q 'side \* 0\.07' "$SRC/Views/SchoolStage.swift" \
  && { echo "FAIL: the school throws a tile that is not the size Play deals one"; exit 1; }
# The counting goes the way play goes, and never snaps back round to East.
grep -q 'p == max(runner, 0) % 4' "$SRC/Views/SchoolStage.swift" \
  || { echo "FAIL: the app's counting ring turns back on itself"; exit 1; }
grep -q "setProperty('--spin', (90 - 90 \* n)" "$WEB/play/learn.mjs" \
  || { echo "FAIL: the page's counting ring turns back on itself"; exit 1; }

# The end of a hand: the felt darkens and the hand being read is lit where it lies.
grep -q 'private var lit: Int?' "$SRC/Views/TableView.swift" \
  || { echo "FAIL: the app's table does not know which hand is being read"; exit 1; }
grep -q '\.curtain-tile.up{' "$WEB/play/style.css" \
  || { echo "FAIL: the page does not light the hand being read"; exit 1; }
# And it is read on the board, not in the middle of a window the board does not fill.
grep -q 'felt.midX - glass.width / 2' "$SRC/Views/Curtain.swift" \
  || { echo "FAIL: the curtain is hung on the glass rather than on the table"; exit 1; }
# The hand read back. The page keeps its own copy of what a mistake is called, so the two
# lists of kinds and the one threshold between them have to stay the same list.
grep -q 'case dead, back, value, lane, call, narrow' "$SRC/Engine/Review.swift" \
  || { echo "FAIL: the app has stopped naming the six mistakes"; exit 1; }
for kind in dead back value lane call narrow; do
  grep -q "^  $kind: " "$WEB/play/review.mjs" \
    || { echo "FAIL: the page does not name the $kind mistake the app does"; exit 1; }
done
grep -q "mark: .threw" "$SRC/Engine/Review.swift" \
  && grep -q "mark: 'threw'" "$WEB/play/review.mjs" \
  || { echo "FAIL: one side does not mark the thrown tile in the hand it shows"; exit 1; }

grep -q 'most: Int = 5' "$SRC/Engine/Review.swift" \
  && grep -q 'most = 5' "$WEB/play/review.mjs" \
  || { echo "FAIL: the two sides cap the review's cards differently"; exit 1; }

grep -q 'You did not win this one' "$SRC/Engine/Review.swift" \
  && grep -q 'You did not win this one' "$WEB/play/review.mjs" \
  || { echo "FAIL: one side reads the hand back to the player differently"; exit 1; }
grep -q 'static let narrow = 4' "$SRC/Engine/Review.swift" \
  && grep -q 'export const NARROW = 4' "$WEB/play/review.mjs" \
  || { echo "FAIL: a narrowed wait starts at a different number on each side"; exit 1; }
# The review is a page of its own: a tab on the site, a full screen in the app. The
# site can only open a tab from a click, so there the Review button is the way in.
grep -q 'fullScreenCover(isPresented: $reviewOpen)' "$SRC/Views/TableView.swift" \
  || { echo "FAIL: the app no longer opens the review as a page of its own"; exit 1; }
grep -q "window.open('','mahjong-review')" "$WEB/play/practice.mjs" \
  || { echo "FAIL: the page no longer opens the review in a tab of its own"; exit 1; }

echo "a die is smaller than a tile, the angled walls clear each other, and a lifted hand is read over bare felt"
