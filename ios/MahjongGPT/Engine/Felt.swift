import CoreGraphics

/* Every proportion here is the one the stylesheet produces on a phone, read off the page
   at 402x874: the board is a square of the content width, a hand tile is 4.4865% of it,
   the gap between tiles 1.3514%, and a seat sits 5.7027% in from its own edge.

   The arithmetic lives here rather than in the view because it is what keeps the four
   seats off each other, and Checks runs it. */
enum Felt {
    static let tile: CGFloat = 0.044865      // 16.6 / 370
    static let gap: CGFloat = 0.013514       // 5 / 370
    static let rowGap: CGFloat = 0.010811    // 4 / 370
    /* The page's own margin. Pulled in to 0.028 it did give the hand bigger tiles --
       the margin is what sets the room between the side walls -- but it is also what
       holds the seats off the rail, and the hand came to rest on the painted frame. */
    static let inset: CGFloat = 0.057027        // 21.1 / 370
    static let compass: CGFloat = 0.214865   // 21.5cqw
    static let compassType: CGFloat = 0.05   // 5cqw
    static let rose: CGFloat = 0.078         // 7.8cqw
    static let riverPad: CGFloat = 0.016216  // 6 / 370
    static let riverOut: CGFloat = 0.19432   // 71.9 / 370, the near and far piles
    static let riverSide: CGFloat = 0.160405 // 59.35 / 370, the two beside you
    static let callType: CGFloat = 0.13      // 13cqi
    static let aspect: CGFloat = 272.0 / 208.0

    /// how wide a row of `n` tiles is, laid out at the page's own size
    static func row(_ n: Int, side S: CGFloat) -> CGFloat {
        n <= 0 ? 0 : CGFloat(n) * S * tile + CGFloat(n - 1) * S * gap
    }

    /* How far in from its own edge a seat's tiles reach. One row ordinarily; two when
       it has sets or flowers face up, since what is open is hung off the hand towards
       the middle of the felt. That is the band the seats either side must stay out of. */
    /* How far in from its own rail a seat's tiles reach. One row ordinarily; two when
       it has sets or flowers face up, since what is open is hung off the hand towards
       the middle of the felt. */
    static func depth(open: Bool, side S: CGFloat) -> CGFloat {
        S * inset + (open ? 2 * S * tile * aspect + S * rowGap : S * tile * aspect)
    }

    /* The air a row needs past its last tile. The decorations are drawn outside the
       tile they belong to -- a ring 3pt beyond its edges, and the NEW tab, which is
       wider than the tile it stands over -- so the row's own width is not the whole of
       what it takes up. Half a tile covers both; a whole tile at each end, which is
       what this used to set aside, cost every hand on an ordinary board a fifth of its
       size to make room for a badge that is only ever on one of them. */
    static func air(side S: CGFloat) -> CGFloat { S * tile * 0.45 }

    /* Where a seat's hand lies on the board and which way up it is drawn, in the
       board's own square. The hand keeps this distance from its edge whether or not the
       seat has anything open: what is open is hung off the hand towards the middle, so
       it is the second row that moves, never the hand. You are at the foot and the
       seats run round to the right. */
    static func hand(_ p: Int, side S: CGFloat, fit: CGFloat = 1) -> (at: CGPoint, turn: Double) {
        let d = S * inset + S * tile * fit * aspect / 2
        let at: CGPoint = switch p {
        case 0: CGPoint(x: S / 2, y: S - d)
        case 1: CGPoint(x: S - d, y: S / 2)
        case 2: CGPoint(x: S / 2, y: d)
        default: CGPoint(x: d, y: S / 2)
        }
        return (at, Double(p) * -90)
    }

    /* What a seat's rows are drawn down to, so that no two tiles on the felt ever meet.

       Two seats' rows lie along rails at right angles, so they can only ever cross at
       the corner between them, and only if BOTH reach it: this row has to come out far
       enough along its own rail to be level with the neighbour's band, and the
       neighbour's row has to come out far enough to be level with this one's. A row
       beside a seat holding little is in nobody's way and is drawn at full size.

       That second half is what was missing. Every row was held off both neighbours'
       bands whether or not either seat had anything near the corner, so a full hand was
       drawn at 0.84 on a board where nothing was in its way, and at 0.67 beside a seat
       with a kong down. The reach is measured at the neighbour's natural size rather
       than its drawn one -- the two would otherwise each depend on the other -- which
       errs towards the smaller row, never the overlapping one. */
    static func fit(seat p: Int, hands: [Int], open: [Int], side S: CGFloat) -> CGFloat {
        let H = S / 2
        let mine = row(max(hands[p], open[p]), side: S) / 2 + air(side: S)
        guard mine > 0 else { return 1 }
        /// it may not run out over the rail, whoever is sitting beside it
        var limit = H - S * inset
        /// how far out along its rail a neighbour must come to be level with this row
        let level = H - depth(open: open[p] > 0, side: S)
        for q in [(p + 3) % 4, (p + 1) % 4] {
            guard row(max(hands[q], open[q]), side: S) / 2 > level else { continue }
            limit = min(limit, H - depth(open: open[q] > 0, side: S) - S * gap)
        }
        return mine > limit ? limit / mine : 1
    }
}
