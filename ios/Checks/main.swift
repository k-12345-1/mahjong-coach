import Foundation

/* The engine's own check, the counterpart of test-scoring.mjs and test-coach.mjs on the
   web side. It compiles the four pure-Swift engine files and nothing else, so it runs on
   the Mac with no simulator: ./Checks/run.sh */

var passed = 0
var failed = 0

func check(_ ok: Bool, _ what: String) {
    if ok { passed += 1 }
    else { failed += 1; print("FAIL: \(what)") }
}

func face(_ name: String) -> Int {
    guard let i = Tiles.faces.firstIndex(of: name) else { fatalError("no tile \(name)") }
    return i
}

// ---- the tiles themselves
check(Tiles.faces.count == 42, "42 faces")
check(Tiles.name(face("characters-5")) == "5 characters", "a character reads as a number and a suit")
check(Tiles.name(face("red-dragon")) == "red dragon", "a dragon loses its hyphen")
check(Tiles.suitOf(face("bamboo-1")) == 2 && Tiles.suitOf(face("east")) == -1, "suits and honours")

// ---- four sets and a pair
let plain = ["dots-2", "dots-3", "dots-4", "bamboo-5", "bamboo-5", "bamboo-5",
             "characters-6", "characters-7", "characters-8", "west", "west", "west",
             "east", "east"].map(face)
check(Hand.winning(plain), "four sets and a pair is a hand")
check(!Hand.winning(Array(plain.dropLast())), "thirteen tiles is not")
check(Hand.distance(Array(plain.dropLast()), exposed: 0) == 0, "one short is waiting on one tile")
check(Hand.distance(plain, exposed: 0) == -1, "a finished hand is -1")

// ---- the count
let allPungs = ["characters-3", "characters-3", "characters-3", "dots-7", "dots-7", "dots-7",
                "bamboo-2", "bamboo-2", "bamboo-2", "south", "south", "south",
                "east", "east"].map(face)
let pungs = Scoring.faanFor(concealed: allPungs, exposed: [], bonuses: [], seatWind: 0,
                            roundWind: 0, won: true, selfDraw: false)
check(pungs.had.contains("all concealed pungs"), "four pungs never opened is its own pattern")
check(pungs.had.contains("no flowers"), "and no flowers pays too")

let openPungs = Scoring.faanFor(
    concealed: ["east", "east"].map(face),
    exposed: [["characters-3", "characters-3", "characters-3"].map(face),
              ["dots-7", "dots-7", "dots-7"].map(face),
              ["bamboo-2", "bamboo-2", "bamboo-2"].map(face),
              ["south", "south", "south"].map(face)],
    bonuses: [], seatWind: 0, roundWind: 0, won: true, selfDraw: false)
check(openPungs.faan == 4, "all pungs open, won: 3 and 1 for no flowers — got \(openPungs.faan)")
check(openPungs.had.contains("all pungs"), "the open version is all pungs")

let greatDragons = ["red-dragon", "red-dragon", "red-dragon",
                    "green-dragon", "green-dragon", "green-dragon",
                    "white-dragon", "white-dragon", "white-dragon",
                    "bamboo-4", "bamboo-5", "bamboo-6",
                    "characters-9", "characters-9"].map(face)
let dragons = Scoring.faanFor(concealed: greatDragons, exposed: [], bonuses: [], seatWind: 0,
                              roundWind: 0, won: true, selfDraw: false)
check(dragons.faan == 10, "the three dragons pay 8, and 1 each for concealed and no flowers — got \(dragons.faan)")
check(dragons.wins.contains { $0.why.lowercased().contains("all three dragons") },
      "and the count says which pattern paid")

let orphans = (Tiles.orphans + [0]).map { $0 }
let thirteen = Scoring.faanFor(concealed: orphans, exposed: [], bonuses: [], seatWind: 0,
                               roundWind: 0, won: true, selfDraw: false)
check(thirteen.had == ["thirteen orphans"], "thirteen orphans is counted alone")
check(thirteen.faan == 13, "and pays the limit, which is thirteen — got \(thirteen.faan)")

/* Seven pairs makes no sets at all, so it has to be counted off the tiles rather than off
   the partition -- which is exactly the hand that used to come back as nothing. */
let pairs = ["characters-1", "characters-1", "characters-4", "characters-4",
             "dots-2", "dots-2", "dots-9", "dots-9",
             "bamboo-5", "bamboo-5", "east", "east", "red-dragon", "red-dragon"].map(face)
let seven = Scoring.faanFor(concealed: pairs, exposed: [], bonuses: [], seatWind: 0,
                            roundWind: 0, won: true, selfDraw: false)
check(seven.had.contains("seven pairs"), "seven pairs is counted")
check(seven.faan == 4 + 1 + 1,
      "seven pairs pays 4, with 1 each for concealed and no flowers — got \(seven.faan)")

/* 1112345678999 in one suit and a tile of that suit over it: a limit of its own, counted
   alone rather than as the full flush and the rest that it contains. */
let gates = ["bamboo-1", "bamboo-1", "bamboo-1", "bamboo-2", "bamboo-3", "bamboo-4",
             "bamboo-5", "bamboo-6", "bamboo-7", "bamboo-8",
             "bamboo-9", "bamboo-9", "bamboo-9", "bamboo-5"].map(face)
let nine = Scoring.faanFor(concealed: gates, exposed: [], bonuses: [], seatWind: 0,
                           roundWind: 0, won: true, selfDraw: false)
check(nine.had == ["nine gates"], "the nine gates is counted alone")
check(nine.faan == 13, "and pays the limit — got \(nine.faan)")

/* A chicken hand is named, so the reading says why it is worth nothing, and pays nothing:
   it cannot be what lifts a hand over a table minimum. Three runs and a pung, opened, in
   three suits, with a flower that is not this seat's -- nothing in the table touches it,
   and all chows, which would have paid its own 1, does not apply either. */
let chicken = Scoring.faanFor(
    concealed: ["characters-9", "characters-9"].map(face),
    exposed: [["characters-2", "characters-3", "characters-4"].map(face),
              ["dots-4", "dots-5", "dots-6"].map(face),
              ["bamboo-6", "bamboo-7", "bamboo-8"].map(face),
              ["dots-8", "dots-8", "dots-8"].map(face)],
    bonuses: [face("flower-2")], seatWind: 0, roundWind: 0, won: true, selfDraw: false)
check(chicken.had.contains("a chicken hand"), "a hand with nothing in it is named")
check(chicken.faan == 0, "and pays nothing at all — got \(chicken.faan)")

/* The faan that is not in the tiles at all, but in how the hand ended. The same hand is
   scored four ways here, so what each flag is worth is read off the difference. */
let plainChows = ["characters-9", "characters-9"].map(face)
let chowMelds = [["characters-2", "characters-3", "characters-4"].map(face),
                 ["dots-4", "dots-5", "dots-6"].map(face),
                 ["bamboo-6", "bamboo-7", "bamboo-8"].map(face),
                 ["dots-1", "dots-2", "dots-3"].map(face)]
func ending(_ f: Finish, drew: Bool = true) -> FaanReading {
    Scoring.faanFor(concealed: plainChows, exposed: chowMelds, bonuses: [face("flower-2")],
                    seatWind: 0, roundWind: 0, won: true, selfDraw: drew, finish: f)
}
let ordinary = ending([])
check(ordinary.faan == 2, "all chows and a self-draw, ending plainly: 2 — got \(ordinary.faan)")
check(ending([.lastTile]).faan == ordinary.faan + 1, "the last tile in play pays 1 more")
check(ending([.afterKong]).faan == ordinary.faan + 1, "a kong's replacement pays 1 more")
check(ending([.afterTwoKongs]).faan == ordinary.faan + 8, "a second kong running pays 8")
check(ending([.afterKong, .afterTwoKongs]).faan == ordinary.faan + 8,
      "and pays instead of the first kong, not as well as it")
check(ending([.robbedKong]).faan == ordinary.faan + 1, "robbing a kong pays 1 more")
check(ending([.robbedFlower]).faan == ordinary.faan + 5, "the eighth bonus tile pays 5 more")

/* The two that are over before the hand starts are limits, and counted alone. */
let heaven = ending([.heavenly])
check(heaven.had == ["heavenly hand"], "a heavenly hand is counted alone")
check(heaven.faan == 13, "and pays the limit — got \(heaven.faan)")
let earth = ending([.earthly], drew: false)
check(earth.had == ["earthly hand"], "an earthly hand is counted alone")
check(earth.faan == 13, "and pays the limit — got \(earth.faan)")

/* A hand that is not finished is worth its patterns and none of the bonuses. */
let held = Scoring.faanFor(concealed: allPungs, exposed: [], bonuses: [], seatWind: 0,
                           roundWind: 0, won: false, selfDraw: false)
check(!held.had.contains("no flowers") && !held.had.contains("concealed"),
      "an unfinished hand collects no bonuses")

// ---- the coach
/* The melds are part of the hand. Leaving them out read this hand as characters and threw
   the west the bamboo hand can still use. */
let shaped = [5, 8, 10, 21, 21, 28, 32]
let withMelds = [[31, 31, 31], [22, 23, 24]]
if let pick = Coach.recommend(shaped, exposed: withMelds.count, publicTiles: [],
                              melds: withMelds, minFaan: 3) {
    check(pick.tile < 9, "a character goes, not the wind the bamboo hand can still use")
    check(pick.tile != 28, "the lone west is faan this hand can still use")
} else {
    check(false, "the coach returned nothing")
}

/* A hand with a run already face up cannot be all pungs, and with a second suit down it
   cannot be either flush -- so its ceiling is what is left. */
check(Coach.faanCeiling([face("east"), face("east")], melds: [[0, 1, 2]]) >= 1,
      "a ceiling is never below one")
let cleanish = ["bamboo-1", "bamboo-2", "bamboo-3", "bamboo-5", "bamboo-6", "bamboo-7",
                "bamboo-9", "red-dragon"].map(face)
check(Coach.direction(cleanish).kind == .halfFlush, "seven bamboo and a dragon is a half flush")
check(Coach.faanCeiling(cleanish) >= 3, "and it can still reach three")

/* The route to the table's floor. A beginner's hand that has committed to nothing gets
   told which way is shortest, and the answer has to move with the minimum and with what
   is already face up -- those are the two things that decide it. */
let scattered = ["characters-2", "characters-3", "characters-5", "characters-7",
                 "characters-8", "dots-4", "bamboo-9", "red-dragon"].map(face)
if let road = Coach.route(scattered, minFaan: 3) {
    check(road.faan >= 3, "a route that does not clear the floor is not a route")
    check(road.name.contains("characters"), "the route follows the suit the hand already has")
    check(road.away == 2, "the two tiles off that suit are what stands in the way")
} else {
    check(false, "a hand with five of one suit has a route to three faan")
}
check(Coach.route(scattered, minFaan: 0) == nil,
      "with no floor there is nothing to steer towards, so nothing is said")
/* A run already face up in bamboo kills all pungs and both flushes in anything else. */
if let road = Coach.route(scattered, melds: [[18, 19, 20]], minFaan: 3) {
    check(!road.name.contains("characters"),
          "a bamboo chow down means the characters flush is gone, not merely expensive")
}
/* Clean beats mixed only when it costs no more; it never costs less. */
if let road = Coach.route(["dots-1", "dots-3", "dots-5", "dots-7", "dots-9",
                           "dots-2", "dots-4"].map(face), minFaan: 3) {
    check(road.faan == 7 && road.away == 0, "a hand already all in one suit is shown the clean flush")
}

let choices = Coach.discardChoices(plain, exposed: 0, publicTiles: [])
check(choices.first!.distance <= choices.last!.distance, "choices come back nearest-first")

// ---- the deal
check(nextDeal(dealer: 0, round: 0, dealt: 0, winner: 0).dealer == 0, "East keeps the deal by winning")
check(nextDeal(dealer: 0, round: 0, dealt: 0, winner: 1).dealer == 1, "otherwise it passes")
check(nextDeal(dealer: 3, round: 3, dealt: 3, winner: 1).over, "and after North the match is over")

// ---- the felt: the four seats never reach each other
/* A seat's row is centred on the board and its neighbours stand a band in from their own
   edges. Whatever a seat holds -- a bare hand, or melds and eight flowers in one row --
   the drawn row has to stop short of both bands, with room for the ring and the NEW tab
   that are drawn outside the tiles themselves. */
let S: CGFloat = 1000
/// a row against three seats holding the same as it, which is the ordinary board
func evenFit(_ n: Int) -> CGFloat {
    Felt.fit(seat: 0, hands: [Int](repeating: n, count: 4), open: [0, 0, 0, 0], side: S)
}
/// and one against three seats holding nothing at all
func aloneFit(_ n: Int) -> CGFloat {
    Felt.fit(seat: 0, hands: [n, 0, 0, 0], open: [0, 0, 0, 0], side: S)
}
for n in 1...20 {
    let drawn = Felt.row(n, side: S) * aloneFit(n)
    check(S / 2 - drawn / 2 >= S * Felt.inset - 0.5,
          "a row of \(n) beside empty seats still stops short of the rail")
}
check(evenFit(8) == 1, "a short row is drawn at the page's own size")
check(evenFit(13) == 1, "and so is a full hand on a board where nothing is in its way")
check(evenFit(20) < 1, "a row long enough to reach the corner is drawn down")
check(evenFit(20) < evenFit(17), "and a longer one further")
/// a seat with a kong down costs its neighbours size, but not as much as it used to
let kong = Felt.fit(seat: 0, hands: [14, 14, 14, 14], open: [0, 14, 0, 0], side: S)
check(kong > 0.7, "a hand beside a seat with everything face up is still readable")
check(Felt.fit(seat: 0, hands: [14, 3, 14, 3], open: [0, 0, 0, 0], side: S) == 1,
      "and a hand between two short seats is not drawn down at all")

/* And no two tiles on the whole felt may ever meet. The rule above only holds a row off
   the seats beside it at their ordinary depth; a seat with sets or flowers face up
   stands a second row deeper, and two such seats next to each other used to cross at
   the corner between them. Every box that carries tiles is laid out here and measured
   against every other, over every way the four seats can be holding.
   The boxes are the ones TableView draws: a seat's hand at `inset` from its edge, what
   it has open one row further in, and its four discards out at `riverOut`/`riverSide`. */
struct Box { let x0, y0, x1, y1: CGFloat; let what: String }
func lay(_ cx: CGFloat, _ cy: CGFloat, _ w: CGFloat, _ h: CGFloat,
         _ p: Int, _ what: String) -> Box {
    /// a quarter turn swaps the box's axes; the seat across the table does not
    let (W, H) = p % 2 == 0 ? (w, h) : (h, w)
    return Box(x0: cx - W/2, y0: cy - H/2, x1: cx + W/2, y1: cy + H/2, what: what)
}
func meet(_ a: Box, _ b: Box) -> CGFloat {
    let w = min(a.x1, b.x1) - max(a.x0, b.x0), h = min(a.y1, b.y1) - max(a.y0, b.y0)
    return w > 0 && h > 0 ? min(w, h) : 0
}
func felt(hands: [Int], opens: [Int]) -> [Box] {
    let tileH = S * Felt.tile * Felt.aspect
    let insetC = S * Felt.inset + tileH / 2
    var out: [Box] = []
    for p in 0..<4 {
        let open = opens[p]
        let deep = open > 0 ? (tileH + S * Felt.rowGap) / 2 : 0
        let d = insetC + deep
        let f = Felt.fit(seat: p, hands: hands, open: opens, side: S)
        let (cx, cy): (CGFloat, CGFloat) = switch p {
        case 0: (S/2, S - d); case 1: (S - d, S/2); case 2: (S/2, d); default: (d, S/2) }
        /// the hand keeps its place and what is open hangs off it towards the middle
        let out_: CGFloat = p < 2 ? 1 : -1
        let step: (CGFloat, CGFloat) = p % 2 == 0 ? (0, out_) : (out_, 0)
        out.append(lay(cx + step.0 * deep * f, cy + step.1 * deep * f,
                       Felt.row(hands[p], side: S) * f, tileH * f, p, "seat \(p) hand"))
        if open > 0 {
            out.append(lay(cx - step.0 * deep * f, cy - step.1 * deep * f,
                           Felt.row(open, side: S) * f, tileH * f, p, "seat \(p) open"))
        }
        let (rx, ry): (CGFloat, CGFloat) = switch p {
        case 0: (S/2, S/2 + S * Felt.riverOut); case 1: (S/2 + S * Felt.riverSide, S/2)
        case 2: (S/2, S/2 - S * Felt.riverOut); default: (S/2 - S * Felt.riverSide, S/2) }
        out.append(lay(rx, ry, Felt.row(4, side: S) + 2 * S * Felt.riverPad,
                       tileH + 2 * S * Felt.riverPad, p, "seat \(p) river"))
    }
    return out
}
var worst: CGFloat = 0, worstAt = ""
let spread = [0, 3, 6, 9, 12, 14, 17, 20]
for a in spread { for b in spread { for c in spread { for d in spread {
    for hand in [13, 14] {
        let boxes = felt(hands: [Int](repeating: hand, count: 4), opens: [a, b, c, d])
        for i in 0..<boxes.count {
            for j in (i + 1)..<boxes.count where meet(boxes[i], boxes[j]) > worst {
                worst = meet(boxes[i], boxes[j])
                worstAt = "\(boxes[i].what) on \(boxes[j].what), open [\(a) \(b) \(c) \(d)]"
            }
        }
    }
} } } }
check(worst == 0, worst == 0 ? "no two tiles on the felt ever meet"
                             : "tiles overlap by \(worst): \(worstAt)")

// ---- the knock, which is the page's and has to stay the page's
/* A tile going down is a soft knock on felt, not a click: the energy sits down at the
   slab's own 265Hz once the strike has gone. The app shipped a 2.4kHz resonator here for
   a long time and nobody could tell, because a separate fault kept the table silent. So
   the samples are listened to rather than the figures being read back. */
let rate = 44100.0
let hush = Knock.noise(rate: rate)
let hit = Knock.samples(rate: rate, noise: hush, cutoff: Knock.cutoff, body: Knock.body)

check(hit.count == Int(rate * 0.075), "the knock runs the 75ms the page gives it")

let peak = hit.map { abs($0) }.max() ?? 0
check(peak > 0.05 && peak <= 1, "the knock is audible and does not clip: \(peak)")

func rms(_ xs: ArraySlice<Float>) -> Double {
    xs.isEmpty ? 0 : (xs.reduce(0.0) { $0 + Double($1 * $1) } / Double(xs.count)).squareRoot()
}
let opening = rms(hit[0..<Int(rate * 0.005)])
let ending = rms(hit[Int(rate * 0.065)...])
check(opening > ending * 50, "it decays away rather than ringing on: \(opening) then \(ending)")

/* Once the strike has died the only thing left is the slab's sine, so the rate the tail
   crosses zero says what pitch is being heard. 265Hz crosses about 24 times across these
   45 milliseconds; the old 2.4kHz click crossed a couple of hundred. This is the check
   that would have caught the wrong sound. */
let tail = Array(hit[Int(rate * 0.025)..<Int(rate * 0.070)])
var crossings = 0
for i in 1..<tail.count where (tail[i - 1] < 0) != (tail[i] < 0) { crossings += 1 }
check(crossings >= 15 && crossings <= 40,
      "the tail is the slab at 265Hz, not a bright click: \(crossings) crossings")

/* The pitch has to wander, or a wash is one recording looped -- which is the thing both
   this file and the page's own comment set out to avoid. */
let a = Knock.samples(rate: rate, noise: hush, cutoff: 820, body: 250)
let b = Knock.samples(rate: rate, noise: hush, cutoff: 980, body: 280)
check(a != b, "two rolls of the dice give two different knocks")

/* Where a seat's hand lies, which the board draws from and the curtain lifts from.
   They read it off the one function so that a hand comes up from the place it was
   lying; if that place is wrong, it is wrong in both and nothing on screen disagrees,
   so it is worth pinning here. */
let B: CGFloat = 300
for f in [CGFloat(1), 0.845, 0.672] {
    let deep = B * Felt.inset + B * Felt.tile * f * Felt.aspect / 2
    let seats = (0..<4).map { Felt.hand($0, side: B, fit: f) }

    /// each hand sits that one distance in from its own edge, and the four agree
    check(abs(B - seats[0].at.y - deep) < 0.001 && abs(B - seats[1].at.x - deep) < 0.001
          && abs(seats[2].at.y - deep) < 0.001 && abs(seats[3].at.x - deep) < 0.001,
          "at \(f) every hand lies the same distance in from its own rail")

    /// and square on it: seats facing one another are mirrored about the middle
    check(abs(seats[0].at.x - B / 2) < 0.001 && abs(seats[2].at.x - B / 2) < 0.001
          && abs(seats[1].at.y - B / 2) < 0.001 && abs(seats[3].at.y - B / 2) < 0.001,
          "at \(f) every hand is centred on its own rail")

    /// a hand drawn smaller stands further in, never off the felt or over the middle
    check(seats.allSatisfy { $0.at.x > 0 && $0.at.x < B && $0.at.y > 0 && $0.at.y < B },
          "at \(f) no hand is laid off the felt")
    check(deep < B / 2, "at \(f) no hand reaches past the middle of the felt")
}
/// and each seat is turned to face its own rail, a quarter at a time round the table
check((0..<4).map { Felt.hand($0, side: B).turn } == [0, -90, -180, -270],
      "the seats are turned a quarter at a time round the table")

// ---- the hand read back: what the review calls a mistake, and in what order
/* The page asks its own copy the same questions in test-review.mjs, and the two have to
   answer alike -- a lesson the app gives and the page does not is a lesson nobody trusts. */
func thrown(tile: Int = 5, best: Int = 5, distance: Int = 2, bestDistance: Int = 2,
            copies: Int = 10, bestCopies: Int = 10, ceiling: Int = 7, ceilingBefore: Int = 7,
            minFaan: Int = 3, brokePair: Bool = false, lane: String = "") -> Review.Throw {
    Review.Throw(tile: tile, best: best, why: "it costs the hand least",
                 distance: distance, bestDistance: bestDistance, copies: copies,
                 bestCopies: bestCopies, ceiling: ceiling, ceilingBefore: ceilingBefore,
                 minFaan: minFaan, brokePair: brokePair, laneSuit: lane,
                 /* the hand it was chosen from, which is what the review shows */
                 hand: [5, 5, 7, 31], melded: [9, 9, 9])
}
func marked(_ f: Review.Fault?, _ m: Review.Mark) -> [Review.Shown] {
    (f?.tiles ?? []).filter { $0.mark == m }
}
check(Review.judge(thrown(), turn: 1) == nil, "the coach's own tile is not a mistake")
let dead = Review.judge(thrown(tile: 31, best: 5, ceiling: 1), turn: 3)
check(dead?.kind == .dead && dead?.line.contains("cannot be declared") == true,
      "a throw that drops the hand under the minimum is dead, and says so")
/* the hand is the lesson -- one tile out of context teaches nothing */
check(dead?.tiles.count == 7
      && (dead?.tiles ?? []).map { String($0.tile) }.joined(separator: ",") == "5,5,7,31,9,9,9",
      "the whole hand is shown, melds and all, in the order it stood in")
check(marked(dead, .threw).count == 1 && marked(dead, .threw).first?.tile == 31,
      "the tile that went out is marked, once")
check(marked(dead, .coach).count == 1 && marked(dead, .coach).first?.tile == 5,
      "and so is the one the coach wanted, once, though the hand held two of them")
check(marked(dead, .meld).count == 3, "what was already down is marked as down")
check(marked(Review.judge(thrown(distance: 3), turn: 4), .coach).isEmpty,
      "a throw the coach agreed with marks no second tile")
check(marked(Review.judge(Decision(kind: .pass, turn: 4, text: "Passed on 3 dots.", tile: 11,
                                   advised: "it leaves you ready")), .passed).first?.tile == 11,
      "the tile that was passed is marked, beside the hand it would have joined")
check(Review.judge(thrown(ceiling: 1, minFaan: 0), turn: 3) == nil,
      "with no minimum in force there is no floor to lose")
check(Review.judge(thrown(ceiling: 1, ceilingBefore: 1), turn: 3) == nil,
      "a hand already under the floor was not killed by this throw")
let back = Review.judge(thrown(best: 7, distance: 3), turn: 4)
check(back?.kind == .back && back?.line.contains("8 characters") == true,
      "a step back from ready names the tile the coach wanted")
check(Review.judge(thrown(brokePair: true), turn: 5)?.kind == .value, "a broken value pair")
check(Review.judge(thrown(minFaan: 0, brokePair: true), turn: 5) == nil,
      "with no minimum a value pair is just a pair")
check(Review.judge(thrown(lane: "dots"), turn: 5)?.kind == .lane, "the suit you were collecting")
check(Review.judge(thrown(best: 7, copies: 10 - Review.narrow), turn: 6)?.kind == .narrow,
      "four draws lost is worth saying")
check(Review.judge(thrown(best: 7, copies: 11 - Review.narrow), turn: 6) == nil, "three is noise")
check((dead?.cost ?? 0) > (back?.cost ?? 0), "dead outranks a step back")
let hand: [Decision] = [
    Decision(kind: .discard, turn: 2, text: "", thrown: thrown(best: 7, distance: 3)),
    Decision(kind: .discard, turn: 3, text: "", thrown: thrown(tile: 6, best: 7, distance: 3)),
    Decision(kind: .discard, turn: 4, text: "", thrown: thrown(tile: 31, best: 7, ceiling: 1)),
    Decision(kind: .discard, turn: 5, text: "", thrown: thrown()),
    Decision(kind: .call, turn: 6, text: "Called Pung on 9 bamboo.", efficient: true),
    Decision(kind: .pass, turn: 7, text: "Passed on 3 dots.", advised: "it leaves you ready"),
]
let read = Review.summary(hand, hands: 1, wins: 0)
check(read.work.count == 4, "every fault worth a card is shown")
/* five at the most: the critical plays, not a transcript of the hand */
check(Review.summary((1...14).map {
          Decision(kind: .discard, turn: $0, text: "", thrown: thrown(best: 7, distance: 3))
      }).work.count == 5, "five at the most, however many went wrong")
check(read.work.first?.kind == .dead, "the worst is first whenever it happened")
check(read.pattern.contains("2 turns went the same way"), "the fault made twice is called a habit")
check(read.faults == 4 && read.read == 6, "every decision is read, not only the faulty ones")
check(read.well.contains { $0.contains("discard was") }, "the throws that were right are counted")
let clean = Review.summary([Decision(kind: .discard, turn: 1, text: "", thrown: thrown())],
                           hands: 1, wins: 1)
check(clean.clear && clean.work.isEmpty, "a hand with nothing wrong says nothing is wrong")
check(clean.well.first?.contains("won 1 hand") == true, "and the win leads what went well")
check(Review.Kind.allCases.count == 6, "six kinds of mistake, no more")


/* the review is of your play: it never names another seat's score */
check(Review.result(won: true, faan: 4, had: "all pungs") == "You won the hand on 4 faan: all pungs.",
      "a win is read back with the faan it was worth")
check(Review.result(away: 3).contains("3 tiles from ready"),
      "a hand that did not get there says how far off it was")
check(!Review.result(away: 3).contains("South") && !Review.result(away: 3).contains("West"),
      "and names no other seat")
check(Review.result(hands: 4, wins: 2).contains("You won 2 hands of 4"),
      "a match counts your hands only")


/* a call that kills the minimum is the worst thing in the hand, not a footnote under it */
let killer = Review.judge(Decision(kind: .call, turn: 7, text: "Called Pung on 1 bamboo.", tile: 9, dead: true))
check(killer?.kind == .dead && killer?.label == Review.Kind.dead.label,
      "a call that puts the minimum out of reach ranks as dead")
check((killer?.cost ?? 0) > (Review.judge(thrown(distance: 5, bestDistance: 1), turn: 2)?.cost ?? 0),
      "and outranks any number of steps back from ready")
check(Review.judge(Decision(kind: .call, turn: 7, text: "Called Chow.", tile: 9))?.kind == .call,
      "a call that only opens the hand still ranks as a call")

print(failed == 0 ? "\(passed) checks passed" : "\(passed) passed, \(failed) FAILED")
exit(failed == 0 ? 0 : 1)
