import AVFoundation

/* The tiles are not recordings: the knock is synthesised, so the app carries no audio
   files and every tile lands at a slightly different pitch. The sound itself is the web
   page's, built by Knock from play/sound.mjs's own figures -- see the note there. A run
   of them is rendered at start-up and one is picked per tile, which is what keeps the
   pitch wandering; a single buffer replayed would be the loop the page takes care to
   avoid, and is what this file used to do. */
@MainActor
enum Sound {
    /// 0 silent, 1 soft, 2 full -- the control steps up and wraps, as it does on the web
    static var level = 2 {
        didSet {
            UserDefaults.standard.set(level, forKey: "mahjong-sound")
            if level != oldValue {
                Account.shared.push(.sound)
                NotificationCenter.default.post(name: Sound.changed, object: nil)
            }
        }
    }

    /// so the glyph in the bar redraws when the phone's own volume moves the setting
    static let changed = Notification.Name("mahjong-sound-changed")

    private static let engine = AVAudioEngine()
    private static let player = AVAudioPlayerNode()
    /// the same knock at a handful of pitches, so no two tiles in a row are identical
    private static var knocks: [AVAudioPCMBuffer] = []
    private static var started = false
    private static let speech = AVSpeechSynthesizer()

    static func load() {
        level = UserDefaults.standard.object(forKey: "mahjong-sound") as? Int ?? 2
        /* The audio session is switched on a beat later. Bringing one up is a tenth of a
           second and more on the main thread, and done while the opening frame is going
           up it is a tenth of a second of plain red. Nothing can be played before the
           first frame anyway, and the glyph only needs the figure read above. */
        Task { @MainActor in watchDevice() }
    }

    /* Turning the phone's own volume down should show on the glyph, not just in the
       loudness: the setting follows the hardware keys as well as the tap. */
    private static var watcher: NSKeyValueObservation?
    /// what the hardware last read, so an echo of the same figure is not a change
    private static var heard: Float = -1

    private static func watchDevice() {
        guard watcher == nil else { return }
        /* The session is set up and switched on here, before anyone is listening for
           the volume. Left until the first clack, it reported a figure of its own as
           it came up, and that was taken for the player reaching for the keys. */
        let session = AVAudioSession.sharedInstance()
        /* .playback, not .ambient. Ambient is silenced by the side switch, so on a phone
           kept on silent the table was mute however the glyph was set -- while the same
           sounds play from the web page, because a browser does not use that category.
           The app has its own three-step control, so the player can still shut it up. */
        try? session.setCategory(.playback, options: [.mixWithOthers])
        try? session.setActive(true, options: [])
        heard = session.outputVolume
        watcher = session.observe(\.outputVolume, options: [.new]) { _, change in
            guard let v = change.newValue else { return }
            Task { @MainActor in apply(v) }
        }
    }

    /// when the player last said so themselves
    private static var chosen = Date.distantPast

    /// the player's own tap: the setting steps up and wraps
    static func step() {
        level = (level + 1) % 3
        chosen = Date()
        heard = AVAudioSession.sharedInstance().outputVolume
    }

    /* The keys move the setting; what the app is set to otherwise is the player's own
       choice and is left alone. Starting the audio engine reports a volume of its own
       a moment later, and taking that for a turn of the knob undid the very tap that
       had started it. */
    private static func apply(_ volume: Float) {
        guard abs(volume - heard) > 0.001 else { return }
        heard = volume
        guard Date().timeIntervalSince(chosen) > 1.5 else { return }
        /// silent below a whisper, soft up to half, full above it
        let want = volume < 0.01 ? 0 : (volume < 0.5 ? 1 : 2)
        if want != level { level = want }
    }

    private static func start() {
        guard !started else { return }
        started = true
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        knocks = render(format: format)
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        try? engine.start()
        player.play()
    }

    /* Eight of them. The page re-rolls the filter and the body on every hit, which a
       pre-rendered buffer cannot do; eight is enough that a wash does not repeat audibly
       and few enough to build in the moment before the first tile lands. */
    private static func render(format: AVAudioFormat) -> [AVAudioPCMBuffer] {
        let rate = format.sampleRate
        let noise = Knock.noise(rate: rate)
        return (0..<8).compactMap { _ in
            let samples = Knock.samples(rate: rate, noise: noise,
                                        cutoff: Knock.wanderedCutoff(),
                                        body: Knock.wanderedBody())
            guard !samples.isEmpty,
                  let buffer = AVAudioPCMBuffer(pcmFormat: format,
                                                frameCapacity: AVAudioFrameCount(samples.count)),
                  let channel = buffer.floatChannelData?[0] else { return nil }
            buffer.frameLength = AVAudioFrameCount(samples.count)
            for i in samples.indices { channel[i] = samples[i] }
            return buffer
        }
    }

    private static func play(_ pick: () -> AVAudioPCMBuffer?, gain: Float) {
        guard level > 0 else { return }
        /* The engine is started before the tile is picked up, not after. start() is what
           builds the buffers, so reading one first meant the very first clack found
           nothing there, turned back, and never started anything -- and every clack
           after it found nothing for the same reason. The table was mute from launch,
           and silently so: there is no error in a sound that is never asked for. */
        start()
        guard let buffer = pick() else { return }
        /// the page's loud(): level over two, so soft is half and full is all of it
        player.volume = gain * (level == 1 ? 0.5 : 1)
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
    }

    /// a tile landing on the table, at the page's own full strength
    static func clack(_ strength: Float = 1) { play({ knocks.randomElement() }, gain: strength) }

    /* A set going face up says nothing. The page lays three knocks down under the call
       and then switches them off -- MELD_SILENT in sound.mjs -- because the call carries
       the moment on its own and the knocks only made it busier. The app was still
       knocking here, which the page has not done for some time. */
    static func meld() { }

    /// the tiles pushed around between hands
    static func wash(seconds: Double = 2.6) {
        guard level > 0 else { return }
        let until = Date().addingTimeInterval(seconds)
        func again() {
            guard Date() < until else { return }
            clack(Float.random(in: 0.35...0.85))
            DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(Int.random(in: 40...150))) {
                MainActor.assumeIsolated { again() }
            }
        }
        again()
    }

    /// the call said out loud, the way it is at a table
    /* The calls themselves, as the page speaks them. A device with a Cantonese voice
       says the call: 上, 碰, 槓, and 麻雀 for a win. With no such voice the word is said
       in English -- and there the win is "Mahjong", which is what is called across a
       real table. The app had been announcing it as "Win", which is the name of the
       button, not the call. */
    private static let calls = ["Chow": "\u{4e0a}", "Pung": "\u{78b0}",
                                "Kong": "\u{69d3}", "Win": "\u{9ebb}\u{96c0}"]

    /* The page lists the women's voices by name, the device not labelling them: Sinji
       speaks Cantonese, Tingting and Meijia Mandarin. Cantonese first, since these are
       Cantonese calls, and any Chinese voice before none at all. */
    private static let voice: AVSpeechSynthesisVoice? = {
        let all = AVSpeechSynthesisVoice.speechVoices()
        let cantonese = all.filter { $0.language.hasPrefix("zh-HK") }
        let chinese = cantonese.isEmpty ? all.filter { $0.language.hasPrefix("zh") } : cantonese
        let women = try? Regex("(?i)sin-?ji|ting-?ting|mei-?jia|xiao|yun-?yun|hui-?hui")
        return chinese.first { v in women.map { v.name.contains($0) } ?? false } ?? chinese.first
    }()

    static func say(_ word: String) {
        guard level > 0 else { return }
        let spoken = voice != nil ? (calls[word] ?? word)
                                  : (word == "Win" ? "Mahjong" : word)
        let line = AVSpeechUtterance(string: spoken)
        if let voice { line.voice = voice }
        line.rate = 0.46
        /// a shade above the voice's own, as the page asks for
        line.pitchMultiplier = 1.04
        line.volume = level == 1 ? 0.5 : 0.9
        /// a second call cuts the first off rather than queueing behind it, as on the page
        speech.stopSpeaking(at: .immediate)
        speech.speak(line)
    }
}
