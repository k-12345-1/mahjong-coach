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
    static func band(deep: Bool, side S: CGFloat) -> CGFloat {
        S * inset + (deep ? 2 * S * tile * aspect + S * rowGap : S * tile * aspect)
    }

    /* What is left of the board for one seat's row, once the seats to either side have
       their own band and a tile of air besides. The air is for the decorations, which
       are drawn outside the tile they belong to: a ring 3pt beyond its edges, the NEW
       tab a third of a tile above its own. */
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

    static func clear(side S: CGFloat, deepNeighbour: Bool = false) -> CGFloat {
        S - 2 * band(deep: deepNeighbour, side: S) - 2 * S * tile
    }

    /* What a row of `n` is drawn at, so that it never reaches its neighbours.
       `neighbour` is the most either of the seats beside it has face up. A seat with
       anything open stands two rows deep rather than one, and a row worked out against
       the shallower band ran into the corner that second row occupies -- four sets and
       a flower at two neighbouring seats and the two rows crossed each other. But the
       deeper band only matters if that second row is long enough to reach the corner in
       the first place, which a flower or two is not; measured at full size rather than
       the size it ends up drawn at, so the answer cannot depend on which seat is worked
       out first. */
    static func fit(_ n: Int, side S: CGFloat, neighbour: Int = 0) -> CGFloat {
        let deep = row(neighbour, side: S) / 2 > S / 2 - band(deep: true, side: S)
        let natural = row(n, side: S)
        let clear = clear(side: S, deepNeighbour: deep)
        return natural > clear && natural > 0 ? clear / natural : 1
    }
}
