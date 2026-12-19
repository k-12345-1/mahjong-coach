import SwiftUI
import UIKit

enum Screen: String, CaseIterable {
    case home, play, learn, chat
    /// the labels the game shell's own menu uses
    var title: String {
        switch self {
        case .home: "HOME"
        case .play: "PLAY"
        case .learn: "LEARN TO PLAY"
        case .chat: "ASK THE COACH"
        }
    }
}

/* Where the site pins things in the corner. Safari hands the page a viewport that already
   starts below the status bar, so `env(safe-area-inset-top)` is 0 there and the game
   screens sit 2.5vw down. An app gets the whole screen, so the same distance is measured
   from the bottom of the status bar instead -- which is what `top` is for below. */
func corner(_ width: CGFloat) -> CGFloat { width * 0.025 }

/* The site's 44px chip is a small thing in the corner of a tall page. Taken off the short
   side so a phone held sideways does not get a button the size of a ninth of the screen:
   the site's figure on a phone, a little more than that on a tablet. It was reckoned at
   0.09 with a floor of 36, which on every phone came out at the floor -- a smaller tab
   than the website's own, and a small thing to hit. */
func chip(_ w: CGFloat, _ h: CGFloat) -> CGFloat { max(44, min(54, min(w, h) * 0.125)) }
/// the hero's own corner, which the stylesheet gives a 16px floor
let heroCorner: CGFloat = 16

/* How far the screen's elements stand clear of the device's own edges. The rounded
   corners, the island and the home indicator all live in that margin, and turned
   sideways they are on the long sides, where the game is widest. Whatever the device
   reserves for itself wins wherever it asks for more than this. */
func margin(_ size: CGSize, _ safe: EdgeInsets) -> EdgeInsets {
    let gap = min(size.width, size.height) * 0.045
    return EdgeInsets(top: max(gap, safe.top), leading: max(gap, safe.leading),
                      bottom: max(gap, safe.bottom), trailing: max(gap, safe.trailing))
}

struct RootView: View {
    @Environment(Table.self) private var table
    @State private var screen: Screen = .home
    @State private var menuOpen = false
    /* The lacquer stands over the first beat of a launch, which is the beat the dragon
       is being drawn in. It used to stand for five seconds with a turning phone on it,
       and a second card answered a phone actually held upright: the game opened sideways
       only, so the turn was the first thing it had to ask for. It opens either way up
       now, so both are gone and this is only the cover it always also was. */
    @State private var opening = true
    /// whether the menu is showing its five links or what the fifth one opens
    @State private var menuSettings = false
    @State private var settingsOpen = false
    @State private var soundLevel = 2
    @State private var learn = LearnState()
    @State private var chat = ChatState()
    @Environment(\.scenePhase) private var phase
    private let account = Account.shared

    var body: some View {
        GeometryReader { geo in
            let full = geo.size
            let edge = margin(full, geo.safeAreaInsets)
            /* What the bar stands in from the corner. The reader is already laid out
               inside the safe area -- the island and the indicator are out of this size
               before we see it -- so the margin's own gap is the whole of it. Taking the
               safe inset again on top, as `edge` does, put the bar a thumb's width in
               from the glass. The words keep `edge`; only the bar comes out to here. */
            let near = min(full.width, full.height) * 0.045
            let w = full.width - edge.leading - edge.trailing
            /* What a page of words gets. The felt is a square and wants the writing
               area; a lesson and an answer are lines of text and want the glass. They
               run out to the same margin the bar in the corner stands on, which on a
               phone held sideways is some forty points a line either side. */
            let wide = full.width - 2 * near
            let h = full.height - edge.top - edge.bottom
            /* The glass, and where the inset content's middle falls on it. The reader is
               laid out inside the safe area, so what it calls the whole screen already
               stops short of the edges; the hero needs the rest of it to swim off. */
            let glass = CGSize(width: full.width + geo.safeAreaInsets.leading
                                      + geo.safeAreaInsets.trailing,
                               height: full.height + geo.safeAreaInsets.top
                                      + geo.safeAreaInsets.bottom)
            let heart = CGPoint(x: geo.safeAreaInsets.leading + edge.leading + w / 2,
                                y: geo.safeAreaInsets.top + edge.top + h / 2)
            ZStack(alignment: .topTrailing) {
                /* The hero stands on the flat lacquer; everything else has the grain
                   over it, exactly as the two stylesheets have it. The ground is not
                   inset -- only the things standing on it are. */
                Color.clear.lacquerGround(grain: screen != .home)

                /* The hero is not inset: a stage that stopped at the writing area
                   left a red band down each side for the dragon to turn inside. */
                if screen == .home {
                    HeroView(width: w, height: h, glass: glass, heart: heart,
                             hold: opening)
                        .frame(width: w, height: h)
                        .padding(edge)
                } else if screen == .play {
                    /* The felt is not inset either. Standing it in the writing area left
                       it too narrow to be both centred and worth looking at: the board
                       and the coach's line had to share 626 points where there are 750. */
                    TableView(settingsOpen: $settingsOpen, floor: geo.safeAreaInsets.bottom)
                        .frame(width: full.width, height: full.height)
                        .dynamicTypeSize(...MG.largestAtTable)
                } else {
                    /* A hand of fourteen tiles has to cross the phone, and every point
                       kept at the sides is a fourteenth of a tile off each of them. The
                       school takes the felt's own measure rather than the writing one,
                       for the same reason the felt does: a row of tiles is not a line of
                       prose and does not want a reading margin. The coach's thread keeps
                       its own. */
                    let column = screen == .learn ? full.width - 16 : wide
                    /* The coach sits on the indicator; a page of words is centred.
                       Nothing at the foot: the reader is already laid out inside the
                       safe area, so the indicator's depth is out of this height before
                       we see it, and a margin here only adds it a second time -- the
                       same double count `near` was made to undo for the bar. What the
                       field keeps clear of the glass is the ten points it holds itself,
                       and under that the indicator's own ground. */
                    let foot: CGFloat = screen == .chat ? 0 : max(edge.top, edge.bottom)
                    ZStack(alignment: .topTrailing) {
                        switch screen {
                        case .home, .play: EmptyView()
                        case .learn: LearnView(state: $learn, onPlay: { screen = .play },
                                                   width: column, screen: glass)
                        case .chat: ChatView(state: $chat, width: wide, floor: edge.bottom)
                        }
                    }
                    /* The same air above and below, so the middle of a page of words is
                       the middle of the glass. The margins the island and the indicator
                       ask for are not the same depth, and a page centred between them sat
                       low on the screen by half the difference; the deeper of the two,
                       taken at both ends, clears them both and centres as well.

                       The coach is not a page of words, though: it is a thread with a
                       field under it, and a field belongs at the foot of the glass. Given
                       the deeper margin at the bottom too, it stood a good inch clear of
                       the screen with nothing beneath it, which reads as the screen having
                       been cut off short. It keeps what the indicator actually asks for
                       and no more; above, the margin stays as it is, because the bar in
                       the corner is still up there. */
                    .frame(width: column,
                           height: full.height - max(edge.top, edge.bottom) - foot)
                    /// the top and foot keep the writing margin; the sides do not
                    .padding(.top, max(edge.top, edge.bottom))
                    .padding(.bottom, foot)
                    /* Across the middle of the glass. A page of words is narrower than
                       the window by the margin the corner bar stands on, and the stack
                       around it hangs its children on the top trailing corner -- so the
                       whole lesson sat hard against the right edge with the margin
                       doubled up on the left. */
                    .frame(maxWidth: .infinity, alignment: .center)
                }

                /* Out here rather than inside the inset content, so it sits where the
                   corner is rather than where the writing starts. */
                Group {
                    if screen == .home {
                        bar([.menu], chip: chip(full.width, full.height)) { _ in menuOpen = true }
                    } else {
                        topBar(chip: chip(full.width, full.height))
                    }
                }
                /* Sideways the bar comes down with everything else: the corner it
                   stands in is a short way from the middle of the glass that way, and
                   held at the margin it read as pinned to the very top. */
                .padding(.top, near + (full.width > full.height ? MG.sideDrop : 0))
                .padding(.trailing, near)
            }
            .frame(width: full.width, height: full.height)
            .overlay { if settingsOpen { SettingsCard { settingsOpen = false } } }
            .overlay { if menuOpen { menu(width: full.width, height: full.height,
                                          floor: geo.safeAreaInsets.bottom) } }
            /* Last, so it stands over all of it: the screen turns before the game opens. */
            .overlay { if opening { opener(size: full) } }
        }
        /* Long enough to cover the dragon's first frame and no longer. The five seconds
           it stood before were five seconds of a turning phone, asked of everyone whether
           or not they needed it; with nothing left to ask, the name rises as the cover
           goes rather than behind a wait. */
        .task {
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation(.easeOut(duration: 0.45)) { opening = false }
        }
        /* The game is the Play screen's, not the app's. Walk off to a lesson in the
           middle of a hand and the table used to play itself out behind you: you came
           back to discards you never saw, or to a hand that had already been won. It
           stands still now, and picks up where it stood when you come back. */
        .onChange(of: screen) { _, now in
            if now == .play { table.resume() } else { table.pause() }
        }
        /* The screen is a fixed frame, so left to itself SwiftUI makes room for the
           keyboard by sliding the whole thing off the top -- and sideways, where the
           keyboard is most of the height, that takes everything the reader was looking
           at with it. The screen stays where it is; the panel that owns a field takes
           the keyboard's height itself. This has to sit outside the reader, which is
           where the avoidance is applied. */
        .ignoresSafeArea(.keyboard)
        /* How far Larger Text is let run. Every size up to here the app lays out; past
           it the felt would be smaller than the tiles standing on it, so it holds. The
           ceiling is well over the 200% a reader is entitled to. */
        .dynamicTypeSize(...MG.largestType)
        /// the app opens on the home screen, so the table is standing still before it is ever seen
        .onAppear { Sound.load(); soundLevel = Sound.level; if screen != .play { table.pause() } }
        .onReceive(NotificationCenter.default.publisher(for: Sound.changed)) { _ in
            soundLevel = Sound.level
        }
        /* the menu always opens on its list, however it was left */
        .onChange(of: menuOpen) { _, open in if !open { menuSettings = false } }
        /* Signed in, the row is read once on the way in -- and the moment it puts
           something new in the store, the three places that read the store re-read it. */
        .task { if Account.configured { await account.pull() } }
        .onChange(of: account.landed) { _, _ in
            table.reload()
            learn.resume()
            Sound.load()
            soundLevel = Sound.level
        }
        /* Being put away is the one moment a save that is still waiting cannot wait. */
        .onChange(of: phase) { _, now in
            if now != .active { Task { await account.flush() } }
        }
    }

    // MARK: - the bar in the corner

    private enum BarButton { case sound, settings, back, on, again, restart, menu }

    /* One bar in the corner holding the menu and whatever the screen in front needs.
       44pt buttons in a white box with an 8pt corner, as the site has it. */
    private func topBar(chip: CGFloat) -> some View {
        /* Sound belongs to the game, which is the only screen that makes any. The
           school starts over instead, and the chat has only its own fresh start. */
        var buttons: [BarButton] = []
        if screen == .play { buttons += [.sound, .settings] }
        if screen == .learn { buttons += [.restart, .back, .on] }
        if screen == .chat { buttons.append(.again) }
        buttons.append(.menu)
        return bar(buttons, chip: chip) { which in
            switch which {
            case .sound:
                Sound.step()
                soundLevel = Sound.level
                Sound.clack()
            case .settings: settingsOpen = true
            case .back: learn.back()
            case .on: learn.on()
            case .again: chat.reset()
            case .restart: learn.restart()
            case .menu: menuOpen = true
            }
        }
    }

    private func bar(_ buttons: [BarButton], chip: CGFloat,
                     tap: @escaping (BarButton) -> Void) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(buttons.enumerated()), id: \.offset) { _, which in
                Button { tap(which) } label: {
                    glyph(for: which, size: chip * 0.42)
                        .frame(width: chip, height: chip)
                        .contentShape(Rectangle())
                }
                .foregroundStyle(Lacquer.ink)
                .disabled(which == .back && !learn.canGoBack)
                .opacity(which == .back && !learn.canGoBack ? 0.3 : 1)
                .accessibilityLabel(label(for: which))
            }
        }
        .background(.white, in: RoundedRectangle(cornerRadius: chip * 0.18, style: .continuous))
    }

    /* 42% of the button, which is what the stylesheet gives the svg */
    @ViewBuilder private func glyph(for which: BarButton, size: CGFloat) -> some View {
        switch which {
        case .sound: Glyph(paths: Icon.sound(level: soundLevel), size: size)
        case .settings: Glyph(paths: [Icon.gear], size: size,
                              circle: CGRect(x: 12 - 2.9, y: 12 - 2.9, width: 5.8, height: 5.8))
        case .back: Glyph(paths: Icon.back, size: size)
        case .on: Glyph(paths: Icon.on, size: size)
        case .again: Glyph(paths: Icon.again, size: size)
        case .restart: Glyph(paths: Icon.again, size: size)
        case .menu: Glyph(paths: Icon.menu, size: size)
        }
    }

    private func label(for which: BarButton) -> String {
        switch which {
        case .sound: ["Sound off", "Sound low", "Sound full"][soundLevel] + ", tap to change"
        case .settings: "Match settings"
        case .back: "Previous lesson"
        case .on: "Next lesson"
        case .again: "Start a new chat"
        case .restart: "Start the lessons again"
        case .menu: "Open menu"
        }
    }

    // MARK: - the way in

    /// a beat of flat lacquer over the launch, and then the name rises on it
    private func opener(size: CGSize) -> some View {
        Color.clear.lacquerGround(grain: false)
            .frame(width: size.width, height: size.height)
            .accessibilityHidden(true)
    }

    // MARK: - the full-screen menu

    private func link(_ title: String, size: CGFloat,
                      tap: @escaping () -> Void) -> some View {
        Button(title, action: tap)
            .font(MG.display(size))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(.white)
            /* line-height 1, which is what the page gives them. Left to the font's own
               the words stood a fifth of their height apart for no reason. */
            .frame(height: size, alignment: .center)
    }

    private func menu(width w: CGFloat, height h: CGFloat, floor: CGFloat) -> some View {
        /* The menu's words are the page's title, and they should fill the screen they are
           on rather than sit in the corner of it. A flat cap off the height left a phone
           held sideways with small words and an empty half, because it did not know how
           many lines it was pricing: the cap is what one line may take if the stack is to
           come to about six sevenths of the height, so four words are set larger than five.
           The width's share is the page's 11vw lifted to 17: that figure was written for a
           window wider than it is tall, and taken off the short side of a phone held
           upright it set the words at under half the width with the rest left empty. The
           longest of them shrinks itself to fit where it has to. */
        let items = Screen.allCases.count + (Account.configured ? 1 : 0)
        /* Upright the words were cut off the width at a figure that left a third of the
           line empty, and the height had room to spare. They are the page's title and
           should fill the screen they are on. Sideways the height still binds, so this
           is a change the long way up only; a word too long for the line scales itself
           down rather than breaking, which is what the floor below is for. */
        /* The share of the width is set by the longest of these words, not by the
           shortest. At a fifth and a bit, ASK THE COACH ran to within a fortieth of the
           margin -- close enough that it read as touching the edge, and on a narrower
           phone, or at a larger text size, the H would have been squeezed outright. */
        let size = min(max(36, w * 0.193), h * 0.86 / (CGFloat(items) * 1.12))
        return ZStack(alignment: .topTrailing) {
            Color.clear.lacquerGround()
            VStack(alignment: .leading, spacing: 0) {
                Spacer(minLength: 0)
                /* Pressing the fifth one takes the menu over rather than opening
                   something beside it, as it does on the web: the links step aside and
                   the panel stands where they were. */
                if menuSettings {
                    AccountBlock(back: { menuSettings = false })
                } else {
                    VStack(alignment: .leading, spacing: size * 0.12) {   // off the words, not the glass
                        ForEach(Screen.allCases, id: \.self) { item in
                            link(item.title, size: size) {
                                screen = item
                                menuOpen = false
                            }
                        }
                        /* With no project behind it there is no account anywhere in the
                           app, and the menu is the four screens it always was. */
                        if Account.configured {
                            link("SETTINGS", size: size) { menuSettings = true }
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            /* Ranged left, as the page sets them. */
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            /* The words are centred in what the reader calls the screen, which stops
               short of the home indicator: sideways that left a half-inch more red
               under the last word than over the first. They are centred on the glass
               the reader actually sees instead. */
            .offset(y: floor / 2)
            /* Out to the same margin the corner bar stands on. This frame is already
               inside the safe area, so taking `edge` again on top held the words a
               thumb's width clear of the glass -- the very thing the bar came out of. */
            .padding(.horizontal, min(w, h) * 0.045)

            Button { menuOpen = false } label: {
                Glyph(paths: Icon.close, size: chip(w, h) * 0.42)
                    .frame(width: chip(w, h), height: chip(w, h))
                    .background(.white, in: RoundedRectangle(cornerRadius: chip(w, h) * 0.18,
                                                             style: .continuous))
            }
            .foregroundStyle(Lacquer.ink)
            /* in the same corner the menu button it replaces stands in, and set down
               the same way round */
            .padding(.top, min(w, h) * 0.045 + (w > h ? MG.sideDrop : 0))
            .padding(.trailing, min(w, h) * 0.045)
            .accessibilityLabel("Close menu")
        }
    }
}

/* The hero: the name, nothing else. 23.3vw of Instrument Serif on two lines, with the
   gold dragon swimming across the join. */
struct HeroView: View {
    /// what the wordmark is sized from -- the same inset width the other screens use
    let width: CGFloat
    let height: CGFloat
    /// the glass itself, which the dragon swims to the edge of
    let glass: CGSize
    /// where the middle of this view falls on that glass
    let heart: CGPoint
    /* True while the turn-your-phone screen is still over this one. The letters rise
       once, and behind it nobody would see them do it. */
    var hold = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// the letters as a picture, for the scene to hold the dragon behind them
    @State private var mask: String?
    /// the letters are below the line until this turns over, and then they rise
    @State private var risen = false
    /* The scene is hung a beat after the first frame. Building a web view and handing it
       the sculpt is work on the main thread, and done while the window is still being
       drawn it is work the opening frame waits on. Nobody sees the dragon in that beat
       anyway: the letters have not finished rising. */
    @State private var staged = false

    /* Upright the name is the only thing on the screen and had a third of the width
       standing empty either side of it. Sideways it is the height that binds -- two
       lines and an eyebrow in a short window -- so the long way up gets the larger
       figure and the long way round keeps the web's own. */
    private var size: CGFloat { width * (height > width ? 0.28 : 0.233) }

    /* How far the glass's middle is from this view's. The hero is laid out inside the
       safe area like every other screen, so a stage that only filled it stopped short of
       the glass and left a red band down each side with the dragon turning inside it. */
    private var drift: CGSize {
        CGSize(width: glass.width / 2 - heart.x, height: glass.height / 2 - heart.y)
    }

    var body: some View {
        ZStack {
            /* Centred on the glass, not on the safe area. The hero is laid out inside
               the insets like every other screen, and sideways the indicator takes a
               strip off the foot while the head gives nothing back -- so letters
               centred in that rect sit a little above the middle of the screen the
               eye is actually measuring. The scene already swims on the glass; the
               name stands on it too. */
            wordmark(flat: false)
                .offset(x: drift.width,
                        y: drift.height + (width > height ? MG.sideDrop : 0))
            /* Over the letters, as z-index:3 puts the frame on the page -- and over is
               not in front: the scene is given the letters as depth and keeps the whole
               creature on one side of the type, swapping sides only while no part of it
               is crossing one. Gone altogether under reduced motion, which is what the
               stylesheet does with it. */
            if !reduceMotion && staged {
                DragonStage(mask: mask)
                    .frame(width: glass.width, height: glass.height)
                    .offset(x: drift.width, y: drift.height)
                    .allowsHitTesting(false)
            }
        }
        .frame(width: width, height: height)
        .accessibilityElement()
        .accessibilityLabel("Hong Kong Mahjong Coach")
        .task(id: "\(glass.width)x\(glass.height)x\(width)") { mask = letters() }
        .task { staged = true }
        .onAppear { if !hold { risen = true } }
        .onChange(of: hold) { _, still in if !still { risen = true } }
    }

    private func wordmark(flat: Bool) -> some View {
        /* The edition line stands in the stack with the two words, so what is centred on
           the glass is the whole name and not only the part of it set in display type.
           It hung off the top as an overlay before, taking no room, which centred
           MAHJONG COACH and left HONG KONG above the middle rather than in it. */
        VStack(spacing: 0) {
            edition(flat: flat).fixedSize().padding(.bottom, size * 0.11)
            line("MAHJONG", size: size, from: 0, flat: flat)
            line("COACH", size: size, from: 7, flat: flat)
        }
    }

    /* 香港 . HONG KONG, the mark the site keeps in its header. It comes up with the
       name, a touch ahead of the first letter, and goes into the mask with it so the
       dragon passes behind the whole wordmark and not across this line. White in the
       mask, where the picture means letter rather than colour. */
    private func edition(flat: Bool) -> some View {
        let up = flat || risen
        return Text("\u{9999}\u{6E2F} \u{00B7} HONG KONG")
            .eyebrow(size: size * 0.13)
            .foregroundStyle(flat ? Color.white : Lacquer.warm)
            .offset(y: up ? 0 : size * 0.5)
            .opacity(up ? 1 : 0)
            .animation(flat ? nil
                       : .timingCurve(0.16, 1, 0.3, 1, duration: Self.riseDur)
                           .delay(Self.riseFrom),
                       value: risen)
            .shadow(color: flat ? .clear : Color(red: 32/255, green: 2/255, blue: 0).opacity(0.42),
                    radius: 8, y: 5)
    }

    /* The scene cannot see the wordmark -- on the site because the letters are in the
       page outside its frame, here because they are not in a page at all. Either way it
       is handed a picture of them: white where a letter is, nothing elsewhere, at the
       size and place they are actually drawn on the glass, since that is the canvas the
       scene lays it over. Rendering the very view that is on screen is what keeps the two
       in step; measuring the type twice would not. The shadows are left off, or their
       soft edge would be read as more letter than there is. */
    @MainActor private func letters() -> String? {
        let page = ZStack {
            Color.clear
            wordmark(flat: true)
                .position(x: glass.width / 2,
                          y: glass.height / 2 + (width > height ? MG.sideDrop : 0))
        }
        .frame(width: glass.width, height: glass.height)
        let render = ImageRenderer(content: page)
        render.scale = min(UIScreen.main.scale, 2)   // the page caps its own at 2 as well
        render.isOpaque = false
        guard let png = render.uiImage?.pngData() else { return nil }
        return "data:image/png;base64," + png.base64EncodedString()
    }

    /* The page sets the name a letter at a time, which throws away the font's own kerning,
       and then hands three pairs the space back by hand. Setting it the same way here is
       what makes the two wordmarks the same width to the pixel. */
    private static let kern: [String: CGFloat] = ["MA": 0.063, "AH": 0.058, "HJ": 0.03]

    /* The page's figures are 0.15s before the first letter, 45ms between them and 0.9s
       for each to come up -- a second and a half in all. On the page that runs over a
       page that is already there; here it runs over an empty window at the end of a
       cold launch, so the whole of it is time spent looking at plain red. Shortened to
       about half, which keeps the letters rising one after another and takes most of
       the wait out. The two words are one run of twelve, which is why COACH is counted
       from seven rather than starting again. */
    private static let riseFrom = 0.06, riseStep = 0.03, riseDur = 0.5

    private func line(_ word: String, size: CGFloat, from: Int, flat: Bool = false) -> some View {
        let letters = Array(word)
        let up = flat || risen
        return HStack(spacing: 0) {
            ForEach(Array(letters.enumerated()), id: \.offset) { i, ch in
                Text(String(ch))
                    .font(MG.display(size))
                    /* each letter starts a line and a tenth below where it belongs */
                    .offset(y: up ? 0 : size * 1.1)
                    .opacity(up ? 1 : 0)
                    .animation(flat ? nil
                               : .timingCurve(0.16, 1, 0.3, 1, duration: Self.riseDur)
                                   .delay(Self.riseFrom + Double(from + i) * Self.riseStep),
                               value: risen)
                    /* The letters are drawn close by pulling each one's neighbour in,
                       not by shortening the letter. Tracked instead -- and tracking is
                       negative here -- a letter's box came out narrower than the letter,
                       and because each one is faded and lifted on its own it is drawn
                       into a layer of that size: the A's right foot, which flares past
                       the width the font advances by, was sliced off square against the
                       red while its left foot kept its serif. The padding goes outside
                       the rise, so what is drawn is the whole letter and only the space
                       after it is taken in. The line comes to the same width either way,
                       which is what keeps it level with the page's. */
                    .padding(.trailing, -0.045 * size)
                    .padding(.leading, i == 0 ? 0
                             : (Self.kern[String(letters[i - 1]) + String(ch)] ?? 0) * size)
            }
        }
        .foregroundStyle(.white)
        .frame(height: size * 0.98, alignment: .center)
        /* What hides a letter until it has risen into the line. The box is let out on
           every side bar the one that matters, because the word's shadow falls 10 below
           it with a 13 blur and a clip on the line itself would cut that off square. */
        .mask {
            Rectangle()
                .padding(.top, -size * 0.5)
                .padding(.horizontal, -size * 0.5)
                .padding(.bottom, -48)
        }
        .shadow(color: flat ? .clear : Color(red: 32/255, green: 2/255, blue: 0).opacity(0.42),
                radius: 13, y: 10)
        .shadow(color: flat ? .clear : Color(red: 32/255, green: 2/255, blue: 0).opacity(0.3),
                radius: 2, y: 2)
    }
}
