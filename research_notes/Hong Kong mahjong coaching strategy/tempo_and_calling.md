# Hong Kong Old Style mahjong: trading speed against value, and the economics of claiming discards

**Scope note / headline caveat for the report writer:** I could not find any Hong Kong Old Style source that states quantitative thresholds of the kind the brief asks for (shanten counts, draws-remaining cutoffs, "switch if it costs N discards"). HK/Cantonese mahjong has no equivalent of the Japanese riichi strategy literature — no books with EV tables, no simulation studies, no equivalent of Fukuchi/Hirasawa/Tenhou-statistics culture that I could locate in English or Chinese. What exists is: (a) precise, citable **faan tables**, from which the economics can be derived arithmetically; (b) **qualitative** advice in English-language general-mahjong FAQs (Tom Sloper's Sloperama) that is explicitly variant-labelled and sometimes says "Chinese/HK"; (c) qualitative Chinese-language advice that is mostly **Taiwanese 16-tile or Mainland/online-platform**, not HK; (d) quantitative/criteria-based work only in **Japanese riichi**, which transfers poorly for the specific reason set out in Q4. Where I give a number it is either sourced or clearly flagged as an arithmetic inference from a sourced faan table.

---

## Q1. What concretely tells a strong player to switch direction mid-hand (abandon a cheap near-ready hand for a slower expensive one, or abandon a flush and just go out)?

### Takeaway
No HK source gives a numeric switch rule. The only concretely stated triggers are **tile-availability triggers** ("copies of the tile I need are already dead → the pattern is dead") and **stage triggers** ("pivot from mid-game onward"); the stage boundaries that do get numbers come from a general-mahjong FAQ, not an HK-specific one. The strongest usable signal in the sources is the HK-specific concept of **叫飛 (number of winning tiles)** — recompute it after a hypothetical call or switch, and compare.

### Cited Findings
- HK Old Style guidance: "Track tiles: if several copies of a needed tile have already been discarded, the pattern may no longer be realistic," and "Pivot: switch to a more achievable goal when the tiles for a high-value pattern stop appearing, **especially from mid-game onward**." — [Mahjong 4 Friends, Hong Kong Old Style guide](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide)
- Same HK source, on taking the discard vs waiting for self-draw (a speed/value trade inside a ready hand): "With more copies still live in early to mid-game, waiting to draw the winning tile can earn the double payment. **Near the end, or when only one copy remains, claiming it is safer.**" — [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide)
- Stage boundaries (general/Chinese strategy page, not HK-specific): "Opening roughly the first 7 turns; middle game after about turns 6–8; endgame around turns 12–16 or when the wall is short." Endgame instruction is explicitly defensive: "Discard tiles that others have already discarded, since your strong hand is useless if someone else wins first." — [Sloperama, Chinese strategy page](https://sloperama.com/shanghai/Images/chinstrat.htm)
- Same page, on committing mid-game: "**Middle game:** Pick a goal, such as all Pungs or a Pure hand, and build toward it." Opening instruction is the opposite: "discard unrelated tiles and keep your options open." — [Sloperama, chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- Wall-exhaustion constant: "The game stops with fourteen tiles left in the wall." "When the wall is low, discard only tiles already visible in the discard area." — [Sloperama, chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- Explicit "be flexible, switch" advice, labelled Chinese/Western: "Be flexible. If one plan isn't working, switch." Switch "when discards and melds show your target has become impossible." — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- HK/Cantonese-specific metric — **叫飛**: "叫飛 is the number of tiles you can win on once ready. If you are waiting on 2 tile types it is 叫2飛; 3 types is 叫3飛." The source states that single-suit shapes such as 清一色 greatly increase 叫飛 because of the extra combinations, and that **when judging "pung or don't pung" you should first compute your 叫飛 after the call**. — [Sing Tao Headline (星島頭條) life-tips article, surfaced via search; direct fetch blocked by redirect loop](https://www.stheadline.com/lifetips/3315165/)
- Wait-width numbers to feed a 叫飛 comparison (generic, all variants): a two-sided wait (e.g. 4-5 waiting 3/6) has 8 live tiles; a one-sided wait (1-2 waiting 3) has 4. A connected pair such as 4-5 has 8 useful draws; an isolated 9 has far fewer paths (only 7-8-9 or 9-9-9). — [Rarepike, Mahjong Strategy](https://rarepike.com/mahjong/strategy/)
- Flush wait width (general/Chinese page): "Pure-hand waits can range from 5 to 9 winning tiles." — [Sloperama, chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- Speed-vs-value situational list (generic, variant-labelled table on the same page puts Hong Kong under "speed, simple hands, aggressive play"): **favour speed** when you are dealer (a win extends your deal), when you are ahead, when multiple opponents look close to ready, or when your shape is naturally fast. **Favour value** when you are behind, when you start with many tiles in one suit or rare honours, when opponents are discarding generously, or **when the wall still has many tiles left**. Default is "moderate value with good efficiency; deviate only when the situation clearly demands it." — [Rarepike](https://rarepike.com/mahjong/strategy/)
- Opposite-direction advice (Chinese Official / MCR, reader case): take the win that is available now rather than holding for a bigger hand, "because the risk that someone else wins first is too high." — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- Contradiction to note: the same FAQ also carries "Chinese: go for high-scoring combinations, since only a few are needed to win the game" alongside "un-American (general): chows are cheap, so steady small wins can put you ahead, but take big-win opportunities when they appear." — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- Mainland/online-platform advice (labelled: Tencent 欢乐麻将 platform guides, **not** HK): when your hand shape is already favourable, do not call loosely; only consider calling to escape a bad shape. "手牌不佳可使用吃碰牌改变进牌次序优化" (a poor hand can use chi/pon to change the draw order and optimise). — [game.xiaomi.com strategy columns, surfaced via search](https://game.xiaomi.com/viewpoint/1359077112_1675913613414_100)

### Inferences
- The only **mechanically checkable** switch signal in the sources is a dead-tile count: a coach can implement "pattern is dead when fewer than N live copies of the tiles the pattern still needs remain visible-or-unseen", because that is exactly what the HK source describes qualitatively ("several copies already discarded → not realistic").
- The 叫飛 framing gives the cleanest implementable rule: compute 叫飛 (winning-tile count) for each candidate direction, multiply by remaining draws, and compare against faan. That is an EV sketch the sources support conceptually, though no source performs the calculation.
- The "favour value when the wall is still deep / favour speed when it is shallow" pairing in Rarepike, combined with the HK source's "pivot from mid-game onward", implies a single monotone rule: **value-seeking is a function of draws remaining**, and the switch point is around the mid-game (roughly turns 6–8 by the chinstrat staging, with ~18 draws per player in a 13-tile game before the 14-tile dead wall).
- Sources conflict on direction of travel (MCR "take the win now" vs Chinese "chase big hands"). For a coach, this is a genuine open parameter, not settled wisdom.

### Gaps
- No source states a shanten count at which to switch, a number of discards you may spend switching, or a "tiles gone from the wall" threshold. I found none in HK, Cantonese, Taiwanese or Mainland sources.
- No HK source discusses abandoning a flush *to go out cheaply* in the specific "I'm ready but it's only 混一色-minus-one" sense. The closest is the generic "pivot" advice above.
- I could not retrieve the Sing Tao 叫飛 article's full text (redirect loop); the 叫飛 content above is from the search engine's extract of it, so the surrounding reasoning and any numbers in the body are unverified.

---

## Q2. How does the table minimum (commonly 3 faan) drive this? What happens when a player is ready but the hand does not clear the minimum?

### Takeaway
The 3-faan floor is the single dominant structural fact in HK Old Style: a bare four-sets-plus-pair hand (雞糊) is worth **0 faan**, and under 三番起糊 declaring it is **詐糊 — a false win, penalised, not merely disallowed**. So the hand you must build is not "a complete hand" but "a complete hand that happens to score 3", and the cheap faan sources that get you there (dragon pung, seat wind, round wind, no-flowers, self-draw, concealed) are 1 faan each — which is why HK play is built around pung-ish, honour-ish, flush-ish shapes rather than chow-ish ones.

### Cited Findings
- "Most games require a minimum of 3 faan to win." The minimum faan requirement is listed explicitly as **house-variable**. — [Wikipedia, Hong Kong mahjong scoring rules](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
- 雞糊 (chicken hand) = **0 faan**: "any 4 sets of pungs/sequences plus 1 pair can win, but scores no faan at all, i.e. zero faan." And: "若然牌局以三番起糊，食雞糊則會被當作詐糊！" — if the table is 三番起糊, winning on a 雞糊 **is treated as a false win (詐糊)**. — [粵語維基百科, 廣東麻雀計番](https://zh-yue.wikipedia.org/wiki/%E5%BB%A3%E6%9D%B1%E9%BA%BB%E9%9B%80%E8%A8%88%E7%95%AA)
- Cantonese-language framing of the two house conventions: HK tables run either **跑馬仔** (no faan minimum) or **三番起糊** (3 faan to win); both must be agreed before the first hand, together with the **faan cap**, "generally 8 faan or 10 faan". Under 三番起糊, winning without enough faan "會被視為食詐糊" (is treated as a false win). — [Pinkoi HK blog, mahjong guide](https://blog.pinkoi.com/hk/lifestyle/2211-mahjong)
- Faan cap figures: Wikipedia gives the absolute maximum as 13 faan, with "a common house modification caps recognized faan at 10" and 8 as another example — [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules). One HK Old Style platform states a flat **8-faan limit** — [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide). A simplified-Chinese Wikipedia line notes older tables played 「雞四」 — 雞糊 (0 faan) allowed as the floor with a 4-faan cap — [粵語維基百科, 廣東麻雀計番](https://zh-yue.wikipedia.org/wiki/%E5%BB%A3%E6%9D%B1%E9%BA%BB%E9%9B%80%E8%A8%88%E7%95%AA)
- Platform implementation of the floor: "A hand must earn at least 3 fan before a player can declare Mahjong on this platform. A hand that is complete but below the minimum **cannot be declared.** Mahjong 4 Friends does not allow 'chicken hands', and some groups do, so house rules matter." This source records **no further penalty**. — [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide)
- **Conflict to flag:** on the penalty for being ready-but-short, the Cantonese sources say declaring it is 詐糊 (penalised false win); the English HK Old Style platform guide says it simply cannot be declared (software blocks it). Both are "true" — one describes live play, one an app — but a coach needs to know which regime it is in. Neither source states the size of the 詐糊 penalty. Wikipedia notes penalties in HK scoring "apply only under discarder-pays-half," so the penalty regime is itself coupled to the payment convention. — [粵語維基](https://zh-yue.wikipedia.org/wiki/%E5%BB%A3%E6%9D%B1%E9%BA%BB%E9%9B%80%E8%A8%88%E7%95%AA); [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide); [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
- **The faan menu, i.e. the routes to 3** (Wikipedia HK scoring rules unless noted):
  - 平和 / All Chows (Common Hand): **1**
  - 門前清 Concealed hand: **1** (not awarded to hands concealed by definition)
  - 自摸 Self-draw: **1**
  - Dragon meld: **1 each**; seat wind or prevailing wind meld: **1 each**; double wind (seat = prevailing): **2**
  - No flowers/seasons (無花): **1**; flower matching own seat wind (正花): **1**; a complete set of all four flowers or all four seasons (一台花): **2**
  - 對對糊 All in Triplets: **3**
  - 混一色 Mixed One Suit (half flush): **3**
  - 清一色 All One Suit (full flush): **7**
  - 小三元 Small Dragons: **5** (inclusive of the dragon-meld faan); 大三元 Great Dragons: **8** (inclusive)
  - 小四喜 Small Winds: **6**, "usually also Mixed One Suit (+3)"
  - 七對子 Seven Pairs: **4**, "played in some variants only; Kongs may be banned"
  - Limit hands at 10 faan: All Honours (字一色), Self Triplets (坎坎糊), Orphans, Nine Gates. At 13: Great Winds, All Kongs, Thirteen Orphans. Limit hands take **no wind/dragon/flower bonuses**.
  — [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules); the 門前清/自摸/平糊/對對糊/混一色 values are independently confirmed in Cantonese at [粵語維基](https://zh-yue.wikipedia.org/wiki/%E5%BB%A3%E6%9D%B1%E9%BA%BB%E9%9B%80%E8%A8%88%E7%95%AA)
- **花糊 as a bypass of the whole hand-building problem:** drawing any **7 of the 8 flower tiles** is an immediate self-drawn win worth **3 faan** — exactly the minimum — regardless of the 13 tiles in hand. All 8 flowers (大花糊 / "Eight Immortals") is **8 faan**. — [粵語維基](https://zh-yue.wikipedia.org/wiki/%E5%BB%A3%E6%9D%B1%E9%BA%BB%E9%9B%80%E8%A8%88%E7%95%AA). An HK/Cantonese consumer guide repeats this: "集齊8隻花牌中嘅7隻，已經有三番㗎啦!" (collecting 7 of the 8 flowers is already 3 faan) — [search extract of HK scoring guides, surfaced for query 雞糊 三番起糊](https://zh.wikipedia.org/zh-hans/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E8%83%A1%E7%89%8C%E5%88%97%E8%A1%A8)
- **Conflicting claim on flowers and the minimum:** a search extract for "mahjong 3 faan minimum strategy Hong Kong" asserted "Flowers never count towards the points necessary for a minimum hand. They only add bonus faan once you're already legal." I could not pin this to a specific fetched page (candidate: [Sloperama FAQ 17](https://www.sloperama.com/mjfaq/mjfaq17.html), **not individually verified**), and it sits awkwardly against the sourced 花糊 = 3 faan rule above. Treat as a genuine house-rule fork: some tables let flower faan count toward the floor, others do not.
- Prescription for living with a 3-faan floor (general FAQ, explicitly framed as advice for a 3-fan-minimum table): "your best beginning strategy if your opponents insist on a 3-fan minimum is to just go for one-suit hands (pure or semipure), all-pung hands, or all-honors hands." — search extract, candidate source [Sloperama FAQ 17](https://www.sloperama.com/mjfaq/mjfaq17.html), not individually verified
- Opposite note from the same family of sources: "Chinese (minimum-fan play): with the right flowers, you can go out with an otherwise weak hand." — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html); [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- HK Old Style platform's own version of the same instruction: "**Build for fan early:** because fan is required to win, plan toward a pattern such as Dragon pungs, seat wind sets, all pungs, or a flush instead of only completing four sets and a pair." — [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide)
- Payment schedules (what a faan is worth, i.e. the exchange rate between speed and value). Wikipedia gives two common HK tables:
  - **Full spicy (全銃):** points = 2^faan → 3 faan = 8, 4 = 16, 5 = 32, 10 = 1024, 13 = 8192.
  - **Half spicy (半銃):** doubles every two faan from 4 onward, odd faan above 4 = 1.5× the previous → 3 faan = 8, 5 = 24, 7 = 48, 10 = 128, 13 = 384.
  - Self-pick: winner receives 1.5× the table amount **and all three other players pay**.
  — [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
- An HK Old Style platform's table (8-faan cap), which matches half-spicy: 1→2, 2→4, 3→8, 4→16, 5→24, 6→32, 7→48, 8→64. — [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide)

### Inferences
- **The exchange rate at the floor is brutal and this is the key number for a coach.** On both published schedules, 3 faan = 8 and 4 faan = 16. So **one extra faan on a minimum hand doubles the payout**, and 3→5 faan triples it (8→24 on half spicy, 8→32 on full spicy). Above ~5 faan on half spicy the marginal faan is worth much less (5→6 is 24→32, +33%), while on full spicy every faan keeps doubling all the way to the cap. **Therefore: on a full-spicy table, value-chasing stays worthwhile much deeper into the faan range than on a half-spicy table.** This is derivable arithmetic from the Wikipedia schedules, not a sourced claim by any strategist.
- The floor makes HK **a minimum-constraint game, not a maximisation game**. The first 3 faan are compulsory and nearly free if you have the right raw material (dragon pung + seat wind + self-draw = 3; 混一色 alone = 3; 對對糊 alone = 3; 7 flowers = 3), and are impossible otherwise. So the real mid-hand question is binary — "does this direction clear 3?" — before it is ever "which direction scores more".
- Because the cheap 1-faan units (dragons, seat/round wind, self-draw, concealed, no-flowers) are mostly **honour-tile and win-condition** faan, and because 平糊 (all chows) is only 1, the floor structurally penalises chow-based hands and rewards pung-based and honour-based hands. See Q6.
- **Standard options when ready but short** (reconstructed from the faan menu; no source lists them as a set, so flag as inference): (1) don't declare — keep drawing and try to upgrade the wait or add a faan; (2) break the wait to add a scoring element (swap a chow for a pung of your seat wind/a dragon; move a chow into suit to reach 混一色); (3) stay on the wait but hold out for **自摸** (+1 faan **and** triple payment) rather than take a discard, which the HK platform source explicitly endorses for early/mid-game; (4) hope for flowers (無花 is lost the moment you draw one; 正花 +1; 7 flowers = instant 3-faan win); (5) give up on winning and play purely defensively.
- Option (3) is the cheapest "find a faan" in the game: it costs nothing structural and is worth +1 faan plus a 1.5× multiplier plus payment from all three opponents, i.e. roughly a 4.5× swing versus a discard win at the same faan on the same schedule (arithmetic from the Wikipedia payment rules). A coach should surface "you are at 2 faan — self-draw makes it legal" as a distinct state.

### Gaps
- No source states the **size** of the 詐糊 penalty in HK Old Style, and Wikipedia says penalties depend on the discarder-pays-half convention, so this is house-variable and unquantified in my sources.
- Faan-value disagreements I could not resolve: 清一色 is 7 in the Wikipedia table, 7 in the zh-yue body text, but **10 in the zh-yue page's own navigation box**; 大三元 is 8 in Wikipedia and the zh-yue body but 10 in its navbox; 對對糊 is 3 on Wikipedia but **6** per another guide surfaced in search; 小四喜 is 6 on Wikipedia but **10** on Mahjong 4 Friends, whose special-hand set also differs (大四喜 15, 九蓮寶燈 15, 十八羅漢 18 vs Wikipedia's 13/10/—). Treat every faan value above ~3 as house-variable and make it configurable.
- I found no HK source quantifying how often hands actually fail the 3-faan floor, nor any data on how often players take option (1)–(5).

---

## Q3. Calling: when is claiming a pung or chow right, and when does it cost more than it gains? What are the stated costs?

### Takeaway
Every source that addresses it says the default is **don't call** — "don't claim the first discard that completes a set" — and the costs are consistently enumerated as: one fewer draw for you, revealing three tiles and your direction, permanently freezing those tiles, forfeiting the 門前清 faan, and (unstated in HK sources but real) making it much harder to fold. The affirmative case for calling is stated only qualitatively: call when the hand is far from ready, when the call secures a scoring element that the closed hand cannot get, or when the tile is the last live copy.

### Cited Findings
**The default-off rule and the costs**
- "Don't claim the first discard that completes a set. Claim only when you have a clear plan and the tile moves your hand closer to winning. Keep a pair rather than rushing to pung a matching tile. Early on, hold off on melding to stay concealed and avoid signaling your plan." — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- Explicitly labelled **Chinese/HK/Western**: "Don't be quick to chow or pung. **Concealed hands score better, and melds reveal your intentions.** Flower-based play is a separate reason to limit melds, since **each meld means one fewer draw from the wall.**" — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- "Melds reveal **three** of your tiles, and they narrow your options." "Don't take a discard for a Pung or Kong unless you have a clear plan and it moves the hand toward a win. **Keep a pair rather than rushing to pung a matching tile, since pairs are harder to build than pungs.**" "Beginners often think melding is progress, but **it is a cost**." — [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- "Exposing a set shows other players how far your hand has progressed, which is why players try to avoid it." "**Exposed sets are fixed.**" A claimed discard "must be exposed as part of that set. It can never go into the concealed hand." An exposed pung can be promoted to a kong **only from a self-drawn tile**, never from a discard. — [Sloperama mjfaq20](https://sloperama.com/mjfaq/mjfaq20.html)
- Concealed sets are "a happy secret" — a completed chow or pung held in hand need not be exposed. — [Sloperama mjfaq20](https://sloperama.com/mjfaq/mjfaq20.html)
- Beginner-habit framing: "When first learning to play, it's typical to grab every opportunity to meld a Pung or Chow" — presented as a habit to unlearn. — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- Generic cost/benefit list: **gains** = faster completion, access to specific tiles, denying tiles to opponents; **costs** = reveals your hand, reduces flexibility, loses concealed-hand bonuses. Guideline given: "**Calling early for cheap sets is usually bad. Calling to complete an expensive hand when one set away is usually good.**" — [Rarepike](https://rarepike.com/mahjong/strategy/)
- **The tempo cost falls on third parties too** (Chinese-language, Mainland/online-platform sources, **not** HK): a call out of turn destroys the draw order — when the upper-seat player pungs a tile discarded by the lower seat, the two players in between **each lose a draw**. One platform guide: "碰了之後自己還會少一次摸牌的機會" (after you pung, you also lose one of your own draws), and people who "see a pair and pung" have not thought about their hand's direction. — [game.xiaomi.com strategy columns, surfaced via search](https://game.xiaomi.com/viewpoint/1359077112_1677556170203_100)
- Mainland/platform guidance (label: online 欢乐麻将, not HK): "大多數情況下不要進行碰牌，除非手牌長期摸不到需要的牌" — in most cases do not pung, unless you have gone a long time without drawing what you need. And: "見牌就吃碰對做牌不利" — calling on sight is bad for hand-building. — [game.xiaomi.com](https://game.xiaomi.com/viewpoint/1359077112_1683765956211_100)
- Sequencing warning from the same family: if you call to reorder draws, you must still have your middle-tile partial sets intact in hand, and you expose yourself to someone sniping your winning tile. — [game.xiaomi.com](https://game.xiaomi.com/viewpoint/1359077112_1681735043967_100)

**When calling is right**
- **Honours should be punged on sight** (Chinese-language; Taiwanese/Mainland framing, but the logic applies in HK because dragon/seat-wind pungs are 1 faan each): "通常字牌（尤其是三元牌或自己的風牌）出現時，因為無法組成順子，只要有機會就應該馬上碰掉以確保台數" — honour tiles (especially dragons or your own wind) cannot form sequences, so whenever one appears you should pung it immediately to lock in score. **Stated exception:** very early in the hand with a very bad hand, keep it as a defensive safe tile. — [game.xiaomi.com](https://game.xiaomi.com/viewpoint/1359077112_1683765956211_100)
- **Pung the last live copy (絕張).** Calling a tile of which no copies remain relieves a dead shape and lets you rebuild; some players follow 「有番必碰、絕張必碰」 (always pung if it scores, always pung the last copy). — [game.xiaomi.com](https://game.xiaomi.com/viewpoint/1359077112_1677556170203_100)
- **Defensive calling:** against an opponent building a flush, punging a tile of their suit when it appears both lowers their chance of completing 清一色 and reduces your own deal-in risk. — [game.xiaomi.com](https://game.xiaomi.com/viewpoint/1359077112_1683765956211_100)
- **Don't pung when you are pair-heavy:** with five or six pairs in hand, do not rush to pung — keeping the pairs serves 七對子 (4 faan in HK where allowed). — [game.xiaomi.com](https://game.xiaomi.com/viewpoint/1359077112_1677556170203_100)
- **It usually takes about two calls to matter:** the same source notes that reaching a ready hand by calling generally requires two effective calls before it counts as working. — [game.xiaomi.com](https://game.xiaomi.com/viewpoint/1359077112_1677556170203_100)
- HK Old Style mechanics that shape the economics: pung/kong can be claimed from **any** player; a chow only from the player to your immediate left; priority is **win > pung/kong > chow**, with ties going to the player nearest in turn order after the discarder; once exposed a set must remain part of the winning hand. — [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide); [Mahjong Time, HK rules](https://www.mahjongtime.com/Hong-Kong-Mahjong-Rules-4.html)
- Claim window (Asian variants incl. HK): a discard is claimable for about **3 seconds**; the window closes earlier if the next player racks the drawn tile. Racking immediately to shut the window is described as an aggressive tactic. — [Sloperama mjfaq20](https://sloperama.com/mjfaq/mjfaq20.html)
- Forum-level warning, general: "calling chi/pon/kan is not necessarily a good thing, so don't just call willy-nilly at every opportunity." — [Reach Mahjong forum, surfaced via search](https://reachmahjong.com/en/forum/viewtopic.php?p=51744)

**Quantitative work (all Japanese riichi — see Q4 on transfer)**
- Criteria framework attributed to Hirasawa Genki: calling is justified when (1) it supplies a yaku the closed hand might lack, (2) **it effectively reduces shanten by 2 or more steps**, (3) the game situation demands speed, or (4) the hand is already high-value through dora. — [riichi.neocities.org, Topic 05: Calls, §5.9](https://riichi.neocities.org/topic-05-calls.html)
- Same page §5.6: "calling **trades value for speed**, and speed is sometimes more important than value." Conditions favouring a call include "the hand is **too far from tenpai to finish closed in time**" and "the hand is an expensive one, like honitsu or toitoi, where the open penalty is acceptable." §5.7 pre-call checks: confirm a yaku survives the call; don't call every completing tile; consider what the meld reveals ("a pon of honors signals a likely yakuhai hand"). — [riichi.neocities.org §5.6–5.7](https://riichi.neocities.org/topic-05-calls.html)
- Stated heuristic: "**the further from tenpai you are, the more calling is warranted**, as long as yaku is kept." — [riichi.neocities.org §5.8](https://riichi.neocities.org/topic-05-calls.html)
- An EV sanity-check rule of thumb from a riichi forum (opinion, explicitly not data): "**halving the hand value should at least double the winning chances** to be interesting (= save EV)." The same poster: the choice depends on the situation, and opening after someone has declared riichi makes no sense. — [Reach Mahjong forum, surfaced via search; direct fetch failed on a TLS error](https://reachmahjong.com/en/forum/viewtopic.php?p=60236)
- Another riichi poster concedes "I haven't read any books by Japanese experts who've analyzed the statistics to compute the actual expected values" — i.e. even in the best-studied variant, published per-call EV tables were not located. — [Reach Mahjong forum, surfaced via search](https://reachmahjong.com/en/forum/viewtopic.php?p=59876)
- Japanese-labelled advice in the English FAQ: "Don't meld Chows without a definite yaku plan. Don't meld Pungs unless Reach is out of reach. **With 20 or fewer tiles left and a weak hand, consider melding to reach tenpai**, but watch what you discard." — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html) (riichi; the 20-tile figure is the only draws-remaining call threshold I found anywhere)

### Inferences
- The "cannot fold" cost the brief asks about is **not stated in any HK source I found**, but follows mechanically from the sourced rules: exposed sets are fixed and must remain in the winning hand, claimed tiles can never return to the concealed hand, and each call removes a tile from hand — so a called hand has fewer spare tiles to use as safe discards. A coach can present this as a derived cost, not a quoted one.
- In HK the cost side of a call is **smaller** than in riichi (only 1 faan of 門前清 at stake, no riichi/ippatsu/menzen-tsumo/ura-dora to forfeit — see Q4) while the benefit side is **larger** for honour pungs (each dragon/seat-wind pung is +1 faan *and* a step toward 對對糊 at 3). This means the HK calling threshold should be **more permissive than riichi for pungs of honours and suit-pure tiles**, and roughly as restrictive for everything else.
- Reconciling the sources into a coachable ordering, strongest-to-weakest reason to pung in HK: (1) a dragon or your seat/round wind — buys a faan outright and is otherwise unformable; (2) a tile that is the last live copy of something you need; (3) a tile that keeps a 混一色/清一色 or 對對糊 alive when you are still far from ready; (4) a defensive pung of a suspected flush-builder's suit; (5) ordinary number tiles when your hand is bad and the wall is shrinking. Do **not** pung: when pair-heavy (七對子), when the hand is already fast and closed, when the call leaves you under 3 faan with no route up, or when it breaks a 坎坎糊/門前清 plan.
- The "about two effective calls" remark is the closest thing to a shanten-reduction threshold in the Chinese sources and lines up with the riichi "reduces shanten by 2 or more" criterion. A coach could implement "call if this call plus one plausible follow-up gets you to ready" as the practical test.

### Gaps
- No HK-specific source states a turn number, draws-remaining count or shanten count at which to start calling. The only such numbers I found (20 tiles left; 2+ shanten reduction; 3-shanten worked example) are **riichi**.
- The Chinese-language "when to pung" material I could retrieve is from Mainland online-platform guides and Taiwanese blogs, not Hong Kong. I did not find an HK forum (e.g. LIHKG) thread or an HK-authored strategy article on calling timing; the Sing Tao 叫飛 piece is the only HK-press item I located and I could not fetch its body.
- Amy Lo's *The Complete Book of Mah-Jongg* is described by an HK bookseller as "the first Mahjong book to cover the Cantonese or 'old rules' game fully", including "rules, tactics, techniques, strategy" — [Bookazine HK listing](https://bookazine.com.hk/products/the-complete-book-of-mah-jongg-an-illustrated-guide-to-the-asian-american-and-international-styles-of-play). This is the single most likely authoritative print source for HK calling tactics and I could not access its contents. **Recommend acquiring it.**

---

## Q4. Does concealment pay in Hong Kong old style specifically? Is there a concealed-hand faan, how large is it, and does the riichi reasoning transfer?

### Takeaway
Yes there is a concealed-hand faan — **門前清, 1 faan** — and it is tiny in absolute terms but, because of where the floor and the payment curve sit, it **doubles the value of a minimum hand**. It is not awarded to hands that are concealed by definition, and at least one HK Old Style implementation does not list it at all, so it is house-variable. The riichi reasoning does **not** transfer: in riichi, closing the hand gates riichi, ippatsu, menzen tsumo, pinfu, ura dora and a 1.5–2× value multiplier; in HK it buys one faan and nothing else.

### Cited Findings
- **門前清 Concealed hand = 1 faan**, and it is "not awarded to hands that are concealed by definition." — [Wikipedia, HK mahjong scoring rules](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
- Cantonese definition: 門前清, 1 faan — "winning without any chow, pung, or kong, **including concealed kongs**." — [粵語維基, 廣東麻雀計番](https://zh-yue.wikipedia.org/wiki/%E5%BB%A3%E6%9D%B1%E9%BA%BB%E9%9B%80%E8%A8%88%E7%95%AA)
- Which hands don't get the extra faan (because they are concealed by definition): 七對子, 十三么, 坎坎糊 (self-triplets), 九子連環 — all already require concealment. — [Chinese-language search extract citing HK faan tables and moegirl 門前清自摸和 entry](https://mzh.moegirl.org.cn/%E9%BA%BB%E5%B0%86/%E7%95%AA%E7%A7%8D/%E9%97%A8%E5%89%8D%E6%B8%85%E8%87%AA%E6%91%B8%E5%92%8C)
- **坎坎糊 is the concealment-maximal HK hand: 10 faan (limit), and it is 對對糊 with no pung and no exposed kong** — i.e. in HK the big concealment payoff is a *hand type*, not a *bonus*. — [Chinese-language search extract of HK faan tables](https://zh-yue.wikipedia.org/wiki/%E5%BB%A3%E6%9D%B1%E9%BA%BB%E9%9B%80%E8%A8%88%E7%95%AA); limit value corroborated as "Self Triplets 10" at [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
- **House-variability:** one HK Old Style platform's full fan list does **not include any concealed-hand bonus at all** — its closest item is the 1-fan Self-Drawn Win. — [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide)
- Size comparison against hands players actually make (all Wikipedia HK table): 門前清 1 vs 混一色 3, 對對糊 3, 清一色 7, 小三元 5, 大三元 8, 七對子 4. — [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
- **Riichi, for contrast (explicitly labelled Japanese riichi):** "closed tenpai is roughly **1.5–2× an equivalent open hand**"; **honitsu drops from 3 to 2 han** and **chinitsu from 6 to 5 han** when opened; calling "eliminates riichi, ippatsu, menzen tsumo, and ura dora." An open hand cannot declare riichi at all. — [riichi.neocities.org, Topic 05](https://riichi.neocities.org/topic-05-calls.html); open-hand/riichi exclusivity also at [Rarepike](https://rarepike.com/mahjong/strategy/)
- Generic statement that the concealment bonuses are "critical in Riichi Mahjong" — the adjective is used only for riichi on that page. — [Rarepike](https://rarepike.com/mahjong/strategy/)
- Chinese-language source making the transfer caveat itself: several Japanese yaku require 門前清 (riichi, 平和, 一盃口, 四暗刻) and others lose value when opened — "這是日麻的規則，香港麻雀的計番方式不完全相同，只能參考其思路" (these are Japanese rules; HK faan scoring is not the same, so you can only borrow the reasoning, not the numbers). — [search extract of Chinese-language HK/JP scoring comparisons](https://mzh.moegirl.org.cn/%E9%BA%BB%E5%B0%86/%E7%95%AA%E7%A7%8D/%E9%97%A8%E5%89%8D%E6%B8%85%E8%87%AA%E6%91%B8%E5%92%8C)
- Cross-variant note: in HK the **flush faan is not reduced by opening the hand** — the Wikipedia and Cantonese tables give 混一色 3 / 清一色 7 with no open/closed distinction, unlike riichi's 3→2 and 6→5. — [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules); [粵語維基](https://zh-yue.wikipedia.org/wiki/%E5%BB%A3%E6%9D%B1%E9%BA%BB%E9%9B%80%E8%A8%88%E7%95%AA)

### Inferences
- **The headline number for a coach: 門前清 is worth 1 faan, but on both published HK payment schedules 3 faan = 8 points and 4 faan = 16, so keeping a minimum hand closed doubles its payout.** Stack it with 自摸 (also 1 faan, plus a 1.5× multiplier, plus payment from all three opponents) and a bare-minimum closed self-drawn hand is worth several times the same hand won open on a discard. So concealment in HK pays **most at the bottom of the faan range** and **least at the top** — on a half-spicy table, adding 門前清 to a 7-faan 清一色 moves 48→64 (+33%), a far weaker incentive than 8→16 (+100%) at the floor. (Arithmetic from the Wikipedia/Mahjong-4-Friends schedules; no source states this.)
- **The riichi reasoning does not transfer.** Riichi's concealment premium is roughly 1.5–2× *plus* an entire set of closed-only yaku and the dora-reveal lottery; HK's is one additive faan on a 3-to-8-or-10-faan scale with no flush penalty for opening. Any coaching rule imported from riichi will be systematically **too reluctant to call** in HK. The one piece that does transfer is the *shape* of the criterion — call when it supplies something the closed hand cannot get, when it cuts the distance to ready by two steps, or when the situation demands speed — because that reasoning is about distance and tempo, not about the Japanese scoring table.
- Where concealment *does* dominate in HK is the specific case of **坎蚊糊/坎坎糊 (concealed all-triplets, 10 faan limit)**: there, every pung you call destroys a limit hand, so the cost of a single call is the whole difference between 3-ish faan and the limit. A coach should treat "am I plausibly on 坎坎糊?" as a hard call-veto, in the way riichi treats "am I plausibly on riichi?".

### Gaps
- I found no HK-specific source that *argues* about whether concealment is worth chasing — only tables that state the 1-faan value. The judgement above is my arithmetic, not an HK strategist's.
- Whether 門前清 stacks with 平糊 at particular tables, and whether a hand with only a **concealed kong** still counts as 門前清, differ between my sources (the Cantonese page explicitly says concealed kongs break it; Wikipedia's wording does not address kongs). House-variable.

---

## Q5. Is there standard advice on claiming the very first discards versus late ones? Does the answer change with how many tiles are left in the wall?

### Takeaway
Yes, and it is the most consistent advice across every source and variant: **almost never call on the opening discards, and become progressively more willing to call as the wall shrinks** — with the one HK/Chinese-flagged exception that an honour tile (dragon or your own wind) should be punged the moment it appears, because it is pure faan and cannot be formed any other way.

### Cited Findings
- "**Early on, hold off on melding to stay concealed and avoid signaling your plan.**" — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- "**Early on, resist melding every chance. Waiting keeps your hand hidden and gives you a chance at a concealed hand, since many good tiles remain in the wall.**" — [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- Opening-phase instruction is to stay uncommitted: "**Opening:** develop your hand by discarding unrelated tiles and keep your options open. Terminals (1s and 9s) appear in fewer melds, so discard them early if you have no clear plan. **Hold your own wind and the round wind until they look hopeless.**" — [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- Stage boundaries: opening ≈ first 7 turns; middle after turns 6–8; endgame turns 12–16 or when the wall is short. — [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- Wall-dependent discard safety (Chinese and Japanese advice both): avoid discarding tiles not yet seen as the wall shrinks. "If you see none of a tile in the discards, it's risky to throw late in the hand." — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- Concrete lateness odds: in one worked case with **13 tiles left in the wall**, an opponent had about a **1-in-4 chance** of holding a specific tile (less with a longer wall). — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- **The one explicit draws-remaining call threshold I found anywhere** (riichi, labelled): "With **20 or fewer tiles left** and a weak hand, consider melding to reach tenpai, but watch what you discard." — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- HK-specific lateness rule for the *final* claim decision: early-to-mid game with copies still live, wait to self-draw for the double payment; "**near the end, or when only one copy remains, claiming it is safer.**" — [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide)
- **Early-discard exception for honours** (Chinese-language, Taiwanese/Mainland sourced): pung dragons and your own wind as soon as they appear, since they cannot form sequences; **the stated exception is the very earliest part of the hand with a very bad hand**, where keeping the honour as a safe defensive tile is better. — [game.xiaomi.com](https://game.xiaomi.com/viewpoint/1359077112_1683765956211_100)
- Early-call ambiguity rule (same family of sources): if you cannot yet read what the discarder is building, don't rush the pung — you lose a draw and may speed up the other players. — [game.xiaomi.com](https://game.xiaomi.com/viewpoint/1359077112_1675913613414_100)
- Claim-window mechanics that make "first discards" decisions real-time: ~3-second window in Asian variants, closed early if the next player racks. — [Sloperama mjfaq20](https://sloperama.com/mjfaq/mjfaq20.html)
- Endgame posture: "**Endgame:** Defend. Discard tiles that others have already discarded, since your strong hand is useless if someone else wins first." Game ends with 14 tiles left in the wall. — [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)

### Inferences
- The sources describe a **monotone function of draws remaining**: deep wall → call almost nothing except honours (concealment and flexibility are cheap to keep, and the draws will come); shallow wall → call to get ready at all, because a closed hand that never gets there is worth zero. The riichi "≤20 tiles" figure is the only published inflection point; for HK, the corresponding figure is unsourced and should be a tunable parameter, but the chinstrat staging (turns 12–16 of ~18) implies something similar.
- There is a **structural asymmetry between the first few discards and the rest in HK specifically** that no source states explicitly: on the opening discards, players throw honours and terminals, so the tiles available to claim are disproportionately the ones that are either pure faan (dragons, winds → pung on sight) or near-worthless (terminals → don't). That makes the first-discards rule nearly binary in HK — pung the honour, ignore everything else — rather than a judgement call.
- Because HK has no furiten and no riichi declaration, there is **no mechanical penalty for switching your wait late**, which means a HK player retains more option value from staying closed late than a riichi player does. This weakly argues for calling *later* in HK than the riichi threshold, not earlier.

### Gaps
- No HK source gives a tiles-left threshold for "now start calling". Every number in this section is either general-mahjong or riichi.
- No source quantifies how much a call costs the two intervening players in tempo terms (the Chinese sources describe the mechanism but give no numbers).

---

## Q6. What is the accepted wisdom on calling a chow at all in HK, given it can only be taken from the player to your left and often scores nothing?

### Takeaway
Two genuinely opposed positions exist in the sources, and the disagreement is worth surfacing rather than resolving: the **tile-count** argument says chows are roughly twice as easy to complete as pungs and are therefore the natural engine of a fast hand; the **faan-structure** argument says that in HK a chow-based hand tops out at 平糊 = 1 faan and so cannot clear the 3-faan floor on its own. The reconciliation implied by the sources is that a chow in HK is only worth taking when it serves a flush (混一色 3 / 清一色 7) or when you already have the floor covered from flowers, winds or dragons.

### Cited Findings
- **All Chows (平糊 / Common Hand) = 1 faan** — [Wikipedia, HK mahjong scoring rules](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules); confirmed as 平糊 1 faan, "four chows plus a pair", at [粵語維基](https://zh-yue.wikipedia.org/wiki/%E5%BB%A3%E6%9D%B1%E9%BA%BB%E9%9B%80%E8%A8%88%E7%95%AA); "All Chows: 1" at [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide)
- Against: "**Hong Kong Old Style has a 3 faan minimum, so a chow-only hand needs extra bonuses to be a legal win.**" — [McGill Mahjong blog, surfaced via search](https://mcgillmahjong.blogspot.com/2014/10/a-look-at-neglected-yaku.html)
- For: Tom Sloper's tile-count calculation gave about **4 usable chow tiles versus 2 pung tiles**, making chows "roughly twice as easy"; he called chows the "basic strategy", though the exchange assumed a 13-tile variant the questioner described only loosely. — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- For, in a minimum-fan context (MCR, labelled): a reader summarised Tom's advice on reaching a 6-point MCR minimum as "going for 1-point chows to supply the missing points"; Tom's own reply emphasised that "**chows are cheap, so steady small wins can add up.**" — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- Counter-balance from the same author: "**Chow hands aren't necessarily the best. Pung hands can use Winds and Dragons**" — and pung hands are not confined to one suit. — [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm); same point in the search extract for the chow/pung query
- Commitment cost of the first chow: "**Once you have one Chow, make the rest of the hand Chows and/or one suit.**" — [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- Structural handicaps of the chow, HK-specific: a chow may be claimed **only from the player to your left**, and only on your turn; pung/kong can be claimed from anyone; and on a contested discard **pung beats chow** (win > pung/kong > chow). — [Mahjong Time, HK mahjong rules](https://www.mahjongtime.com/Hong-Kong-Mahjong-Rules-4.html); [Mahjong 4 Friends](https://mahjong4friends.com/guides/hong-kong-old-style-mahjong-guide); [Sloperama mjfaq20](https://sloperama.com/mjfaq/mjfaq20.html); priority also in [MCR Rulebook 2006](https://mahjong.dk/hubfs/Mahjong%20documents/MCR/MCR_Rulebook_2006.pdf) (MCR, labelled)
- Shape-quality rule bearing on which chow to take: "a two-way incomplete chow call is better than a two-pair call"; prefer two-way waits to one-way waits. — [Sloperama, Weekly Mah-Jongg column](https://sloperama.com/mahjongg/column147.html); [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- Riichi counterpart for comparison (labelled): "Don't meld Chows without a definite yaku plan." Chi is available only from the left, only for sequences, and is overridden by pon/kan from anyone and by ron; the riichi teaching page gives **no separate chi decision criteria** beyond the general call criteria. — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html); [riichi.neocities.org §5.2](https://riichi.neocities.org/topic-05-calls.html)

### Inferences
- **The chow's problem in HK is not its tile count, it is its faan ceiling.** Running the faan table: four chows + pair = 平糊 1; add 自摸 1 and 無花 1 and you are at 3 — legal, minimum value. A chow hand therefore clears the floor *only* with help from win-condition faan, flowers or concealment, every one of which is 1 faan and partly out of your control (and 無花 is destroyed by drawing a single flower). By contrast four pungs + pair = 對對糊 3 **on its own**, and a dragon or seat-wind pung inside it adds 1 more. **This asymmetry — 3 faan for free from pungs vs 1 from chows — is the strongest single argument in the whole research for why HK play is pung-oriented, and it is derivable directly from the sourced faan tables.**
- Therefore the defensible HK rule for chowing: **chow only if (a) the chow is in the suit you are flushing (混一色 3 / 清一色 7, neither of which is reduced for an open hand in HK), or (b) you already hold ≥2 faan of win-condition/flower/honour material so that 平糊 + extras clears 3, or (c) the wall is short, you are far from ready, and a cheap legal win is better than no win.** The sources support each clause separately; none states the rule.
- The "only from your left" restriction means roughly **one-third of the discard stream** is chowable versus all of it for pungs, which compounds the faan disadvantage. A coach should treat chow opportunities as scarce *and* low-value, i.e. require a higher bar, not a lower one, than for pungs — the inverse of the generic tile-count intuition.
- Because a chow commits you (the chinstrat "once you have one chow…" rule), the first chow is a **direction-setting decision** in HK, not a tempo decision: it effectively declares 平糊-or-flush and forecloses 對對糊/坎坎糊.

### Gaps
- I found no HK-authored statement of the "when to chow" rule. The two positions above come from a general-mahjong FAQ and a blog aside; the reconciliation is mine.
- No source quantifies how often HK hands actually win as 平糊 versus 對對糊/混一色/清一色. Such a distribution would settle the question and I found none.

---

## Q7. Worked examples, with tiles and reasoning

### Takeaway
I found **no worked example in any Hong Kong Old Style source** — not one tile-by-tile calling or switching decision. The worked examples below are what exists: wait-shape examples from a general Chinese-strategy page, and a single full calling decision from a Japanese riichi teaching page. The riichi one is the only complete "here is the hand, here is the call, here is why" example I located in any variant.

### Cited Findings
**Riichi, fully worked (clearly labelled Japanese riichi — transfer caveats in Q4)**
- Hand: **3m 4m | 6p 7p 8p | 2s 3s 5s 6s | 5z 5z | 6z 7z**. Situation: East-2, roughly **3-shanten**, holding a pair of haku (5z). On **turn 4**, an opponent discards 5z.
  - **For pon:** a haku triplet guarantees 1 han of yakuhai; the remaining shape keeps two-sided (ryanmen) partial sets (3m4m, 2s3s, 5s6s); shanten drops significantly.
  - **Against pon:** riichi, ippatsu, menzen tsumo and ura dora are all forfeited, and reaching a closed ready hand from 3-shanten is uncertain.
  - **Verdict: pon.** Attributed to the heuristic that "the further from tenpai you are, the more calling is warranted, as long as yaku is kept."
  — [riichi.neocities.org, Topic 05: Calls, §5.8](https://riichi.neocities.org/topic-05-calls.html)

**Wait-shape examples (general/Chinese strategy page, applicable to HK's 13-tile structure)**
- **2-2-2-4** (rest of hand complete): wins on **3 or 4**.
- **2-2-2-3**: wins on **1, 3, or 4**.
- **2-3-4-5-6**: wins on **1, 4, or 7** — the "1-4-7" pattern.
- **2-2-2-3-4-5-6**: wins on **1, 3, 4, 6, or 7**.
- **1-1-1-2-3-4-5-6-7-8-9-9-9** (Nine Gates / Heavenly Gates): wins on **any number** of the suit.
- Discard choice: with a dead pair and a 2-Bam pair, **discard one 2-Bam and keep 2-Bam + 3-Bam** (converting a pair into a two-sided partial set).
- Defensive corollary of 1-4-7: if the player to your right discards a 4, discarding a 1 or 7 is usually safer.
- "Prefer two-way waits to one-way waits."
— all from [Sloperama, Chinese strategy page](https://sloperama.com/shanghai/Images/chinstrat.htm)

**Tile-efficiency micro-examples (generic)**
- 4-5 of a suit: **8 useful draws** (four 3s, four 6s). Isolated 9: only the 7-8-9 or 9-9-9 paths.
- A 5 fits three sequences (3-4-5, 4-5-6, 5-6-7); a 1 fits only 1-2-3.
- Waiting on 3-or-6 to complete 4-5 = **8 tiles**; waiting on 3 to complete 1-2 = **4 tiles**.
- One pair early is efficient; zero pairs means you must create one; **three or more pairs conflict** with sequence-building.
- Listed common errors: keeping isolated honours, breaking a pair to chase a sequence, holding terminals when middles are available, failing to recalculate after each draw.
— [Rarepike, Mahjong Strategy](https://rarepike.com/mahjong/strategy/)

**Tile-reading examples**
- "Avoid feeding a high-scoring hand. **When a player makes a third meld in one suit, that's a warning sign.**" — [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- "If a pair of Dragons has been discarded, the third and fourth are probably safe." — [Sloperama chinstrat](https://sloperama.com/shanghai/Images/chinstrat.htm)
- With **13 tiles left in the wall**, an opponent holds a given specific tile with probability about **1 in 4**. — [Sloperama mjfaq08](https://www.sloperama.com/mjfaq/mjfaq08.html)
- Base rate for defence calibration: "In four-player play, you win about **25%** of hands at best." A discard win (ron) typically costs the dealer-in the full hand value, while a self-draw is split among the other players. — [Rarepike](https://rarepike.com/mahjong/strategy/) — note that in HK the self-draw case is **1.5× the table amount paid by all three**, so the HK self-draw premium is larger than this generic description implies, per [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)

### Inferences
- The absence of HK worked examples is itself the finding: a coach for HK Old Style cannot be validated against published example decisions the way a riichi coach can. The faan tables are the only hard ground.
- A HK-flavoured version of the riichi §5.8 example can be constructed by substitution and would invert the verdict's *reasoning* while keeping the *conclusion*: swap the haku pair for a pair of 紅中 (red dragon) and the decision becomes easier, not harder, because punging it buys **+1 faan of a required 3** and costs only the 1-faan 門前清, with no riichi/ippatsu/ura to lose. Flag this as a constructed illustration, not a sourced example, if the report uses it.
- Conversely, a HK player holding a 坎坎糊 shape (many concealed triplets) faces the opposite call: punging the third copy destroys a **10-faan limit hand** to gain tempo on a 3-faan floor. That is the single largest call-veto in HK and has no riichi analogue of comparable size relative to the scale.

### Gaps
- **No HK Old Style worked example of any kind** — no calling decision, no mid-hand switch, no "ready but short of 3 faan" case study. This is the biggest hole in the research. Likely places to look that I could not access: Amy Lo, *The Complete Book of Mah-Jongg* (described by an HK bookseller as the first book to cover the Cantonese/"old rules" game fully, with "rules, tactics, techniques, strategy", listed at HK$160 — [Bookazine HK](https://bookazine.com.hk/products/the-complete-book-of-mah-jongg-an-illustrated-guide-to-the-asian-american-and-international-styles-of-play)); and HK Chinese-language player forums, which did not surface in English-interfaced web search.
- No quantitative work on calling rates or EV exists for HK that I could find. The only quantitative material in any variant was riichi, and even there a riichi forum participant states he knows of **no** published Japanese expert statistical analysis computing actual per-call expected values — [Reach Mahjong forum](https://reachmahjong.com/en/forum/viewtopic.php?p=59876). Treat all EV heuristics (including the "halve the value, double the win rate" rule) as opinion.
- Sources that blocked retrieval and may hold relevant material: the Sing Tao 叫飛 article (redirect loop), a Bilibili pung-strategy article (CAPTCHA), the playeahk HK faan guide (HTTP 403), and a Reach Mahjong forum thread on call EV (TLS error).

---

## Appendix: variant labelling summary (for the report writer)

| Source | Variant | Reliability |
|---|---|---|
| Wikipedia *HK mahjong scoring rules*; 粵語維基 *廣東麻雀計番* | **HK Old Style / Cantonese** | Good for faan values and rule structure; internally inconsistent on some values (see Q2 gaps) |
| Mahjong 4 Friends HK Old Style guide | **HK Old Style**, as implemented by one platform | Good for its own rule set; its special-hand values diverge from Wikipedia; no concealed-hand faan listed |
| Pinkoi HK, Sing Tao, HK consumer scoring guides | **HK Old Style** | Consumer-press level; good for conventions (跑馬仔 vs 三番起糊, caps, 叫飛 vocabulary), not for tactics |
| Sloperama (mjfaq08, mjfaq20, chinstrat, columns) | **Mixed, explicitly labelled per item**; some items tagged "Chinese/HK" | Tom Sloper is a recognised authority; qualitative only; Q&A items are individual opinion |
| Rarepike strategy page | **Generic**, with a per-variant table that tags HK as "speed, simple hands, aggressive" | Unattributed web guide; useful framing, no sourcing |
| game.xiaomi.com / Tencent 欢乐麻将 columns | **Mainland Chinese online platform rules** — NOT HK | Platform marketing/strategy columns; reasoning is transferable, numbers and faan logic are not |
| kikinote, uptogo (Taiwanese blogs) | **Taiwanese 16-tile** — NOT HK | Explicitly different hand size and 台 scoring; do not import thresholds |
| riichi.neocities.org; Reach Mahjong forum; McGill Mahjong blog | **Japanese riichi** (McGill item makes one HK aside) | Best-developed calling criteria anywhere; transfers only in shape, not magnitude (Q4) |
| MCR Rulebook 2006 | **Mainland Chinese Official (MCR)** — NOT HK | Authoritative for MCR; 8-point minimum and a different faan system |
| HK Mahjong Association league rulebook (Google Doc surfaced repeatedly in Chinese searches) | **Japanese riichi**, as run by a HK body — NOT HK Old Style | Verified by direct download: it is a 立直麻雀聯賽規則 (riichi league rulebook). Do not mistake it for HK Old Style material |
