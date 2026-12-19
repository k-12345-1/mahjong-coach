import SwiftUI

struct TableView: View {
    @Environment(Table.self) private var table
    @Binding var settingsOpen: Bool
    /// how far the glass goes on below this view: the home indicator's own strip
    var floor: CGFloat = 0
    /* The felt gets what the words under it do not need, so the budget is measured
       against the reader's own type size rather than against the figures the page
       happens to use. Turn Larger Text up and the table gives ground to the advice. */
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var reviewOpen = false
    /// how far the end-of-hand curtain has got: -1 the call, 0 up a seat, nil not up
    @State private var curtain: Int? = nil
    /// which of that seat's faan is being pointed at
    @State private var curtainWhy = 0
    /* Which seat's line has been turned face up. The tiles come into the middle green
       side up and are turned over once they are lying in a row, so the hand is seen to
       be revealed rather than arriving already open. */
    @State private var opened: Int? = nil
    /// whose line is drawn away from its seat, and whether it has arrived in the middle
    @State private var showing: Int? = nil
    @State private var drawn = false
    /* Where the felt is sitting on the glass. The curtain is hung over the whole window
       rather than over the board, so it cannot see the board's square from where it is
       and has to be told, or a hand cannot be lifted off the place it was lying. */
    @State private var felt: CGRect = .zero

    /// whether the tiles are being mixed between one hand and the next
    @State private var washing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// the seat whose hand the curtain is reading just now
    private var lit: Int? {
        guard let curtain, curtain >= 0, curtain < table.finalScores.count else { return nil }
        return table.finalScores[curtain].seat
    }
    /* The hand being read comes up into the middle of the felt, square and large
       enough to read, and goes back to its seat when the reading moves on. The hand
       on show is the one in the middle: that is the whole of what the curtain says. */
    private var middling: Int? { lit }
    /// where in that hand the faan being said was earned, so the tiles can be ringed
    private var ringed: [Int] {
        guard let curtain, curtain >= 0, curtain < table.finalScores.count else { return [] }
        let wins = table.finalScores[curtain].wins
        guard curtainWhy < wins.count else { return [] }
        return wins[curtainWhy].at
    }

    /* The review is a page of its own, as it is a tab of its own on the site: the
       table stays as it was, standing behind it, and the review has the whole screen
       to be read in. */
    @ViewBuilder
    private func column<Content: View>(w: CGFloat, h: CGFloat, alignment: Alignment,
                                       @ViewBuilder _ content: () -> Content) -> some View {
        content().frame(width: w, height: h, alignment: alignment)
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            if w > h {
                /* Landscape: the felt is square, so stacking the board over its coach line and
                   buttons -- the portrait flow -- leaves the board boxed into the short height
                   and the wide sides empty. Here the board fills the height on the left and the
                   line and buttons stand in a column beside it, so the width is the game's. */
                /* The page reads down: the felt, then the coach's line, then the status
                   under it. Beside the felt the advice had a column a few words wide and
                   the two sat apart; underneath, it reads at a proper measure. What the
                   felt gives up in height it takes back from its own margin. */
                let measure = w - 32
                /* The felt, a line of advice, and one row under it -- the lot standing in
                   the middle with room at either end. Run from the top edge the board's
                   own far wall went off the screen and the status line fell past the
                   bottom of it. The board is placed off the one-line case so it does not
                   shift when the advice runs long; the second line grows downwards. */
                let k = MG.scale(typeSize)
                /* The row under the coach, at the height it needs when a claim puts
                   buttons in it. It was sized off its quiet height instead, and a row
                   that filled with buttons grew downwards past the foot of the glass:
                   Pung and Pass came to rest on the home indicator. The sixteen points
                   are reserved in every hand now, which costs the felt that much and is
                   the only place they can come from -- above the row sit the coach's
                   card and the board, both of them already full. */
                let quietBar = 40 * k
                /* The advice runs to two lines when it names a second tile or a hand to
                   aim at, and the slot holds the room for both whether or not this turn
                   needs it. Reserving one line read as ten points saved and cost the
                   whole thing: the stack came out taller than the glass, SwiftUI drew it
                   compressed, and the status line ended up printed across the foot of
                   the coach's card. Room for the longest case, every turn. */
                /* Sideways the card has the whole width of the glass, and the longest
                   advice still turns a third line on a phone: the slot holds three, or
                   what will not fit is drawn over the felt above and the status below. */
                let coachH = 16 + 3 * 21 * k
                let gap: CGFloat = 4
                /* The air above the card and the air below it are measured to what the
                   reader sees -- the felt's painted edge above, the status's own ink
                   below -- and the status draws some way down inside its row. That lead
                   is air like any other, so the card's own room below it is nil and all
                   of the air goes over its head; split evenly instead, the card looked
                   pushed up against the felt with a hand's breadth under it. */
                let gapUp: CGFloat = 9
                let gapDown: CGFloat = 0
                /* What the table keeps clear of the top: the very margin the bar in the
                   corner stands on, so the felt's top rail and the bar's top edge run
                   along one line rather than the felt sitting higher than everything
                   else on the screen. The figure is the bar's own. */
                let edge = min(w, h) * 0.045
                /* and of the bottom -- but this height already stops short of the home
                   indicator, so a small foot here reads as a good deal more on the glass.
                   Buttons, when a claim puts any in the row, take the rest of it. */
                let foot: CGFloat = 0
                /* Sized off the quiet row. The row was held at the height the buttons need
                   whether or not any were in it, and the table paid for that in every hand:
                   it sat 10 points off the top edge and the sixteen spare points sat under
                   the status doing nothing. The stack hangs from the top, so a row that
                   does fill with buttons grows downwards into the margin below it and the
                   table neither moves nor resizes. */
                /* The air the status keeps above and below itself once the coach is
                   gone -- measured to the foot of the glass, which is further down than
                   this height goes. */
                let breath: CGFloat = 20
                /* With the coach switched off its slot is not wanted, and the felt gets
                   it. The board used to be cut to the same size either way and the room
                   the coach would have taken was left standing empty under it, which is
                   a smaller table for nothing: a fifth of the felt's own height, given
                   up to a card that is not there. */
                let side = max(0, min(table.coach
                                      ? h - edge - foot - coachH - gapUp - gapDown - quietBar
                                      : h + floor - edge - quietBar - 2 * breath,
                                      w - 32))
                /* The card takes the same width as the row beneath it. Cut to the felt's
                   own measure it read as one block with the board, but sideways the felt
                   is a square in a short height and the sentence ran to four and five
                   lines in a slot that holds three -- printed over the felt above it and
                   the status below. The width is there; the advice is the point of the
                   screen, so it gets it. */
                let card = measure
                let margin = edge
                column(w: w, h: h, alignment: .center) {
                  VStack(spacing: 0) {
                    board(side: side)
                    if table.coach {
                        coachLine(width: card, floor: coachH, centred: true)
                            .padding(.top, gapUp)
                            .opacity(curtain == nil ? 1 : 0.25)
                        /* The row takes the writing measure, not the card's. The card is
                           cut to four hundred and twenty so the coach's sentence reads at
                           a proper width, and the status was handed the same, held to one
                           line and allowed to shrink to seven tenths: at that size some
                           forty-six characters fit, sixty-six at the floor, and the long
                           narration -- a discard, a draw, the turn, the round and the wall
                           -- runs to better than eighty. It was cut off with half the
                           glass standing empty either side of it.
                           the way on is not offered while the table is still counting out */
                        actionBar(width: measure, tight: true).padding(.top, gapDown)
                            .opacity(curtain == nil ? 1 : 0.25)
                            .disabled(curtain != nil)
                    } else {
                        /* Nothing stands between the felt and the status with the coach
                           switched off, and the status used to sit under the board's foot
                           with the coach's empty room below it. It stands in the middle of
                           what is left instead -- measured to the foot of the glass, which
                           is further down than this height goes. */
                        actionBar(width: card, tight: true)
                            .padding(.top, max(gap,
                                (h + floor - edge - side - quietBar) / 2))
                    }
                  }
                /* The block stands in the middle of the glass. The row at the foot is held
                   at the height the buttons need whether or not any are in it, so the felt
                   never resizes when a claim is offered -- but the points it keeps back
                   were all left under the status, and the table sat high with the air
                   pooled beneath it. Centred, that spare falls evenly above and below. */
                  .padding(.top, margin)
                }
            } else {
                /* --under:173px; --lift:28px; --table-w:min(100%,900px,100dvh - 173 - 28 - 36) */
                /* The felt takes all but a hairline of the width. It kept the writing
                   margin, which is for lines of text to be read at and is room the table
                   simply gave back on the one screen where the table is the whole point. */
                let content = w - 16
                let side = min(content, h - 237)
                /* Upright the whole column is centred on the glass: the felt, the coach's
                   line and the row of status under it, which is the 173 the page reserves
                   (13 + 59 + 12 + 89). It used to be reckoned off 132, which left the
                   column sitting high with the air pooled under it. */
                /* What stands under the felt: the gap to the card, the card's own
                   slot, the gap to the row, and the row. Reckoned at 173 while the
                   parts came to less, the column was centred on a figure it did not
                   fill and the spare was left at the foot.
                   Six tenths of what is over goes above the felt rather than half, so
                   the board sits a little down the glass instead of dead centre --
                   which is where it reads right, because what is under it is ink and
                   what is over it is nothing. */
                let under: CGFloat = 9 + 59 + 7 + 94
                let above = max(28, (h - side - under) * 0.6)
                column(w: w, h: h, alignment: .top) {
                  VStack(spacing: 0) {
                    board(side: side)
                    /* Centred in its slot, as it is across the screen. Held to the top the
                       slot grows a spacer, and a spacer in a stack that is not itself given
                       a height takes every point the felt has not used -- which is what put
                       a hand's breadth of nothing between the coach and the status and left
                       the status stranded on the bottom edge. */
                    coachLine(width: side, centred: true).padding(.top, 3)
                        .opacity(curtain == nil ? 1 : 0.25)
                    actionBar(width: side).padding(.top, 12)
                        .opacity(curtain == nil ? 1 : 0.25)
                        .disabled(curtain != nil)
                  }
                  .padding(.top, above)
                }
            }
        }
        /* The curtain is hung over the whole window rather than over the board, so the
           hand it lifts has the screen's width to be read at and no tap meant for it
           reaches the table underneath. */
        .fullScreenCover(isPresented: $reviewOpen) { ReviewSheet() }
        .overlay {
            if curtain != nil {
                GeometryReader { g in
                    Curtain(table: table, side: min(g.size.width, g.size.height),
                            glass: g.size, felt: felt, stack: middleStack(),
                            step: $curtain, why: $curtainWhy)
                        .frame(width: g.size.width, height: g.size.height)
                }
            }
        }
        /* One space for the board and the curtain both, so that what the curtain is
           told about the felt means the same thing to it as to the board. */
        .coordinateSpace(name: "glass")
        .onPreferenceChange(FeltFrame.self) { felt = $0 }
        /* The review is asked for: the curtain reads the hands out over the table, and
           the review opens when the Review button is pressed and not before. */
        /* A hand is picked up off its own seat, carried into the middle, and only once
           it is lying there is it turned over; when the reading moves on it goes back
           over and is carried out to its seat again before the next one comes in. */
        .onChange(of: middling) { _, now in
            Task { @MainActor in
                withAnimation(.easeOut(duration: 0.3)) { opened = nil }
                if showing != nil {
                    withAnimation(.easeOut(duration: 0.44)) { drawn = false }
                    try? await Task.sleep(for: .milliseconds(460))
                }
                guard middling == now else { return }
                drawn = false
                showing = now
                guard now != nil else { return }
                try? await Task.sleep(for: .milliseconds(50))
                guard middling == now else { return }
                withAnimation(.easeOut(duration: 0.5)) { drawn = true }
                try? await Task.sleep(for: .milliseconds(540))
                guard middling == now else { return }
                withAnimation(.easeOut(duration: 0.34)) { opened = now }
            }
        }
        .onChange(of: table.phase) { _, now in
            if now == .ended { Haptics.thud() }
            if now != .ended { curtain = nil; curtainWhy = 0; opened = nil; showing = nil }
        }
        /* What the table does to close a hand out, as the page does it: nothing moves,
           the felt darkens, the win is called once over the whole board, and only then
           is each hand turned over where it lies and read. */
        .task(id: table.phase) {
            guard table.phase == .ended, !table.finalScores.isEmpty else { return }
            /// a beat to see the table as it finished, before the dark comes down
            try? await Task.sleep(for: .milliseconds(700))
            guard table.phase == .ended else { return }
            let called = table.finalScores.first?.won == true
            withAnimation(.easeOut(duration: 0.4)) { curtain = called ? -1 : 0 }
            guard called else { return }
            try? await Task.sleep(for: .milliseconds(1700))
            /// unless it has already been tapped past
            if curtain == -1 { withAnimation(.easeOut(duration: 0.4)) { curtain = 0 } }
        }
    }

    // MARK: - the felt

    private func board(side S: CGFloat) -> some View {
        let tile = S * Felt.tile
        let gap = S * Felt.gap

        return ZStack {
            Image("tile-table")
                .resizable()
                .scaledToFill()
                .frame(width: S, height: S)
                .clipped()
                .background(Lacquer.felt)

            compass(side: S)

            /* The felt goes dark at the end of a hand so that the hand being read is
               the one thing lit. It is laid over the baize and under the tiles, which
               stay exactly where they were: what is not being read is dimmed where it
               lies rather than cleared away. */
            if curtain != nil {
                Rectangle()
                    .fill(.black.opacity(0.58))
                    .frame(width: S, height: S)
                    .transition(.opacity)
            }

            ForEach(0..<4, id: \.self) { p in
                river(p, side: S, tile: tile, gap: gap)
            }
            .opacity(washing ? 0 : (curtain == nil ? 1 : 0.38))
            .animation(.easeOut(duration: 0.4), value: curtain)
            ForEach(0..<4, id: \.self) { p in
                seat(p, side: S, tile: tile, gap: gap)
                    .opacity(showing == p ? 0 : (lit == nil ? 1 : (lit == p ? 1 : 0.34)))
            }
            /// what is being watched while the tiles are mixed is the tiles, not the rows
            .opacity(washing ? 0 : 1)
            .animation(.easeOut(duration: 0.4), value: lit)
            /* The hand being read, on its way in from its own seat and back out to it. */
            if let p = showing { middleLine(p, side: S, tile: tile, gap: gap) }

            if washing { Wash(side: S, tile: tile) }

            if let word = table.callWord {
                Text(word)
                    .font(MG.display(S * Felt.callType))
                    .tracking(S * Felt.callType * 0.04)
                    .foregroundStyle(Color(red: 1, green: 0.874, blue: 0.604))
                    .shadow(color: Color(red: 45/255, green: 8/255, blue: 0), radius: 0, y: 2)
                    .shadow(color: .black.opacity(0.69), radius: 19)
                    .transition(.scale(scale: 1.25).combined(with: .opacity))
                    .id(word)
            }
        }
        .frame(width: S, height: S)
        .background(GeometryReader { g in
            Color.clear.preference(key: FeltFrame.self, value: g.frame(in: .named("glass")))
        })
        .animation(.easeOut(duration: 0.25), value: table.callWord)
    }

    /* The compass is marked straight on the felt: the four winds, each facing its own
       seat, with the seat whose turn it is lit. */
    private func compass(side S: CGFloat) -> some View {
        let box = S * Felt.compass
        return ZStack {
            Rose()
                .stroke(Lacquer.compass.opacity(0.78), lineWidth: 1)
                .frame(width: S * Felt.rose, height: S * Felt.rose)
            ForEach(0..<4, id: \.self) { p in
                Text(Tiles.windMarks[table.wind(of: p)])
                    .font(.custom("Songti TC", fixedSize: S * Felt.compassType))
                    .foregroundStyle(table.seat == p ? Lacquer.compassLit : Lacquer.compass)
                    /* each wind 5% in from its own edge, as the page sets them */
                    .offset(y: box * 0.334)
                    .rotationEffect(.degrees(Double(p) * -90))
            }
        }
        .frame(width: box, height: box)
        .animation(.easeInOut(duration: 0.25), value: table.seat)
    }

    /* An eight point rose, as the indicator on a table has: long points to the winds,
       short ones between, inside two rings and around a small one. Straight from the
       page's own drawing, which is set out in a box of 48. */
    /* Not private: the school's felt draws the same rose, so that the board three
       lessons are played out on is the board you then sit down at. */
    struct Rose: Shape {
        private static let d = [
            "M32.91 15.09L29.58 23.51L24.49 18.42Z", "M32.91 32.91L24.49 29.58L29.58 24.49Z",
            "M15.09 32.91L18.42 24.49L23.51 29.58Z", "M15.09 15.09L23.51 18.42L18.42 23.51Z",
            "M24.00 2.50L28.03 20.11L19.97 20.11Z", "M45.50 24.00L27.89 28.03L27.89 19.97Z",
            "M24.00 45.50L19.97 27.89L28.03 27.89Z", "M2.50 24.00L20.11 19.97L20.11 28.03Z",
        ]
        func path(in rect: CGRect) -> Path {
            let k = min(rect.width, rect.height) / 48
            var path = Path()
            for r in [14.4, 12.6, 4.3] as [CGFloat] {
                path.addEllipse(in: CGRect(x: rect.minX + (24 - r) * k,
                                           y: rect.minY + (24 - r) * k,
                                           width: 2 * r * k, height: 2 * r * k))
            }
            for d in Self.d { path.addPath(SVGPath(d: d, viewBox: 48).path(in: rect)) }
            return path
        }
    }

    /* A seat shows four discards at a time in four fixed places; the fifth takes the place
       of the oldest, so a pile never outgrows its corner of the table. */
    private func river(_ p: Int, side S: CGFloat, tile: CGFloat, gap: CGFloat) -> some View {
        var shown = [Int?](repeating: nil, count: 4)
        for (i, n) in table.rivers[p].enumerated() { shown[i % 4] = n }
        let centre: CGPoint = switch p {
        case 0: CGPoint(x: S / 2, y: S / 2 + S * Felt.riverOut)
        case 1: CGPoint(x: S / 2 + S * Felt.riverSide, y: S / 2)
        case 2: CGPoint(x: S / 2, y: S / 2 - S * Felt.riverOut)
        default: CGPoint(x: S / 2 - S * Felt.riverSide, y: S / 2)
        }
        return HStack(spacing: gap) {
            ForEach(0..<4, id: \.self) { slot in
                if let n = shown[slot] {
                    /* While a hand is being read the table is green but for that hand:
                       the discards go back over too, so nothing else is showing. */
                    Turn(tile: n, width: tile, over: curtain == nil,
                         ring: table.lastDiscard?.seat == p
                            && table.rivers[p].count - 1 == slotIndex(p, slot) ? .solid : .none)
                        .animation(.easeOut(duration: 0.4).delay(Double(slot) * 0.05),
                                   value: table.rivers[p].count)
                }
                else { Color.clear.frame(width: tile, height: tile * Felt.aspect) }
            }
        }
        .padding(S * Felt.riverPad)
        /* Where the tile would land. The page draws a gold line round your own river the
           moment a tile leaves your hand, and round nothing else -- one continuous line,
           no dashes, and round the row of four places rather than the whole quarter of
           the felt that row sits in. A tile here is picked up rather than dragged, so the
           box stands from the moment you choose one until you put it down. */
        .overlay {
            if p == 0 && table.choice >= 0 && table.phase == .player {
                RoundedRectangle(cornerRadius: S * Felt.riverPad * 1.6)
                    .strokeBorder(Lacquer.gold, lineWidth: 2)
            }
        }
        .animation(.easeOut(duration: 0.16), value: table.choice)
        /* and it is thrown by being put there: the box is the target, so a tile picked up
           travels to where the discard lands rather than being tapped twice where it sits. */
        .contentShape(Rectangle())
        .onTapGesture {
            guard p == 0, table.choice >= 0, table.phase == .player else { return }
            table.playerDiscard(at: table.choice)
            Haptics.tap()
        }
        /* The felt is drawn at one scale: when the hands come down to fit the board,
           what has been thrown comes down with them, or the discards read as a bigger
           set of tiles than the hands they came out of. */
        .scaleEffect(table.tableFit(side: S))
        .rotationEffect(.degrees(Double(p) * -90))
        .position(centre)
    }

    /// which discard of this seat currently occupies that place on the felt
    private func slotIndex(_ p: Int, _ slot: Int) -> Int {
        var last = -1
        for i in table.rivers[p].indices where i % 4 == slot { last = i }
        return last
    }

    private func seat(_ p: Int, side S: CGFloat, tile: CGFloat, gap: CGFloat) -> some View {
        let inset = S * Felt.inset + tile * Felt.aspect / 2
        let open = table.faceUp(p)
        /* A row may not run into the seats to either side of it. Those two stand a tile's
           depth in from their own edge, so what is left is the board less both of their
           bands, less a tile of air at each end. That air is what the decorations need:
           a ring is drawn 3pt outside the tile it circles and the NEW tab stands a third
           of a tile above its own, and both of those crossed into the corner tiles while
           the tiles themselves still fit. The page's proportions give a fourteen-tile
           hand more than what is left, and melds and flowers can make a row longer still,
           so a row that does not fit is drawn smaller rather than over its neighbours. */
        let fit = table.tableFit(side: S)
        /* A seat with sets or flowers face up is two rows deep, and both rows were being
           centred on the one distance -- so that seat's hand came to rest half a row
           nearer the rail than the hand of a seat holding nothing, and the four seats sat
           at two different depths. The hand is what should keep its place, so the extra
           row is hung off it towards the middle of the felt. */
        let deep = open.isEmpty ? 0 : (tile * Felt.aspect + S * Felt.rowGap) / 2
        let d = inset + deep
        let centre: CGPoint = switch p {
        case 0: CGPoint(x: S / 2, y: S - d)
        case 1: CGPoint(x: S - d, y: S / 2)
        case 2: CGPoint(x: S / 2, y: d)
        default: CGPoint(x: d, y: S / 2)
        }
        /* What is open stands inside the hand, towards the middle of the felt. Outside it
           there is no room: the hand already sits a seat's width from the edge, and a
           second row beyond that hung off the felt onto the rail. Inside, the hand keeps
           the place the clearance above was worked out for. */
        /* While this hand is being read, the tiles the faan being said was counted on
           are ringed in gold where they lie. The hand is laid out as what is open over
           what is held, and the faan are numbered over the two together, so each row
           takes the marks that fall inside it. */
        let marks = lit == p ? ringed : []
        let held = table.hands[p].count
        return seatRows(p, open: open, marks: marks, held: held, side: S, tile: tile, gap: gap)
            .scaleEffect(fit)
            .rotationEffect(.degrees(Double(p) * -90))
            .position(centre)
    }

    /* The hand being read: what was held and what was showing, in the order the faan
       are numbered in, drawn as one line. It is mounted on its own seat, the size and
       the way round it was lying there, and carried into the middle of the board --
       and carried back out to its seat when the reading moves on. */
    @ViewBuilder
    private func middleLine(_ p: Int, side S: CGFloat, tile: CGFloat, gap: CGFloat) -> some View {
        let all = table.hands[p] + table.faceUp(p)
        let fit = table.tableFit(side: S)
        /// where that seat's hand itself lies, which is where the line comes from
        let d = S * Felt.inset + tile * Felt.aspect / 2
        let home: CGPoint = switch p {
        case 0: CGPoint(x: S / 2, y: S - d)
        case 1: CGPoint(x: S - d, y: S / 2)
        case 2: CGPoint(x: S / 2, y: d)
        default: CGPoint(x: d, y: S / 2)
        }
        /* Drawn up close: a hand being read is one row of tiles to look at, so the
           pitch between them is half what it is at a seat and every point saved goes
           into the size of the tile. */
        let shut = gap * 0.22
        HStack(spacing: shut) {
            ForEach(Array(all.enumerated()), id: \.offset) { _, n in
                Turn(tile: n, width: tile, over: opened == p)
            }
        }
        .overlay { faanRing(lit == p ? ringed : [], of: all.count, tile: tile, gap: shut, tight: true) }
        .scaleEffect(fit * (drawn ? lineScale(side: S, tile: tile, gap: gap) : 1))
        .rotationEffect(.degrees(drawn ? 0 : Double(p) * -90))
        .position(drawn ? CGPoint(x: S / 2, y: S / 2) : home)
        .zIndex(4)
    }

    /* Half the height of the hand lying in the middle, so that what is said about it
       can stand clear of it. A seat with sets or flowers showing is two rows deep. */
    private func middleStack() -> CGFloat {
        guard middling != nil, felt.width > 0 else { return 0 }
        let S = felt.width
        let tile = S * Felt.tile, gap = S * Felt.gap
        let k = table.tableFit(side: S) * lineScale(side: S, tile: tile, gap: gap)
        /// one line, however much of it was held and however much was showing
        return tile * Felt.aspect * k / 2
    }

    /* A seat at rest: what is showing in a row towards the middle of the felt, the hand
       under it. The two are not one row, because the hand is what keeps its place. */
    @ViewBuilder
    private func seatRows(_ p: Int, open: [Int], marks: [Int], held: Int,
                          side S: CGFloat, tile: CGFloat, gap: CGFloat) -> some View {
        VStack(spacing: S * Felt.rowGap) {
            if !open.isEmpty {
                HStack(spacing: gap) {
                    /* Sets and flowers lie face up all hand, but under the curtain they
                       belong to a hand like any other: green until it is read. */
                    ForEach(Array(open.enumerated()), id: \.offset) { i, n in
                        Turn(tile: n, width: tile, over: curtain == nil)
                    }
                }
                .overlay { faanRing(marks.filter { $0 >= held }.map { $0 - held },
                                    of: open.count, tile: tile, gap: gap) }
            }
            /* Once the hand is over your own tiles are no longer controls: drawn as
               buttons nobody can press, they go grey, and the hand being read out is
               the one hand you cannot see. */
            Group {
                if p == 0 && table.phase == .ended {
                    HStack(spacing: gap) {
                        ForEach(Array(table.hands[0].enumerated()), id: \.offset) { _, n in
                            Turn(tile: n, width: tile, over: curtain == nil)
                        }
                    }
                } else {
                    hand(p, tile: tile, gap: gap)
                }
            }
            .overlay { faanRing(marks.filter { $0 < held }, of: held, tile: tile, gap: gap) }
        }
    }

    /* One tile size for every hand read in the middle, set by the longest of the four
       so that the widest line is the width of the table and none of the others is a
       different size from it. */
    private func lineScale(side S: CGFloat, tile: CGFloat, gap: CGFloat) -> CGFloat {
        let n = CGFloat((0..<4).map { table.hands[$0].count + table.faceUp($0).count }.max() ?? 14)
        let wide = n * tile + (n - 1) * gap * 0.22
        guard wide > 0, S > 0 else { return 1 }
        /* The row is the width of the felt, less what the gold ring stands outside it:
           every point left over is in the tiles, which is the whole point of laying the
           hand out in one line. */
        return min(2.4, S * 0.985 / (wide * table.tableFit(side: S)))
    }

    /* One ring round the run of tiles a faan was counted on, drawn over the row where
       it lies. A row is centred on its seat, so a tile's place in it is known from its
       index: this is the box from the first marked tile to the last. */
    @ViewBuilder
    private func faanRing(_ idx: [Int], of n: Int, tile: CGFloat, gap: CGFloat,
                          tight: Bool = false) -> some View {
        if n > 0, let lo = idx.min(), let hi = idx.max(), hi < n {
            let pad = max(2, tile * (tight ? 0.06 : 0.13))
            let x = (CGFloat(lo + hi) / 2 - CGFloat(n - 1) / 2) * (tile + gap)
            RoundedRectangle(cornerRadius: tile * 0.3)
                .strokeBorder(Lacquer.gold, lineWidth: max(1.5, tile * 0.06))
                .frame(width: CGFloat(hi - lo + 1) * tile + CGFloat(hi - lo) * gap + pad * 2,
                       height: tile * Felt.aspect + pad * 2)
                .shadow(color: Lacquer.gold.opacity(0.5), radius: tile * 0.22)
                .offset(x: x)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder private func hand(_ p: Int, tile: CGFloat, gap: CGFloat) -> some View {
        if p == 0 {
            let pick = table.coach && table.phase == .player ? table.coachPick()?.tile : nil
            /* The tab stands above the tile, so it is lifted by its own height rather
               than by a fraction of the tile's width. An alignment guide looked like the
               tidy way to say that and did nothing inside an overlay; the height is
               knowable, so it is measured. */
            let tabSize = max(7.5, min(10, tile * 0.42))
            let tabLift = MG.monoBoldHeight(tabSize) + tile * 0.10 + 2
            HStack(spacing: gap) {
                ForEach(Array(table.hands[0].enumerated()), id: \.offset) { i, n in
                    Button {
                        guard table.phase == .player else { return }
                        /* Tapped again it goes back in the hand. Throwing it used to be a
                           second tap in the same place, which left the gold box marking a
                           spot nothing was ever done in. */
                        if table.choice == i { table.choice = -1 }
                        else { table.choice = i }
                    } label: {
                        /* picked up: it lifts and takes a solid ring. Just drawn: the same
                           ring and the NEW tab over it. The coach's pick is dashed, so at a
                           glance it is never read as either of those. */
                        Turn(tile: n, width: tile, over: true,
                             lifted: table.choice == i,
                             ring: table.choice == i || i == table.newTileIndex ? .solid
                                 : (n == pick ? .dashed : .none))

                            .overlay(alignment: .top) {
                                if i == table.newTileIndex && table.choice != i {
                                    Text("NEW")
                                        /* One word on one line, standing clear above the
                                           tile. Sized off the tile and held to its width,
                                           it broke after the second letter and read NE
                                           over W. It is a label, not a column. */
                                        .font(MG.monoBold(tabSize))
                                        .lineLimit(1)
                                        .fixedSize()
                                        .padding(.horizontal, tile * 0.14)
                                        .padding(.vertical, tile * 0.05)
                                        .background(Lacquer.gold,
                                                    in: RoundedRectangle(cornerRadius: 3))
                                        .foregroundStyle(Color(red: 41/255, green: 35/255, blue: 20/255))
                                        .offset(y: -tabLift)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .disabled(table.phase != .player)
                    /* Picking a tile up and putting it in the box are two taps in two
                       places, and the box is not a control VoiceOver can land on. The
                       throw is offered here instead, on the tile itself. */
                    .accessibilityAddTraits(table.choice == i ? .isSelected : [])
                    .accessibilityAction(named: "Discard") {
                        guard table.phase == .player else { return }
                        table.choice = i
                        table.playerDiscard(at: i)
                        Haptics.tap()
                    }
                }
            }
        } else {
            HStack(spacing: gap) {
                /* A seat across the table shows nothing while the hand is live, and at
                   the end only while the curtain is reading it: one hand is face up at a
                   time, turned over where it lies and turned back when the reading moves
                   on, so what is open is always what is being talked about. */
                ForEach(Array(table.hands[p].enumerated()), id: \.offset) { i, n in
                    Turn(tile: n, width: tile, over: lit == p)
                        .animation(.easeOut(duration: 0.34).delay(Double(i) * 0.04),
                                   value: lit)
                }
            }
        }
    }

    // MARK: - the line under the table, and the bar under that

    @ViewBuilder private func coachLine(width: CGFloat, floor: CGFloat = 59,
                                        centred: Bool = false) -> some View {
        /* The slot holds the room so the board does not move when the advice runs to two
           lines; the box inside it hugs whatever is said. A floor, not a ceiling -- set
           as a fixed height, a narrow column of advice grew straight through the status
           line underneath it. */
        VStack(spacing: 0) {
            if let (lead, rest) = table.coachLine() {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Coach")
                        .font(MG.mono(11))
                        .tracking(1.4)
                        .textCase(.uppercase)
                        .foregroundStyle(Lacquer.gold)
                        .fixedSize()
                    /* The advice is the point of the screen and was set smaller than
                       anything else on it. */
                    (lead.isEmpty ? Text(rest) : Text(lead).bold() + Text(" — ") + Text(rest))
                        .webType(MG.display(15), lineHeight: 21, over: MG.uiDisplay(15))
                        .foregroundStyle(Lacquer.tipSay)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 10)
                .background(Color.white.opacity(0.06),
                            in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(Lacquer.tipLine)
                }
            }
            /* Only where the slot has room to hold. Across the screen the slot hugs
               what is said, and a spacer there took every point the felt had not
               used and pushed the row below it onto the bottom edge -- which is
               where the status sat whenever the coach was switched off. */
            if floor > 0 && !centred { Spacer(minLength: 0) }
        }
        .frame(width: width)
        /* Centred in the slot across the screen. The slot holds room for two lines
           whether or not this turn needs two, and held to the top the card hugged the
           felt and left all the slack beneath it -- so one line of advice sat right
           under the board with a hand's breadth of nothing between it and the status.
           Centred, the air falls either side of it. */
        /* With nothing to say -- the hand over, or the coach switched off -- the slot
           holds no room at all: the board does not move at the end of a hand, so an
           empty card's worth of air between the felt and the buttons is just a gap. */
        .frame(minHeight: table.coachLine() == nil ? 0 : floor,
               alignment: centred ? .center : .top)
    }

    @ViewBuilder private func actionBar(width: CGFloat, tight: Bool = false) -> some View {
        if tight {
            /* Across the screen the buttons and the status share one row of a set
               height: a claim offered used to add a row, and the status went off the
               bottom edge with it. */
            HStack(spacing: 12) {
                Spacer(minLength: 0)
                pills
                status.lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 0)
            }
            .frame(width: width, height: hasPills ? 40 : 24)
        } else {
            VStack(spacing: 14) {
                pills
                status.frame(width: width)
            }
            .frame(width: width)
            /* Room for a row of pills and two lines of narration at the size it is
               now read at; at 89 the second line was drawn past the slot. */
            .frame(minHeight: 94, alignment: .top)
        }
    }

    /// whether that row has any buttons in it this moment
    private var hasPills: Bool {
        table.phase == .offer || table.canDeclareWin || table.phase == .ended
    }

    /* The tiles are mixed on the table before the next hand is dealt, the way they are
       at a table, and the wash is played over the mixing rather than after it -- the
       deal at the end of it is told not to sound a second one. Someone who has asked
       for less movement gets the pause and the sound without the milling. */
    private func washThenDeal() {
        guard !washing else { return }
        washing = true
        let seconds: Double = reduceMotion ? 0.5 : 2.4
        Sound.wash(seconds: seconds)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(seconds))
            table.nextHand(sounding: false)
            washing = false
        }
    }

    /// whatever the table is asking for right now, and nothing when it asks nothing
    /* A run that wraps rather than a row that cannot. Three chows and a pass come to
       some four hundred and twenty points where the board's own measure is three
       eighty-six, and an HStack given more than it has does not shrink or clip -- it
       draws over both edges, so the first chow and the pass were cut in half against
       the sides of the glass. The pills are drawn closer now, which fits the four on
       one line on a phone, and the run breaks to a second line rather than off the
       screen if ever a hand offers more or the words run longer. */
    private var pills: some View {
        FlowRow(spacing: 8) {
            if table.phase == .offer, let offer = table.offer {
                ForEach(offer.options) { option in
                    pill(option.name) { table.claim(option); Haptics.tap() }
                }
                pill("Pass", ghost: true) { table.pass() }
            }
            if table.canDeclareWin { pill("Win") { table.declareSelfDraw() } }
            if table.phase == .ended {
                if table.match.winner == nil {
                    pill("Next hand") { washThenDeal() }
                } else {
                    pill("New match") { table.newMatch() }
                }
                pill("Review", ghost: true) { reviewOpen = true }
            }
        }
    }

    private var status: some View {
        Text(table.statusLine)
            .webType(MG.mono(15), lineHeight: 22, over: MG.uiMono(15))
            .tracking(0.26)
            .foregroundStyle(Lacquer.status)
            .multilineTextAlignment(.center)
    }

    private func pill(_ title: String, ghost: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(MG.mono(11))
                .tracking(11 * 0.07)
                .textCase(.uppercase)
                .padding(.vertical, 7)
                /* Nineteen points either side of ten characters is what put the row
                   past the glass. Fourteen reads the same and brings the four within
                   the board's measure. */
                .padding(.horizontal, 14)
                .frame(minHeight: 38)
                .background(ghost ? .clear : Color(red: 1, green: 0.957, blue: 0.882), in: Capsule())
                .overlay {
                    if ghost {
                        Capsule().strokeBorder(Color(red: 243/255, green: 196/255, blue: 168/255)
                            .opacity(0.48))
                    }
                }
                .foregroundStyle(ghost ? Lacquer.tipSay
                                       : Color(red: 100/255, green: 27/255, blue: 18/255))
                .fixedSize()
        }
    }
}

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func thud() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

/// where the felt is sitting, so the curtain can lift a hand off the place it was lying
private struct FeltFrame: PreferenceKey {
    static let defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if next != .zero { value = next }
    }
}
