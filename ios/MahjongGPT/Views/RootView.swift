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

                    /* The bar sits in the corner the margin already leaves it: its own
                       inset on top of that pushed it too far down and in. */
                    if screen == .home {
                        bar([.menu]) { _ in menuOpen = true }
                    } else {
                        topBar
                    }
                }
                .frame(width: w, height: h)
                .padding(edge)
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
            .padding(.top, edge.top).padding(.trailing, edge.trailing)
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

    /* Where the dragon rests when it is not swimming -- the place the page draws it. */
    private var mooring: CGPoint { CGPoint(x: width * 0.395, y: height * 0.497) }

    var body: some View {
        let size = width * 0.233
        ZStack {
            VStack(spacing: 0) {
                line("MAHJONG", size: size)
                line("GPT", size: size)
            }
            /* the dragon is drawn over the letters, as z-index:3 puts it on the page */
            if reduceMotion {
                dragon.position(mooring)
            } else {
                TimelineView(.animation) { slice in
                    let t = slice.date.timeIntervalSinceReferenceDate
                    let swim = swim(at: t)
                    dragon
                        .rotationEffect(.degrees(swim.tilt))
                        .position(swim.at)
                }
            }
        }
        .frame(width: width, height: height)
        .accessibilityElement()
        .accessibilityLabel("MahjongGPT")
    }

    private var dragon: some View {
        Image("hero-dragon")
            .resizable()
            .scaledToFit()
            .frame(width: width * 0.5435)
    }

    /* A long lap of the hero and back to the mooring, which the handoff's canvas rig
       describes: in from one side, across the title, up, and round again. The body is a
       rigid image here, so the swimming is in the path and the tilt that follows it --
       ponytail: no spine bend; the handoff's row-by-row mesh is the upgrade if it reads
       stiff. The lap is slow enough to sit behind reading the name. */
    private func swim(at time: TimeInterval) -> (at: CGPoint, tilt: Double) {
        let period = 19.0
        let u = (time.truncatingRemainder(dividingBy: period)) / period
        let turn = u * 2 * .pi
        /* an off-centre ellipse, leaning, so the lap is never a plain circle */
        let x = mooring.x + width * 0.150 * sin(turn) + width * 0.045 * sin(turn * 2)
        let y = mooring.y - height * 0.115 * cos(turn) + height * 0.038 * sin(turn * 3)
        /* the head leads: point along the way it is going, gently */
        let dx = width * 0.150 * cos(turn) * 2 + width * 0.090 * cos(turn * 2)
        let dy = height * 0.115 * sin(turn) * 2 + height * 0.114 * cos(turn * 3)
        return (CGPoint(x: x, y: y), atan2(dy, dx) * 9 / .pi)
    }

    /* The page sets the name a letter at a time, which throws away the font's own kerning,
       and then hands four pairs the space back by hand. Setting it the same way here is
       what makes the two wordmarks the same width to the pixel. */
    private static let kern: [String: CGFloat] = ["MA": 0.063, "AH": 0.058, "HJ": 0.03, "PT": 0.02]

    private func line(_ word: String, size: CGFloat) -> some View {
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
        .shadow(color: Color(red: 32/255, green: 2/255, blue: 0).opacity(0.42), radius: 13, y: 10)
        .shadow(color: Color(red: 32/255, green: 2/255, blue: 0).opacity(0.3), radius: 2, y: 2)
    }
}
