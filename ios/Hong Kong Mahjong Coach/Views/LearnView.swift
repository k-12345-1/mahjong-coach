import SwiftUI

struct LearnState {
    /* Where the school was left, kept as the web app keeps it: one number, the lesson,
       and nothing about how it was answered. Until now this app kept nothing -- walking
       out of the school and back in started it again. */
    static let schoolKey = "mahjong-school"
    static var recalled: Int {
        let n = UserDefaults.standard.integer(forKey: schoolKey)
        return n > 0 && n < Lessons.all.count ? n : 0
    }

    var step = LearnState.recalled {
        didSet {
            UserDefaults.standard.set(step, forKey: LearnState.schoolKey)
            Account.noteSchool()
        }
    }
    /// a lesson reached before is landed on at its task, with the tour as the step behind it
    var toured = LearnState.recalled > 0
    var tapped: [Int] = []       // the order task, as far as it has got
    var picked: [Int] = []       // the pick task
    var chosen: Int?             // the choice task
    var bins: [Int: Int] = [:]   // the sort task: tile index -> which kind it went in
    var held: Int?               // the tile waiting for a bin
    var wrong = false
    var solved = false

    var lesson: Lesson { Lessons.all[min(step, Lessons.all.count - 1)] }
    var canGoBack: Bool { step > 0 || (step == 0 && toured) }
    /// every lesson read: the closing screen rather than a lesson
    var finished: Bool { step >= Lessons.all.count }

    /// after a sign-in has brought a further lesson down from elsewhere
    mutating func resume() {
        step = LearnState.recalled
        toured = step > 0
        clear()
    }

    mutating func clear() {
        tapped = []; picked = []; chosen = nil; bins = [:]; held = nil
        wrong = false; solved = false
    }
    mutating func on() {
        if step == 0 && !toured { toured = true; return }
        /* One past the last lesson is where the school finishes, rather than the forward
           arrow quietly doing nothing on the final screen. */
        guard step < Lessons.all.count else { return }
        step += 1
        clear()
    }
    /* Back to the first lesson and its tour, which is what the page's own reset does. */
    mutating func restart() {
        step = 0
        toured = false
        clear()
    }
    mutating func back() {
        if step == 0 { toured = false; clear(); return }
        step -= 1
        clear()
        if step == 0 { toured = true }
    }
}

/// A line of a lesson is either words or a row of tiles.
enum SayBlock: Identifiable {
    case prose(String)
    case tiles([String])
    var id: String {
        switch self {
        case .prose(let t): "p" + t
        case .tiles(let f): "t" + f.joined()
        }
    }
}

func sayBlocks(_ text: String) -> [SayBlock] {
    guard !text.isEmpty else { return [] }
    var out: [SayBlock] = []
    for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
        var rest = String(line)
        while let open = rest.range(of: "[["), let close = rest.range(of: "]]") {
            let before = String(rest[rest.startIndex..<open.lowerBound])
            if !before.trimmingCharacters(in: .whitespaces).isEmpty { out.append(.prose(before)) }
            let faces = rest[open.upperBound..<close.lowerBound]
                .split(separator: " ").map(String.init)
            out.append(.tiles(faces))
            rest = String(rest[close.upperBound...])
        }
        if !rest.trimmingCharacters(in: .whitespaces).isEmpty { out.append(.prose(rest)) }
    }
    return out
}

/* The school, set the way the page sets it on a phone: a 23px serif line, 13px serif
   prose under it, the question in 10.5px mono small caps, and the tiles at the size the
   lesson's own container query gives them. */
struct LearnView: View {
    @Binding var state: LearnState
    /// the way through to the table from the closing screen
    var onPlay: () -> Void = {}
    let width: CGFloat
    /// the glass, which the page's own sizes are written against (vw and vh)
    let screen: CGSize
    /* Counting the tiles in one at a time is the lesson speaking, not decoration, so
       under Reduce Motion they still arrive in order -- they simply arrive where they
       belong instead of travelling there. */
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var lesson: Lesson { state.lesson }
    /* How far an introduced suit has got: nothing, the line, the tiles being counted
       out, and then the question joining them. A lesson that is not an intro is
       straight to the last of those. */
    /* Nothing has been told yet. Set at the end instead, a lesson's tiles were drawn
       once at full strength and then taken away again to be counted back in. */
    @State private var told = 0
    /* Whether a lesson played out on the felt has finished its run. The question used
       to sit under a stage that was still playing, which invites an answer to a thing
       you have not been shown yet -- the seating lesson asks which seat follows yours
       and only names the seats on its second beat. */
    @State private var played = false
    /* What a row of tiles has to fit in. The lesson's frame is also what the scroll
       clips at, so a row let out past it to use the writing margin was not wider -- it
       was cut, at both ends, which took a tile off either side of every row in the
       school. The margin is not room; it is the edge. */
    private var measure: CGFloat { inner }

    /// --tile: min(clamp(28px, min(10vw,10vh), 92px), 12cqw, what a row of n leaves)
    private func fitTile(_ n: Int, gap: CGFloat, air: CGFloat = 0,
                         plate: Bool = true) -> CGFloat {
        /* The height term is what binds the long way round, where a lesson has four
           hundred points to put a title, two rows of tiles and two questions in. Cut
           from an eighth of the height to a tenth, the whole of chow, pung, kong,
           flowers, mahjong and the sort stands on the glass without being scrolled. */
        /* An eighth was too much and a tenth too little: the long way round the
           lesson fits well inside the glass at a tenth and the tiles read small. */
        let a = clampTo(28, min(0.115 * screen.width, 0.115 * screen.height), 92)
        let c = CGFloat(max(n, 1))
        /* A plate keeps five points at either end. A bare row keeps three, which is not
           margin but slack: solved to the width exactly, a row of fourteen came out the
           same width as the box holding it, and the rounding of a single tile was enough
           to drop the last one onto a second line. */
        let ends: CGFloat = plate ? 10 : 6
        return max(16, min(a, 0.12 * measure, (measure - ends - (c - 1) * gap - air) / c))
    }

    /* One size for every tile in the school, not one per lesson. Cut lesson by lesson,
       each page was as large as its own longest row allowed, so bamboo's nine stood half
       as big again as chow's thirteen and the school changed size under you as you walked
       through it. The figure is what fourteen across a phone leaves -- the longest row
       anywhere here, which is mahjong's hand and the one you are dealt at the end -- so
       every row in every lesson is the same size and every one of them is on one line.
       Sideways it is the height that binds instead, as before, and nothing moves.

       The row is solved to twenty points inside the box that holds it rather than to the
       box itself: a row that comes out exactly as wide as what it is given does not fit
       it, because the box hands a row a little less than it says it will, and the
       fourteenth tile went onto a second line every time.
       ponytail: the margin is measured off one run rather than read from the layout;
       a GeometryReader around the row would solve it exactly if this ever drifts. */
    private var schoolTile: CGFloat {
        /* Upright, the figure is what a suit of NINE leaves across the phone, not what
           fourteen leaves. Nine is the widest row that still reads at a proper size --
           a suit, and both rows of characters, dots and bamboo -- so those lessons are
           drawn as large as the glass allows and every other row matches them.
           A hand of thirteen or fourteen no longer fits one line at that size and wraps
           onto a second, nine and then the rest. That is the trade: a hand on two lines,
           for one size through the whole school and tiles you can see. */
        /* Solved against FIVE, the widest gap any row of nine is drawn at -- a lesson's
           own row stands them at three, a task's at five. Solved against three, a task's
           nine came to three hundred and eighty-six points in a line of three hundred
           and seventy-eight and the ninth tile dropped onto a line of its own. */
        if tall { return fillRow(9, gap: 5, measure: measure, cap: roomy) }
        /* Sideways it is the height that binds, as it always was, and the long rows
           still go on one line. */
        return min(fitTile(14, gap: 2, plate: false), (measure - 8 - 13 * 2) / 14)
    }

    /// Upright, where the glass is narrow and tall and a short row can have the width.
    private var tall: Bool { screen.height > screen.width }

    /* The largest a tile is allowed to be however few are in the row: a tenth or so of
       the glass, and never more than an eighth of the line. Without it a pair would be
       drawn half the width of the phone. */
    private var roomy: CGFloat {
        min(clampTo(28, min(0.115 * screen.width, 0.115 * screen.height), 92),
            0.12 * measure)
    }

    /* The lesson's column. It stood sixteen points inside a measure that is itself
       already eighteen inside the glass, so a row of tiles began thirty-four points
       from the edge and every tile paid for it -- fourteen of them share whatever is
       left. Eight keeps a clear margin and hands the row twenty-four points back. */
    private var inner: CGFloat { width - 8 }
    /// the long way round, where the bar in the corner stands over the lesson's head
    private var wide: Bool { screen.width > screen.height }

    /* There was a nudge here, to sit the lesson a little below the middle so it did
       not read as crowded under the corner bar. Sideways there is no room for it:
       the tallest lessons already come within a point of filling the glass, and the
       nudge was what sent chow, pung, kong, flowers and mahjong past the foot and
       made them scroll. A page that must be scrolled to be finished is worse than
       one sitting fourteen points high, so the nudge is gone. */

    /* Whether anything below the opening line is standing yet. An introduced lesson
       says its piece before it shows anything, and the stack is centred in the screen,
       so while the rest is folded away the line sits in the middle of the glass by
       itself -- then the count starts, the rest opens, and the line rises to its place
       as the tiles come in. A lesson that is not introduced has nothing to wait for. */
    private var open: Bool { !lesson.intro || told >= 2 }

    var body: some View {
        /* .learn-body is a flex box and .learn-inner sits in the middle of it: a lesson is
           centred in the screen, and only runs from the top when it is too tall to be. */
        GeometryReader { geo in
            ScrollView {
                /* The page centres a lesson -- title, tiles and prompt all on the middle
                   line -- rather than ranging it left. */
                VStack(alignment: .center, spacing: 0) {
                    /* A lesson of its own, not the last one re-dressed. Reused, the parts
                       that had already appeared kept their state and their pixels while
                       the new lesson gathered around them. */
                    if state.finished {
                        finishCard
                    } else if state.step == 0 && !state.toured {
                        /* The tour stands on exactly the width the lesson is given, and
                           no more. Measured to the glass instead, it ran wider than the
                           scroll it sits in, and the dragons and the flowers at either
                           end of the bottom row were clipped by the edge. */
                        TourView(line: lesson.title, groups: lesson.tour,
                                 width: measure, screen: screen) {
                            state.toured = true
                        }
                    } else {
                        lessonBody
                    }
                }
                /* Built anew for each lesson rather than the last one re-dressed: the
                   parts that had already appeared were keeping their state, and their
                   pixels, while the next lesson gathered around them. */
                .id(state.finished ? -1 : state.step)
                /* Nothing of the last lesson is left standing while the next one gathers:
                   the step changes, the screen is lacquer and nothing else, and the line
                   arrives on an empty stage. Held over, the old tiles and the old question
                   were still there underneath the new ones coming in. */
                .opacity(told >= 1 ? 1 : 0)
                .onChange(of: state.step) { told = 0 }
                .task(id: state.step) { await tell() }
                .frame(width: inner, alignment: .center)
                .padding(.horizontal, 4)
                /* The same air top and bottom. The top keeps the lesson clear of the bar
                   in the corner, and the stack centres what it is given -- so taking that
                   clearance off the top alone pushed every lesson half of it down the
                   glass, off the middle it was meant to sit on. */
                /* Sideways a lesson has four hundred points for a title, two rows of
                   tiles and two questions, so the air top and bottom is cut to what
                   keeps it off the corner bar -- otherwise chow, pung, kong, flowers
                   and mahjong each ran past the foot of the glass and had to be
                   scrolled to be finished. */
                /* Six sideways, not twelve: with the air at twelve the tallest lesson
                   came out a point over the glass and the whole page shifted under a
                   finger. Six leaves eleven points in hand. */
                /* A tap anywhere on an answered lesson goes on, as it does on the
                   page. Held here rather than on the task's own block, so the whole
                   lesson answers to it and not only the few points the tiles stand in.
                   The tiles are buttons and keep their own taps, so a finger aimed at
                   one never carries the lesson on under it. */
                .contentShape(Rectangle())
                .onTapGesture { if state.solved { state.on() } }
                .padding(.vertical, corner(width) + (screen.width > screen.height ? 6 : 30))
                /* Sideways the bar in the corner stands over the head of the lesson,
                   and a page centred between the two edges reads as sitting high
                   beneath it. Padding the top of a block its frame centres moves it
                   down by half, so this is a nudge of fourteen, the long way round
                   only -- upright the bar is far enough off not to crowd it. */
                /* Taken out of the height rather than added to it. Laid on top of a
                   block already as tall as the glass, the nudge made the lesson that
                   much too tall, and chow, pung, kong, flowers and mahjong each had to
                   be scrolled by exactly the nudge to be seen whole. Centred in a box
                   that much shorter and then set down by it, the lesson sits its ten
                   points below the middle and the page still comes to rest. */
                .padding(.top, wide ? 2 * MG.sideDrop : 0)
                .frame(minHeight: geo.size.height - (wide ? 2 * MG.sideDrop : 0),
                       alignment: .center)
            }
            .scrollBounceBehavior(.basedOnSize)
            /// no rail down the edge of a lesson; the page has none
            .scrollIndicators(.hidden)
        }
    }

    @ViewBuilder private var lessonBody: some View {
        /* The opening lesson's line belongs to the tour, which has already shown it; the
           page gives that lesson no title of its own, so neither does this. */
        if lesson.tour.isEmpty {
            Text(lesson.title)
                .webType(MG.display(29), lineHeight: 30.5, over: MG.uiDisplay(29))
                .tracking(-0.69)
                .foregroundStyle(Lacquer.cream)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 8.05)
                .rises(0)
        }

        /* .learn-say.steps: four separate statements read down a column, each on its own
           line with a hairline above it -- ranged left, because that is a list, not
           prose. The page sets no numbers against them. */
        /* A lesson need not open with a line. Left to run on an empty one this drew
           a block with nothing in it and kept the air under it all the same. */
        if lesson.say.isEmpty {
            EmptyView()
        } else if lesson.steps {
            VStack(alignment: .leading, spacing: 0) {
                let lines = lesson.say.split(separator: "\n", omittingEmptySubsequences: false)
                ForEach(Array(lines.enumerated()), id: \.offset) { i, words in
                    if i > 0 { Rectangle().fill(Lacquer.rule).frame(height: 1) }
                    Text(String(words))
                        .webType(MG.display(21), lineHeight: 31.5, over: MG.uiDisplay(21))
                        .foregroundStyle(Lacquer.say)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, i == 0 ? 0 : 9.6)
                        .padding(.bottom, i == lines.count - 1 ? 0 : 9.6)
                }
            }
            .padding(.bottom, 22.4)
            .rises(1)
        } else {
            ForEach(Array(sayBlocks(lesson.say).enumerated()), id: \.offset) { i, block in
                switch block {
                case .prose(let words):
                    Text(words)
                        .webType(MG.display(21), lineHeight: 31.5, over: MG.uiDisplay(21))
                        .foregroundStyle(Lacquer.say)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 10)
                case .tiles(let faces):
                    /* One size, and only the one: a tile shown in the words is drawn at
                       the size of the tiles the lesson asks you to handle. */
                    tileRow(faces, width: schoolTile, plate: true, counted: lesson.intro)
                        /* Out to the lesson's full width: the stack keeps the writing
                           margin for its words, and a row of tiles takes it back. */
                        .padding(.bottom, 10)
                        .folded(open)
                }
            }
            .padding(.bottom, 8)
            .rises(1)
        }

        /* A lesson played out on the felt rather than read: the beats carry what the
           paragraphs used to, and the question underneath is unchanged. */
        if let stage = lesson.stage {
            SchoolStage(kind: stage, width: inner, wide: screen.width > screen.height,
                        height: screen.height, played: $played)
                .padding(.bottom, screen.width > screen.height ? 10 : 18)
                .rises(1)
                .id(state.step)
        }

        /* .learn-named: the tiles the lesson is about, each with its name under it --
           a wind tile does not say which seat it is unless you can read the character. */
        if !lesson.row.isEmpty {
            /* Closed up from the page's eight: the daylight between tiles is room the
               tiles themselves can have, and on a phone they want it. */
            FlowRow(spacing: max(4, 0.007 * screen.width)) {
                ForEach(Array(lesson.row.enumerated()), id: \.offset) { i, face in
                    /* A tile's name arrives with the tile, not before it: 170ms apart
                       when the suit is being introduced, 220ms otherwise. */
                    let out = told >= 2
                    VStack(spacing: schoolTile * 0.2) {
                        TileView(tile: Tiles.faces.firstIndex(of: face),
                                 width: schoolTile, shadow: 5)
                        Text(Tiles.label(face)).eyebrow(size: 12, tracking: 0.14)
                            .foregroundStyle(Lacquer.gold)
                    }
                    .opacity(out ? 1 : 0)
                    .offset(x: out || reduceMotion ? 0 : -12)
                    /// likewise: the naming runs on the way in only
                    .animation(out ? .timingCurve(0.2, 0.75, 0.2, 1, duration: 0.34)
                        .delay(Double(i) * (lesson.intro ? 0.17 : 0.22)) : nil, value: told)
                }
            }
            .padding(.top, 11)
            .padding(.bottom, 21)
            .rises(2)
            .folded(open)
        }

        /* .learn-cards: the rungs, each named above and explained below. Sideways they
           stand in a row as the page sets them. Upright a phone has not the width for
           three of them: the notes came down to three or four words a line and ran to
           eight lines deep, so one faan, three faan and seven faan go one under the
           next, which is the order they are read in anyway. */
        if !lesson.cards.isEmpty {
            let stacked = screen.height > screen.width
            AnyLayout(stacked ? AnyLayout(VStackLayout(alignment: .center, spacing: 20))
                              : AnyLayout(HStackLayout(alignment: .top,
                                                       spacing: max(16, 0.034 * inner)))) {
                ForEach(Array(lesson.cards.enumerated()), id: \.offset) { _, card in
                    VStack(alignment: .center, spacing: 7) {
                        Text(card.cap).eyebrow(size: 12, tracking: 0.14)
                            .foregroundStyle(Lacquer.gold)
                        tileRow(card.tiles, width: schoolTile, plate: false)
                        if !card.note.isEmpty {
                            Text(card.note)
                                .webType(MG.display(15), lineHeight: 21, over: MG.uiDisplay(15))
                                .foregroundStyle(Lacquer.ask)
                                .multilineTextAlignment(.center)
                                /* Stacked, a note has the whole measure to run along and
                                   reads in two lines instead of eight. */
                                .frame(maxWidth: stacked ? inner : 196)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            .padding(.bottom, 14)
            .rises(2)
            .folded(open)
        }

        if let task = lesson.task {
            TaskView(task: task, state: $state, tile: schoolTile, width: inner,
                     wide: screen.width > screen.height)
                .rises(3)
                /* the last tile has landed, or the felt has finished playing, so the
                   question joins it */
                .opacity(lesson.intro && told < 3 ? 0 : (lesson.stage != nil && !played ? 0 : 1))
                .animation(.easeOut(duration: 0.3), value: told)
                .animation(.easeOut(duration: 0.4), value: played)
                /* Tapping the felt plays it again; the question does not go away again
                   once it has been shown. It comes back only on the next lesson. */
                .onChange(of: state.step) { played = false }
                .folded(open)
        }

        /* No button to go on. There is no Check -- the answer is read the moment enough
           tiles have been tapped -- and an answered lesson says so and says to tap, with
           the arrow in the white bar there for anyone who looks for one. */
    }

    /* The end of the school, as the page has it: the hand you can now read -- three runs,
       a pung and a pair, which is what a mahjong is -- and the two ways on from here.
       Reached by the forward arrow off the last lesson, so the arrow always does something. */
    @ViewBuilder private var finishCard: some View {
        Text("You\u{2019}re ready to play!")
            .webType(MG.display(31), lineHeight: 32.6, over: MG.uiDisplay(31))
            .tracking(-0.84)
            .foregroundStyle(Lacquer.cream)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 15)
            .rises(0)

        tileRow(["characters-1", "characters-2", "characters-3",
                 "dots-4", "dots-5", "dots-6",
                 "bamboo-7", "bamboo-8", "bamboo-9",
                 "red-dragon", "red-dragon", "red-dragon",
                 "green-dragon", "green-dragon"], width: schoolTile, plate: false)
            .padding(.bottom, 21)
            .rises(1)

        HStack(spacing: 10) {
            Button { onPlay() } label: {
                Text("TAKE A SEAT").eyebrow(size: 12, tracking: 0.14)
                    .foregroundStyle(Lacquer.lacquer)
                    .padding(.horizontal, 17)
                    .padding(.vertical, 10)
                    .background(Lacquer.cream, in: Capsule())
            }
            Button { state.restart() } label: {
                Text("START AGAIN").eyebrow(size: 12, tracking: 0.14)
                    .foregroundStyle(Lacquer.cream)
                    .padding(.horizontal, 17)
                    .padding(.vertical, 10)
                    .overlay(Capsule().strokeBorder(Lacquer.cream.opacity(0.42), lineWidth: 1))
            }
        }
        .rises(2)
    }

    /* The page's own clock for an introduced suit: the line at 60ms, the tiles counted
       out from 900ms, and the question once the last of them has landed. */
    private func tell() async {
        guard lesson.intro else { told = 3; return }
        told = 0
        try? await Task.sleep(for: .milliseconds(60))
        guard !Task.isCancelled else { return }
        told = 1
        try? await Task.sleep(for: .milliseconds(840))
        guard !Task.isCancelled else { return }
        told = 2
        let tiles = sayBlocks(lesson.say).reduce(0) { n, b in
            if case .tiles(let f) = b { return n + f.count } else { return n }
        }
        let step = tiles > 9 ? 110 : 170
        try? await Task.sleep(for: .milliseconds(max(0, tiles - 1) * step + 740))
        guard !Task.isCancelled else { return }
        told = 3
    }

    /* .learn-tiles: a faint plate behind a run of tiles, 7px corners and 3px between. */
    private func tileRow(_ faces: [String], width tw: CGFloat,
                         plate: Bool, counted: Bool = false) -> some View {
        /* A suit is counted out so you watch it climb from 1 to 9 rather than meeting
           all nine at once. A whole hand is counted out quicker than a suit. */
        let step = faces.count > 9 ? 0.110 : 0.170
        let gap: CGFloat = faces.count > 9 ? 2 : (plate ? 3 : max(2, 0.004 * inner))
        /* Every row in the school is one size, handed down from above -- three example
           tiles are the size of the hand under them, and the hand is the size of the
           suit two lessons back. A row longer than the line wraps rather than shrink. */
        /* Three points between tiles is the page's own figure and it is right for a
           short reference row. A hand of fourteen is a different thing: thirteen gaps
           of three is thirty-nine points off the line, which is nearly two tiles'
           worth, and the size is solved against the gap -- so a long row is drawn at
           two and the fourteenth stays on the line with the rest. */
        return FlowRow(spacing: gap) {
            ForEach(Array(faces.enumerated()), id: \.offset) { i, face in
                /* .learn-tiles img: every tile deals in. A counted run is told its place
                   in the row as well, so it climbs from one end to the other. */
                let out = told >= 2
                TileView(tile: Tiles.faces.firstIndex(of: face), width: tw, shadow: 2)
                    .opacity(out ? 1 : 0)
                    /* In from the left and straight onto its place. Dropped in and
                       lifted again, a row read as sinking before it arrived. */
                    .offset(x: out || reduceMotion ? 0 : -12)
                    /* Counted in, cleared at once. The same delays ran whichever way
                       the row was going, so stepping to the next lesson emptied the
                       old one tile by tile from the left before the new one began. */
                    .animation(out ? .timingCurve(0.2, 0.75, 0.2, 1, duration: 0.34)
                        .delay(counted ? Double(i) * step : Double(i) * 0.035) : nil,
                        value: told)
            }
        }
        /* No plate behind the run. It was there to group a reference row, but with the
           tiles counted out it read as an outline of where they were going. */
        .padding(.vertical, plate ? 4 : 0)
    }
}

/* learn-rise: a lesson arrives rather than snapping on -- each part of it a shade
   behind the one before, and the whole screen is there inside a quarter of a second.
   The page's own delays: 0, .025, .05, .07, .09. */
private extension View {
    func rises(_ i: Int) -> some View { modifier(Rise(index: i)) }
}

/* @keyframes learn-deal: a tile does not appear, it is put down -- up from six points
   and a shade small, over a quarter of a second. The page runs it on every tile it
   draws, the ones dropped into a bin included, which take a little longer. */
struct Deal: ViewModifier {
    var seconds: Double = 0.24
    var delay: Double = 0
    @State private var down = false

    func body(content: Content) -> some View {
        content
            .opacity(down ? 1 : 0)
            .offset(x: down ? 0 : -12)
            .onAppear {
                withAnimation(.timingCurve(0.2, 0.75, 0.2, 1, duration: seconds)
                    .delay(delay)) { down = true }
            }
    }
}

private struct Rise: ViewModifier {
    let index: Int
    @State private var up = false
    private static let delays: [Double] = [0, 0.025, 0.05, 0.07, 0.09]

    func body(content: Content) -> some View {
        content
            /* A plain fade, in place. Carried up from eight points below, every part of
               the lesson appeared to sink as it arrived. */
            .opacity(up ? 1 : 0)
            .onAppear {
                withAnimation(.timingCurve(0.2, 0.75, 0.2, 1, duration: 0.22)
                    .delay(Self.delays[min(index, Self.delays.count - 1)])) { up = true }
            }
    }
}

/// The largest tile a row of n fills `measure` with at that gap, never above `cap`.
/// Eight points are held back: a row solved to exactly what it is given does not fit
/// it, because the box hands a row a little less than it says it will.
func fillRow(_ n: Int, gap: CGFloat, measure: CGFloat, cap: CGFloat) -> CGFloat {
    let c = CGFloat(max(n, 1))
    return max(16, min(cap, (measure - 8 - (c - 1) * gap) / c))
}

func clampTo(_ lo: CGFloat, _ v: CGFloat, _ hi: CGFloat) -> CGFloat { min(max(lo, v), hi) }

/* The tour, as the page runs it. Each kind walks on in the middle of the screen at the
   size it is taught at, is held there to be looked at, and only then steps out to its
   own place -- so the middle, which is the one place a tile is ever arriving, is never
   occupied when the next one lands. When the last has parked, nothing more is coming:
   the six open out, come up to full size, and the middle carries the one thing left. */
struct TourView: View {
    let line: String
    let groups: [LessonCard]
    let width: CGFloat
    let screen: CGSize
    var done: () -> Void

    /// how far the clock has run: which kinds have arrived, which have parked
    @State private var arrived = 0
    @State private var parked = 0
    @State private var lit = false
    @State private var said = false
    @State private var settled = false

    /* .stage-tiles img: clamp(38px, min(6.8vw, 8.4vh), 76px) */
    private var tile: CGFloat {
        clampTo(38, min(0.068 * screen.width, 0.084 * screen.height), 76)
    }
    private var stageHeight: CGFloat { clampTo(230, 0.56 * screen.height, 460) }
    private var dy: CGFloat {
        settled ? clampTo(74, 0.17 * screen.height, 150)
                : clampTo(72, 0.145 * screen.height, 124)
    }

    /// how wide a kind stands: its tiles and the four points between them
    private func span(_ i: Int) -> CGFloat {
        let n = CGFloat(groups[i].tiles.count)
        return n * tile + (n - 1) * 4
    }

    /* fitStage: once everything has landed the distance out is measured rather than
       assumed. The winds and the flowers are four tiles where a suit is three and those
       two stand side by side, so one gap came out wider than the other; each neighbour
       is placed off the middle one's own edge instead, which makes every gap the same. */
    /// the air between one kind and the next once they have parked
    private var air: CGFloat { 22 }

    /// the three kinds of a row, in the order they stand: left, middle, right
    private func line(_ i: Int) -> [Int] { i < 3 ? [0, 2, 1] : [3, 5, 4] }

    private var park: CGFloat {
        guard settled, groups.count == 6 else { return 0.56 }
        let fits = [0, 3].map { i -> CGFloat in
            (width - 2 * air) / line(i).reduce(0) { $0 + span($1) }
        }
        return min(0.95, fits.min() ?? 0.95)
    }

    /* Where a kind comes to rest, measured so that the row it is in stands in the
       middle of the stage. Each kind used to be placed off the middle one's edge by
       its own width -- which is even while the three kinds are the same size, and the
       bottom row is not: the winds and the flowers are four tiles where a suit is
       three, so that row reached further to the right than to the left and the whole
       set sat off centre. The row is laid out from its own left edge instead, and that
       edge is put where the row's full width leaves the same air at either end. */
    private func dx(_ i: Int) -> CGFloat {
        guard groups.count == 6 else { return 0 }
        guard settled else {
            let mid = i < 3 ? 2 : 5
            if i == mid { return 0 }
            return (i == 0 || i == 3 ? -1 : 1) * 0.31 * width
        }
        let row = line(i)
        let full = row.reduce(0) { $0 + park * span($1) } + 2 * air
        var x = -full / 2
        for j in row {
            if j == i { return (x + park * span(j) / 2).rounded() }
            x += park * span(j) + air
        }
        return 0
    }

    var body: some View {
        ZStack {
            Text(line)
                .webType(MG.display(29), lineHeight: 31.9, over: MG.uiDisplay(29))
                .tracking(-0.69)
                .foregroundStyle(Lacquer.cream)
                .multilineTextAlignment(.center)
                .frame(width: width * 0.96)
                .opacity(lit && !said ? 1 : 0)
                /* read in the middle, then out of the way of what it was talking about */
                .offset(y: said ? -0.18 * screen.height : 0)
                .animation(.timingCurve(0.22, 0.7, 0.18, 1, duration: 0.95), value: said)
                .animation(.easeInOut(duration: 0.8), value: lit)

            Text("Tap to continue.")
                .webType(MG.display(29), lineHeight: 31.9, over: MG.uiDisplay(29))
                .tracking(-0.69)
                .foregroundStyle(Lacquer.warm)
                .opacity(settled ? 1 : 0)
                .animation(.easeInOut(duration: 0.7).delay(0.5), value: settled)

            ForEach(Array(groups.enumerated()), id: \.offset) { i, group in
                let here = i < arrived, out = i < parked
                VStack(spacing: 0) {
                    HStack(spacing: 4) {
                        ForEach(Array(group.tiles.enumerated()), id: \.offset) { _, face in
                            TileView(tile: Tiles.faces.firstIndex(of: face),
                                     width: tile, shadow: 7)
                        }
                    }
                    Text(group.cap).eyebrow(size: 12, tracking: 0.14)
                        .foregroundStyle(Lacquer.gold)
                        .padding(.top, tile * 0.22)
                }
                .scaleEffect(out ? park : (here ? 1 : 0.8))
                .opacity(here ? (out && !settled ? 0.74 : 1) : 0)
                .offset(x: out ? dx(i) : 0,
                        y: (out ? (i < 3 ? -dy : dy) : 0) + (settled ? 0 : stageHeight * 0.06))
                .animation(.timingCurve(0.22, 0.7, 0.18, 1, duration: 1.05), value: arrived)
                .animation(.timingCurve(0.22, 0.7, 0.18, 1, duration: 1.05), value: parked)
                .animation(.timingCurve(0.22, 0.7, 0.18, 1, duration: 1.05), value: settled)
            }
        }
        .frame(width: width, height: stageHeight)
        .task { await run() }
        .contentShape(Rectangle())
        .onTapGesture { if settled { done() } }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(line)
        .accessibilityHint(settled ? "Tap to continue." : "")
    }

    /* The page's own clock, to the millisecond. A kind steps aside, and only when it is
       clear does the next one land: the move itself takes 1.05s, so 900ms between the
       two leaves it all but arrived. The line has the screen to itself until 2.7s, so
       the tiles are never coming in over the top of it. */
    private func run() async {
        func at(_ ms: Int, _ go: @MainActor () -> Void) async {
            try? await Task.sleep(for: .milliseconds(ms))
            guard !Task.isCancelled else { return }
            await MainActor.run(body: go)
        }
        await at(60) { lit = true }
        await at(1840) { said = true }
        for i in 0..<groups.count {
            await at(i == 0 ? 800 : 900) { arrived = i + 1 }
            await at(1400) { parked = i + 1 }
        }
        await at(600) { settled = true }
    }
}

struct TaskView: View {
    let task: LessonTask
    @Binding var state: LearnState
    let tile: CGFloat
    let width: CGFloat
    /// the long way round, where a lesson fills the glass and has nothing to spare
    let wide: Bool

    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            if !state.solved {
                Text(task.prompt)
                .font(MG.mono(15.5))
                .tracking(1.125)
                .textCase(.uppercase)
                .foregroundStyle(Lacquer.ask)
                /* Upright the question takes two lines, and the stack centres the block
                   while the lines inside it ranged left -- so a short second line hung
                   off to one side under a centred title and a centred row of tiles. */
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 13)
            }

            switch task {
            case .order(_, let row, let answer, let note):
                tiles(row) { i in
                    guard !state.solved else { return }
                    if answer[state.tapped.count] == i {
                        state.tapped.append(i)
                        state.wrong = false
                        Sound.clack(0.6)
                        if state.tapped.count == answer.count { state.solved = true }
                    } else {
                        state.wrong = true
                        state.tapped = []
                    }
                } lit: { state.tapped.contains($0) }
                feedback(ok: note, bad: "Not that one. Start again from the 1.")

            case .choice(_, let options, let answer, let note, let wrong):
                choices(options) { i in
                    state.chosen = i
                    state.solved = i == answer
                    state.wrong = i != answer
                }
                feedback(ok: note, bad: wrong)

            case .pick(let need, let rule, _, let row, let note, let wrong):
                tiles(row) { i in
                    guard !state.solved else { return }
                    if let at = state.picked.firstIndex(of: i) { state.picked.remove(at: at) }
                    else { state.picked.append(i) }
                    state.wrong = false
                    if state.picked.count == need {
                        let faces = state.picked.map { row[$0] }
                        if rule.accepts(faces) { state.solved = true; Sound.meld() }
                        else { state.wrong = true; state.picked = [] }
                    }
                } lit: { state.picked.contains($0) }
                feedback(ok: note, bad: wrong)

            case .sort(_, let row, let bins, let note, let wrong):
                sortTask(row: row, bins: bins, note: note, wrong: wrong)
            }
        }
        .frame(width: width, alignment: .center)
    }

    private func tiles(_ row: [String], tap: @escaping (Int) -> Void,
                      lit: @escaping (Int) -> Bool) -> some View {
        /* Centred, and wrapping when it must. An adaptive grid fills the width with
           columns and then fills those from the left, which left a short run of tiles
           against the left edge with the rest of the screen empty beside it. */
        /* The gap a long row is drawn with has to be the gap its tile size was
           solved for, or the row does not fit the line it was measured against. */
        let gap: CGFloat = row.count > 9 ? max(2, 0.004 * width) : 5
        return FlowRow(spacing: gap) {
            ForEach(Array(row.enumerated()), id: \.offset) { i, face in
                Button { tap(i) } label: {
                    TileView(tile: Tiles.faces.firstIndex(of: face), width: tile,
                             lifted: lit(i), ring: lit(i) ? .solid : .none, shadow: 3)
                }
                .buttonStyle(.plain)
                .modifier(Deal(delay: Double(i) * 0.035))
            }
        }
        .padding(.bottom, 10)
    }

    /* .learn-choice: a 12px pill in the serif, hairline in rgba(255,199,168,.3). */
    private func choices(_ options: [String], tap: @escaping (Int) -> Void) -> some View {
        FlowRow(spacing: 7) {
            ForEach(Array(options.enumerated()), id: \.offset) { i, option in
                Button { tap(i) } label: {
                    Text(option)
                        .webType(MG.display(21), lineHeight: 27.3, over: MG.uiDisplay(21))
                        .padding(.vertical, 9)
                        .padding(.horizontal, 15)
                        .background(state.chosen == i && state.solved
                                    ? Lacquer.gold.opacity(0.12) : .clear,
                                    in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(state.chosen == i && state.solved
                                              ? Lacquer.gold : Lacquer.choiceLine)
                        }
                        .foregroundStyle(state.chosen == i && state.solved ? .white : Lacquer.choice)
                }
            }
        }
        .padding(.bottom, 12)
    }

    @ViewBuilder private func sortTask(row: [String], bins: [String],
                                       note: String, wrong: String) -> some View {
        let left = row.indices.filter { state.bins[$0] == nil }
        /* Centred, and wrapping when it must. An adaptive grid fills the width with
           columns and then fills those from the left, which left a short run of tiles
           against the left edge with the rest of the screen empty beside it. The tray
           stands them close, as the page does, so all thirteen read along one line. */
        FlowRow(spacing: max(2, 0.004 * width)) {
            ForEach(left, id: \.self) { i in
                Button { state.held = state.held == i ? nil : i } label: {
                    TileView(tile: Tiles.faces.firstIndex(of: row[i]), width: tile,
                             lifted: state.held == i, ring: state.held == i ? .solid : .none,
                             shadow: 3)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 12)

        /* Six kinds, three across and two down, each an open box with what has gone into
           it and its name underneath -- the way the page sets them out. A grid that filled
           the width put five on one line and left the sixth on its own, and a count stood
           where the page shows the tiles themselves. */
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                  spacing: 10) {
            ForEach(Array(bins.enumerated()), id: \.offset) { b, bin in
                Button {
                    guard let held = state.held else { return }
                    if Lessons.kindOf(row[held]) == b {
                        state.bins[held] = b
                        state.held = nil
                        state.wrong = false
                        Sound.clack(0.5)
                        if state.bins.count == row.count { state.solved = true }
                    } else {
                        state.wrong = true
                    }
                } label: {
                    VStack(spacing: 5) {
                        HStack(spacing: 3) {
                            ForEach(row.indices.filter { state.bins[$0] == b }, id: \.self) { i in
                                TileView(tile: Tiles.faces.firstIndex(of: row[i]),
                                         width: tile * 0.66, shadow: 2)
                                    .modifier(Deal(seconds: 0.32))
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: tile * 1.4)
                        .padding(5)
                        .overlay {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(state.held != nil ? Lacquer.gold.opacity(0.6)
                                                                : Lacquer.choiceLine,
                                              style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        }
                        Text(bin).eyebrow(size: 12, tracking: 0.14)
                    }
                    .foregroundStyle(Lacquer.choice)
                }
            }
        }
        .padding(.bottom, 12)
        feedback(ok: note, bad: wrong)
    }

    /* What a right answer gets. Five of the tasks said so in their own note and the
       rest said nothing at all -- the learner got an explanation with no word that
       they had got it, and nothing to say the school goes on. The word is the view's
       now, so every task gives it, and the notes keep only what they teach.
       The question above is spent once it is answered, so it steps aside and the
       answer takes its place: the lesson stays the height it was, which sideways is
       the whole of what there is. */
    @ViewBuilder private func feedback(ok _: String, bad: String) -> some View {
        if state.solved {
            VStack(spacing: wide ? 7 : 10) {
                /* Sideways the two small lines go on one, because the glass has room
                   for the lesson and nothing over. */
                Text(wide ? "Correct · Tap to continue" : "Correct")
                    .eyebrow(size: 13, tracking: 0.16)
                    .foregroundStyle(Lacquer.gold)
                    .multilineTextAlignment(.center)
                /* The reason a right answer was right is not drawn. It restated the
                   answer more often than it taught anything -- "two green dragons is a
                   pair", under two green dragons the learner has just picked out -- and
                   the word and the way on are what the moment is for.
                   ponytail: the notes are still in Lessons.swift, unread, so any one
                   worth keeping can be put back without writing it again. */
                if !wide {
                    Text("Tap to continue").eyebrow(size: 12, tracking: 0.14)
                        .foregroundStyle(Lacquer.ask)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityHint("Tap to continue.")
        } else if state.wrong && !bad.isEmpty {
            Text(bad)
                .webType(MG.display(21), lineHeight: 30.2, over: MG.uiDisplay(21))
                .foregroundStyle(Lacquer.warm)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// A row that wraps, the way `flex-wrap` does -- for choices of different lengths.
struct FlowRow: Layout {
    var spacing: CGFloat = 7

    /* Against the room there is, not against nothing: a child that wraps its own words
       reports one long line when asked for its ideal size, and the run then laid the
       next one over the top of it. */
    private func measure(_ view: LayoutSubview, width: CGFloat) -> CGSize {
        view.sizeThatFits(ProposedViewSize(width: width.isFinite ? width : nil, height: nil))
    }

    /* Where the run breaks, worked out once so that measuring it and placing it cannot
       disagree -- each line's subviews, how wide that line came out, and how tall. */
    private func lines(_ subviews: Subviews, width: CGFloat)
    -> [(range: Range<Int>, width: CGFloat, height: CGFloat)] {
        var out: [(range: Range<Int>, width: CGFloat, height: CGFloat)] = []
        var start = 0, x: CGFloat = 0, tall: CGFloat = 0
        for (i, view) in subviews.enumerated() {
            let size = measure(view, width: width)
            /* A point of grace. A run that fits on one line is handed back its own
               width, and the next pass then asks whether it fits in exactly that --
               where a hair of rounding either way threw the last tile onto a line
               of its own. */
            if x > 0 && x + size.width > width + 1 {
                out.append((range: start..<i, width: x - spacing, height: tall))
                start = i; x = 0; tall = 0
            }
            x += size.width + spacing
            tall = max(tall, size.height)
        }
        if start < subviews.count {
            out.append((range: start..<subviews.count, width: x - spacing, height: tall))
        }
        return out
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = lines(subviews, width: proposal.width ?? .infinity)
        let widest = rows.map(\.width).max() ?? 0
        let tall = rows.reduce(0) { $0 + $1.height } + spacing * CGFloat(max(0, rows.count - 1))
        /* inline-flex: a run that fits on one line is only as wide as it is, which lets
           whatever holds it put it in the middle */
        return CGSize(width: rows.count == 1 ? widest : (proposal.width ?? widest), height: tall)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize,
                       subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for line in lines(subviews, width: bounds.width) {
            /* the line stands in the middle of the width it was given, not against its
               left edge -- a last line of two tiles under a full one is centred too */
            var x = bounds.minX + (bounds.width - line.width) / 2
            for i in line.range {
                let size = measure(subviews[i], width: bounds.width)
                subviews[i].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += line.height + spacing
        }
    }
}


private extension View {
    /// held at no height at all, and let out again on the same curve the tiles use
    func folded(_ open: Bool) -> some View {
        frame(height: open ? nil : 0, alignment: .top)
            .clipped()
            /* Out at once, in on the curve. Folding away over four-tenths of a second
               held the last lesson's tiles on screen, shrinking, while the next one's
               line was already written over them. */
            .animation(open ? .timingCurve(0.2, 0.75, 0.2, 1, duration: 0.42) : nil,
                       value: open)
    }
}
