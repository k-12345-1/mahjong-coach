import Foundation

struct FaanWin: Identifiable {
    let id = UUID()
    let why: String
    let faan: Int
    /// where in the laid-out hand the faan was earned, so the tiles can be pointed at
    let at: [Int]
}

struct FaanReading {
    let faan: Int
    let had: [String]
    let wins: [FaanWin]
}

/* The faan table follows the modern Hong Kong "new chapter" list: every pattern below is
   scored at the value that list gives it, a hand is capped at the ten-faan limit, and the
   patterns that contain other patterns are counted once, not twice.

   The limit is thirteen. It was ten, which is the older ceiling and the one the doubling
   table stops at; the list the table follows runs its own limit hands at thirteen, and a
   hand capped at ten could not tell a limit hand from all honours.

   The count takes no part of the table with it: everything it needs is in the hand it is
   given, which is what makes it checkable on its own. */
/* How the hand was finished. Everything else in the table is read off the tiles the seat
   is holding; these are the facts only the table itself knows -- which draw the winning
   tile came off, whether anything was left in the wall, whose throw it was -- so they are
   handed in rather than guessed at. An empty set is a hand that finished the ordinary way. */
struct Finish: OptionSet {
    let rawValue: Int
    init(rawValue: Int) { self.rawValue = rawValue }
    /// the wall was empty: the winning tile was the last one in play
    static let lastTile = Finish(rawValue: 1 << 0)
    /// the winning tile was the replacement drawn after a kong went down
    static let afterKong = Finish(rawValue: 1 << 1)
    /// and the draw that found the kong was a replacement itself
    static let afterTwoKongs = Finish(rawValue: 1 << 2)
    /// the dealer went out on the fourteen tiles dealt, before anyone had thrown
    static let heavenly = Finish(rawValue: 1 << 3)
    /// a seat went out on the dealer's first throw, before drawing anything
    static let earthly = Finish(rawValue: 1 << 4)
    /// the winning tile was taken off a kong another seat was adding to
    static let robbedKong = Finish(rawValue: 1 << 5)
    /// the eighth bonus tile was taken from the seat who drew it
    static let robbedFlower = Finish(rawValue: 1 << 6)
}

/// whether any honour is among them, and the one suit they are all in if there is one
private func honoursIn(_ tiles: [Int]) -> Bool { tiles.contains { $0 >= 27 } }
private func soleSuit(_ tiles: [Int]) -> Int? {
    let suits = Set(tiles.filter { $0 < 27 }.map { $0 / 9 })
    return suits.count == 1 ? suits.first : nil
}

enum Scoring {
    static let limit = 13

    private enum Kind { case pung, chow, kong, pair }
    private struct Scored { let kind: Kind; let tile: Int }

    static func faanFor(concealed held: [Int],
                        exposed: [[Int]],
                        bonuses flowers: [Int],
                        seatWind: Int,
                        roundWind: Int = 0,
                        won: Bool,
                        selfDraw: Bool,
                        finish: Finish = []) -> FaanReading {
        let concealed = held.filter { $0 < 34 }
        let tiles = (concealed + exposed.flatMap { $0 }).filter { $0 < 34 }
        var counts = [Int](repeating: 0, count: 34)
        for tile in tiles { counts[tile] += 1 }

        /* The tiles as they are laid out in the seat -- concealed hand first, then the
           melds and bonuses beside it -- so each faan can point at the tiles that earned it. */
        let shown = held + exposed.flatMap { $0 } + flowers
        func places(_ tile: Int) -> [Int] {
            shown.indices.filter { shown[$0] == tile }
        }
        func placesAny(_ list: [Int]) -> [Int] {
            shown.indices.filter { list.contains(shown[$0]) }
        }
        let everything = shown.indices.filter { shown[$0] < 34 }

        var faan = 0
        var had: [String] = []
        var wins: [FaanWin] = []
        func add(_ tag: String, _ why: String, _ n: Int, _ at: [Int] = []) {
            faan += n
            had.append(tag)
            wins.append(FaanWin(why: why, faan: n, at: at))
        }
        func done() -> FaanReading {
            FaanReading(faan: min(faan, limit), had: had, wins: wins)
        }

        /* Won before the hand had properly begun. Both are limits of their own and both are
           counted alone, as the list has them: there is nothing else about such a hand worth
           adding to a score that is already at the ceiling. */
        if won, finish.contains(.heavenly) {
            add("heavenly hand", "The dealer went out on the tiles dealt", 13, everything)
            return done()
        }
        if won, finish.contains(.earthly) {
            add("earthly hand", "Out on the dealer's first throw", 13, everything)
            return done()
        }

        /* Thirteen orphans is its own hand and its own limit: nothing else is counted on it. */
        if won, tiles.count == 14,
           Tiles.orphans.allSatisfy({ counts[$0] >= 1 }),
           tiles.allSatisfy({ Tiles.orphans.contains($0) }) {
            add("thirteen orphans", "The thirteen orphans", 13, everything)
            return done()
        }

        /* The nine gates: 1112345678999 in one suit, concealed, with any one tile of that
           suit over it, so that every one of the nine waits finishes the hand. It is a full
           flush and more besides, and the list scores it as a limit of its own rather than
           as the sum of what it contains. */
        if won, exposed.isEmpty, tiles.count == 14, !honoursIn(tiles),
           let suit = soleSuit(tiles) {
            let want = [3, 1, 1, 1, 1, 1, 1, 1, 3]
            let have = (0..<9).map { counts[suit * 9 + $0] }
            if zip(have, want).allSatisfy({ $0 >= $1 }),
               zip(have, want).reduce(0, { $0 + $1.0 - $1.1 }) == 1 {
                add("nine gates", "The nine gates", 13, everything)
                return done()
            }
        }

        func kindOf(_ meld: [Int]) -> Kind {
            guard let first = meld.first else { return .chow }
            if meld.allSatisfy({ $0 == first }) { return meld.count >= 4 ? .kong : .pung }
            return .chow
        }
        let open = exposed.map { Scored(kind: kindOf($0), tile: $0[0]) }
        var closed = [Int](repeating: 0, count: 34)
        for tile in concealed { closed[tile] += 1 }
        let rest = Hand.partition(closed, needPair: true)
        let sets: [Scored]? = rest.map { reading in
            open + reading.filter { $0.kind != .pair }
                .map { Scored(kind: $0.kind == .pung ? .pung : .chow, tile: $0.tile) }
        }
        let allPungs = (sets?.count == 4) && (sets?.allSatisfy { $0.kind != .chow } ?? false)
        let allChows = (sets?.count == 4) && (sets?.allSatisfy { $0.kind == .chow } ?? false)

        /* All kongs is a limit hand on its own. */
        if let sets, sets.filter({ $0.kind == .kong }).count == 4 {
            add("all kongs", "Four kongs", 13, everything)
            return done()
        }

        let dragonPungs = Tiles.dragons.filter { counts[$0] >= 3 }
        let dragonPair = Tiles.dragons.filter { counts[$0] == 2 }
        if dragonPungs.count == 3 {
            add("great three dragons", "All three dragons, in pungs", 8, placesAny(dragonPungs))
        } else if dragonPungs.count == 2 && dragonPair.count == 1 {
            add("small three dragons", "Two dragon pungs and a pair of the third", 5,
                placesAny(dragonPungs + dragonPair))
        } else {
            for d in dragonPungs {
                add("dragon pung", "Pung of " + Tiles.name(d), 1, places(d))
            }
        }

        let windPungs = [27, 28, 29, 30].filter { counts[$0] >= 3 }
        let windPair = [27, 28, 29, 30].filter { counts[$0] == 2 }
        let mine = 27 + seatWind
        if windPungs.count == 4 {
            add("great four winds", "All four winds, in pungs", 13, placesAny(windPungs))
        } else if windPungs.count == 3 && windPair.count == 1 {
            add("small four winds", "Three wind pungs and a pair of the fourth", 6,
                placesAny(windPungs + windPair))
        } else {
            /* A pung of East held by East in the East round counts twice, once as the seat
               wind and once as the round wind, which is the one place the two stack. */
            if counts[mine] >= 3 { add("seat wind", "Pung of your own seat wind", 1, places(mine)) }
            let prevailing = 27 + roundWind
            if counts[prevailing] >= 3 { add("round wind", "Pung of the round wind", 1, places(prevailing)) }
        }

        /* Seven pairs makes no sets, so the partition above returns nothing for it and
           every shape measured off `sets` passes it by. It is counted here on the tiles
           themselves. The flush below still reads it, which is right: seven pairs in one
           suit is seven pairs and a full flush both. */
        let sevenPairs = won && exposed.isEmpty && tiles.count == 14
            && (0..<34).filter { counts[$0] == 2 }.count == 7
        if sevenPairs { add("seven pairs", "Seven pairs", 4, everything) }

        let suitsPresent = [0, 1, 2].filter { su in tiles.contains { $0 < 27 && $0 / 9 == su } }
        let honours = tiles.contains { $0 >= 27 }
        let terminals = !tiles.isEmpty && tiles.allSatisfy { $0 >= 27 || $0 % 9 == 0 || $0 % 9 == 8 }

        if suitsPresent.isEmpty && !tiles.isEmpty {
            add("all honours", "Honours all the way through", 10, everything)
        } else if terminals && allPungs && !honours {
            add("pure terminals", "Ones and nines, nothing else", 10, everything)
        } else if terminals && allPungs {
            add("mixed terminals", "Ones, nines and honours only", 1, everything)
        } else {
            if suitsPresent.count == 1 && !honours {
                add("full flush", "One suit and nothing else", 7, everything)
            } else if suitsPresent.count == 1 {
                add("half flush", "One suit plus honours", 3, everything)
            }
            if allPungs && exposed.isEmpty {
                add("all concealed pungs", "Four pungs, not one of them opened", 10, everything)
            } else if allPungs {
                add("all pungs", "Every set a pung", 3, everything)
            }
        }

        if won {
            /* All concealed pungs already says the hand was never opened. */
            if exposed.isEmpty && !had.contains("all concealed pungs") {
                add("concealed", "Won without opening a set", 1)
            }
            if selfDraw { add("self-draw", "Won on a tile drawn yourself", 1) }
            if finish.contains(.lastTile) {
                add("last tile", "Won on the last tile in play", 1)
            }
            /* The second kong in a row pays instead of the first, not as well as it. */
            if finish.contains(.afterTwoKongs) {
                add("double kong", "Won on the replacement after a second kong", 8)
            } else if finish.contains(.afterKong) {
                add("after a kong", "Won on the replacement a kong drew", 1)
            }
            if finish.contains(.robbedKong) {
                add("robbing the kong", "Won on a tile taken off a kong going down", 1)
            }
            if finish.contains(.robbedFlower) {
                add("seven robbing one", "The eighth bonus tile, taken from the seat who drew it", 5)
            }
            if flowers.isEmpty {
                add("no flowers", "Finished with no flowers", 1)
            } else {
                /* A full set of flowers is scored instead of, not as well as, the seat
                   flower that sits inside it. */
                /* All eight: the four flowers and the four seasons together, which the list
                   scores as a limit rather than as the two full sets it is made of. */
                if (34...41).allSatisfy({ flowers.contains($0) }) {
                    add("eight immortals", "All four flowers and all four seasons", 13,
                        placesAny(Array(34...41)))
                }
                var full: [Int] = []
                for base in [34, 38] where !had.contains("eight immortals")
                    && (0...3).allSatisfy({ flowers.contains(base + $0) }) {
                    full.append(base)
                    add("a full set", "All four " + (base == 34 ? "flowers" : "seasons"), 2,
                        placesAny([base, base + 1, base + 2, base + 3]))
                }
                for base in [34, 38] where !full.contains(base) && !had.contains("eight immortals") {
                    let own = base + seatWind
                    if flowers.contains(own) {
                        add("own flower", "Your own " + Tiles.name(own), 1, places(own))
                    }
                }
            }
            if allChows { add("all chows", "Every set a run", 1, everything) }
            /* A chicken hand is worth nothing, and saying so is the point: it is named so
               the reading explains itself rather than coming back blank, but it pays no
               faan and so cannot carry a hand over a table minimum. */
            if faan == 0 { add("a chicken hand", "A chicken hand, four sets and a pair", 0, everything) }
        }
        if faan > limit { had.append("over the limit") }
        return done()
    }
}
