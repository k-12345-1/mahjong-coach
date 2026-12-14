# Coach design

What the research in `reports/Hong Kong mahjong coaching strategy.md` changes about
`play/coach.mjs` and the Coach line in `play/practice.mjs`. Ordered by value for effort,
not by how interesting it is.

The coach today reasons about **shape and nothing else**: `handDistance` for shanten,
`discardChoices` for ukeire, and `recommend` which nudges toward faan only as a tiebreak
and only when a minimum is set. Everything below is a departure from that.

---

## 1. The faan gate is not a tiebreak, it is a legality test

**Finding.** Hong Kong is a minimum-constraint game. Four chows and a pair is 平糊, 1 faan,
and under 三番起糊 it is **not a win** — declaring it is 詐糊, a penalised false win. Only
對對糊 and 混一色 clear 3 faan unaided.

**What is wrong now.** `recommend()` treats faan as a merit adjustment:

```js
const cost = tile => !minFaan ? 0
  : (pays.has(tile) && counts[tile] >= 2 ? 8 : 0)
  + (clean && suitOf(tile) === dominant ? 5 : 0);
```

A hand at distance 0 with no faan route outranks a hand at distance 1 that can actually be
declared. The coach will walk a player into a hand they cannot win with.

**Change.** Add `faanFloor(hand, melds, opts)` → the best faan the hand can still reach,
and gate on it before shape:

- sort by `legal` (can this reach `minFaan`?) first, then distance, then copies
- when nothing legal is within reach, say so by name: *"this hand cannot reach 3 faan — play it for safety"*
- when the hand is one faan short, name the routes the report lists: add a dragon or seat/round
  wind pung, move a chow into the dominant suit, stay closed (門前清), or hold out for 自摸

**Why this first.** It is the largest correctness bug, and `fanDirections()` already computes
most of what it needs. Smallest diff of anything here.

## 2. Name the direction, and default to Half Flush

**Finding.** 7+ tiles of one suit points to a flush; 3+ pairs points to All Pungs; commit by
draw 6–8. Half Flush occurs 1 in 26 against All Pungs at 1 in 41 for the same 3 faan, and it
fails gracefully — a failed Full Flush is still a legal 3-faan win, a failed All Pungs is
nothing.

**Change.** A `direction(hand, melds, turn)` returning one of `half-flush | all-pungs |
value-pungs | chow-fallback | undecided`, surfaced in the Coach line: *"You are on Half Flush —
7 bamboo, 3 faan."* Before draw 6 it stays `undecided` and the coach advises on shape alone.

**Voice.** The report is emphatic that this threshold is a synthesis of two commercial sources,
not a published standard. The line should say so once, the first time it fires, and the
threshold belongs in config.

## 3. Pung on sight, chow almost never

**Finding.** Four pungs = 3 faan; four chows = 1. A chow can only be taken from the player to
your left and loses to a pung on a contested discard. So chows need a *higher* bar than pungs —
the inverse of the usual tile-count advice, and the opposite of what a riichi-derived rule says.

**What is wrong now.** `claimAdvice()` ranks claims purely by the distance they leave:

```js
if(best&&best.after<current)return {take:best.o,why:'it leaves you '+distanceText(best.after)};
```

It will recommend a chow that makes the hand illegal, and it will decline a dragon pung that is
worth a faan if the pung does not shorten the hand.

**Change.** Order claims by the report's list: a dragon or seat/round wind pung first (it buys a
faan outright and cannot be made as a run), then the last live copy, then a tile that keeps the
committed direction alive, then a defensive pung, then ordinary tiles when the hand is poor and
the wall short. Chow only when it is in the flushing suit, or two faan are already banked, or the
wall is short enough that a cheap legal win beats no win. Veto any call that drops the hand below
the minimum, and veto every pung when the hand is plausibly on 坎坎糊 — calling there trades up to
10 faan for 1.

## 4. Defence, which does not exist yet

**Finding.** Nothing in Hong Kong mahjong has a danger model — no paper, no dataset, no bot. And
the riichi machinery does not port: **HK has no furiten**, so an opponent's earlier discards are
not safe against them. That collapses the top eight rungs of the standard safe-tile ladder.

**What survives is everything that counts visible tiles.** The construction needs no HK data:

> for each candidate discard, enumerate the wait shapes that tile would complete — two-sided,
> closed, edge, pair, single — weight each by how many copies of the required partner tiles are
> unseen, and multiply by the suspected player's P(ready).

That reproduces 4/5/6 > 3/7 > 2/8 > 1/9 from first principles and gets one-chance and no-chance
for free.

**P(ready)** comes off the table, not off behaviour: exposed meld count (four means one tile
away), turn index, the suit a player has stopped discarding, and flowers laid down — which are an
exact public count of their extra draws. Bakuuchi's readiness classifier uses the riichi flag as
1 feature of 6,888, so this is the same model minus about thirty-six features.

**Two things riichi has no equivalent for, and they matter more than the probabilities:**

- **包牌 as a hard veto.** Feeding an opponent's fourth exposed set (十二章包) or third dragon
  pung (大三元包) makes you pay all three shares even on their self-draw. Check every candidate
  discard against every opponent with three or more exposed sets. This is not a probability, it
  is a refusal.
- **Faan-source danger.** A live dragon or seat/round wind is doubly bad to feed: it may complete
  the hand *and* be the faan that lifts it over the minimum. Corollary the sources miss — an open
  hand of mixed-suit chows with no honours and no flowers is close to harmless.

**Voice, and this is the point of the whole feature.** Never say a tile is safe. The only
certainty in HK is a tile whose four copies are gone. *"6 bamboo is probably safer than 5
characters, but nothing here makes it certain"* is a sentence no existing HK product says.

## 5. Fold, including the HK-only reason to

**Finding.** The best published rule is a four-condition disjunction — more than 4 from ready, two
or more opponents close, your tiles all gone, or late with few tiles left — from a weak source and
the only one there is. The HK addition the sources miss: **fold when the hand cannot legally reach
3 faan**, however close to complete it is. A shape-ready 2-faan hand is worth nothing and should
be played as a pure safety hand. A ported riichi engine scores that as "tenpai, push" and is
flatly wrong.

**Change.** A `fold` state in the Coach line that switches the advice from "discard for shape" to
"discard for safety", triggered by the disjunction above plus the faan gate from §1.

## 6. Kongs and the seventh flower — small, rule-driven, high value

- **A kong is one extra draw plus a ~2-faan lottery ticket**, not faan. The kong meld itself scores
  nothing in HK. Say it in those terms.
- **Never 加槓 while any opponent might be waiting on that tile.** Only the added kong can be
  robbed, and the robbed konger pays the whole self-draw amount alone plus a faan.
- **If the hand has or could have four concealed pungs, konging any of them trades up to 10 faan
  for 1** (坎坎糊 forbids kongs; under GGHK even a concealed kong breaks 門前清). Largest single
  kong mistake available.
- **The seventh flower is an immediate 3-faan win and must be claimed before the replacement
  draw.** A hard real-time prompt at the moment the seventh flower lands — this one is a timing
  trap, not advice.

## 7. Config, not constants

The report ends with twelve switches that are all table-variable, of which the game currently has
one (`minFaan`). Shipping the rest as constants produces confidently wrong advice. The two that
change the coach's output most:

- **Doubling schedule** — 全辣 (2^faan) against 半辣 (doubles every two faan). Hard-coding ×2
  overstates danger by about 2.7× at Full Flush.
- **Flowers toward the minimum** — counted, excluded, or "counted but the minimum was raised to
  compensate". Genuinely unsettled; it decides which marginal hands are legal, and therefore every
  discard recommendation in a close hand.

---

## Build order

1. **§1 faan gate** and **§3 claim ordering** — the two correctness bugs, both small, both using
   machinery already in `coach.mjs`.
2. **§6 kong and flower prompts** — a few rules, no new model, immediately visible.
3. **§2 direction naming** — small, and it makes the coach feel like it understands the hand.
4. **§4 danger model** — the real build, and the only part of this that nothing else in Hong Kong
   mahjong does.
5. **§7 config** — when the game needs to play at more than one table's rules.

Skipped: `mahjong-tile-efficiency` (MIT, has an `'HK'` mode) would replace `handDistance` and
`discardChoices`. The fifty lines in `coach.mjs` already do that job and already count live tiles.
Add it when we need its special-hand branches, not before.
