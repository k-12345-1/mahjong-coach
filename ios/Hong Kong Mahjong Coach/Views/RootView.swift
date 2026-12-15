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
    /// the turn-your-screen card, up while the phone really is being held upright
    @State private var upright = false
    /* And up on its own for the first five seconds of every launch, held or not. The
       game only ever stands sideways, so the turn is the first thing it asks for, and
       it asks before the name rather than only of the people it catches holding the
       phone the wrong way. Nothing is played over it. */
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
                             hold: opening || upright)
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
                    ZStack(alignment: .topTrailing) {
                        switch screen {
                        case .home, .play: EmptyView()
                        case .learn: LearnView(state: $learn, onPlay: { screen = .play },
                                                   width: wide, screen: glass)
                        case .chat: ChatView(state: $chat, width: wide, floor: edge.bottom)
                        }
                    }
                    .frame(width: wide, height: h)
                    /// the top and foot keep the writing margin; the sides do not
                    .padding(EdgeInsets(top: edge.top, leading: 0,
                                        bottom: edge.bottom, trailing: 0))
                }

                /* Out here rather than inside the inset content, so it sits where the
                   corner is rather than where the writing starts. */
                Group {
                    if screen == .home {
                        bar([.menu]) { _ in menuOpen = true }
                    } else {
                        topBar
                    }
                }
                .padding(.top, near).padding(.trailing, near)
            }
            .frame(width: full.width, height: full.height)
            .overlay { if settingsOpen { SettingsCard { settingsOpen = false } } }
            .overlay { if menuOpen { menu(width: full.width, height: full.height) } }
            /* Last, so it stands over all of it: the screen turns before the game opens. */
            .overlay { if opening || upright { opener(size: full) } }
        }
        /* Five seconds on every launch, whichever way the phone is being held, and the
           name rises behind it as it goes rather than standing there already up. The
           card was cut back to a reply to the device -- shown only to someone actually
           holding the phone upright -- and that is still what keeps it up past the five
           seconds, below. The app is landscape only, so the window comes up sideways
           however the phone is lying and says nothing about how it is being held: the
           device itself is asked. */
        .task {
            try? await Task.sleep(for: .seconds(5))
            withAnimation(.easeOut(duration: 0.45)) { opening = false }
        }
        .task {
            UIDevice.current.beginGeneratingDeviceOrientationNotifications()
            /* The first reading is not in the instant generation starts -- the device
               has to take one, and until it has, how the phone is held is simply not
               known. Waited for, up to a second; a device that never answers at all,
               which is the simulator, is left alone rather than shown the card. */
            for _ in 0..<10 {
                if UIDevice.current.orientation != .unknown { break }
                try? await Task.sleep(for: .milliseconds(100))
            }
            withAnimation(.easeOut(duration: 0.3)) {
                upright = UIDevice.current.orientation.isPortrait
            }
        }
        .onReceive(NotificationCenter.default.publisher(
            for: UIDevice.orientationDidChangeNotification)) { _ in
            withAnimation(.easeOut(duration: 0.45)) {
                upright = UIDevice.current.orientation.isPortrait
            }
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
    private var topBar: some View {
        /* Sound belongs to the game, which is the only screen that makes any. The
           school starts over instead, and the chat has only its own fresh start. */
        var buttons: [BarButton] = []
        if screen == .play { buttons += [.sound, .settings] }
        if screen == .learn { buttons += [.restart, .back, .on] }
        if screen == .chat { buttons.append(.again) }
        buttons.append(.menu)
        return bar(buttons) { which in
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

    private func bar(_ buttons: [BarButton], tap: @escaping (BarButton) -> Void) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(buttons.enumerated()), id: \.offset) { _, which in
                Button { tap(which) } label: {
                    glyph(for: which)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .foregroundStyle(Lacquer.ink)
                .disabled(which == .back && !learn.canGoBack)
                .opacity(which == .back && !learn.canGoBack ? 0.3 : 1)
                .accessibilityLabel(label(for: which))
            }
        }
        .background(.white, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    @ViewBuilder private func glyph(for which: BarButton) -> some View {
        /* 42% of the button, which is what the stylesheet gives the svg */
        let size: CGFloat = 44 * 0.42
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

    /* Five seconds of lacquer with a phone turning on it, then the name. The game only
       ever stands sideways, so the turn is the first thing it asks for. */
    private func opener(size: CGSize) -> some View {
        ZStack {
            Color.clear.lacquerGround(grain: false)
            Glyph(paths: Icon.rotate, strokeWidth: 1.1, size: min(size.width, size.height) * 0.26)
                .foregroundStyle(.white)
        }
        .frame(width: size.width, height: size.height)
        .accessibilityElement()
        .accessibilityLabel("Turn your device sideways. Mahjong Coach opens in a moment.")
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

    private func menu(width w: CGFloat, height h: CGFloat) -> some View {
        /* The menu's words are the page's title. In landscape the short side is the height,
           so the size is taken mostly off it -- bigger than the old 9vh cap, which shrank the
           words when the screen turned. */
        let size = min(max(44, w * 0.11), h * 0.17)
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
                    VStack(alignment: .leading, spacing: w * 0.012) {   // gap: 1.2vw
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
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            /* Out to the same margin the corner bar stands on. This frame is already
               inside the safe area, so taking `edge` again on top held the words a
               thumb's width clear of the glass -- the very thing the bar came out of. */
            .padding(.horizontal, min(w, h) * 0.045)

            Button { menuOpen = false } label: {
                Glyph(paths: Icon.close, size: 44 * 0.42)
                    .frame(width: 44, height: 44)
                    .background(.white, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .foregroundStyle(Lacquer.ink)
            /* in the same corner the menu button it replaces stands in */
            .padding(.top, min(w, h) * 0.045).padding(.trailing, min(w, h) * 0.045)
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

    private var size: CGFloat { width * 0.233 }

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
            wordmark(flat: false).offset(x: drift.width, y: drift.height)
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
        .accessibilityLabel("Mahjong Coach")
        .task(id: "\(glass.width)x\(glass.height)x\(width)") { mask = letters() }
        .task { staged = true }
        .onAppear { if !hold { risen = true } }
        .onChange(of: hold) { _, still in if !still { risen = true } }
    }

    private func wordmark(flat: Bool) -> some View {
        VStack(spacing: 0) {
            line("MAHJONG", size: size, from: 0, flat: flat)
            line("COACH", size: size, from: 7, flat: flat)
        }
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
            wordmark(flat: true).position(x: glass.width / 2, y: glass.height / 2)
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
                    .tracking(-0.045 * size)
                    .padding(.leading, i == 0 ? 0
                             : (Self.kern[String(letters[i - 1]) + String(ch)] ?? 0) * size)
                    /* each letter starts a line and a tenth below where it belongs */
                    .offset(y: up ? 0 : size * 1.1)
                    .opacity(up ? 1 : 0)
                    .animation(flat ? nil
                               : .timingCurve(0.16, 1, 0.3, 1, duration: Self.riseDur)
                                   .delay(Self.riseFrom + Double(from + i) * Self.riseStep),
                               value: risen)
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
