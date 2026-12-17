import SwiftUI

/* The end of a hand, played out on the table itself, as the page plays it.
   The hands have already gone face up where they lay. The table then darkens, the win
   is called once over the whole board, and after that each hand in turn comes up off
   the felt into a single row across the middle -- big enough to read -- with the seat's
   wind and what the hand was worth. Nothing moves on its own past the call: each hand
   waits for a tap, so a hand can be looked at for as long as it takes to look at it.

   ponytail: the page also rings the tiles that earned each faan, one reason at a time.
   That breakdown is already a tap away in Review, so this shows the hand's total and
   stops there. */
struct Curtain: View {
    let table: Table
    /// the board's side, which is what the type is scaled against
    let side: CGFloat
    /* How wide the lifted row may be. The page's board is nearly the whole of its
       viewport, so a row across 88% of it is a row across most of the screen; here the
       board is a square in the middle of a landscape window, and a row held to that
       square would come out less than half the size the page reads at. It takes the
       width the screen has instead, which is the same row the page shows. */
    let glass: CGSize
    /// where the board is sitting in that same space, which is where a hand comes from
    let felt: CGRect

    private var span: CGFloat { glass.width }
    /* How far the board's middle is from the window's. Nothing is drawn against the
       glass's centre: it is the felt that is being read. */
    private var middle: CGSize {
        guard felt.width > 0 else { return .zero }
        return CGSize(width: felt.midX - glass.width / 2, height: felt.midY - glass.height / 2)
    }
    /// -1 is the call; 0 upwards is a seat in finalScores order; nil is not up at all
    @Binding var step: Int?

    /* Whether the hand on show is up and face up. A hand is not simply swapped for the
       next one: it goes back the way it came, turning green on the way down to its own
       seat, and only then does the next one come up off the felt. That is the page's
       lift and put-back, and without it the hands read as slides rather than as tiles
       somebody is turning over and pushing back. */
    @State private var up = false
    /* And whether it is still down at its seat. The two are not one flag: a hand turns
       green where it stands and is only then pushed back, because a row that fades out
       while its tiles are still coming over is a row nobody saw turn. */
    @State private var home = true

    private var rows: [SeatScore] { table.finalScores }
    private var row: SeatScore? {
        guard let step, step >= 0, step < rows.count else { return nil }
        return rows[step]
    }

    /// what a seat had in front of it when the hand ended: what it held, then what it showed
    private func tiles(_ p: Int) -> [Int] {
        table.hands[p] + table.melds[p].flatMap { $0 } + table.bonuses[p]
    }

    var body: some View {
        ZStack {
            /* The felt goes dark so the hand above it reads as being off the baize. It
               takes the taps too: the board underneath is still a live set of controls
               and a tap meant to turn the page would otherwise discard a tile. */
            Rectangle()
                .fill(.black.opacity(0.62))
                /// the dark goes to the glass; what is written on it does not
                .ignoresSafeArea()

            /* Hung on the board rather than on the glass. The dark goes to the edges
               of the window, but what is written on it belongs to the table it is
               written about -- and on a tall phone the glass's middle is a good inch
               below the felt's, which put the call, the hand and its caption low. */
            ZStack {
                if step == -1 {
                    Text("Mahjong")
                        .font(MG.display(side * Felt.callType))
                        .tracking(side * Felt.callType * 0.04)
                        .foregroundStyle(Lacquer.gold)
                        .shadow(color: .black.opacity(0.7), radius: 18)
                        .transition(.scale(scale: 1.2).combined(with: .opacity))
                }

                if let row {
                    hand(row)
                }
            }
            .offset(middle)
        }
        /* The whole curtain takes the tap, not just the dark behind it: a tap that lands
           on the hand it is showing is still a tap asking for the next one. */
        .contentShape(Rectangle())
        .onTapGesture { advance() }
        .animation(.easeOut(duration: 0.4), value: step)
        /* Whoever moved the curtain on, a seat coming up is a hand being lifted. The
           table itself turns the call into the first hand, so this cannot hang off the
           tap alone. */
        .onAppear { if let step, step >= 0 { lift() } }
        .onChange(of: step) { _, now in if let now, now >= 0 { lift() } }
    }

    @ViewBuilder
    private func hand(_ r: SeatScore) -> some View {
        let all = tiles(r.seat)
        let n = max(all.count, 1)
        let gap = max(4, span * 0.0075)
        /* As wide as the row can be and still stand clear of both edges, and never so
           tall that a short hand turns into a row of placards. */
        let w = min(side * 0.2, (span * 0.9 - CGFloat(n - 1) * gap) / CGFloat(n))
        let head = max(9, side * 0.036)
        let foot = max(7.5, side * 0.026)

        /* The row is drawn in the middle and carried from there to the seat and back,
           so it has to be the middle: with the words in the stack with it, the stack's
           centre is a little above the tiles and the hand lands beside its seat rather
           than on it. They are hung off the row instead and faded as it goes. */
        let tall = w * Felt.aspect
        let place = onTable(r.seat, drawn: w)

        ZStack {
            HStack(spacing: gap) {
                ForEach(Array(all.enumerated()), id: \.offset) { i, t in
                    Turn(tile: t, width: w, over: up)
                        /* They turn one after another rather than as a block, which is
                           the speed a hand is turned over by a hand -- going up and
                           going back down again. */
                        .animation(.easeOut(duration: 0.34).delay(Double(i) * 0.045),
                                   value: up)
                }
            }
            /* Drawn down to the size it is on the felt, laid the way that seat lies, and
               carried out to it. Read from the inside out: the row shrinks about its own
               middle, turns about it, and only then is taken across. */
            .scaleEffect(home ? place.down : 1)
            .rotationEffect(.degrees(home ? place.turn : 0))
            .offset(home ? place.go : .zero)

            Text(caption(r))
                .font(MG.monoBold(head))
                .tracking(head * 0.09)
                .foregroundStyle(r.won ? Lacquer.gold : Lacquer.cream)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .offset(y: -(tall / 2 + side * 0.045 + head * 0.6))
                .opacity(home ? 0 : 1)

            Text(step == rows.count - 1 ? "TAP TO CLOSE" : "TAP TO CONTINUE")
                .font(MG.monoBold(foot))
                .tracking(foot * 0.14)
                .foregroundStyle(Lacquer.cream.opacity(0.55))
                .offset(y: tall / 2 + side * 0.045 + foot * 0.6)
                /// nothing to tap for while a hand is on its way to or from its seat
                .opacity(up && !home ? 1 : 0)
        }
        /// the words belong to the row standing in the middle, not to it on the table
        .animation(.easeOut(duration: 0.4), value: home)
        .padding(.horizontal, span * 0.03)
    }

    /// the seat's wind, who it is, and what the hand came to
    private func caption(_ r: SeatScore) -> String {
        var line = r.mark + "  " + r.name.uppercased()
        if r.won { line += "  \u{00b7}  MAHJONG" }
        /// a hand that scored nothing says so, as the page does, rather than showing a dash
        let worth = r.faan > 0 ? r.score : "0 faan"
        return line + "  \u{00b7}  " + worth.uppercased()
    }

    /* Where a seat's hand is lying on the glass, as against the middle of the window
       where the lifted row is drawn: how far to carry it, how much to draw it down by
       to be the size it is on the felt, and which way round it lies there. With the
       board's square unknown -- the first frame, before it has reported itself -- the
       hand is left in the middle rather than thrown to a corner. */
    private func onTable(_ seat: Int, drawn w: CGFloat) -> (go: CGSize, down: CGFloat, turn: Double) {
        guard felt.width > 0, w > 0 else { return (.zero, 1, 0) }
        let S = felt.width
        /// the felt's one scale, so a tile flying onto it arrives the size it lands at
        let fit = table.tableFit(side: S)
        let place = Felt.hand(seat, side: S, fit: fit)
        /// measured from the middle of the felt, which is where the row is drawn
        return (CGSize(width: place.at.x - S / 2, height: place.at.y - S / 2),
                S * Felt.tile * fit / w,
                place.turn)
    }

    /* A tap puts the hand on show back where it came from and brings up the next one.
       The two do not overlap: the tiles have to be seen turning green and going down
       before the next hand is turned up, or the board reads as one row dissolving into
       another. */
    /// how long a whole row takes to come over, last tile included
    private func turning(_ seat: Int) -> Int {
        400 + min(900, tiles(seat).count * 45)
    }

    /* A tap puts the hand on show back where it came from and brings up the next one.
       The tiles come over first, where they stand; only once the row is green does it
       go back to its seat, and only then is the next hand lifted. The three do not
       overlap, or the board reads as one row dissolving into another. */
    /// how long a hand takes to cross the felt, either way
    private static let carry = 0.46

    /* A tap turns the hand on show back over where it stands and then carries it home
       to its seat, and only once it is down is the next one picked up. The three do not
       overlap: a hand that travelled while it turned would read as a card being dealt
       rather than as a hand somebody is putting back. */
    private func advance() {
        guard let now = step else { return }
        if now < 0 { step = 0; return }   // still on the call; the first hand comes up
        guard up, !home else { return }   // already on its way back; the tap is spare
        let seat = rows[now].seat
        withAnimation(.easeOut(duration: 0.34)) { up = false }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(turning(seat)))
            guard step == now else { return }
            withAnimation(.easeOut(duration: Self.carry)) { home = true }
            try? await Task.sleep(for: .milliseconds(Int(Self.carry * 1000) + 60))
            guard step == now else { return }
            step = now + 1 >= rows.count ? nil : now + 1
        }
    }

    /* A hand is turned over where it lies and only then brought in, which is how it is
       done over a table: nobody carries a hand to the middle and turns it there. It is
       mounted on its own seat and face down first, so that both are seen to happen
       rather than arriving already done. */
    private func lift() {
        up = false
        home = true
        let seat = rows[max(step ?? 0, 0)].seat
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(60))
            withAnimation(.easeOut(duration: 0.34)) { up = true }
            try? await Task.sleep(for: .milliseconds(turning(seat)))
            withAnimation(.easeOut(duration: Self.carry)) { home = false }
        }
    }
}
