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
struct ReviewSheet: View {
    @Environment(Table.self) private var table
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let reading = table.review()
        ZStack {
            Color.clear.lacquerGround()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(table.match.winner == nil ? "Hand review" : "Match review")
                        .webType(MG.display(23), lineHeight: 24.15, over: MG.uiDisplay(23))
                        .tracking(-0.69)
                        .foregroundStyle(Lacquer.cream)

                    if !table.finalScores.isEmpty {
                        VStack(alignment: .leading, spacing: 7) {
                            ForEach(table.finalScores) { row in
                                HStack(alignment: .firstTextBaseline) {
                                    Text("\(row.mark)  \(row.name)")
                                        .font(MG.mono(12))
                                        .foregroundStyle(row.won ? Lacquer.gold : Lacquer.cream)
                                    Spacer()
                                    Text(row.score)
                                        .font(MG.mono(12))
                                        .foregroundStyle(Lacquer.warm)
                                }
                                if !row.note.isEmpty {
                                    Text(row.note)
                                        .webType(MG.display(13), lineHeight: 18.72, over: MG.uiDisplay(13))
                                        .foregroundStyle(Lacquer.warm)
                                }
                            }
                        }
                    }

                    /* Worst first, three at the most, and the tiles say it before the
                       words do: the tile that went out beside the tile that should have,
                       with one line under them at reading size. A player handed eleven
                       faults in footnote type goes away with none of them. */
                    VStack(alignment: .leading, spacing: 12) {
                        Text("What to work on").eyebrow().foregroundStyle(Lacquer.gold)
                        if reading.work.isEmpty {
                            line("Nothing went wrong worth a lesson: every throw was the one"
                               + " the coach would have made, or as good as.")
                        }
                        ForEach(reading.work) { faultCard($0) }
                        if !reading.pattern.isEmpty {
                            Text(reading.pattern)
                                .webType(MG.display(15), lineHeight: 22, over: MG.uiDisplay(15))
                                .foregroundStyle(Lacquer.warm)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    section("What went well", reading.well)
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
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func section(_ title: String, _ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).eyebrow().foregroundStyle(Lacquer.gold)
            ForEach(lines, id: \.self) { line($0) }
        }
    }

    private func line(_ text: String) -> some View {
        Text("· " + text)
            .webType(MG.display(14), lineHeight: 20.16, over: MG.uiDisplay(14))
            .foregroundStyle(Lacquer.say)
            .fixedSize(horizontal: false, vertical: true)
    }

    /* One fault: what it is called, the tiles it is about, and the line it comes to.
       The tile that went out is ringed in red and the one the coach wanted in gold, the
       same two colours the table itself uses for a throw and for the coach's pick. */
    @ViewBuilder
    private func faultCard(_ f: Review.Fault) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 6) {
                Text(f.label).font(MG.mono(11)).tracking(11 * 0.09)
                    .textCase(.uppercase).foregroundStyle(Lacquer.gold)
                Text("· turn \(f.turn)").font(MG.mono(11)).tracking(11 * 0.06)
                    .textCase(.uppercase).foregroundStyle(Lacquer.warm)
            }
            if !f.tiles.isEmpty {
                HStack(alignment: .bottom, spacing: 14) {
                    ForEach(Array(f.tiles.enumerated()), id: \.element.id) { i, shown in
                        if i > 0 {
                            Text("→").font(MG.mono(15)).foregroundStyle(Lacquer.warm)
                                .padding(.bottom, 26)
                                .accessibilityHidden(true)
                        }
                        VStack(spacing: 5) {
                            Image(Tiles.image(shown.tile))
                                .resizable().scaledToFit()
                                .frame(width: 52)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 6)
                                        .strokeBorder(i > 0 ? Lacquer.gold : Lacquer.threw, lineWidth: 2)
                                }
                            Text(shown.caption).font(MG.mono(10)).foregroundStyle(Lacquer.warm)
                            Text(shown.name)
                                .webType(MG.display(13), lineHeight: 16, over: MG.uiDisplay(13))
                                .foregroundStyle(Lacquer.cream)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            Text(f.coach.isEmpty ? f.told : f.told + " " + f.coach)
                .webType(MG.display(15), lineHeight: 22, over: MG.uiDisplay(15))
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
}
