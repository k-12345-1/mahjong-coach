import SwiftUI

enum Screen: String, CaseIterable {
    case home, play, learn, chat
    /// the labels the game shell's own menu uses
    var title: String {
        switch self {
        case .home: "HOME"
        case .play: "PLAY"
        case .learn: "LEARN TO PLAY"
        case .chat: "MAHJONG GPT"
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
    /// the turn-your-screen card that stands in front of the game for its first five seconds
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
            let h = full.height - edge.top - edge.bottom
            ZStack(alignment: .topTrailing) {
                /* The hero stands on the flat lacquer; everything else has the grain
                   over it, exactly as the two stylesheets have it. The ground is not
                   inset -- only the things standing on it are. */
                Color.clear.lacquerGround(grain: screen != .home)

                ZStack(alignment: .topTrailing) {
                    switch screen {
                    case .home: HeroView(width: w, height: h)
                    case .play: TableView(settingsOpen: $settingsOpen)
                    case .learn: LearnView(state: $learn, width: w)
                    case .chat: ChatView(state: $chat, width: w, floor: edge.bottom)
                    }

                }
                .frame(width: w, height: h)
                .padding(edge)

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
            .overlay { if menuOpen { menu(width: full.width, height: full.height, edge: edge) } }
            /* Last, so it stands over all of it: the screen turns before the game opens. */
            .overlay { if opening { opener(size: full) } }
        }
        .task {
            try? await Task.sleep(for: .seconds(5))
            withAnimation(.easeOut(duration: 0.45)) { opening = false }
        }
        /* The screen is a fixed frame, so left to itself SwiftUI makes room for the
           keyboard by sliding the whole thing off the top -- and sideways, where the
           keyboard is most of the height, that takes everything the reader was looking
           at with it. The screen stays where it is; the panel that owns a field takes
           the keyboard's height itself. This has to sit outside the reader, which is
           where the avoidance is applied. */
        .ignoresSafeArea(.keyboard)
        .onAppear { Sound.load(); soundLevel = Sound.level }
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

    private enum BarButton { case sound, settings, back, on, again, menu }

    /* One bar in the corner holding the menu and whatever the screen in front needs.
       44pt buttons in a white box with an 8pt corner, as the site has it. */
    private var topBar: some View {
        var buttons: [BarButton] = [.sound]
        if screen == .play { buttons.append(.settings) }
        if screen == .learn { buttons += [.back, .on] }
        if screen == .chat { buttons.append(.again) }
        buttons.append(.menu)
        return bar(buttons) { which in
            switch which {
            case .sound:
                Sound.level = (Sound.level + 1) % 3
                soundLevel = Sound.level
                Sound.clack()
            case .settings: settingsOpen = true
            case .back: learn.back()
            case .on: learn.on()
            case .again: chat.reset()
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
        case .menu: "Open menu"
        }
    }

    // MARK: - the way in

    /* Five seconds of lacquer with a phone turning on it, then the name. The game only
       ever stands sideways, so the turn is the first thing it asks for. */
    private func opener(size: CGSize) -> some View {
        ZStack {
            Color.clear.lacquerGround(grain: false)
            Glyph(paths: Icon.rotate, strokeWidth: 1.5, size: min(size.width, size.height) * 0.26)
                .foregroundStyle(.white)
        }
        .frame(width: size.width, height: size.height)
        .accessibilityElement()
        .accessibilityLabel("Turn your device sideways. MahjongGPT opens in a moment.")
    }

    // MARK: - the full-screen menu

    private func link(_ title: String, size: CGFloat,
                      tap: @escaping () -> Void) -> some View {
        Button(title, action: tap)
            .font(MG.display(size))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(.white)
    }

    private func menu(width w: CGFloat, height h: CGFloat, edge: EdgeInsets) -> some View {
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
                    VStack(alignment: .leading, spacing: h * 0.022) {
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
            /* the links keep the same distance from the edge as everything else */
            .padding(.leading, edge.leading + 16).padding(.trailing, edge.trailing + 16)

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
    let width: CGFloat
    let height: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// the letters as a picture, for the scene to hold the dragon behind them
    @State private var mask: String?

    private var size: CGFloat { width * 0.233 }

    var body: some View {
        ZStack {
            wordmark(flat: false)
            /* Over the letters, as z-index:3 puts the frame on the page -- and over is
               not in front: the scene is given the letters as depth and keeps the whole
               creature on one side of the type, swapping sides only while no part of it
               is crossing one. Gone altogether under reduced motion, which is what the
               stylesheet does with it. */
            if !reduceMotion {
                DragonStage(mask: mask)
                    .frame(width: width, height: height)
                    .allowsHitTesting(false)
            }
        }
        .frame(width: width, height: height)
        .accessibilityElement()
        .accessibilityLabel("MahjongGPT")
        .task(id: "\(width)x\(height)") { mask = letters() }
    }

    private func wordmark(flat: Bool) -> some View {
        VStack(spacing: 0) {
            line("MAHJONG", size: size, flat: flat)
            line("GPT", size: size, flat: flat)
        }
    }

    /* The scene cannot see the wordmark -- on the site because the letters are in the
       page outside its frame, here because they are not in a page at all. Either way it
       is handed a picture of them: white where a letter is, nothing elsewhere, at the
       size and place they are actually drawn. Rendering the very view that is on screen
       is what keeps the two in step; measuring the type twice would not. The shadows are
       left off, or their soft edge would be read as more letter than there is. */
    @MainActor private func letters() -> String? {
        let render = ImageRenderer(content: wordmark(flat: true)
            .frame(width: width, height: height))
        render.scale = min(UIScreen.main.scale, 2)   // the page caps its own at 2 as well
        render.isOpaque = false
        guard let png = render.uiImage?.pngData() else { return nil }
        return "data:image/png;base64," + png.base64EncodedString()
    }

    /* The page sets the name a letter at a time, which throws away the font's own kerning,
       and then hands four pairs the space back by hand. Setting it the same way here is
       what makes the two wordmarks the same width to the pixel. */
    private static let kern: [String: CGFloat] = ["MA": 0.063, "AH": 0.058, "HJ": 0.03, "PT": 0.02]

    private func line(_ word: String, size: CGFloat, flat: Bool = false) -> some View {
        let letters = Array(word)
        return HStack(spacing: 0) {
            ForEach(Array(letters.enumerated()), id: \.offset) { i, ch in
                Text(String(ch))
                    .font(MG.display(size))
                    .tracking(-0.045 * size)
                    .padding(.leading, i == 0 ? 0
                             : (Self.kern[String(letters[i - 1]) + String(ch)] ?? 0) * size)
            }
        }
        .foregroundStyle(.white)
        .frame(height: size * 0.98, alignment: .center)
        .shadow(color: flat ? .clear : Color(red: 32/255, green: 2/255, blue: 0).opacity(0.42),
                radius: 13, y: 10)
        .shadow(color: flat ? .clear : Color(red: 32/255, green: 2/255, blue: 0).opacity(0.3),
                radius: 2, y: 2)
    }
}
