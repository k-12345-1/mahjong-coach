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

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var beat = 0
    @State private var running = false
    /* Which seat the counting is on. The beats are a sequence of pictures; this is the
       one thing inside a beat that moves on its own, because "play runs round" and
       "count seven seats along" are both a finger going round the table and neither
       reads as anything if the table just sits there. */
    @State var runner = -1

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
            Beat(say: "The four are pushed together into a square.", hold: 2.2),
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
        /* Sideways the glass is four hundred points tall and the lesson still has a
           title above and a question with its answers below, so the square is cut to
           what is left rather than to the width. */
        wide ? min(width * 0.36, 152) : min(width, 300)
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
        if reduceMotion { beat = beats.count - 1; return }
        running = true
        beat = 0
        for i in beats.indices {
            withAnimation(.easeInOut(duration: 0.45)) { beat = i }
            try? await Task.sleep(for: .seconds(beats[i].hold))
            if Task.isCancelled { running = false; return }
        }
        running = false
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

    private var felt: some View {
        ZStack {
            RoundedRectangle(cornerRadius: side * 0.035, style: .continuous)
                .fill(Lacquer.felt)
            Image("tile-table")
                .resizable()
                .scaledToFill()
                .frame(width: side, height: side)
                .clipped()
                .opacity(0.55)
                .clipShape(RoundedRectangle(cornerRadius: side * 0.035, style: .continuous))
            RoundedRectangle(cornerRadius: side * 0.035, style: .continuous)
                .strokeBorder(Color.black.opacity(0.35), lineWidth: side * 0.018)
        }
    }

    /* The four winds, each at its own edge facing its own seat, as the compass on the
       real table has them. Seat 0 is nearest you and takes the bottom; the others go
       round to the right, which is the way play runs seen from above. */
    private func wind(_ p: Int, lit: Bool, shown: Bool) -> some View {
        /* Upright, all four of them, which is NOT what the compass on the real table
           does -- there each wind faces its own seat, because four people are sitting
           round it. This is a diagram, read by one person from one side, and a lesson
           whose question is which seat follows which cannot afford three of its four
           names to be upside down. */
        Text(["東", "南", "西", "北"][p])
            .font(.custom("Songti TC", fixedSize: side * 0.082))
            .foregroundStyle(lit ? Lacquer.gold : Lacquer.compass.opacity(1.4))
            .offset(x: [0, side * 0.295, 0, -side * 0.295][p],
                    y: [side * 0.295, 0, -side * 0.295, 0][p])
            .opacity(shown ? 1 : 0)
            .scaleEffect(shown ? 1 : 0.7)
    }

    /// A seat's row of tiles, drawn as one bar lying along its own edge.
    private func bar(_ p: Int, length: CGFloat, thick: CGFloat, out: CGFloat,
                     tint: Color, shown: Bool = true) -> some View {
        RoundedRectangle(cornerRadius: thick * 0.28, style: .continuous)
            .fill(tint)
            .frame(width: length, height: thick)
            .offset(y: out)
            .rotationEffect(.degrees(Double(p) * -90))
            .opacity(shown ? 1 : 0)
    }

    private var ivory: Color { Color(red: 240/255, green: 232/255, blue: 212/255) }

    /// A single tile, face down or up, as a small rounded rectangle.
    private func chip(_ w: CGFloat, up: Bool = true) -> some View {
        RoundedRectangle(cornerRadius: w * 0.22, style: .continuous)
            .fill(up ? ivory : Color(red: 122/255, green: 158/255, blue: 92/255))
            .frame(width: w, height: w * 1.31)
            .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
    }
}

// MARK: - sitting down

extension SchoolStage {
    /* Who sits where, and which way it goes round. East takes the near edge, because
       the near edge is the seat you are in everywhere else in the app, and the others
       follow to the right -- counterclockwise seen from above, which is how a table
       actually runs. */
    @ViewBuilder var seating: some View {
        let thick = side * 0.046
        let out = side * 0.385

        ForEach(0..<4, id: \.self) { p in
            bar(p, length: side * 0.42, thick: thick, out: out,
                tint: lit(p) ? Lacquer.gold.opacity(0.85) : ivory.opacity(0.5),
                shown: p == 0 || beat >= 1)
        }
        ForEach(0..<4, id: \.self) { p in
            wind(p, lit: lit(p), shown: p == 0 || beat >= 1)
        }
        .animation(.easeInOut(duration: 0.4), value: beat)
        .animation(.easeInOut(duration: 0.3), value: runner)

        /* The two dice, in the middle where they are thrown. They are only there for
           the roll itself and go once a seat has been settled on. */
        HStack(spacing: side * 0.03) {
            die(3); die(5)
        }
        .opacity(beat == 0 ? 1 : 0)
        .animation(.easeInOut(duration: 0.4), value: beat)

        /* The first tile, thrown into the middle by East. */
        chip(side * 0.075)
            .offset(y: beat >= 2 ? side * 0.10 : out)
            .opacity(beat == 2 || beat == 3 ? 1 : 0)
            .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.55), value: beat)

        /* The way round, drawn only while it is being said: a ring with its gap at the
           seat the turn is at, so the eye is carried round rather than told. */
        Circle()
            .trim(from: 0, to: 0.86)
            .stroke(Lacquer.gold.opacity(0.42),
                    style: StrokeStyle(lineWidth: side * 0.011, lineCap: .round))
            .frame(width: side * 0.44, height: side * 0.44)
            .rotationEffect(.degrees(Double(max(runner, 0)) * -90 + 104))
            .opacity(beat == 3 ? 1 : 0)
            .animation(.easeInOut(duration: 0.35), value: beat)
            .animation(.easeInOut(duration: 0.42), value: runner)
    }

    /// which seat is lit at this moment
    func lit(_ p: Int) -> Bool {
        switch kind {
        case .seating:
            if beat == 3 { return p == runner }
            if beat == 4 { return p == 0 }
            if beat <= 2 { return p == 0 }
            return false
        case .wall:
            if beat == 3 { return runner >= 0 && p == runner % 4 }
            return false
        case .turn:
            if beat == 4 { return p == 1 }
            if beat == 5 { return true }
            return p == 0 && beat <= 3
        }
    }

    /// A die, drawn with its pips, for the roll.
    func die(_ n: Int) -> some View {
        let d = side * 0.085
        let pip = d * 0.16
        /// the three columns and three rows a die's pips sit on
        let spots: [Int: [(CGFloat, CGFloat)]] = [
            3: [(-1, -1), (0, 0), (1, 1)],
            5: [(-1, -1), (1, -1), (0, 0), (-1, 1), (1, 1)]
        ]
        return RoundedRectangle(cornerRadius: d * 0.2, style: .continuous)
            .fill(Lacquer.cream)
            .frame(width: d, height: d)
            .overlay {
                ForEach(Array((spots[n] ?? []).enumerated()), id: \.offset) { _, s in
                    Circle()
                        .fill(Color(red: 170/255, green: 26/255, blue: 20/255))
                        .frame(width: pip, height: pip)
                        .offset(x: s.0 * d * 0.26, y: s.1 * d * 0.26)
                }
            }
            .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
    }
}

// MARK: - breaking the wall

extension SchoolStage {
    /* The square of four walls, the roll, the count round to the wall that is opened,
       and the break itself. The stacks are drawn as one bar a side rather than thirty-six
       little tiles: at three hundred points across, eighteen stacks a side is a tile
       every four points, which reads as a dotted line and not as a wall. The one place
       it is worth drawing them singly is the break, so that is where they are. */
    @ViewBuilder var wall: some View {
        let thick = side * 0.055
        /// apart while they are being built, pushed together from the second beat
        let out = beat >= 1 ? side * 0.345 : side * 0.425

        /* Each wall is as long as the square is wide, so the four of them close at the
           corners. Cut shorter they stood as four loose planks with daylight at every
           corner, which is the one thing a wall is not. */
        ForEach(0..<4, id: \.self) { p in
            bar(p, length: 2 * out + thick, thick: thick, out: out,
                tint: lit(p) ? Lacquer.gold.opacity(0.8) : ivory.opacity(0.62))
        }
        .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.6), value: beat)
        .animation(.easeInOut(duration: 0.22), value: runner)

        /* The winds last, so no wall is drawn over the name of the seat behind it. */
        ForEach(0..<4, id: \.self) { p in
            wind(p, lit: lit(p), shown: true)
        }
        .animation(.easeInOut(duration: 0.22), value: runner)

        /* The break: a gap cut in West's wall, seven stacks in from its right-hand end,
           with the live wall on one side of it and the dead wall on the other. */
        Group {
            Rectangle()
                .fill(Lacquer.felt)
                .frame(width: side * 0.022, height: thick * 1.5)
                .offset(x: side * 0.10, y: -out)
            Rectangle()
                .fill(Color(red: 170/255, green: 26/255, blue: 20/255).opacity(0.85))
                .frame(width: side * 0.20, height: thick)
                .offset(x: side * 0.21, y: -out)
                .opacity(beat >= 7 ? 1 : 0)
        }
        .opacity(beat >= 4 ? 1 : 0)
        .animation(.easeInOut(duration: 0.4), value: beat)

        HStack(spacing: side * 0.03) { die(3); die(5) }
            .opacity(beat == 2 || beat == 3 ? 1 : 0)
            .animation(.easeInOut(duration: 0.4), value: beat)

        /* The hands, dealt out from the break: each seat's tiles arrive inside its own
           wall, two at a time, and East ends with one more than the rest. */
        ForEach(0..<4, id: \.self) { p in
            let n = beat >= 6 ? (p == 0 ? 7 : 6) : 6
            HStack(spacing: side * 0.008) {
                ForEach(0..<n, id: \.self) { _ in chip(side * 0.040) }
            }
            .offset(y: out - thick * 2.1)
            .rotationEffect(.degrees(Double(p) * -90))
            .opacity(beat >= 5 ? 1 : 0)
            .scaleEffect(beat >= 5 ? 1 : 0.8)
        }
        .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.5), value: beat)

        Text("DEAD WALL")
            .eyebrow(size: 9, tracking: 0.16)
            .foregroundStyle(Lacquer.gold)
            .offset(y: -side * 0.20)
            .opacity(beat >= 7 ? 1 : 0)
            .animation(.easeInOut(duration: 0.4), value: beat)
    }
}

// MARK: - taking a turn

extension SchoolStage {
    /* Take one, put one down -- then who may take what has been put down. The first
       half is a tile moving twice; the second is which seats light up when a claim is
       named, because that is the whole of the rule. */
    @ViewBuilder var turn: some View {
        let thick = side * 0.046
        let out = side * 0.385

        ForEach(0..<4, id: \.self) { p in
            bar(p, length: side * 0.42, thick: thick, out: out,
                tint: lit(p) ? Lacquer.gold.opacity(0.85) : ivory.opacity(0.5))
            wind(p, lit: lit(p), shown: true)
        }
        .animation(.easeInOut(duration: 0.35), value: beat)

        /* The wall it is drawn from, along the far edge. */
        bar(2, length: side * 0.5, thick: side * 0.035, out: side * 0.30,
            tint: ivory.opacity(0.34))
            .opacity(beat == 1 ? 1 : 0.45)

        /* The tile taken: from the far wall down to your own edge. */
        chip(side * 0.075)
            .offset(y: beat >= 2 ? out - thick * 1.6 : -side * 0.30)
            .opacity(beat >= 1 ? 1 : 0)
            .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.6), value: beat)

        /* The tile put down: out of your hand and face up in the middle. */
        chip(side * 0.075)
            .offset(y: beat >= 3 ? 0 : out - thick * 1.6)
            .opacity(beat >= 3 && beat < 6 ? 1 : 0)
            .overlay {
                RoundedRectangle(cornerRadius: side * 0.075 * 0.22, style: .continuous)
                    .strokeBorder(Lacquer.gold, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
                    .frame(width: side * 0.075 + 6, height: side * 0.075 * 1.31 + 6)
                    .opacity(beat >= 4 ? 1 : 0)
            }
            .animation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.55), value: beat)

        /* What beats what, said once at the end rather than drawn. */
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
