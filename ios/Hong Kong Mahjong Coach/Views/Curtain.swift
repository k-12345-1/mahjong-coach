import SwiftUI

/* The end of a hand, played out on the table itself, as the page plays it.
   Nothing moves. Every tile stays where it was laid; the felt and everything finished
   with goes dark, the win is called once over the whole board, and then each hand is
   turned face up where it lies -- the winner first, then the rest by what they were
   worth -- lit above the dark while it is read. The tiles each faan was counted on are
   ringed in gold in the hand itself, one reason at a time.
   The board draws the hands and the rings, because the board is where they are lying.
   What is here is the dark, the call, and the words under them. */
struct Curtain: View {
    let table: Table
    /// the board's side, which is what the type is scaled against
    let side: CGFloat
    let glass: CGSize
    /// where the board is sitting in that same space: the one part that is not darkened
    let felt: CGRect
    /// half the height of the hand lying in the middle, which the words stand clear of
    let stack: CGFloat

    /* How far the board's middle is from the window's. Nothing is drawn against the
       glass's centre: it is the felt that is being read. */
    private var middle: CGSize {
        guard felt.width > 0 else { return .zero }
        return CGSize(width: felt.midX - glass.width / 2, height: felt.midY - glass.height / 2)
    }
    /// -1 is the call; 0 upwards is a seat in finalScores order; nil is not up at all
    @Binding var step: Int?
    /// which of that seat's faan is being pointed at
    @Binding var why: Int

    private var rows: [SeatScore] { table.finalScores }
    private var row: SeatScore? {
        guard let step, step >= 0, step < rows.count else { return nil }
        return rows[step]
    }

    var body: some View {
        ZStack {
            /* Nothing is drawn over the table: the board darkens its own baize and
               lights the hand being read where it lies. What this takes is the taps,
               so that one meant for the curtain cannot reach the table under it. */
            Color.clear
                .ignoresSafeArea()

            /* Hung on the board rather than on the glass: what is written belongs to the
               table it is written about, and on a tall phone the glass's middle is a good
               inch below the felt's. */
            ZStack {
                if step == -1 {
                    Text("Mahjong")
                        .font(MG.display(side * Felt.callType))
                        .tracking(side * Felt.callType * 0.04)
                        .foregroundStyle(Lacquer.gold)
                        .shadow(color: .black.opacity(0.7), radius: 18)
                        .transition(.scale(scale: 1.2).combined(with: .opacity))
                }
                if let row { words(row) }
            }
            .offset(middle)
        }
        /* The whole curtain takes the tap, not just the dark: a tap that lands on the
           hand being read is still a tap asking for the next thing. */
        .contentShape(Rectangle())
        .onTapGesture { advance() }
        .animation(.easeOut(duration: 0.4), value: step)
        .animation(.easeOut(duration: 0.25), value: why)
    }

    /* The seat, what the hand came to, and the one faan being pointed at -- read in the
       middle of the felt, over the compass, with the hand itself lit at its own seat. */
    @ViewBuilder
    private func words(_ r: SeatScore) -> some View {
        let head = max(10, side * 0.038)
        let say = max(9.5, side * 0.036)
        let foot = max(7.5, side * 0.026)
        /* The hand is lying across the middle of the felt, so the words stand just
           clear of it: whose hand it is and what it was worth above, what to do next
           below, both close enough to read as belonging to the tiles between them. */
        let up = stack + side * 0.076
        let down = stack + side * 0.036
        ZStack {
            VStack(spacing: side * 0.02) {
                Text(caption(r))
                    .font(MG.monoBold(head))
                    .tracking(head * 0.09)
                    .foregroundStyle(r.won ? Lacquer.gold : Lacquer.cream)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(reason(r))
                    .font(MG.display(say * 1.25))
                    .foregroundStyle(Lacquer.cream.opacity(0.92))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: side * 0.86)
            .offset(y: -up)

            Text(last(r) ? "TAP TO CLOSE" : "TAP TO CONTINUE")
                .font(MG.monoBold(foot))
                .tracking(foot * 0.14)
                .foregroundStyle(Lacquer.cream.opacity(0.55))
                .offset(y: down)
        }
        /* Written straight onto the darkened felt, in gold over cream, as the page
           writes it. Nothing is boxed: the shadow is what holds it off the baize. */
        .shadow(color: .black.opacity(0.85), radius: side * 0.03)
        .shadow(color: .black.opacity(0.5), radius: side * 0.008)
    }

    /// the seat's wind, who it is, and what the hand came to
    private func caption(_ r: SeatScore) -> String {
        var line = r.mark + "  " + r.name.uppercased()
        if r.won { line += "  \u{00b7}  MAHJONG" }
        /// a hand that scored nothing says so, as the page does, rather than showing a dash
        let worth = r.faan > 0 ? r.score : "0 faan"
        return line + "  \u{00b7}  " + worth.uppercased()
    }

    private func reason(_ r: SeatScore) -> String {
        guard why < r.wins.count else {
            return "Nothing here scores" + (r.note.isEmpty ? "" : " — " + r.note)
        }
        let w = r.wins[why]
        return w.faan > 0 ? w.why + " — \(w.faan) faan" : w.why
    }

    /// whether this is the last thing the curtain has to say
    private func last(_ r: SeatScore) -> Bool {
        step == rows.count - 1 && why >= max(r.wins.count, 1) - 1
    }

    /* A tap moves on: to the next faan of the hand being read, then to the next hand,
       and after the last of them the curtain goes. */
    private func advance() {
        guard let now = step else { return }
        if now < 0 { step = 0; why = 0; return }
        let reasons = max(rows[now].wins.count, 1)
        if why + 1 < reasons { why += 1; return }
        why = 0
        step = now + 1 >= rows.count ? nil : now + 1
    }
}
