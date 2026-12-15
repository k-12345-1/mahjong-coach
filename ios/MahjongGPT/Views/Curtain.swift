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
    let span: CGFloat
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
                    .opacity(home ? 0 : 1)
                    .scaleEffect(home ? 0.86 : 1)
                    /// back towards the seat it belongs to, which is where it came from
                    .offset(away(row.seat, home: home))
                    .animation(.easeOut(duration: 0.4), value: home)
            }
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

        VStack(spacing: side * 0.045) {
            Text(caption(r))
                .font(MG.monoBold(head))
                .tracking(head * 0.09)
                .foregroundStyle(r.won ? Lacquer.gold : Lacquer.cream)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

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

            Text(step == rows.count - 1 ? "TAP TO CLOSE" : "TAP TO CONTINUE")
                .font(MG.monoBold(foot))
                .tracking(foot * 0.14)
                .foregroundStyle(Lacquer.cream.opacity(0.55))
                /// nothing to tap for while a hand is on its way back to its seat
                .opacity(up ? 1 : 0)
        }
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

    /* Which way a seat lies from the middle of the board, so a hand can be put back
       towards its own place rather than dropped where it stands. You are at the foot,
       and the seats run round to the right. */
    private func away(_ seat: Int, home: Bool) -> CGSize {
        guard home else { return .zero }
        let d = side * 0.3
        switch seat {
        case 0:  return CGSize(width: 0, height: d)
        case 1:  return CGSize(width: d, height: 0)
        case 2:  return CGSize(width: 0, height: -d)
        default: return CGSize(width: -d, height: 0)
        }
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
    private func advance() {
        guard let now = step else { return }
        if now < 0 { step = 0; return }   // still on the call; the first hand comes up
        guard up, !home else { return }   // already on its way back; the tap is spare
        let seat = rows[now].seat
        withAnimation(.easeOut(duration: 0.34)) { up = false }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(turning(seat)))
            guard step == now else { return }
            withAnimation(.easeOut(duration: 0.4)) { home = true }
            try? await Task.sleep(for: .milliseconds(430))
            guard step == now else { return }
            step = now + 1 >= rows.count ? nil : now + 1
        }
    }

    /* A hand is lifted off its own seat and turned over on the way up, which is the
       other half of the same gesture. It is mounted down and face down first, so that
       both are seen to happen rather than arriving already done. */
    private func lift() {
        up = false
        home = true
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(60))
            withAnimation(.easeOut(duration: 0.4)) { home = false }
            withAnimation(.easeOut(duration: 0.34)) { up = true }
        }
    }
}
