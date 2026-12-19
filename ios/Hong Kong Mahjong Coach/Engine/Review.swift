import Foundation

/* ---- what went wrong, named -------------------------------------------------------
   The coach already says, at every one of your turns, which tile it would throw and
   why. A hand is therefore its own record: beside each tile you threw is the tile it
   wanted, and the difference between the two is the lesson. All this file does is name
   that difference and put the worst of them first.

   A fault comes out as the tiles it is about and a short line under them. The lesson is
   which tile went out instead of which, and two tiles side by side say that at a glance
   where the paragraph it used to be did not.

   It holds no tiles and no table, only the few numbers a decision was taken on. The
   page keeps the same file in play/review.mjs, kind for kind and word for word, so the
   two read a hand back the same way. */
enum Review {
    /* Tying on distance and losing a handful of draws is the quietest mistake in the
       game, and below four tiles it is noise rather than a lesson. */
    static let narrow = 4

    /* The order is the order they are worth hearing in, not the order they happen in: a
       hand that can no longer be declared is a different size of mistake from a wait a
       little narrower than it had to be. */
    enum Kind: String, CaseIterable {
        case dead, back, value, lane, call, narrow

        var rank: Int {
            switch self {
            case .dead: return 6
            case .back: return 5
            case .value: return 4
            case .lane: return 3
            case .call: return 2
            case .narrow: return 1
            }
        }
        var label: String {
            switch self {
            case .dead: return "Put the minimum out of reach"
            case .back: return "Stepped back from ready"
            case .value: return "Broke a value pair"
            case .lane: return "Threw the suit you were collecting"
            case .call: return "Opened the hand for nothing"
            case .narrow: return "Narrowed the wait"
            }
        }
    }

    /* One throw of yours, as it was measured at the moment the tile left the hand --
       afterwards the wall has moved on and the question cannot be asked again. */
    struct Throw {
        let tile: Int
        let best: Int
        let why: String
        let distance: Int
        let bestDistance: Int
        let copies: Int
        let bestCopies: Int
        let ceiling: Int
        let ceilingBefore: Int
        let minFaan: Int
        var brokePair = false
        /// the suit being collected, where this tile came out of it
        var laneSuit = ""
        /// the hand as it stood, the thrown tile included, and what was already down
        var hand: [Int] = []
        var melded: [Int] = []
    }

    /// what a tile in the hand was at that moment, if it was anything
    enum Mark { case plain, threw, coach, meld, called, passed }

    /// one tile of the hand the fault is about
    struct Shown: Identifiable {
        let id = UUID()
        let tile: Int
        var mark: Mark = .plain
        /* a tile's name is written in lower case everywhere else, but here it stands on
           its own under the tile rather than inside a sentence */
        var name: String {
            let said = Tiles.name(tile)
            return said.prefix(1).uppercased() + said.dropFirst()
        }
    }

    struct Fault: Identifiable {
        let id = UUID()
        let kind: Kind
        let label: String
        let turn: Int
        let cost: Int
        /// the hand as it stood, with the tiles that matter marked
        let tiles: [Shown]
        /// the whole of what there is to say about it
        let said: String
        /// the same, with the turn in front, for the plain list
        let line: String
    }

    private static func plural(_ n: Int, _ one: String, _ many: String) -> String {
        "\(n) \(n == 1 ? one : many)"
    }

    /* The hand as it stood at that moment, every tile of it, with the one that went out
       ringed and the one the coach wanted ringed differently. A single tile out of
       context teaches nothing: what you have to see is the hand you were choosing from. */
    private static func row(_ hand: [Int], _ melded: [Int],
                            threw: Int? = nil, coach: Int? = nil) -> [Shown] {
        var out: [Shown] = []
        var tookThrow = false, tookCoach = false
        for tile in hand {
            if !tookThrow, tile == threw { out.append(Shown(tile: tile, mark: .threw)); tookThrow = true }
            else if !tookCoach, let coach, tile == coach {
                out.append(Shown(tile: tile, mark: .coach)); tookCoach = true
            } else { out.append(Shown(tile: tile)) }
        }
        out.append(contentsOf: melded.map { Shown(tile: $0, mark: .meld) })
        return out
    }

    static func judge(_ d: Decision) -> Fault? {
        switch d.kind {
        case .discard: return d.thrown.flatMap { judge($0, turn: d.turn) }
        /* A call is judged on the one thing it cannot be taken back from: the set goes
           face up, and what it costs is counted in faan before it is counted in shape. */
        case .call:
            guard !d.efficient else { return nil }
            /* A call that puts the table's minimum out of reach is the same mistake as
               the throw that does it, and ranks with it: a hand that cannot be declared
               is the worst thing that can happen to one. */
            let kind: Kind = d.dead ? .dead : .call
            var tiles = row(d.hand, d.melded)
            if d.tile >= 0 { tiles.append(Shown(tile: d.tile, mark: .called)) }
            return Fault(kind: kind, label: kind.label, turn: d.turn,
                         cost: kind.rank * 1000 + (d.dead ? 999 : 100),
                         tiles: tiles, said: d.text,
                         line: "Turn \(d.turn): " + d.text)
        /* A pass is only a mistake where the coach, asked at that moment, said to take it. */
        case .pass:
            guard !d.advised.isEmpty else { return nil }
            let said = "Worth taking: " + d.advised + "."
            var tiles = row(d.hand, d.melded)
            if d.tile >= 0 { tiles.append(Shown(tile: d.tile, mark: .passed)) }
            return Fault(kind: .call, label: "Passed a set worth taking", turn: d.turn,
                         cost: Kind.call.rank * 1000 + 500,
                         tiles: tiles, said: said,
                         line: "Turn \(d.turn): you passed \(Tiles.name(d.tile)). " + said)
        }
    }

    static func judge(_ t: Throw, turn: Int) -> Fault? {
        let tiles = row(t.hand, t.melded, threw: t.tile, coach: t.tile == t.best ? nil : t.best)
        let coach = t.tile == t.best ? ""
            : "It wanted \(Tiles.name(t.best)): \(t.why)."
        /* The tiles say which one went out and which was wanted; the words say why. */
        func say(_ kind: Kind, _ weight: Int, _ told: String) -> Fault {
            let said = told + (coach.isEmpty ? "" : " " + coach)
            return Fault(kind: kind, label: kind.label, turn: turn,
                         cost: kind.rank * 1000 + min(999, weight),
                         tiles: tiles, said: said,
                         line: "Turn \(turn): you threw \(Tiles.name(t.tile)). " + said)
        }

        if t.minFaan > 0 && t.ceilingBefore >= t.minFaan && t.ceiling < t.minFaan {
            return say(.dead, 999, "The last route to \(t.minFaan) faan went with it, and a"
                     + " hand under the minimum cannot be declared at all.")
        }
        if t.distance > t.bestDistance {
            return say(.back, (t.distance - t.bestDistance) * 200,
                       plural(t.distance - t.bestDistance, "step", "steps")
                       + " further from ready than it had to be.")
        }
        if t.brokePair && t.minFaan > 0 {
            return say(.value, 300, "That pair was the cheapest faan on the table, and it is broken now.")
        }
        if !t.laneSuit.isEmpty {
            return say(.lane, 200, "It came out of the \(t.laneSuit) you were collecting.")
        }
        if t.bestCopies - t.copies >= narrow {
            return say(.narrow, t.bestCopies - t.copies,
                       "It leaves " + plural(t.copies, "tile", "tiles")
                       + " that improve the hand, where the gold one"
                       + " would have left \(t.bestCopies).")
        }
        return nil
    }

    struct Reading {
        var well: [String]
        var work: [Fault]
        var pattern: String
        var faults: Int
        var read: Int
        var hands: Int
        var clear: Bool
    }

    /* The hand read back as it went for YOU. The table's own closing line names every
       seat's score; this one does not. A review is of your play, and a column of other
       people's results at the head of it is the first thing the eye stops on. */
    static func result(won: Bool = false, faan: Int = 0, had: String = "",
                       away: Int = 0, hands: Int = 1, wins: Int = 0) -> String {
        if hands > 1 {
            return wins > 0
                ? "You won " + plural(wins, "hand", "hands") + " of \(hands)."
                : "You did not win a hand in \(hands)."
        }
        if won {
            return "You won the hand" + (faan > 0 ? " on \(faan) faan" : "")
                 + (had.isEmpty ? "." : ": " + had + ".")
        }
        if away > 0 {
            return "You did not win this one \u{2014} " + plural(away, "tile", "tiles")
                 + " from ready when it ended."
        }
        return "You did not win this one, though the hand was there at the end."
    }

    /* The whole of a hand, or of a match, read back. `work` is what went wrong, worst
       first and never more than five: the hand's worst plays, not every turn of it. */
    static func summary(_ decisions: [Decision], hands: Int = 1, wins: Int = 0,
                        most: Int = 5) -> Reading {
        let mine = decisions.filter { $0.kind == .discard }
        let faults = decisions.compactMap(judge).sorted {
            $0.cost != $1.cost ? $0.cost > $1.cost : $0.turn < $1.turn
        }
        let clean = mine.count - mine.filter { judge($0) != nil }.count

        var well: [String] = []
        if wins > 0 { well.append("You won " + plural(wins, "hand", "hands") + ".") }
        if clean > 0 {
            well.append(plural(clean, "discard was", "discards were")
                      + " the tile the coach would have thrown, or as good as.")
        }
        if let efficient = decisions.first(where: { $0.kind == .call && $0.efficient }) {
            well.append(efficient.text)
        }
        if well.isEmpty {
            well = ["Nothing stood out yet — the hand was over too quickly to read much into it."]
        }

        /* The same mistake twice is worth more than two mistakes, because it is a habit
           and a habit is the thing a player can go away and change. */
        var counts: [Kind: Int] = [:]
        for f in faults { counts[f.kind, default: 0] += 1 }
        let repeated = counts.filter { $0.value >= 2 }
            .sorted { $0.value != $1.value ? $0.value > $1.value : $0.key.rank > $1.key.rank }.first
        let pattern = repeated.map {
            plural($0.value, "turn", "turns") + " went the same way: "
            + $0.key.label.lowercased() + "."
        } ?? ""

        return Reading(well: well, work: Array(faults.prefix(most)), pattern: pattern,
                       faults: faults.count, read: decisions.count, hands: hands,
                       clear: faults.isEmpty)
    }
}

/* One thing the player did, kept until the hand is read back. */
struct Decision {
    enum Kind { case discard, call, pass }
    let kind: Kind
    let turn: Int
    let text: String
    var efficient = false
    /// the tile called or passed, where the decision was about one
    var tile = -1
    /// a call that put the table's minimum out of reach
    var dead = false
    /// why the coach wanted the passed tile taken, where it did
    var advised = ""
    /// the hand as it stood when the call or pass was made, and what was already down
    var hand: [Int] = []
    var melded: [Int] = []
    var thrown: Review.Throw?
}
