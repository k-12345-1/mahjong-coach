import SwiftUI

/* Washing the tiles. Between one hand and the next the table is mixed face down, which
   at a real table is the noisy part and the part that tells you a new hand is coming.
   The tiles start from the rows they were lying in and are pushed about the felt for a
   few seconds; the board beneath is hidden while they move, so what is being watched is
   the hand just played being broken up. Nothing here touches the game -- the deal
   happens after, when the mixing is done.

   ponytail: the tiles pushed around are a plain fifty-two, not the hand that was
   actually on the table. They are face down and moving, so which tile is which is not
   something anybody can see. */
struct Wash: View {
    /// the board's side; the mixing happens inside that square and nowhere else
    let side: CGFloat
    let tile: CGFloat

    /// how long one push across the felt takes, which is the page's own figure
    static let step = 0.62
    /// enough to read as a table full of tiles
    private static let count = 52

    private struct Spot: Equatable { var at: CGPoint; var turn: Double }
    @State private var spots: [Spot] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var tall: CGFloat { tile * Felt.aspect }

    /* Where the tiles are lying when the mixing starts: thirteen along each seat's own
       rail, which is near enough the hand that was there to read as the same tiles
       being swept up. */
    private func lying() -> [Spot] {
        (0..<Self.count).map { i in
            let p = i / 13, k = CGFloat(i % 13) - 6
            let place = Felt.hand(p, side: side)
            let d = k * (tile + side * Felt.gap)
            return Spot(at: p % 2 == 0 ? CGPoint(x: place.at.x + d, y: place.at.y)
                                       : CGPoint(x: place.at.x, y: place.at.y + d),
                        turn: place.turn)
        }
    }

    /// one push: every tile somewhere else on the felt, and lying at some angle to it
    private func scatter() -> [Spot] {
        /// kept off the rim, so a tile never looks like it is sliding off the table
        let edge = max(tile, tall) * 0.7
        let spanX = max(0, side - edge * 2 - tile)
        let spanY = max(0, side - edge * 2 - tall)
        return (0..<Self.count).map { _ in
            Spot(at: CGPoint(x: edge + tile / 2 + .random(in: 0...spanX),
                             y: edge + tall / 2 + .random(in: 0...spanY)),
                 turn: .random(in: -27...27))
        }
    }

    var body: some View {
        ZStack {
            ForEach(Array(spots.enumerated()), id: \.offset) { _, s in
                TileView(tile: nil, width: tile)
                    .rotationEffect(.degrees(s.turn))
                    .position(s.at)
            }
        }
        .frame(width: side, height: side)
        .task {
            /// one beat at the old places first, so the first push is seen as movement
            spots = lying()
            /* Someone who has asked for less movement gets the pause and the sound
               without the milling: the tiles stay where the hand left them. */
            guard !reduceMotion else { return }
            try? await Task.sleep(for: .milliseconds(60))
            while !Task.isCancelled {
                withAnimation(.easeInOut(duration: Self.step)) { spots = scatter() }
                try? await Task.sleep(for: .milliseconds(Int(Self.step * 1000)))
            }
        }
    }
}
