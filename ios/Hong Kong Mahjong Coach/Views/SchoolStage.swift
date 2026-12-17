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
    /* Whether this instance has played once. The felt is rebuilt for each lesson,
       so a fresh one clears the question and a tap that replays it does not. */
    @State private var ran = false

    private var beats: [Beat] {
        switch kind {
        case .seating: return [
            Beat(say: "Everyone rolls. The highest takes East.", hold: 2.2),
            Beat(say: "South, West and North follow counterclockwise.", hold: 2.6),
            Beat(say: "East deals and throws the first tile.", hold: 2.0),
            Beat(say: "Then play runs the same way round.", hold: 3.0),
            Beat(say: "East keeps the seat by winning the hand.", hold: 2.4),
            Beat(say: "A pung of your seat’s wind scores a faan — so does the round’s.",
                 hold: 3.2)
        ]
        case .wall: return [
            Beat(say: "Each player builds a wall, two tiles high and eighteen long.",
                 hold: 2.8),
            Beat(say: "Each is pushed in at an angle, so the corners meet with no gaps.",
                 hold: 2.8),
            Beat(say: "East rolls a seven.", hold: 2.0),
            Beat(say: "Counting round from East as one, the seventh seat is West.",
                 hold: 3.2),
            Beat(say: "Seven stacks in from that wall’s right-hand end: the break.",
                 hold: 2.8),
            Beat(say: "Dealing starts there and goes round in twos, to twelve each.",
                 hold: 2.8),
            Beat(say: "East takes two more, the others one — fourteen and thirteen.",
                 hold: 3.0),
            Beat(say: "The tiles just past the break are the dead wall.", hold: 2.6)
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
           glass in Play. Sideways there are four hundred points of height for a title,
           the felt, a question and its answers, so there the square is cut to what is
           left over rather than to the width. */
        wide ? min(width * 0.40, 172) : width
    }

    var body: some View {
        /* Sideways the felt and its line stand side by side. Stacked they ran the
           lesson off the bottom of the glass with three hundred points of lacquer
           standing empty either side of the square -- the long way round has width
           and no height, so the reading goes beside the picture and not under it. */
        AnyLayout(wide ? AnyLayout(HStackLayout(alignment: .center, spacing: 22))
                       : AnyLayout(VStackLayout(spacing: 14))) {
            ZStack {
                felt
                switch kind {
                case .seating: seating
                case .wall:    wall
                case .turn:    turn
                }
            }
            .frame(width: side, height: side)

            VStack(spacing: wide ? 14 : 14) {
                /* The line that goes with the beat. It is held at the height of the
                   longest of them so nothing walks up and down the glass as the beats
                   change under it. */
                Text(beats[min(beat, beats.count - 1)].say)
                    .webType(MG.display(wide ? 17 : 18), lineHeight: wide ? 23 : 24,
                             over: MG.uiDisplay(wide ? 17 : 18))
                    .foregroundStyle(Lacquer.say)
                    .multilineTextAlignment(wide ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: wide ? min(width * 0.46, 360) : min(width, 340),
                           height: wide ? 72 : 50,
                           alignment: wide ? .leading : .top)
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
                .frame(maxWidth: wide ? .infinity : nil, alignment: .leading)
                .accessibilityHidden(true)
            }
            .frame(width: wide ? min(width * 0.46, 360) : nil)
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
            while !Task.isCancelled {
                for p in 0..<4 {
                    withAnimation(.easeInOut(duration: 0.3)) { runner = p }
                    try? await Task.sleep(for: .seconds(0.52))
                    if Task.isCancelled { return }
                }
            }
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
                       shown: Bool = true) -> some View {
        HStack(spacing: max(1, side * Felt.gap)) {
            ForEach(0..<max(n, 1), id: \.self) { _ in
                TileView(tile: nil, width: w, labelled: false)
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
       the compass; the caption says the true number. Thirteen is what closes the square
       exactly at this tile size, and a square that closes is the point of the lesson.

       A pinwheel of four rows closes only when each row's half-length equals its own
       distance from the middle -- then its leading end lands on the next wall's inner
       face and its trailing end on the one behind's outer face, with the whole row slid
       back by half a tile's depth. So the distance is read off the row rather than
       picked, and the stacks are counted to suit. */
    var wallStacks: Int { 13 }
    var wallOut: CGFloat {
        (CGFloat(wallStacks) * wallTile + CGFloat(wallStacks - 1) * max(1, side * Felt.gap)) / 2
    }
    /// how far back along itself each wall is pushed, which is what shuts the corners
    var wallShift: CGFloat { -wallTile * Felt.aspect / 2 }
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
            tiles(p, count: 6, width: w, out: out, shown: p == 0 || beat >= 1)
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

        /// the first tile, thrown into the middle by East
        face(Tiles.faces.firstIndex(of: "bamboo-5") ?? 0, side * 0.07)
            .offset(y: beat >= 2 ? side * 0.115 : out)
            .opacity(beat == 2 || beat == 3 ? 1 : 0)
            .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.55), value: beat)

        /* The way round, drawn only while it is being said: a ring with its gap at the
           seat the turn is at, so the eye is carried round rather than told. */
        Circle()
            .trim(from: 0, to: 0.86)
            .stroke(Lacquer.gold.opacity(0.42),
                    style: StrokeStyle(lineWidth: side * 0.011, lineCap: .round))
            .frame(width: side * 0.52, height: side * 0.52)
            .rotationEffect(.degrees(Double(max(runner, 0)) * -90 + 104))
            .opacity(beat == 3 ? 1 : 0)
            .animation(.easeInOut(duration: 0.35), value: beat)
            .animation(.easeInOut(duration: 0.42), value: runner)
    }

    /// which seat the light is on at this moment
    func lit(_ p: Int) -> Bool {
        switch kind {
        case .seating:
            if beat == 3 { return p == runner }
            return p == 0 && beat != 5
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
        /// apart while they are being built, pushed in from the second beat
        /* How far out the walls stand before they are pushed in. Far enough to be
           seen moving, near enough that the angled square still reads as a square:
           at 0.055 out and five degrees over it read as four loose rows. */
        let out = beat >= 1 ? wallOut : wallOut + side * 0.008

        ForEach(0..<4, id: \.self) { p in
            wallRow(p, width: w, out: out, broken: p == 2 && beat >= 4,
                    home: beat >= 1)
                .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.7), value: beat)
        }

        roll
            .opacity(beat == 2 || beat == 3 ? 1 : 0)
            .animation(.easeInOut(duration: 0.4), value: beat)

        /* The hands, dealt out from the break. They sit outside the wall, between it and
           the player, which is where a hand sits -- and East ends with one more. */
        ForEach(0..<4, id: \.self) { p in
            tiles(p, count: beat >= 6 && p == 0 ? 8 : 7, width: seatTile,
                  out: reach(seatTile), shown: beat >= 5)
                .scaleEffect(beat >= 5 ? 1 : 0.86)
                .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.5), value: beat)
        }

        /* Against the wall it names, not adrift in the middle of the felt. */
        Text("DEAD WALL")
            .eyebrow(size: side > 200 ? 9 : 8, tracking: 0.16)
            .foregroundStyle(Lacquer.gold)
            .offset(x: -side * 0.17, y: -out + w * Felt.aspect * 0.5 + side * 0.045)
            .opacity(beat >= 7 ? 1 : 0)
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
    private func wallRow(_ p: Int, width w: CGFloat, out: CGFloat, broken: Bool,
                         home: Bool) -> some View {
        let gap = max(1, side * Felt.gap)
        /* The break is the stack that was lifted out, so it is drawn as a hole where a
           stack stood and not as a space wedged between them: the wall is the same
           length opened as closed, and the square stays shut either way. Wedged in, it
           pushed both ends of that wall a half-tile into its neighbours; and taking the
           tile out of the row entirely left SwiftUI animating a tile away across the
           felt every time the wall opened. */
        let live = wallStacks - 3
        return HStack(spacing: gap) {
            ForEach(0..<live, id: \.self) { i in
                TileView(tile: nil, width: w, labelled: false)
                    .opacity(broken && i == live - 1 ? 0 : 1)
                    .animation(.easeInOut(duration: 0.35), value: broken)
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
                            .opacity(broken && beat >= 7 ? 1 : 0)
                    }
            }
        }
        .rotationEffect(.degrees(home ? 0 : -3))
        /* Slid back along itself by more than the angle swings its leading end
           (wallOut * sin 3 is about 0.018 of the board), so the corners come close
           without ever biting into each other. */
        .offset(x: home ? wallShift : wallShift - side * 0.02, y: out)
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

        ForEach(0..<4, id: \.self) { p in
            tiles(p, count: 6, width: w, out: out)
        }

        /// the wall it is drawn from, lying inside the far seat
        tiles(2, count: 6, width: wallTile, out: wallOut)
            .opacity(beat == 1 ? 1 : 0.5)
            .animation(.easeInOut(duration: 0.4), value: beat)

        /// the tile taken: off the far wall and down into your own hand
        face(Tiles.faces.firstIndex(of: "bamboo-5") ?? 0, side * 0.07)
            .offset(y: beat >= 2 ? out - w * Felt.aspect * 1.15 : -wallOut)
            .opacity(beat >= 1 ? 1 : 0)
            .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.6), value: beat)

        /// the tile put down: out of your hand and face up in the middle
        face(Tiles.faces.firstIndex(of: "characters-3") ?? 0, side * 0.07)
            .overlay {
                RoundedRectangle(cornerRadius: side * 0.07 * 0.115, style: .continuous)
                    .strokeBorder(Lacquer.gold, style: StrokeStyle(lineWidth: 2, dash: [3, 2.5]))
                    .padding(-3)
                    .opacity(beat >= 4 ? 1 : 0)
            }
            .offset(y: beat >= 3 ? side * 0.115 : out - w * Felt.aspect * 1.15)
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
