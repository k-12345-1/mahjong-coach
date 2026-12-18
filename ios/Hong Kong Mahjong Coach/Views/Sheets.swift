import SwiftUI

/* Settings is the match panel the play screen otherwise keeps off the table: a card over
   the felt in the same lacquer the rest of the screen is in, on a #2a0500a8 scrim, with
   room beside it to tap the table and close it. */
struct SettingsCard: View {
    @Environment(Table.self) private var table
    var close: () -> Void

    var body: some View {
        @Bindable var table = table
        ZStack {
            Color(red: 42/255, green: 5/255, blue: 0).opacity(0.66)
                .ignoresSafeArea()
                .onTapGesture(perform: close)

            /* The card scrolls when it is taller than the glass. It never was at the
               sizes the page uses, so it was laid out as a block -- and with Larger
               Text turned up the Difficulty row went off the top and the button that
               starts a match went off the bottom, with no way to reach either. */
            GeometryReader { geo in
              ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                row("Difficulty") {
                    Picker("", selection: $table.settings.level) {
                        ForEach(Level.allCases, id: \.self) { Text($0.label).tag($0) }
                    }
                }
                row("Faan minimum") {
                    Picker("", selection: $table.settings.minFaan) {
                        ForEach([0, 1, 2, 3, 5], id: \.self) { Text("\($0)").tag($0) }
                    }
                }
                row("Between turns") {
                    Picker("", selection: $table.turnSeconds) {
                        ForEach([1.0, 3.0, 5.0, 7.0, 10.0], id: \.self) {
                            Text("\(Int($0)) second\($0 == 1 ? "" : "s")").tag($0)
                        }
                    }
                }
                HStack {
                    Text("Play with coach").font(MG.mono(11.7)).foregroundStyle(Lacquer.cream)
                    Spacer()
                    Toggle("", isOn: $table.coach).labelsHidden().tint(Lacquer.gold)
                }

                Text(table.settings.minFaan > 0
                     ? "A hand has to be worth \(table.settings.minFaan) faan before it can be declared, which is what makes the game about value rather than speed. A match is four rounds, East through North, and the deal passes each hand unless East wins it."
                     : "With no minimum any four sets and a pair can be declared, and the hand becomes a race. A match is four rounds, East through North, and the deal passes each hand unless East wins it.")
                    .webType(MG.display(13), lineHeight: 18.72, over: MG.uiDisplay(13))
                    .foregroundStyle(Lacquer.warm)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)

                Button {
                    table.newMatch()
                    close()
                } label: {
                    Text("Start new match")
                        .font(MG.mono(11))
                        .tracking(11 * 0.07)
                        .textCase(.uppercase)
                        .padding(.vertical, 9)
                        .padding(.horizontal, 13)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(Lacquer.cream, in: RoundedRectangle(cornerRadius: 5))
                        .foregroundStyle(Lacquer.deep)
                }
                .padding(.top, 4)
            }
                .padding(22)
                .frame(maxWidth: 420)
                .background(Color(red: 122/255, green: 3/255, blue: 0),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color(red: 1, green: 0.878, blue: 0.796).opacity(0.33))
                }
                .shadow(color: Color(red: 29/255, green: 3/255, blue: 0).opacity(0.48),
                        radius: 25, y: 18)
                /* The card keeps its own taps. The scroll view that holds it covers the
                   scrim behind, so without this the room beside the card stopped
                   closing the panel -- and with the close gesture alone, a tap on the
                   card's own words closed it too. */
                .onTapGesture { }
                .padding(.horizontal, 36)
                .padding(.vertical, 12)
                /// centred while it fits, and run from the top only once it does not
                .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .center)
                .contentShape(Rectangle())
                .onTapGesture(perform: close)
              }
              .scrollBounceBehavior(.basedOnSize)
              .scrollIndicators(.hidden)
            }
        }
    }

    private func row<Content: View>(_ title: String, @ViewBuilder control: () -> Content) -> some View {
        let name = Text(title).font(MG.mono(11.7)).foregroundStyle(Lacquer.cream)
        let picker = control()
            .pickerStyle(.menu)
            .tint(Lacquer.gold)
            .font(MG.mono(11.7))
            .fixedSize()
        /* Side by side while there is room for both, and the label over its control
           once there is not. Held in a row at every size, "Difficulty" was broken
           across two lines in the middle of the word. */
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) {
                name.fixedSize()
                Spacer(minLength: 0)
                picker
            }
            VStack(alignment: .leading, spacing: 4) {
                name.fixedSize()
                picker
            }
        }
    }
}

/* The review the coach offers once a hand is over: the same card, with the count of each
   hand and what the discards said about how it was played. */
/* The review stands under the board rather than over it: the hand it is talking about
   is the one just played, and reading it with the table covered up was reading it
   blind. `inline` is that placing -- on the felt's own ground, no sheet, no Done. */
struct ReviewSheet: View {
    @Environment(Table.self) private var table
    @Environment(\.dismiss) private var dismiss
    var inline = false
    var width: CGFloat = 0
    var close: (() -> Void)?

    var body: some View {
        if inline { panel.frame(maxWidth: width > 0 ? width : .infinity, alignment: .leading) }
        else {
            ZStack {
                Color.clear.lacquerGround()
                ScrollView { panel }
            }
        }
    }

    private var panel: some View {
        let reading = table.review()
        return VStack(alignment: .leading, spacing: 16) {
            /* No control up here: the table's own sound, settings and menu float at the
               top right of the glass, and anything the review puts there sits under
               them. The way out is at the foot, where the reading ends. */
            Text(table.match.winner == nil ? "Hand review" : "Match review")
                .webType(MG.display(23), lineHeight: 24.15, over: MG.uiDisplay(23))
                .tracking(-0.69)
                .foregroundStyle(Lacquer.cream)

            /* Your result, and nobody else's: the curtain has just read the
               other three seats out tile by tile, and a review is of your play. */
            Text(table.yourResult())
                .webType(MG.display(17), lineHeight: 24, over: MG.uiDisplay(17))
                .foregroundStyle(Lacquer.cream)
                .fixedSize(horizontal: false, vertical: true)

            /* Worst first, ten at the most, and each one is the hand it was about:
               a single tile out of context teaches nothing. */
            VStack(alignment: .leading, spacing: 12) {
                Text("What to work on").eyebrow().foregroundStyle(Lacquer.gold)
                Text("Your throw is ringed in red, the coach\u{2019}s in gold.")
                    .webType(MG.display(13), lineHeight: 18.72, over: MG.uiDisplay(13))
                    .foregroundStyle(Lacquer.warm)
                if reading.work.isEmpty {
                    note("Nothing went wrong worth a lesson: every throw was the one"
                       + " the coach would have made, or as good as.")
                }
                ForEach(reading.work) { faultCard($0) }
                if !reading.pattern.isEmpty {
                    Text(reading.pattern)
                        .webType(MG.display(17), lineHeight: 25, over: MG.uiDisplay(17))
                        .foregroundStyle(Lacquer.warm)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            /* What went well is a point of feedback like the others, and wears the
               same card -- there are simply no tiles to put in it. */
            VStack(alignment: .leading, spacing: 12) {
                Text("What went well").eyebrow().foregroundStyle(Lacquer.gold)
                ForEach(reading.well, id: \.self) { note($0) }
            }

            let every = table.reviewLines()
            if !every.isEmpty {
                /* The turn-by-turn list is still here for anyone who wants it,
                   folded away so it is not the first thing read. */
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(every, id: \.self) { line($0) }
                    }
                    .padding(.top, 6)
                } label: {
                    Text("Every discard and call").eyebrow().foregroundStyle(Lacquer.gold)
                }
                .tint(Lacquer.gold)
            }
            Text("The coach measures standard hand shape and suggests faan paths. Improving copies count unseen tiles, including tiles opponents may hold.")
                .webType(MG.display(13), lineHeight: 18.72, over: MG.uiDisplay(13))
                .foregroundStyle(Lacquer.warm)

            if inline, let close {
                Button("Close review") { close() }
                    .font(MG.mono(11))
                    .tracking(11 * 0.07)
                    .textCase(.uppercase)
                    .padding(.vertical, 9)
                    .padding(.horizontal, 13)
                    .frame(minHeight: 38)
                    .background(Lacquer.cream, in: Capsule())
                    .foregroundStyle(Lacquer.deep)
                    .padding(.top, 6)
            }
            if !inline {
                Button("Done") { dismiss() }
                    .font(MG.mono(11))
                    .tracking(11 * 0.07)
                    .textCase(.uppercase)
                    .padding(.vertical, 9)
                    .padding(.horizontal, 13)
                    .frame(minHeight: 38)
                    .background(Lacquer.cream, in: Capsule())
                    .foregroundStyle(Lacquer.deep)
                    .padding(.top, 6)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func line(_ text: String) -> some View {
        Text("· " + text)
            .webType(MG.display(16), lineHeight: 23, over: MG.uiDisplay(16))
            .foregroundStyle(Lacquer.say)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// a point of feedback with no tiles to show: the same card, the sentence alone
    private func note(_ text: String) -> some View {
        Text(text)
            .webType(MG.display(16), lineHeight: 23, over: MG.uiDisplay(16))
            .foregroundStyle(Lacquer.cream)
            .fixedSize(horizontal: false, vertical: true)
            .padding(13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Lacquer.cream.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Lacquer.gold.opacity(0.22), lineWidth: 1)
            }
    }

    /* One point of feedback: what it is called, the hand it was about, and the line it
       comes to. The hand is centred and whole, the tile that went out ringed in red and
       the one the coach wanted in gold -- the same two colours the table itself uses. */
    @ViewBuilder
    private func faultCard(_ f: Review.Fault) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 6) {
                Text(f.label).font(MG.mono(13)).tracking(13 * 0.08)
                    .textCase(.uppercase).foregroundStyle(Lacquer.gold)
                Text("· turn \(f.turn)").font(MG.mono(13)).tracking(13 * 0.06)
                    .textCase(.uppercase).foregroundStyle(Lacquer.warm)
            }
            if !f.tiles.isEmpty {
                /* Fourteen tiles across a phone: the row is given the width it has and
                   the tiles take an even share of it, down to a floor where they would
                   stop being readable and wrap instead. */
                let span = max(260, (width > 0 ? width : 360) - 66)
                let wide = min(40, (span - CGFloat(f.tiles.count - 1) * 3)
                                   / CGFloat(max(1, f.tiles.count)))
                HStack(spacing: 3) {
                    ForEach(f.tiles) { shown in
                        Image(Tiles.image(shown.tile))
                            .resizable().scaledToFit()
                            .frame(width: wide)
                            .opacity(shown.mark == .meld ? 0.55 : 1)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                            .overlay {
                                if let ring = ring(shown.mark) {
                                    /* a ring alone is lost against the red, so it carries a
                                       dark halo outside it, as the page gives it */
                                    RoundedRectangle(cornerRadius: 4).strokeBorder(ring, lineWidth: 2)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6)
                                                .strokeBorder(Lacquer.deep.opacity(0.85), lineWidth: 3)
                                                .padding(-3))
                                }
                            }
                            /* the tile that went out stands up out of the row, as a thrown
                               tile does on the felt */
                            .offset(y: shown.mark == .threw ? -7 : 0)
                            .zIndex(shown.mark == .plain || shown.mark == .meld ? 0 : 1)
                            .padding(.leading, shown.mark == .called || shown.mark == .passed ? 10 : 0)
                            .accessibilityLabel(Tiles.name(shown.tile))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 7)
            }
            Text(f.said)
                .webType(MG.display(18), lineHeight: 26, over: MG.uiDisplay(18))
                .foregroundStyle(Lacquer.cream)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Lacquer.cream.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Lacquer.gold.opacity(0.22), lineWidth: 1)
        }
    }

    private func ring(_ mark: Review.Mark) -> Color? {
        switch mark {
        case .threw: return Lacquer.flung
        case .coach, .called, .passed: return Lacquer.gold
        default: return nil
        }
    }
}
