import SwiftUI

/* Three lessons of the school are about things that HAPPEN -- who sits where and which
   way play runs, how the wall is built and opened, what a turn actually consists of.
   They were three and four paragraphs of prose each, and prose is the wrong instrument
   for a sequence: the reader has to build the picture themselves, in the right order,
   from a standing start. So those three are played out instead, a beat at a time on a
   small felt, with one line under each beat saying what is happening.

   The felt here is a drawing, not the table from Play. It knows nothing of the engine --
   no hands, no wall, no scoring -- because what it has to show is the shape of the thing
   and not a position. Seats are bars, tiles are rounded rectangles, and the winds are
   the same characters the compass on the real table carries. */

enum StageKind { case seating, wall, turn }

/// One beat: what the felt is doing, and the line read under it.
private struct Beat {
    let say: String
    /// how long it holds before the next one, in seconds
    let hold: Double
}

struct SchoolStage: View {
    let kind: StageKind
    /// the lesson's column
    let width: CGFloat
    /// the long way round, where there is no room to spare
    let wide: Bool
    /// the glass's own height, which is what the square is cut to sideways
    let height: CGFloat
    /// set once the beats have run through, which is when the question may be asked
    @Binding var played: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var beat = 0
    @State private var running = false
    /* Which seat the counting is on. The beats are a sequence of pictures; this is the
       one thing inside a beat that moves on its own, because "play runs round" and
       "count seven seats along" are both a finger going round the table and neither
       reads as anything if the table just sits there. */
    @State var runner = -1
    /* The three dice. Hong Kong is thrown with three, and they are thrown, not laid
       out: three pictures of dice sitting still is a diagram of a roll. */
    @State var dice = [1, 2, 4]
    @State var tumbling = false
    /* Whether the tile has left the wall yet. A tile already in the hand when the beat
       opens is not a tile being taken, so the draw happens inside its own beat. */
    @State var took = false
    /// whether the counting has come back to East and the ring is going out
    @State var ringOut = false
    /* Whether this instance has played once. The felt is rebuilt for each lesson,
       so a fresh one clears the question and a tap that replays it does not. */
    @State private var ran = false

    private var beats: [Beat] {
        switch kind {
        case .seating: return [
            Beat(say: "Everyone rolls. The highest takes East.", hold: 2.2),
            Beat(say: "South, West and North follow counterclockwise.", hold: 2.6),
            Beat(say: "East deals and throws the first tile.", hold: 2.0),
            Beat(say: "Then play runs the same way round.", hold: 4.2),
            Beat(say: "East keeps the seat by winning the hand.", hold: 2.4)
        ]
        case .wall: return [
            Beat(say: "Each player builds a wall, two tiles high and eighteen long.",
                 hold: 2.8),
            Beat(say: "Each is pushed in at an angle, so the corners close up.",
                 hold: 2.8),
            Beat(say: "East rolls a seven.", hold: 2.0),
            Beat(say: "Counting round from East as one, the seventh seat is West.",
                 hold: 3.2),
            Beat(say: "Seven stacks in from that wall’s right-hand end: the break.",
                 hold: 2.8),
            /* Said while there is still a wall to say it of: the dead end can be
               pointed at and seen to be part of something only while the rest of
               that wall is standing behind it. */
            Beat(say: "The tiles just past the break are the dead wall.", hold: 2.8),
            Beat(say: "Dealing starts there and goes round in twos, to twelve each.",
                 hold: 2.8),
            Beat(say: "East takes two more, the others one — fourteen and thirteen.",
                 hold: 3.0)
        ]
        case .turn: return [
            Beat(say: "A turn is two things: take a tile, then put one down.", hold: 2.6),
            Beat(say: "Take it from the wall…", hold: 2.0),
            Beat(say: "…or claim the tile just discarded, if it finishes a set.",
                 hold: 2.8),
            Beat(say: "Then discard one from your hand, face up in the middle.",
                 hold: 2.8),
            Beat(say: "A chow can only be claimed by the player whose turn is next.",
                 hold: 3.0),
            Beat(say: "A pung, a kong or a win can be claimed by anyone.", hold: 2.8),
            Beat(say: "A win beats a pung or a kong, and those beat a chow.", hold: 3.0)
        ]
        }
    }

    /* The felt is square and takes the lesson's width upright. Sideways the glass is
       four hundred points tall and the lesson has a title, the caption and a question
       to fit under it, so the square is cut to what is left rather than the width. */
    private var side: CGFloat {
        /* Upright the felt takes the lesson's whole column, as the board takes the
           glass in Play. Sideways it is cut to the height instead -- the room the title
           and the line leave -- forty-five for the title, seventy for the line and its
           dots, twenty for the drop the lesson sits at sideways, the rest the margins
           -- as Play cuts its board to what the coach's card and the status row leave.
           The question is not in that sum: it is held back until the beats have run,
           and by then a lesson may be scrolled. Measured on the glass rather than
           guessed: at a hundred and fifty-five the line's second half ran off the foot
           of it, and this leaves a few points under the dots and no more. */
        wide ? min(min(width, 520), max(170, height - 180)) : width
    }

    var body: some View {
        /* The table large and in the middle with its line under it, sideways as much as
           upright, which is how Play plays sideways: there the board takes the height
           and the coach reads underneath. Set beside its line instead, the square was
           cut to the height of a sentence -- a hundred and seventy points of table with
           three hundred of lacquer standing either side of it. */
        VStack(spacing: 4) {
            ZStack {
                felt
                switch kind {
                case .seating: seating
                case .wall:    wall
                case .turn:    turn
                }
            }
            .frame(width: side, height: side)

            VStack(spacing: 5) {
                /* The line that goes with the beat. It is held at the height of the
                   longest of them so nothing walks up and down the glass as the beats
                   change under it. */
                Text(beats[min(beat, beats.count - 1)].say)
                    /* The size the rest of the school's prose is set at: this line is
                       the whole of what a felt lesson says, and it was the smallest
                       type on the glass. */
                    .webType(MG.display(21), lineHeight: 28, over: MG.uiDisplay(21))
                    .foregroundStyle(Lacquer.say)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    /* The line takes the room it needs and sits right under the table,
                       with its dots right under it; the room for a second line is held
                       at the foot of the whole block instead, where it is no gap and
                       still keeps what is below from walking. */
                    .frame(width: min(width, max(side, 340)), alignment: .center)
                    .id(beat)
                    .transition(.opacity)

                /* Where you are in the sequence, and the way to see it again. Dots
                   rather than a bar: there are six or eight beats, not a duration. */
                HStack(spacing: 5) {
                    ForEach(0..<beats.count, id: \.self) { i in
                        Circle()
                            .fill(i == beat ? Lacquer.gold : Lacquer.rule)
                            .frame(width: 5, height: 5)
                    }
                }
                .accessibilityHidden(true)
            }
            .frame(height: 70, alignment: .top)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        /* Tapping the felt plays it again. The lesson's own tap carries you on once the
           question is answered, so this one only claims the felt itself. */
        .onTapGesture { if !running { Task { await run() } } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(beats.map(\.say).joined(separator: " "))
        .accessibilityHint("Tap to play it again.")
        .task { await run() }
        .task(id: beat) { await count() }
    }

    private func run() async {
        /* Reduced motion gets the whole thing at once -- the last beat, which is the
           settled picture -- and the lines are in the label above either way. */
        if !ran { played = false; ran = true }
        if reduceMotion { beat = beats.count - 1; played = true; return }
        running = true
        beat = 0
        /* Cleared here rather than when the counting starts: set at the top of its own
           beat it was still true as that beat opened, and the ring spent the beat
           fading back in from the last time it went out. */
        ringOut = false
        for i in beats.indices {
            withAnimation(.easeInOut(duration: 0.45)) { beat = i }
            try? await Task.sleep(for: .seconds(beats[i].hold))
            if Task.isCancelled { running = false; return }
        }
        running = false
        /* Only ever set, never cleared: tapping the felt plays it again and the question
           stays where it is. The next lesson clears it. */
        withAnimation(.easeOut(duration: 0.4)) { played = true }
    }

    /* The finger going round. Seating runs it for ever while that beat holds, because
       play does go round for ever; the wall runs it once, one seat a count, and stops
       on the seventh, because that is a thing you do once and the answer is where it
       stops. */
    private func count() async {
        guard !reduceMotion else { runner = kind == .wall ? 6 : 0; return }
        switch (kind, beat) {
        case (.seating, 3):
            /* One lap, counted up and never reset: taken back to nought at North the
               ring swung three quarters of a turn the other way to reach East, which
               is backwards. It stops where it started, on East, and then goes out
               slowly -- a ring still going round says the counting never ends. */
            for n in 0...4 {
                withAnimation(.easeInOut(duration: 0.3)) { runner = n }
                try? await Task.sleep(for: .seconds(0.52))
                if Task.isCancelled { return }
            }
            ringOut = true
        case (.turn, 0):
            took = false
        case (.turn, 1):
            /* The tile is at the wall before it is off it. Taken the moment the beat
               opens, there is nothing to see: the picture is the tile moving. */
            took = false
            try? await Task.sleep(for: .seconds(0.7))
            if Task.isCancelled { return }
            withAnimation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.6)) { took = true }
        case (.seating, 0):
            /* Everyone rolls and the highest takes East, so East's own throw is a high
               one. The number is not counted on in this lesson; in the wall's it is. */
            await throwDice([6, 5, 4])
        case (.wall, 2):
            await throwDice([1, 2, 4])
        case (.wall, 3):
            for i in 0..<7 {
                withAnimation(.easeInOut(duration: 0.18)) { runner = i }
                try? await Task.sleep(for: .seconds(0.34))
                if Task.isCancelled { return }
            }
        default:
            runner = -1
        }
    }

    // MARK: - the felt itself

    /* The same felt Play lays out, drawn the same way -- the picture at its own
       strength over the lacquer green, not faded into a tint of it. The board three
       lessons are played out on should be the board you then sit down at. */
    private var felt: some View {
        /* Play draws the board as a bare square -- the picture over the lacquer green,
           no rounding and no stroke, because the wooden rail is in the picture. A
           rounded corner and a black outline on top of it made this a different table
           from the one the lesson is teaching you to sit down at. */
        ZStack {
            Image("tile-table")
                .resizable()
                .scaledToFill()
                .frame(width: side, height: side)
                .clipped()
                .background(Lacquer.felt)
            compass
        }
    }

    /* Play's own compass: the eight-point rose and the four winds at the middle of the
       felt, each facing its own seat, the one whose turn it is picked out in gold. It
       is the same drawing and the same shape, so the table reads as the table. */
    private var compass: some View {
        let box = side * Felt.compass
        return ZStack {
            TableView.Rose()
                .stroke(Lacquer.compass.opacity(0.78), lineWidth: 1)
                .frame(width: side * Felt.rose, height: side * Felt.rose)
            ForEach(0..<4, id: \.self) { p in
                Text(Tiles.windMarks[p])
                    .font(.custom("Songti TC", fixedSize: side * Felt.compassType))
                    .foregroundStyle(seatLit(p) ? Lacquer.compassLit : Lacquer.compass)
                    .offset(y: box * 0.334)
                    .rotationEffect(.degrees(Double(p) * -90))
            }
        }
        .frame(width: box, height: box)
        .animation(.easeInOut(duration: 0.3), value: beat)
        .animation(.easeInOut(duration: 0.25), value: runner)
    }

    /// whichever seat the beat has the light on, read by the compass and the seat labels
    private func seatLit(_ p: Int) -> Bool { lit(p) }

    /* A seat's tiles: real ones, face down, lying along that seat's own edge, as they
       lie on the board in Play. They were pale bars, which read as a diagram of a table
       rather than as a table. */
    private func tiles(_ p: Int, count n: Int, width w: CGFloat, out: CGFloat,
                       shown: Bool = true,
                       faces list: [Int] = SchoolStage.hand) -> some View {
        HStack(spacing: max(1, side * Felt.gap)) {
            ForEach(0..<max(n, 1), id: \.self) { i in
                /* Your own hand lies face up and the other three lie face down, which
                   is the table you sit down to in Play. Four identical rows of backs
                   are a diagram of a table; this is a table. */
                TileView(tile: p == 0 ? Self.held(i, list) : nil, width: w, labelled: false)
            }
        }
        .offset(y: out)
        .rotationEffect(.degrees(Double(p) * -90))
        .opacity(shown ? 1 : 0)
    }

    /// One tile face up, from the same art the board deals.
    private func face(_ tile: Int, _ w: CGFloat) -> some View {
        TileView(tile: tile, width: w, shadow: 2, labelled: false)
    }

    /* Who is sitting where, in letters, outside their own tiles. The compass carries the
       winds the way the table does -- each facing its own seat, so three of the four are
       turned away from the reader -- and the one lesson whose question is which seat
       follows which cannot be answered off a board like that. Only that lesson gets
       them; the other two are not about the names. */
    private func seatName(_ p: Int, out: CGFloat) -> some View {
        Text(["EAST", "SOUTH", "WEST", "NORTH"][p])
            .eyebrow(size: side > 200 ? 9 : 7, tracking: 0.1)
            .foregroundStyle(seatLit(p) ? Lacquer.gold : Lacquer.compass)
            .offset(x: [0, out, 0, -out][p], y: [out, 0, -out, 0][p])
            .animation(.easeInOut(duration: 0.3), value: beat)
            .animation(.easeInOut(duration: 0.25), value: runner)
    }

}

// MARK: - the measures every sequence shares

extension SchoolStage {
    /* How far out a row of tiles of this width stands: the same arithmetic Play uses to
       keep four seats off each other, so a hand sits where a hand sits. */
    func reach(_ w: CGFloat) -> CGFloat {
        side * 0.5 - side * Felt.inset - w * Felt.aspect / 2
    }

    /* The widest a row of `n` tiles may be drawn and still clear the two rows that turn
       the corner beside it. Four rows at `out` from the middle, each turned a quarter
       from the last, make a square ring whose inner edge is at `out - w*aspect/2`; a
       row's half-length has to stay inside that, or its ends run over its neighbours.
       The wall was nine tiles long by eye and overlapped at all four corners. Sizes are
       capped by this rather than set by it, so a row that already fits keeps the size
       the board deals it. */
    func fits(_ n: CGFloat, out: CGFloat) -> CGFloat {
        let gap = side * Felt.gap
        return max(1, (2 * out - (n - 1) * gap) / (n + Felt.aspect))
    }

    /* A seat's own tiles, at the size the board deals them -- Play's own measure, so a
       hand in the lesson is the hand you are looking at a minute later. They were half
       again as big, which reads as a different table. */
    var seatTile: CGFloat { min(side * Felt.tile, fits(8, out: side * 0.402)) }
    var wallTile: CGFloat { side * Felt.tile }

    /* ponytail: thirteen stacks a side, not eighteen. Eighteen at the size Play deals a
       tile is a wall half again as long as the felt has room for between the hands and
       the compass; the caption says the true number. Twelve is the longest wall that
       closes the square at this tile size and still leaves daylight between its own
       ends and the hands lying along the next edge, and both of those are the lesson.

       A pinwheel of four rows closes only when each row's half-length equals its own
       distance from the middle -- then its leading end lands on the next wall's inner
       face and its trailing end on the one behind's outer face, with the whole row slid
       back by half a tile's depth. So the distance is read off the row rather than
       picked, and the stacks are counted to suit. */
    var wallStacks: Int { 12 }
    /// the part of a wall that is dealt from: all of it but the dead end
    var live: Int { wallStacks - 3 }
    var wallOut: CGFloat {
        (CGFloat(wallStacks) * wallTile + CGFloat(wallStacks - 1) * max(1, side * Felt.gap)) / 2
    }
    /// how far back along itself each wall is pushed, which is what shuts the corners
    var wallShift: CGFloat { -wallTile * Felt.aspect / 2 }

    /* The walls, at rest and while they are still being built: how far out from the
       middle, how far back along themselves, and how far off true. They are never
       straightened -- a pushed-together wall sits at an angle to the next one, which is
       what shuts the corner, and four rows squared up to the table is the thing the
       pushing is undoing. The slide at rest is narrow at both ends: nothing opens the
       corners (so it cannot be less), and the row's trailing end has to stop short of
       the hand lying along the next edge (so it cannot be much more). Probing the page
       at every hundredth put the window at 0.008 to 0.013; Checks keeps it there. */
    var wallRest: (out: CGFloat, slide: CGFloat, turn: Double) { (wallOut, side * 0.01, -3) }
    var wallBuilt: (out: CGFloat, slide: CGFloat, turn: Double) {
        (wallOut + side * 0.03, side * 0.055, -8)
    }

    /* The thirteen the near seat is holding, in the order Play sorts them: a lone nine
       of characters, two runs of dots, three bamboo and a spare, and a pair of red
       dragons. It is a real hand rather than a row of backs, because the lesson is
       about the table you are about to sit at. */
    static let hand = [8, 11, 12, 13, 15, 16, 17, 19, 20, 21, 25, 31, 31]
    /// the fourteenth East is holding over the thirteen, and the tile it throws first
    static let spare = 29        // west: a lone wind, which is where most hands start
    /// the tile taken off the wall in the turn lesson, or claimed instead of taken
    static let drawn = 22        // 5 bamboo, which fills the 2-3-4 already in the hand
    /// and the one put down in its place: the one tile in the hand that builds nothing
    static let thrown = 8        // 9 characters, the lone terminal

    /* The hand once the turn has been taken: the nine of characters is gone and the
       tile off the wall is at the end of the row, where Play puts one just drawn. */
    static let afterTurn = Array(hand.dropFirst()) + [drawn]

    static func held(_ i: Int, _ list: [Int] = hand) -> Int {
        i < list.count ? list[i] : spare
    }

    /// where the i'th tile of a row of n sits along that row, from the row's middle
    func along(_ i: Int, of n: Int, width w: CGFloat) -> CGFloat {
        (CGFloat(i) - CGFloat(n - 1) / 2) * (w + max(1, side * Felt.gap))
    }
}

// MARK: - sitting down

extension SchoolStage {
    /* Who sits where, and which way it goes round. East takes the near edge, because the
       near edge is the seat you are in everywhere else in the app, and the others follow
       to the right -- counterclockwise seen from above, which is how a table runs. */
    @ViewBuilder var seating: some View {
        let w = seatTile
        let out = reach(w)

        ForEach(0..<4, id: \.self) { p in
            /* Thirteen is what a hand is, and East is holding the fourteenth until it
               throws it: a match opens with East putting one tile down. */
            tiles(p, count: p == 0 && beat < 2 ? 14 : 13, width: w, out: out,
                  shown: p == 0 || beat >= 1)
                .animation(.easeInOut(duration: 0.45), value: beat)
        }
        ForEach(0..<4, id: \.self) { p in
            /* Set in from the tiles rather than beside them: ranged against the row
                   they name, EAST and SOUTH ran under the end of the row to their right. */
                seatName(p, out: side * 0.255)
                .opacity(p == 0 || beat >= 1 ? 1 : 0)
                .animation(.easeInOut(duration: 0.45), value: beat)
        }

        /* The two dice, in the middle where they are thrown, and gone once a seat has
           been settled on. */
        roll
            .opacity(beat == 0 ? 1 : 0)
            .animation(.easeInOut(duration: 0.4), value: beat)

        /* The first tile of the match, out of the end of East's row -- where the
           fourteenth was lying a moment ago -- and into East's own discards, at the
           distance from the middle Play throws a tile to. */
        face(Self.spare, w)
            .offset(x: beat >= 2 ? 0 : along(13, of: 14, width: w),
                    y: beat >= 2 ? side * Felt.riverOut : out)
            .opacity(beat == 2 || beat == 3 ? 1 : 0)
            .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.55), value: beat)

        /* The way round, drawn only while it is being said: a ring with its gap at the
           seat the turn is at, so the eye is carried round rather than told. The gap
           runs from 0.86 of the way round to the end, which puts its middle 334.8
           degrees clockwise of three o'clock, and the near seat's name sits at 90 --
           hence the 115.2, which lands the gap square on each name in turn. */
        Circle()
            .trim(from: 0, to: 0.86)
            .stroke(Lacquer.gold.opacity(0.42),
                    style: StrokeStyle(lineWidth: side * 0.011, lineCap: .round))
            .frame(width: side * 0.52, height: side * 0.52)
            .rotationEffect(.degrees(Double(max(runner, 0)) * -90 + 115.2))
            .opacity(beat == 3 && !ringOut ? 1 : 0)
            .animation(.easeInOut(duration: 0.35), value: beat)
            .animation(.easeInOut(duration: 0.42), value: runner)
            .animation(.easeOut(duration: 1.3), value: ringOut)
    }

    /// which seat the light is on at this moment
    func lit(_ p: Int) -> Bool {
        switch kind {
        case .seating:
            /* The counting runs on past North into East again rather than starting
               over: a ring that snaps back round to East is play going the other way,
               which is the one thing this lesson is for. */
            if beat == 3 { return p == max(runner, 0) % 4 }
            return p == 0
        case .wall:
            if beat == 3 { return runner >= 0 && p == runner % 4 }
            if beat >= 4 { return p == 2 }
            return p == 0 && beat <= 2
        case .turn:
            if beat == 4 { return p == 1 }
            if beat == 5 { return true }
            return p == 0 && beat <= 3
        }
    }

    /// Where the pips sit on each face, in a box running -1 to 1.
    static let spots: [[(CGFloat, CGFloat)]] = [
        [(0, 0)],
        [(-1, -1), (1, 1)],
        [(-1, -1), (0, 0), (1, 1)],
        [(-1, -1), (1, -1), (-1, 1), (1, 1)],
        [(-1, -1), (1, -1), (0, 0), (-1, 1), (1, 1)],
        [(-1, -1), (1, -1), (-1, 0), (1, 0), (-1, 1), (1, 1)],
    ]

    /// A die, with its pips. Turned a little while it is still tumbling.
    func die(_ n: Int, _ i: Int) -> some View {
        /* A die is smaller than a tile: thrown at 0.082 of the board they came out
           half again as wide as the tiles they were thrown beside, which reads as
           three dominoes rather than three dice. Play's tile is 0.044865. */
        let d = side * 0.036
        let pip = d * 0.16
        let face = Self.spots[min(max(n, 1), 6) - 1]
        return RoundedRectangle(cornerRadius: d * 0.2, style: .continuous)
            .fill(Lacquer.cream)
            .frame(width: d, height: d)
            .overlay {
                ForEach(Array(face.enumerated()), id: \.offset) { _, s in
                    Circle()
                        .fill(Color(red: 170/255, green: 26/255, blue: 20/255))
                        .frame(width: pip, height: pip)
                        .offset(x: s.0 * d * 0.26, y: s.1 * d * 0.26)
                }
            }
            .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
            /* Each one turns a different way and lands a little apart from the others,
               so three dice read as three thrown dice and not as a row of three. */
            .rotationEffect(.degrees(tumbling ? [-38, 29, -21][i % 3] : [-7, 5, -3][i % 3]))
            .offset(y: tumbling ? [-1, 1, -1][i % 3] * side * 0.012 : 0)
            .animation(.easeOut(duration: 0.12), value: tumbling)
            .animation(.easeOut(duration: 0.12), value: dice)
    }

    /// The three of them, as they are thrown.
    var roll: some View {
        HStack(spacing: side * 0.012) {
            ForEach(0..<3, id: \.self) { i in die(dice[i], i) }
        }
    }

    /* The throw. The faces are changed fast while the dice are in the air and then
       settle, which is the whole of what makes a roll look like a roll -- a still
       picture of three dice is a diagram of one. Seven is what the beats are counted
       on, so the wall's throw always comes to rest on seven. */
    func throwDice(_ settle: [Int]) async {
        guard !reduceMotion else { dice = settle; return }
        tumbling = true
        for _ in 0..<11 {
            dice = (0..<3).map { _ in Int.random(in: 1...6) }
            try? await Task.sleep(for: .milliseconds(70))
            if Task.isCancelled { tumbling = false; return }
        }
        tumbling = false
        dice = settle
    }
}

// MARK: - breaking the wall

extension SchoolStage {
    /* The square of four walls, the roll, the count round to the wall that is opened,
       and the break itself.
       ponytail: nine stacks a side, not eighteen. At three hundred points across,
       eighteen is a tile every four points, which reads as a dotted line and not as a
       wall; the caption says the true number. Draw the eighteen if the square ever gets
       a screen big enough to carry them. */
    @ViewBuilder var wall: some View {
        let w = wallTile
        /// apart and well off true while they are built, pushed in from the second beat
        let out = (beat >= 1 ? wallRest : wallBuilt).out

        ForEach(0..<4, id: \.self) { p in
            /* Once every hand is dealt the walls are clutter, the dead end with
               them: what is left to say is about the fourteen and the thirteens in
               front of the players. The dead wall has had its own beat by then, and
               stood through it with the whole wall behind it. */
            wallRow(p, width: w, taken: p == 2 ? dealt : 0, home: beat >= 1)
                .opacity(beat >= 6 ? 0 : 1)
                .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.7), value: beat)
        }

        roll
            .opacity(beat == 2 || beat == 3 ? 1 : 0)
            .animation(.easeInOut(duration: 0.4), value: beat)

        /* The hands, dealt out from the break. They sit outside the wall, between it and
           the player, which is where a hand sits -- and East ends with one more. */
        /* Twelve each while the deal goes round in twos, then the last one -- two of
           them for East. The beats say fourteen and thirteen, so the hands have to be
           fourteen and thirteen. */
        ForEach(0..<4, id: \.self) { p in
            tiles(p, count: beat >= 7 ? (p == 0 ? 14 : 13) : 12, width: seatTile,
                  out: reach(seatTile), shown: beat >= 6)
                .scaleEffect(beat >= 6 ? 1 : 0.86)
                .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.5), value: beat)
        }

        /* Against the wall it names, not adrift in the middle of the felt -- and gone
           with it, or it labels a patch of empty baize. */
        Text("DEAD WALL")
            .eyebrow(size: side > 200 ? 9 : 8, tracking: 0.16)
            .foregroundStyle(Lacquer.gold)
            .offset(x: -side * 0.17, y: -out + w * Felt.aspect * 0.5 + side * 0.045)
            .opacity(beat == 5 ? 1 : 0)
            .animation(.easeInOut(duration: 0.4), value: beat)
    }

    /* One wall. Once it is opened it comes apart at the break: the live wall on one side
       of the gap, and past it the tiles replacements are drawn from, which the last beat
       marks. */
    /* A wall is not pushed straight in. Each player shoves theirs forward AND along,
       so that its leading end closes the corner against the next wall's inner edge and
       the four lock together like a pinwheel -- four walls pushed straight in meet
       corner to corner with a gap at each one, and the gaps are the thing the pushing
       is for. The shift is worked out from the row at its longest, which is once the
       break has opened it, so the corner never closes past its neighbour.

       `home` is false while they are still being built, and then they come in: out of
       the square, slid back along themselves and turned a few degrees off true. */
    /* How much of the opened wall has gone into the hands: the break itself, then the
       run behind it as the deal goes round, until nothing is left of that wall but its
       dead end. Tiles are taken from a wall, so the wall has to go down. */
    var dealt: Int {
        switch beat {
        case 4, 5: return 1
        case 6, 7: return live
        default:   return 0
        }
    }

    private func wallRow(_ p: Int, width w: CGFloat, taken: Int,
                         home: Bool) -> some View {
        let gap = max(1, side * Felt.gap)
        let stand = home ? wallRest : wallBuilt
        /* The break is the stack that was lifted out, so it is drawn as a hole where a
           stack stood and not as a space wedged between them: the wall is the same
           length opened as closed, and the square stays shut either way. Wedged in, it
           pushed both ends of that wall a half-tile into its neighbours; and taking the
           tile out of the row entirely left SwiftUI animating a tile away across the
           felt every time the wall opened. */
        return HStack(spacing: gap) {
            ForEach(0..<live, id: \.self) { i in
                TileView(tile: nil, width: w, labelled: false)
                    .opacity(i >= live - taken ? 0 : 1)
                    .animation(.easeInOut(duration: 0.45), value: taken)
            }
            ForEach(0..<3, id: \.self) { _ in
                TileView(tile: nil, width: w, labelled: false)
                    .overlay {
                        /* Marked the way the coach marks a tile on the board -- a gold
                           dashed ring -- and only on the wall that was opened. A red
                           wash over every wall said all four were dead, which is both
                           untrue and the opposite of what the beat is pointing at. */
                        RoundedRectangle(cornerRadius: w * 0.115, style: .continuous)
                            .strokeBorder(Lacquer.gold,
                                          style: StrokeStyle(lineWidth: 1.5, dash: [2.5, 2]))
                            .padding(-1.5)
                            .opacity(taken > 0 && beat >= 5 ? 1 : 0)
                    }
            }
        }
        /* It stays off true once it is in, because that is what a wall pushed in at
           an angle looks like; what changes is how far out it stands and how far back
           along itself it is slid. The slide beats the swing of the leading end at
           both stands, so no two tiles ever cross. */
        .rotationEffect(.degrees(stand.turn))
        .offset(x: wallShift - stand.slide, y: stand.out)
        .rotationEffect(.degrees(Double(p) * -90))
    }
}

// MARK: - taking a turn

extension SchoolStage {
    /* Take one, put one down -- then who may take what has been put down. The first half
       is a tile moving twice; the second is which seats light up when a claim is named,
       because that is the whole of the rule. */
    @ViewBuilder var turn: some View {
        let w = seatTile
        let out = reach(w)

        /* Thirteen throughout, but not the same thirteen: once the tile is thrown the
           hand holds the one taken off the wall instead of the one put down, or it is
           a hand that threw a tile it is somehow still holding. */
        ForEach(0..<4, id: \.self) { p in
            tiles(p, count: 13, width: w, out: out,
                  faces: beat >= 3 ? Self.afterTurn : Self.hand)
        }

        /* The tile taken: it lies on the far wall until the beat has been read, and
           only then comes off it and down beside your own hand. */
        face(Self.drawn, w)
            /* It waits just inside the wall rather than on top of it -- a tile drawn
               over the stack it came from is two tiles in one place. */
            .offset(y: took ? out - w * Felt.aspect * 1.15
                            : -wallOut + w * Felt.aspect * 1.15)
            .opacity(beat == 1 ? 1 : 0)
            .animation(.easeInOut(duration: 0.35), value: beat)

        /* Or the same tile from the other place it can come from: the seat before you
           has just thrown it, and it is sitting in that seat's discards to be claimed.
           Shown instead of the draw rather than beside it, because the beat says "or" --
           and a tile cannot be taken from the wall and claimed off the table at once. */
        face(Self.drawn, w)
            .overlay {
                RoundedRectangle(cornerRadius: w * 0.115, style: .continuous)
                    .strokeBorder(Lacquer.gold, style: StrokeStyle(lineWidth: 2, dash: [3, 2.5]))
                    .padding(-3)
            }
            .offset(x: -side * Felt.riverSide)
            .opacity(beat == 2 ? 1 : 0)
            .animation(.easeInOut(duration: 0.4), value: beat)

        /* The tile put down: out of the end of your own row where it was lying -- the
           one tile in the hand that builds nothing -- and face up in your discards. */
        face(Self.thrown, w)
            .overlay {
                RoundedRectangle(cornerRadius: w * 0.115, style: .continuous)
                    .strokeBorder(Lacquer.gold, style: StrokeStyle(lineWidth: 2, dash: [3, 2.5]))
                    .padding(-3)
                    .opacity(beat >= 4 ? 1 : 0)
            }
            .offset(x: beat >= 3 ? 0 : along(0, of: 13, width: w),
                    y: beat >= 3 ? side * Felt.riverOut : out)
            .opacity(beat >= 3 && beat < 6 ? 1 : 0)
            .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.55), value: beat)

        /// what beats what, said once at the end rather than drawn
        VStack(spacing: 3) {
            Text("WIN").eyebrow(size: 10, tracking: 0.18).foregroundStyle(Lacquer.gold)
            Text("PUNG · KONG").eyebrow(size: 10, tracking: 0.18)
                .foregroundStyle(Lacquer.gold.opacity(0.72))
            Text("CHOW").eyebrow(size: 10, tracking: 0.18)
                .foregroundStyle(Lacquer.gold.opacity(0.5))
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 14)
        .background {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(red: 9/255, green: 34/255, blue: 26/255))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Lacquer.gold.opacity(0.4))
                }
                .shadow(color: .black.opacity(0.5), radius: 8)
        }
        .opacity(beat >= 6 ? 1 : 0)
        .animation(.easeInOut(duration: 0.4), value: beat)
    }
}
