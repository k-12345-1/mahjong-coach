import SwiftUI
import UIKit

/* Every number in this file was read off the web app running at 402x874 -- a phone --
   with getComputedStyle, not guessed from the stylesheet. Where the CSS scales with the
   viewport the Swift scales with it too; where the CSS pins a pixel value, so does this. */

enum Lacquer {
    /// --lacquer: the flat ground the hero stands on, with no grain over it
    static let lacquer = Color(red: 156/255, green: 4/255, blue: 0/255)
    /// what the ground reads as once the grain is laid over it
    static let ground = Color(red: 156/255, green: 9/255, blue: 4/255)
    static let felt = Color(red: 16/255, green: 56/255, blue: 43/255)
    static let deep = Color(red: 88/255, green: 6/255, blue: 4/255)

    static let cream = Color(red: 255/255, green: 250/255, blue: 240/255)   // --cream
    static let chalk = Color(red: 233/255, green: 230/255, blue: 230/255)   // --chalk
    static let gold = Color(red: 249/255, green: 215/255, blue: 130/255)
    static let say = Color(red: 255/255, green: 243/255, blue: 228/255)     // lesson prose
    static let ask = Color(red: 255/255, green: 217/255, blue: 201/255)     // lesson prompt
    static let tipSay = Color(red: 255/255, green: 241/255, blue: 219/255)
    static let status = Color(red: 255/255, green: 241/255, blue: 226/255)
    static let choice = Color(red: 255/255, green: 233/255, blue: 221/255)
    static let warm = Color(red: 255/255, green: 222/255, blue: 208/255)    // --muted
    /* the ring the review puts round the tile that went out, where it stands lifted out
       of the hand beside the one the coach wanted in gold -- #ff7a5e, as the page rings
       it: a deeper red is swallowed by the lacquer behind it */
    static let flung = Color(red: 255/255, green: 122/255, blue: 94/255)
    static let ink = Color(red: 32/255, green: 32/255, blue: 32/255)        // the top bar's icons

    /* the hairline between the statements of a stepped lesson -- #ffffff21 */
    static let rule = Color.white.opacity(0.129)
    static let choiceLine = Color(red: 255/255, green: 199/255, blue: 168/255).opacity(0.3)
    static let tipLine = Color(red: 243/255, green: 196/255, blue: 168/255).opacity(0.24)
    static let youLine = Color(red: 255/255, green: 199/255, blue: 168/255).opacity(0.25)
    static let askLine = Color(red: 255/255, green: 217/255, blue: 198/255)
    static let compass = Color(red: 243/255, green: 220/255, blue: 192/255).opacity(0.47)
    static let compassLit = Color(red: 249/255, green: 215/255, blue: 130/255).opacity(0.753)
}

/* The two faces the site serves, carried in the bundle: the same woff2 files, converted.
   The sizes are the page's own, in points, and they are what the app reads at the
   setting everyone starts on. Turn Larger Text up and they grow from there: the page
   cannot do that and a phone must, since a reader who needs 200% type is not served by
   a layout that was only ever drawn at one size. Everything is hung off .body, so one
   ratio moves the whole app and a line never grows apart from the box it sits in. */
enum MG {
    /* How far a screen's stack sits below the middle the long way round. Sideways the
       bar in the corner stands over the head of everything, and a stack centred between
       the two edges reads as high beneath it. Upright the bar is far enough off not to
       crowd anything, so there it is nil. The felt lessons pay for it out of their
       square, so the line under the table keeps the room it had. */
    static let sideDrop: CGFloat = 10

    static let displayName = "InstrumentSerif-Regular"
    static let monoName = "JetBrainsMono-Medium"
    static let monoBoldName = "JetBrainsMono-SemiBold"

    static func display(_ size: CGFloat) -> Font { .custom(displayName, size: size, relativeTo: .body) }
    static func mono(_ size: CGFloat) -> Font { .custom(monoName, size: size, relativeTo: .body) }
    static func monoBold(_ size: CGFloat) -> Font { .custom(monoBoldName, size: size, relativeTo: .body) }

    /* What the reader's setting does to a size: iOS's own body ladder, 17 points at the
       step every phone ships on. The fonts above are scaled by SwiftUI off the same
       ladder; this is for the room they need -- a line box, a row, the budget the felt
       is measured against -- which SwiftUI knows nothing about. */
    static func scale(_ size: DynamicTypeSize) -> CGFloat {
        let body: CGFloat = switch size {
        case .xSmall: 14; case .small: 15; case .medium: 16; case .large: 17
        case .xLarge: 19; case .xxLarge: 21; case .xxxLarge: 23
        case .accessibility1: 28; case .accessibility2: 33
        case .accessibility3: 40; case .accessibility4: 47; case .accessibility5: 53
        @unknown default: 17
        }
        return body / 17
    }

    /* As far as the layouts here can hold and still be a mahjong table: a shade over
       two and a third times the type everyone else sees, which clears the 200% that
       WCAG asks for. Past this the felt would be smaller than the tiles on it. */
    static let largestType = DynamicTypeSize.accessibility3

    /* The table holds less of it. Everywhere a reader reads -- the school, the answers,
       the menu, the settings -- goes the whole way; the felt stops here. A board is a
       fixed thing measured in the same points as the words under it, and the tiles on
       it cannot grow at all, so past this step the table gives up more than the line
       beneath it gains. A third again on the advice and the status, and a board still
       worth looking at. */
    static let largestAtTable = DynamicTypeSize.xxxLarge

    static func uiDisplay(_ size: CGFloat) -> UIFont {
        UIFont(name: displayName, size: size) ?? .systemFont(ofSize: size)
    }
    /// how tall a line of the bold mono actually is, for things placed against it
    static func monoBoldHeight(_ size: CGFloat) -> CGFloat {
        (UIFont(name: monoBoldName, size: size)
         ?? .monospacedSystemFont(ofSize: size, weight: .semibold)).lineHeight
    }

    static func uiMono(_ size: CGFloat) -> UIFont {
        UIFont(name: monoName, size: size) ?? .monospacedSystemFont(ofSize: size, weight: .medium)
    }

    /// CSS line-height sets the whole line box; SwiftUI only adds to it. This is the difference.
    static func leading(_ target: CGFloat, over font: UIFont) -> CGFloat {
        max(0, target - font.lineHeight)
    }
}

extension View {
    /// `font: Npx / Mpx` as the browser computes it
    func webType(_ font: Font, lineHeight: CGFloat, over ui: UIFont) -> some View {
        modifier(WebType(font: font, lineHeight: lineHeight, ui: ui))
    }

    /// The ground the whole app stands on: one flat lacquer with the grain tiled over it.
    func lacquerGround(grain: Bool = true) -> some View {
        ZStack {
            Lacquer.lacquer
            if grain {
                Image("grain").resizable(resizingMode: .tile)
            }
            self
        }
        .ignoresSafeArea()
    }
}

/* .eyebrow on the web: 11px mono, uppercase, .15em of tracking. The places that use a
   different size pass it in. */
struct Eyebrow: ViewModifier {
    var size: CGFloat = 11
    var tracking: CGFloat = 0.15
    @Environment(\.dynamicTypeSize) private var typeSize
    func body(content: Content) -> some View {
        content
            .font(MG.mono(size))
            /// the letters grow, so the air between them grows with them
            .tracking(size * tracking * MG.scale(typeSize))
            .textCase(.uppercase)
    }
}

/* The line box the page specifies, kept proportional as the type grows. Left at the
   figure the stylesheet gives, the lines closed up on each other as the letters got
   bigger -- the leading is a difference between two sizes, so it scales with them. */
private struct WebType: ViewModifier {
    let font: Font
    let lineHeight: CGFloat
    let ui: UIFont
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        content.font(font)
            .lineSpacing(MG.leading(lineHeight, over: ui) * MG.scale(typeSize))
    }
}

extension View {
    func eyebrow(size: CGFloat = 11, tracking: CGFloat = 0.15) -> some View {
        modifier(Eyebrow(size: size, tracking: tracking))
    }
}
