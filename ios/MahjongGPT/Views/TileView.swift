import SwiftUI

/* One tile, drawn from the art the site serves, with the same 11.5%/8.8% corner. The
   board gives its tiles no shadow at all; the school and the chat put one under theirs,
   so the shadow is asked for rather than assumed. */
/* A concealed tile going face up, turning on its own axis as it goes. The hands
   coming over is the moment a hand is decided, and the table used to swap the backs
   for the faces between one frame and the next, which reads as a glitch rather than
   as a reveal. */
struct Turn: View {
    let tile: Int
    var width: CGFloat
    /// whether its face is showing; animate this and the tile turns
    var over: Bool
    /* What the face is wearing. They are passed through rather than put on outside,
       because a tile that swapped one view for another to turn would change identity
       half way and jump instead of turning. */
    var lifted = false
    var ring: TileView.Ring = .none

    var body: some View {
        ZStack {
            TileView(tile: nil, width: width, lifted: lifted).opacity(over ? 0 : 1)
            /* The face is mounted back to front inside the turn, so that by the time the
               tile has come round it is the right way up rather than mirrored. */
            TileView(tile: tile, width: width, lifted: lifted, ring: ring)
                .opacity(over ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .rotation3DEffect(.degrees(over ? 180 : 0), axis: (x: 0, y: 1, z: 0),
                          perspective: 0.45)
    }
}

struct TileView: View {
    enum Ring { case none, solid, dashed }

    let tile: Int?
    var width: CGFloat
    var lifted = false
    var marked = false
    /// a solid ring is the tile you picked up or just drew; the coach's pick is dashed
    var ring: Ring = .none
    var shadow: CGFloat = 0
    var labelled = true

    private var height: CGFloat { width * 272 / 208 }

    var body: some View {
        Image(tile.map(Tiles.image) ?? "tile-back")
            .resizable()
            .interpolation(.high)
            .frame(width: width, height: height)
            .shadow(color: shadow > 0 ? Color(red: 58/255, green: 4/255, blue: 2/255).opacity(0.53) : .clear,
                    radius: shadow, y: shadow * 0.6)
            .overlay {
                /* outline: 2px #f9d782, offset 2 -- the same ring the board draws, solid
                   for a tile in hand and dashed for the one the coach would throw. */
                if effectiveRing != .none {
                    RoundedRectangle(cornerRadius: width * 0.115, style: .continuous)
                        .strokeBorder(Lacquer.gold, style: StrokeStyle(
                            lineWidth: 2, dash: effectiveRing == .dashed ? [3, 2.5] : []))
                        .padding(-3)
                }
            }
            .offset(y: lifted ? -width * 0.19 : 0)
            .animation(.easeOut(duration: 0.16), value: lifted)
            .accessibilityLabel(labelled ? (tile.map(Tiles.name) ?? "face down tile") : "")
    }

    private var effectiveRing: Ring {
        if ring != .none { return ring }
        return marked ? .dashed : .none
    }
}
