import Foundation

/* ---- what went wrong, named -------------------------------------------------------
   The coach already says, at every one of your turns, which tile it would throw and
   why. A hand is therefore its own record: beside each tile you threw is the tile it
   wanted, and the difference between the two is the lesson. All this file does is name
   that difference and put the worst of them first.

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
    }

    struct Fault: Identifiable {
        let id = UUID()
        let kind: Kind
        let label: String
        let turn: Int
        let cost: Int
        let line: String
    }

    private static func plural(_ n: Int, _ one: String, _ many: String) -> String {
        "\(n) \(n == 1 ? one : many)"
    }

    static func judge(_ d: Decision) -> Fault? {
        switch d.kind {
        case .discard: return d.thrown.flatMap { judge($0, turn: d.turn) }
        /* A call is judged on the one thing it cannot be taken back from: the set goes
           face up, and what it costs is counted in faan before it is counted in shape. */
        case .call:
            guard !d.efficient else { return nil }
            return Fault(kind: .call, label: Kind.call.label, turn: d.turn,
                         cost: Kind.call.rank * 1000 + (d.dead ? 999 : 100),
                         line: "Turn \(d.turn): " + d.text)
        /* A pass is only a mistake where the coach, asked at that moment, said to take it. */
        case .pass:
            guard !d.advised.isEmpty else { return nil }
            return Fault(kind: .call, label: "Passed a set worth taking", turn: d.turn,
                         cost: Kind.call.rank * 1000 + 500,
                         line: "Turn \(d.turn): " + d.text + " Taking it was worth it: " + d.advised + ".")
        }
    }

    static func judge(_ t: Throw, turn: Int) -> Fault? {
        let instead = t.tile == t.best ? ""
            : " The coach would have thrown \(Tiles.name(t.best)), because \(t.why)."
        func say(_ kind: Kind, _ weight: Int, _ told: String) -> Fault {
            Fault(kind: kind, label: kind.label, turn: turn,
                  cost: kind.rank * 1000 + min(999, weight),
                  line: "Turn \(turn): you threw \(Tiles.name(t.tile)), " + told + instead)
        }

        if t.minFaan > 0 && t.ceilingBefore >= t.minFaan && t.ceiling < t.minFaan {
            return say(.dead, 999, "and the last route to \(t.minFaan) faan went with it"
                     + " — after that the hand could not be declared at all.")
        }
        if t.distance > t.bestDistance {
            return say(.back, (t.distance - t.bestDistance) * 200,
                       "which left the hand "
                       + plural(t.distance - t.bestDistance, "step", "steps")
                       + " further from ready than it had to be.")
        }
        if t.brokePair && t.minFaan > 0 {
            return say(.value, 300, "breaking a pair that was the cheapest faan on the table.")
        }
        if !t.laneSuit.isEmpty {
            return say(.lane, 200, "out of the \(t.laneSuit) you were collecting.")
        }
        if t.bestCopies - t.copies >= narrow {
            return say(.narrow, t.bestCopies - t.copies,
                       "leaving " + plural(t.copies, "tile", "tiles")
                       + " that would improve the hand where \(Tiles.name(t.best))"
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

    /* The whole of a hand, or of a match, read back. `work` is what went wrong, worst
       first and never more than three, because a list of eleven faults teaches nothing. */
    static func summary(_ decisions: [Decision], hands: Int = 1, wins: Int = 0,
                        most: Int = 3) -> Reading {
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
    /// a call that put the table's minimum out of reach
    var dead = false
    /// why the coach wanted the passed tile taken, where it did
    var advised = ""
    var thrown: Review.Throw?
}
