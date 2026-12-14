# Defence in Hong Kong Old Style Mahjong

**Scope note for the report writer:** Hong Kong old-style (香港麻雀 / 廣東牌, 13-tile) is a *thinly documented* variant for defence specifically. The best-sourced material is (a) **rule text** from an official HK competition rulebook and Wikipedia, from which defensive logic can be derived rigorously, and (b) **Cantonese popular-press tip lists**. The dense, quantified defence literature is almost entirely **Japanese riichi**, and it is labelled as such throughout below.

**Source-quality warning.** Several English "HK mahjong strategy" sites that surface for these queries (`mahjongspot.com`, `tilebuddy.app`, `mahjonggame.hk`, `mahjmahj.co`, `rarepike.com`, `mahjongplaybook.com`, `clan-guide.com`, `hk-tryho.com`) are thin SEO/affiliate content with no named authors, no cited data, and in several cases **fabricated-looking statistics** (e.g. clan-guide.com cites "a 2022 competition" showing safe-tile play cut deal-in rate by 15%, and "a 2025 study" showing 20% higher win rate, naming no source — [clan-guide.com](https://clan-guide.com/blog/hong-kong-mahjong-strategy-guide)). I cite them where they are the only source for a HK-specific claim, but **every such claim should be treated as folk heuristic, not evidence**. The one genuinely authoritative source found is the **Hong Kong Mahjong Association (香港麻雀協會) GGHK Classical Hong Kong Mahjong Rulebook** — [PDF](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf) (hereafter **GGHK rulebook**; it is the "十三張清張" = 13-tile *no-flower* competition ruleset).

---

## Q1. With no riichi declaration, what observable signals say an opponent is close to ready?

### Takeaway
HK reading is built from five observable channels — exposed melds (明章), the discard river's suit profile, discard *tempo*, flowers/scoring tiles already banked against the 3-faan minimum, and wall depth. No source gives calibrated probabilities for any of them; the strongest *hard* signal in HK is structural rather than behavioural: **count the opponent's exposed sets**, because four exposed sets means one tile from a win and also triggers a liability rule.

### Cited Findings

**Exposed melds (明章) — the clearest channel**
- "Exposed melds are the clearest signal." Two open runs in one suit, or an open dragon pung, indicate both the hand's direction and roughly its value — [mahjongspot.com HK strategy](https://www.mahjongspot.com/rules/ct13/strategy) *(low-quality source)*.
- An opponent showing a dragon pung or a scoring wind pung "is already partway to the 3-faan floor, so their hand is closer to completion than an empty table suggests" — [mahjongspot.com](https://www.mahjongspot.com/rules/ct13/strategy) *(low-quality source)*.
- Revealed sets show which suit a player is collecting and their likely strategy; a player with 3 exposed melds and only four concealed tiles left has a high chance of being ready — [tilebuddy.app](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/) *(low-quality source)*; the "three melds + four tiles in hand = very likely ready" formulation also appears in Chinese-language tells lists — [Zhihu 如何判断对手有没有听牌](https://zhuanlan.zhihu.com/p/62251079) *(variant not stated; Mainland/general Chinese mahjong)*.
- **Rule-anchored:** the GGHK rulebook defines a **十二章包 / 張張包** liability: when a player reaches 十二章 — i.e. **four exposed set combinations** (明坎, 明順, and kongs of all kinds) — the player who supplied the fourth exposed set pays the entire self-draw amount for all three opponents if that player then self-draws. 「十二章包（張張包）：當某家達到十二章，即是已經有四組明章組合（包括明坎、明順、以及所有種類的槓子），供給第四個明章組合的一家包付自摸分數。若第四個明章組合為暗槓，則沒有人需要包。」 — GGHK rulebook, 得分授受法 §2.
- Same rulebook, **大三元包**: 「當某家的明章組合有齊中、發、白的坎子/槓子時，供給第三副三元牌的一家包付自摸分數。」 (feeding the third dragon pung makes you liable for the whole self-draw).
- English Wikipedia lists further HK liability rules: **九張包** (discarder enabled a pure-flush win after the winner had melded three sets of one suit), **十二張包自摸**, and **五子包生** (discarding a *fresh* tile when five or fewer tiles remain in the wall) — [Hong Kong mahjong scoring rules, Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules).

**Discard river and a suit going quiet**
- "Discards reveal their suit. A player who stops discarding a suit has likely started collecting it," described as "the most common tell in a Half Flush game" — [mahjongspot.com](https://www.mahjongspot.com/rules/ct13/strategy) *(low-quality source)*.
- A player who avoids a suit entirely "may be building a flush or mixed one suit" — [mahjonggame.hk](https://www.mahjonggame.hk/learn/hk-mahjong/strategy) *(low-quality source)*. Also lists "very clean discard patterns" and "discarding safe honours late" as warning signs, and early discarded *sequence* tiles as pointing to an All Pungs (對對糊) plan.
- A *shift* in which suit is being discarded is the signal — e.g. "they were discarding characters and now they're discarding bamboo" — [tilebuddy.app](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/) *(low-quality source)*.
- Cantonese mainstream-media tip list (TVB/myTV SUPER): 「細看對家牌：留意對手出牌順序，估計佢哋叫咩糊，從而防守，避免出銃畀人食糊。」 and 「讀牌知敵：記住枱面出過咩牌，估對手牌型，避免打出佢哋叫糊嘅牌。」 — [myTV SUPER 東張+ 打牌必勝術：拜年打麻雀20個食糊秘訣](https://www.mytvsuper.com/tc/scoopplus/lifestyle/culture/16761055280396/).
- 「如果對家連續打出中張牌（4-6），好大機會佢哋在做清一色或大牌。」 (an opponent repeatedly discarding *middle* tiles is probably building a flush or a big hand) — [clan-guide.com](https://clan-guide.com/blog/hong-kong-mahjong-strategy-guide) *(unsourced claims site)*.

**Discard tempo / speed**
- 「例如，當對手的打牌速度突然加快或減慢，可能是接近聽牌的暗示」 (a sudden change — faster *or* slower — in an opponent's discard speed can hint they are near ready) — [hk-tryho.com 麻雀技巧進階](https://www.hk-tryho.com/blog/mahjong-strategy-tips-guide) *(commercial blog)*.
- "Fast draws and discards might mean they're close to winning or have a clear plan"; sudden hesitation may mean they drew something interesting or are considering a claim; a player making **no calls at all** "could indicate a concealed hand strategy or a Thirteen Orphans attempt" — [tilebuddy.app](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/) *(low-quality source)*.
- Chinese-language tells lists give the sharper version: drawing and discarding the drawn tile **with almost no pause** (摸牌後幾乎不停頓就直接打出 — i.e. tsumogiri) usually means the player is already ready; and a player in a flush who suddenly discards a *middle* tile may have just become ready; as does discarding a tile that had been sitting at the *end* of their hand, or suddenly releasing a safe tile they had been holding — [Zhihu](https://zhuanlan.zhihu.com/p/62251079), [PTT MJ board, 如何判斷別人有沒有聽牌](https://www.ptt.cc/bbs/MJ/M.1604330520.A.CE6.html) *(Taiwanese 16-tile board; the tsumogiri and hand-position tells are variant-independent, the counting is not)*.
- Counterpoint on reliability: a Zhihu respondent argues that guessing an opponent's *specific* wait is largely luck and not reliably inferable, and that the sound approach is to **defend by statistical prior — assume a two-sided (兩面) wait** — [Zhihu 如何判断麻将里的危险张 (search-engine summary; page returned HTTP 403 to direct fetch)](https://www.zhihu.com/question/550790529).

**Wall depth / stage of hand**
- 「進入中盤後期，尤其是牌牆上牌數少於40張時，任何一張從未露面的生張…點炮風險指數級上升」 (once fewer than ~40 tiles remain in the wall, any tile that has never appeared is sharply more dangerous) — surfaced via search of Chinese strategy content; **I could not fetch or verify the originating page, and the "40 tiles" figure is unsupported — treat as folklore** (search result for 港式麻雀 防守 技巧 放炮).
- 「在行將結束的時候一定要謹慎的出牌，防止放炮」 (be especially careful near the end of the hand, when most players are ready) — same caveat, [gameabc.com 麻将技巧——防炮](https://www.gameabc.com/news/201706/3907.html) *(general Chinese mahjong, not HK-specific)*.
- **Rule-anchored:** the 五子包生 liability above means the rules themselves designate "fresh tile with ≤5 tiles left in the wall" as the canonical reckless discard — [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules).

**Flowers**
- Flowers in HK are **immediately exposed and replaced** from the back of the wall: 「如果取得花牌，則需「補花」。」 — [YOHO Hong Kong 香港麻雀規則](https://www.yohohongkong.com/zh-hk/post/1447); the GGHK rulebook describes the opening 補花 round and notes the set is 「136張麻雀牌,視乎規則選用8張花牌」 — flowers are **optional** (the GGHK competition ruleset is 清張, i.e. flowerless).
- **The 3-faan minimum is a rule, not a convention:** 「三番起糊：手牌必須有三番以上才可以食糊。」 — GGHK rulebook, 計分 §3; also 「香港麻雀一般三番起糊」 — [YOHO Hong Kong](https://www.yohohongkong.com/zh-hk/post/1447).
- Round-wind tiles are dangerous for **all** players simultaneously, because a round-wind pung scores for everyone at the table — [tilebuddy.app](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/) *(low-quality source)*; the GGHK faan table confirms 門風/圈風 pung = 1 faan each, 2 faan if the tile is both 「門風及圈風重疊時計兩番」.

**Other rule-derived signals**
- A player who has been declared **相公 / 大相公** (wrong number of tiles) is **barred from winning for the rest of the hand**, including 花糊: 「如果手牌多了﹐稱為「大相公」，這局會被禁止食糊（包括花糊）」 and 「一旦被確認為相公﹐便會被禁止食糊﹐即使後來手牌又回復了正確數目﹐也不能再食糊。」 — GGHK rulebook, 相公 §3–4.
- **Kong exposure cuts both ways:** 「搶槓當自摸：搶槓視為開槓者出銃」 — robbing the kong is scored as the *konger* having dealt in. The Cantonese tip list therefore warns 「槓牌慎行：槓牌加番但易畀人搶槓食糊，特別暗槓要小心，只槓安全牌。」 — [myTV SUPER](https://www.mytvsuper.com/tc/scoopplus/lifestyle/culture/16761055280396/); rule text from GGHK rulebook, 開槓 §2.

### Inferences
- **The highest-confidence HK readiness signal is a meld count combined with the 3-faan floor, not behaviour.** Because HK requires 3 faan to win at all, an opponent's *tile shape* being ready is insufficient — they must also have a faan source. The observable faan sources are exactly the things laid on the table: dragon pungs, seat/round wind pungs, one-suit meld patterns (混一色 3 / 清一色 7), all-pung meld patterns (對對糊 3), kongs, and flowers. This gives a cleanly implementable two-axis danger score: **(shape proximity) × (visible faan source)**.
- **An open hand of mixed-suit chows with no honours and no flowers is close to harmless in HK.** Its only cheap faan route is 平糊 (4 chows, no pungs) at 1 faan, which cannot reach 3 faan on its own. In a flowerless (清張) game such a player is effectively unable to win; in a flower game, their flowers are visible on the table, so the coach can check. *(Derived from the GGHK faan table + 三番起糊; I found no source stating this explicitly — see Gaps.)*
- **Flowers should be read as "banked faan", i.e. as a danger multiplier on an otherwise cheap hand**, and as a mild speed signal (each flower is replaced from the wall, so a flower-rich player has drawn more tiles). The *faan value* of a flower is the missing link — see Gaps.
- **The liability (包) rules make certain reads mandatory, not optional**: before discarding, the coach must check whether the discard would give any opponent their 4th exposed set, their 3rd dragon pung, or their 3rd/4th one-suit meld, because the penalty is not "they might win" but "you pay all three shares even on their self-draw."

### Gaps
- **No calibrated numbers for any HK readiness signal.** No source gives P(ready | 3 exposed melds), P(ready | tsumogiri), or similar for HK. The riichi literature has such numbers but they are declaration-conditioned (see Q3/Q6) and do not transfer.
- **Faan value of a flower not confirmed.** Neither the HK Mahjong Association rulebook (flowerless ruleset) nor YOHO Hong Kong states how many faan a flower is worth. The common convention (own seat flower = 1 faan; 七花/八花 = 花糊) is widely believed but I did not find it in a source I could verify. The GGHK rulebook does confirm 花糊 exists as a category (it is referenced in the 相公 and 詐糊 clauses).
- **Discard-speed tells have no HK-specific source at all.** The only direct speed citations are a commercial Hong Kong blog and Mainland/Taiwanese forum posts.
- **"Fewer than 40 tiles in the wall" threshold is unverifiable** — I could not reach the originating page and no corroborating source gives a wall-depth number. The rules-based ≤5-tiles threshold (五子包生) is the only defensible one.

---

## Q2. How is a safe discard chosen in HK? Standard categories and ranking.

### Takeaway
HK's safe-tile ladder is **materially different from riichi's**, and the difference is one rule: **HK old style has no permanent furiten**. An opponent's own earlier discards are *not* reliably safe against them, so the riichi #1 category (genbutsu) is demoted, and **"three or four copies visible"** becomes the only *certain* safety category.

### Cited Findings

**The rule that drives everything: HK has no permanent furiten**
- The GGHK rulebook's **only** restriction of this kind is same-turn: 「原則上，只要符合了糊牌形和起糊番數便可以食糊。唯獨在同巡內不能食跟張牌。」 (in principle any hand meeting the winning shape and minimum faan may win; *the sole exception is that within the same 巡 you may not win on a 跟張*) — GGHK rulebook, 食糊 §6.
- The rulebook goes further and *explicitly* legalises what riichi furiten forbids: 「即使拆牌打出了暗順組合中的其中一張牌，在下次摸牌前上上家的跟張牌（又稱諸張牌）仍屬合法鳴牌。」 (even if you broke a concealed run and discarded one of its tiles, claiming the corresponding following tile from the player two seats upstream before your next draw is still a legal call) — GGHK rulebook, 鳴牌 §2.
- zh.wikipedia's HK mahjong article describes only a same-turn pass restriction: 「在同一巡中，若有其他玩家打出能讓自己食糊的牌子，但自己放棄了食糊，則在該巡內有另一名玩家打出同一張牌，也不可以喊食糊，只能靠自摸」 — [香港麻雀, 中文維基百科](https://zh.wikipedia.org/wiki/香港麻雀).
- **Sources disagree on how wide this is.** A search-engine summary of the same Wikipedia material asserted a much broader 過水 rule — that after passing on a winning tile you may not win on *any tile in that wait set* (e.g. the whole 1/4/7 line) until you next draw, with a violation treated as 詐糊. **Direct fetch of the Wikipedia article did not contain that text**, so I cannot confirm it. Treat 過水's breadth as **house-variable** and ask the table.
- HK-specific English source states the consequence plainly: "There is no furiten restriction in this game," so "a tile in someone's discard row is not safe against them" — [mahjongspot.com](https://www.mahjongspot.com/rules/ct13/strategy) *(low-quality source, but consistent with the rulebook)*.
- **Direct conflict in the literature:** riichi-derived English guides treat a player's own discards (genbutsu) as 100% safe — [rarepike.com](https://rarepike.com/mahjong/defensive-play/) — and two HK-badged SEO sites also rank "tiles the suspected winner already discarded" as a top-two safe category ([tilebuddy.app](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/), [mahjonggame.hk](https://www.mahjonggame.hk/learn/hk-mahjong/strategy)). Given the rulebook text above, **those rankings are wrong for HK as a hard safety guarantee**; they survive only as a soft Bayesian signal (see Inferences).

**Categories HK sources actually endorse**
- **Four copies visible = the only certainty.** "The only completely safe tile is one whose four copies are all visible" — [mahjongspot.com](https://www.mahjongspot.com/rules/ct13/strategy).
- **Three copies visible = cannot be ponged.** "Tiles with 3 copies already visible are impossible to claim for a pung"; copy-count ladder given as 0 visible = dangerous, 1 = risky, 2 = safer, 3 = "completely safe" — [tilebuddy.app](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/) *(note: "completely safe" at 3 copies is wrong — a chow or a single wait on the 4th copy still exists for suited tiles; it is correct only for honours)*.
- **Honours already ponged by someone else, and terminals in an unclaimed suit**, are listed as the better probabilistic bets, along with tiles from suits two or more opponents keep discarding — [mahjongspot.com](https://www.mahjongspot.com/rules/ct13/strategy).
- **留熟打生 ("keep the cooked, throw the raw") is the canonical Cantonese formulation**: 「盡量留住對家已打過嘅「熟牌」，打出對家未打過嘅「生牌」，減少放銃風險。」 — [clan-guide.com](https://clan-guide.com/blog/hong-kong-mahjong-strategy-guide). Note this is stated *backwards* in that source relative to its own gloss; the standard maxim is 留熟打熟/打熟張 — throw **熟張** (tiles already seen in the river), keep 生張 back. The myTV SUPER version is unambiguous: 「中盤（摸牌第5至12巡階段）後，多打安全牌（如已出過嘅），避免出銃」 — [myTV SUPER](https://www.mytvsuper.com/tc/scoopplus/lifestyle/culture/16761055280396/).
- 「多留意牌河，盡量打已出過嘅熟牌，避免打生張。」 and 「牌池出現的相對安全，出現的越多越安全。」 (the more copies of a tile have appeared in the pool, the safer it is) — HK strategy content surfaced in search; the latter from [bcmaster123.com 港式麻雀遊戲](https://www.bcmaster123.com/post/港式麻雀遊戲-跑馬仔教學) *(gambling-affiliate site — low quality, but the maxim is standard)*.
- **Freshness of a discard matters:** "a tile discarded in the last 2–3 turns is generally more reliable than one discarded 10 turns ago" — [mahjongplaybook.com](https://mahjongplaybook.com/strategy/defensive-mahjong/) *(low-quality source; variant not clearly stated)*.
- **Middle tiles are the thing to hold back:** HK guides advise holding middle tiles when you cannot win, and discarding "isolated tiles before connected ones, and terminals before middles, since these sit in fewer possible runs" — [mahjongspot.com](https://www.mahjongspot.com/rules/ct13/strategy); "middle tiles are riskier than terminals when danger rises" — [mahjonggame.hk](https://www.mahjonggame.hk/learn/hk-mahjong/strategy).
- **Suit-direction safety:** if an opponent is chasing a flush, that suit becomes dangerous and the other two suits are comparatively safe against them — [tilebuddy.app](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/); "avoid honour tiles and terminal numbers that complete common patterns when an opponent is close to winning" — [mahjmahj.co](https://mahjmahj.co/styles/hong-kong-mahjong) *(low-quality source)*.
- **Don't feed sequences:** 「唔好連續打順子相關牌（如一萬後打二萬），易畀人上牌或碰。」 (don't discard consecutive sequence-adjacent tiles) — [myTV SUPER](https://www.mytvsuper.com/tc/scoopplus/lifestyle/culture/16761055280396/).
- **Only kong safe tiles** (because of 搶槓 liability) — [myTV SUPER](https://www.mytvsuper.com/tc/scoopplus/lifestyle/culture/16761055280396/).
- **Choose whom to feed if you must:** 「寧願給得分低的人放炮，也不願給得分高的人放炮。」 (better to deal into the cheap hand than the expensive one) — general Chinese mahjong strategy content surfaced in search *(not HK-specific, and the source could not be individually verified)*.

### Inferences
- **Working HK safety ladder (synthesised; the sources do not publish a single ranked list).** Ordered by certainty, not by folklore:
  1. **All four copies visible** — mathematically impossible to be a wait. *Certain.*
  2. **Three copies of an honour visible** — pung and kanchan/ryanmen do not exist for honours, so only a tanki or shanpon on the 4th copy remains; with three visible, shanpon is dead and only a single-tile tanki survives. *Near-certain.*
  3. **Three copies of a suited tile visible** — kills pung/shanpon waits on it, but **does not** kill chow waits (an opponent holding e.g. 4-5 still waits on 3 and 6). *Partial only — a common beginner error, and the error is present in [tilebuddy.app](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/).*
  4. **Honours with 3+ visible across river and melds, or already ponged by a third party.**
  5. **A tile the feared player discarded *in this same 巡*** — the one category HK rules make genuinely safe, per 「同巡內不能食跟張牌」.
  6. **Tiles in the suit(s) the feared player is actively discarding** (anti-flush read).
  7. **A tile discarded by the feared player recently (last 2–3 turns)** — soft Bayesian evidence only in HK: they did not want it *then* and a wait rarely improves backwards, but no rule prevents the win. **This is the single biggest rules-driven difference from riichi.**
  8. **Terminals (1/9) and unclaimed honours in a quiet suit.**
  9. **Anything fresh (生張), middle tiles (4/5/6) worst.**
- **"Tile discarded since their last draw" is not a meaningful HK category the way it is in riichi.** In riichi it is safe because the player is locked into furiten; in HK it is safe only *within the same 巡*. For a coach, the implementable version is: **a tile is hard-safe against player P only if P discarded or passed on it in the current 巡, or if its copies are exhausted.**
- **Honours deserve a sharper treatment in HK than in riichi** because of 三番起糊: a dragon or seat/round wind is simultaneously (a) a likely *wait* and (b) a *faan source*, so feeding a live dragon is doubly bad — it may complete the hand and it may be the very thing lifting it over 3 faan. A dead honour (3 visible, or already ponged elsewhere) is both safe and valueless to them.

### Gaps
- **No HK source ranks the categories against each other numerically.** Every ordering above is either qualitative in the source or my synthesis.
- **The breadth of 過水 could not be resolved** (same-turn only vs. whole-wait-set-until-next-draw). This is the most consequential open rules question for a defence engine and must be exposed as a configuration flag.
- **No HK data on how much safety "recently discarded" actually buys** without a furiten rule.

---

## Q3. Does suji (筋) or kabe (壁) reasoning transfer to HK?

### Takeaway
**Kabe/wall reasoning transfers cleanly and fully — it is pure tile-counting.** **Suji does not transfer cleanly**: Chinese-language sources state explicitly that suji is a *derivative of the furiten rule*, which HK lacks. The Cantonese 147/258/369 maxim does circulate in HK material, but as an inference about what an opponent *holds*, not as a safety guarantee — and HK sources state it in a logically stronger (and partly unjustified) form.

### Cited Findings
- **Suji's origin is furiten, stated directly:** 「筋牌是在振听规则下衍生出的防守概念。」 (suji is a defensive concept derived from the furiten rule) and 「147、258、369的同花色数牌互为筋牌」 — Chinese-language discussion of 筋牌 theory, surfaced via search; the clearest statements come from [majianhule8.com 麻將 147、258、369 一路的概念是什麼？](https://www.majianhule8.com/t/topic/944) and [114114514.xyz 防守理论](https://www.114114514.xyz/3/3-3/) *(fan/community sites; the furiten-derivation point is however uncontroversial and matches the riichi literature).*
- **Suji only defends against two-sided waits:** suji 「主要用来防守两面搭子」 — it says nothing about kanchan (closed), penchan (edge), tanki (single) or shanpon (pair) waits. Riichi sources put the coverage at roughly 60% of waits, leaving ~40% unprotected (search summary of Japanese safe-tile guides, e.g. [janten.net 安全牌の選び方](https://janten.net/guide/anpai), [tsumoron.com 安全牌](https://tsumoron.com/articles/glossary/anzen-hai/)) — **riichi-derived; treat the 60/40 split as riichi-specific.**
- **HK/Cantonese material does use the 147/258/369 line explicitly:** 「當對手打四萬時，便代表他沒有二萬、三萬，及不需要一萬，按呢套路，你就有安全選擇！」 (when an opponent discards 4-man, it means they hold no 2-man or 3-man and do not need 1-man — on that pattern, you have a safe choice) — [myTV SUPER 東張+](https://www.mytvsuper.com/tc/scoopplus/lifestyle/culture/16761055280396/). **Note the claim is doubly overstated**: discarding 4m neither proves they lack 2m/3m nor, absent furiten, that they cannot win on 1m.
- **Kabe / wall and one-chance / no-chance (riichi vocabulary, mechanism is variant-free):** 「壁：通过4张可见牌来确认待牌被排除的牌」 (the wall: using the four visible copies to rule out a wait) — search summary of Japanese safe-tile guides, e.g. [janten.net](https://janten.net/guide/anpai). The osamuko guide treats a 3-tile kabe as equivalent to **one-chance**, and advises counting it one rank safer during an early riichi; one-chance is "considered safe because the last copy may be in another hand," and "against two riichi, this reasoning doesn't hold" — [osamuko.com, Basic Defense Techniques](https://osamuko.com/basic-defense-techniques-in-mahjong/) **(riichi)**.
- **The riichi safety ladder, for contrast — labelled riichi, do not transfer wholesale.** osamuko's rank chart runs: **SS** genbutsu / furiten tiles (100% safe); **S** yakuhai with 2+ discarded, non-yakuhai wind with 1+ discarded, suji terminals; **A** otakaze winds, double-suji 4/5/6; **B** yakuhai with 1 discarded, suji 2/8, suji 3/7; **C** live yakuhai, suji 2/3/7/8, and the tile discarded immediately before the riichi tile; **D** terminals, single-suji 4/5/6, dora yakuhai; **E** 2/8 and 3/7; **F** no-suji 4/5/6 — "roughly twice as dangerous as 123/789." Spacing between adjacent ranks is "roughly 50% in deal-in probability." Modifiers: tiles adjacent to the riichi declaration tile or to dora drop a rank; **dora ≈ two ranks worse**; the dealer is **~50% more dangerous** than a non-dealer; tiles near dora **~2× more dangerous** — [osamuko.com](https://osamuko.com/basic-defense-techniques-in-mahjong/) **(riichi)**.
- Riichi.wiki's Defense page reportedly carries actual deal-in percentages per class — ≈0% for a 4th honour copy, **1.9% for suji terminals, 8.0% for non-suji terminals, up to 13.9% for non-suji 4/5/6** — [riichi.wiki/Defense](https://riichi.wiki/Defense). **Caveat: I could not fetch this page (HTTP 403); these figures come from a search-engine summary of it and are unverified second-hand, and the wiki reportedly does not state their derivation.** They are also **riichi-only** and conditioned on a riichi declaration.

### Inferences
- **Kabe/wall: transfers 1:1 to HK and should be implemented.** It is arithmetic over visible tiles (river + melds + your own hand + flowers) and depends on no rule that HK lacks. Concretely: if all four 3-dots are visible, nobody can hold a 1-2 or 2-4 shape waiting on 3, so 1-dot's 2/3-side wait is reduced; if all four 8-bam are visible, nobody waits 7/9-bam via a 7-8 or 8-9 shape. Both no-chance (4 visible) and one-chance (3 visible) extend unchanged.
- **Suji: transfers only as a *hand-content* inference, never as a safety guarantee, and the coach must say so.** In riichi, "P discarded 4m ⇒ P cannot win on 1m or 7m" is a theorem (furiten). In HK it is at most "P probably does not hold a 2m-3m ryanmen", which (a) is weak because P may have drawn into it after discarding, and (b) says nothing about the ~40% of waits suji never covered. My assessment: **suji should be used as a tiebreaker between otherwise equal-danger tiles in HK, never as a reason to call a tile safe.**
- **The riichi rank charts are not portable, for a structural reason beyond furiten:** every riichi number is conditioned on a *declaration* that fixes the hand as ready and concealed at a known turn. HK gives no such conditioning event, so the correct HK analogue of "non-suji 4/5/6 = 13.9%" would be a much smaller, much noisier number multiplied by P(opponent is ready). The *ordinal* structure of the riichi chart (middle > edge > terminal > dead honour; dealer-equivalents worse; near-value tiles worse) is what transfers.
- **HK's own flavour of the 147/258/369 maxim is used offensively as much as defensively** (「147打小，258打中，369打大」 for choosing which of three same-line floaters to shed — [bilibili 麻将口诀技巧攻略](https://www.bilibili.com/video/BV1No4y1Z7HA/), *Mainland Chinese framing*), so a developer searching for it will find efficiency advice mixed with defence advice. They are different rules and should not be conflated.

### Gaps
- **No HK-specific study or even HK-specific qualitative source evaluates whether suji works in HK.** The furiten-derivation argument is mine, built on sources that state the derivation in a Japanese/Mainland context.
- **riichi.wiki's percentage table is unverified** (403 on fetch). If the report needs exact numbers, someone should re-fetch that page directly.
- **No quantitative tile-danger work exists for HK, Cantonese, or any non-riichi variant** that I could find. This appears to be a genuine hole in the literature, not a search failure — the Japanese ecosystem has the data because riichi declarations produce clean labelled datasets.

---

## Q4. The folding heuristic — when does a HK player abandon their hand?

### Takeaway
No source gives a quantified HK fold threshold. The best-sourced checklist is a four-condition disjunction (hand ≥4 tiles from ready, 2+ opponents dangerous, your needed tiles dead, wall nearly empty), plus one timing rule: **decide by draws 6–8 whether your hand has a faan path at all**, and fold early rather than late.

### Cited Findings
- **The four-condition fold checklist** (fold if any hold): you are **more than 4 tiles away** from any winning hand; **two or more players** seem close to winning; the key tiles you need have **all been discarded**; it is **late in the round with few wall tiles left**. "Once you fold, your only goal is to avoid being the shooter, and you should discard only proven-safe tiles" — [tilebuddy.app, Tip 9](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/) *(low-quality source; this is the most concrete HK fold rule I found anywhere)*.
- **Timing:** advanced players check **within the first 6–8 draws** whether their hand supports a value path or should "pivot to defense"; and "folding early saves more points than folding late"; and "avoiding a large loss usually matters more than winning a small hand" — [mahjonggame.hk](https://www.mahjonggame.hk/learn/hk-mahjong/strategy) *(low-quality source)*.
- **Fold on value mismatch, not on fear:** when an opponent's exposed melds suggest real value and your own hand is far from completion, "put the hand down"; folding is "a reason to stop pushing a dead hand, not as a reason to play scared"; and the fold-state goal is to "accept a drawn wall as a good result rather than a wasted one" — [mahjongspot.com](https://www.mahjongspot.com/rules/ct13/strategy) *(low-quality source)*.
- **Three opponents ready ⇒ unconditional fold:** 「假如三家听牌，则坚决放弃做牌，不放炮就是胜利。」 (if all three opponents are ready, resolutely abandon building your hand — not dealing in *is* winning) — general Chinese mahjong strategy content surfaced in search; closest attributable page [gameabc.com 麻将技巧——防炮](https://www.gameabc.com/news/201706/3907.html) *(general Chinese mahjong, not HK-specific)*.
- **The Cantonese formulation is about hand quality, not shanten count:** 「當手牌唔靚，就要轉為防守，目標係唔放銃，避免輸大錢。」 (when your hand isn't pretty, switch to defence; the goal is not to deal in, to avoid losing big) — [clan-guide.com](https://clan-guide.com/blog/hong-kong-mahjong-strategy-guide); and 「中盤轉守：頭盤牌差就轉防守，避開大牌，穩穩食小糊。」 (mid-game switch to defence: if your opening hand is poor, go defensive, avoid big hands, settle for small wins) — [myTV SUPER](https://www.mytvsuper.com/tc/scoopplus/lifestyle/culture/16761055280396/).
- **Riichi fold guidance, for contrast (labelled riichi):** no numeric thresholds either, but: at about **2 shanten with a poor hand, consider discarding genbutsu**; against one riichi with no safe tile, **break a pair or triplet to buy safe discards for later turns**; push B/C-rank tiles only if the discard brings you to tenpai or you are around **1 shanten with a good shape**; and point standings override the chart — [osamuko.com](https://osamuko.com/basic-defense-techniques-in-mahjong/) **(riichi)**.
- **Cost of folding, quantified — riichi only:** one analysis puts the expected cost of folding a hand in riichi at **1,100–1,900 points** — [npmahjong.com, What folding in riichi mahjong costs](https://npmahjong.com/blog/what-folding-costs) **(riichi; does not transfer numerically, but the methodology — price the fold rather than treating it as free — does)**.
- **Related riichi datum on open hands:** facing a riichi, players with **no calls dealt in 8.3%** of the time; players with **two calls, 14.7%** — [npmahjong.com, When to call in riichi mahjong](https://npmahjong.com/blog/calling-strategy-riichi) **(riichi)**. The mechanism — an open hand has fewer concealed tiles to use as safe discards — is variant-independent.

### Inferences
- **A HK fold rule has to be stated in faan-cost terms, because HK has no "mangan" anchor and the doubling is steep.** The defensible synthesis from the cited material: fold when `(your distance from a legal 3-faan win) × (P someone is ready)` exceeds `(their visible faan value)`. Operationally, the tilebuddy checklist is the implementable proxy, with one HK-specific addition the sources miss: **fold also when your hand cannot legally reach 3 faan**, however close to shape-complete it is. A shape-ready hand with 2 faan is worth nothing and should be played as a pure safety hand.
- **Fold *earlier* in HK than in riichi**, for a structural reason: HK hands are frequently open (chow/pung calling is unrestricted and there is no yaku requirement beyond the faan floor), so by mid-hand your concealed reserve of safe tiles is small. The riichi 8.3%/14.7% call datum quantifies exactly this effect in the one variant where it was measured, and HK open hands are typically *more* open than riichi ones.
- **HK's "keep a safety reserve" discipline is the practical form of folding.** Because HK lacks genbutsu safety (Q2), a HK player cannot rely on re-throwing the danger player's discards. The HK equivalent of riichi's "break a pair to buy a safe discard" is **deliberately retaining pairs of near-dead honours and terminals from draw ~6 onward** as fold fuel. No source states this; it follows from Q2 + the osamuko pair-breaking advice.
- **The 6–8 draw checkpoint is the right place to put the coach's attack/defend decision**, because it coincides with when melds start appearing and when the first suit-quiet signals become readable.

### Gaps
- **No HK source gives a shanten-based fold threshold** (nothing equivalent to "fold at 2-shanten"). The "more than 4 tiles away" figure in tilebuddy is the closest and is unsourced.
- **No HK source prices a fold** (the opportunity cost of abandoning). The only pricing found is riichi.
- **No source addresses the HK-specific question of folding with a shape-ready but sub-3-faan hand**, which is a situation that cannot arise in riichi (where the yaku requirement is checked differently) and is common in HK.
- **Nothing on how many opponents must look dangerous** beyond "two or more" (tilebuddy) and "all three" (general Chinese sources).

---

## Q5. How does HK's payment structure change defence?

### Takeaway
HK settlement comes in **two incompatible house schemes** — **discarder-pays-all (全銃)** and **discarder-pays-half** — and they imply *different defensive games*. In both, the discarder's exposure is **2× what any single player pays on a self-draw**; the schemes differ in whether you pay anything when *someone else* deals in, which is exactly what determines whether pure folding is profitable. On top of this sit the **包牌 liability rules**, which can make one careless discard cost you all three shares.

### Cited Findings
- **Two schemes, stated as alternatives.** Discarder-pays-all: "The discarder pays the full points... for a 3-faan (8-point) hand, the discarder pays 8 and the other two players pay nothing." Discarder-pays-half: "The discarder pays half the points, and the other half is split between the two remaining players" — i.e. for an 8-point hand, discarder 4, each other player 2. **Self-pick: all three pay**; the winner receives **1.5× the table amount** (8 → 12, i.e. 4 from each) — [Hong Kong mahjong scoring rules, Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules).
- **The official HK Mahjong Association competition ruleset uses discarder-pays-all:** 「全銃：食出銃時由出銃者包付所有分數。」 — GGHK rulebook, 得分授受法 §1.
- **The GGHK payment table (100底半辣上 = 100-base, half-double, rounded up):**

  | 番數 | 出銃 (discarder alone) | 自摸 (each of three) |
  |---|---|---|
  | 3 | 32 | 16 ×3 |
  | 4 | 64 | 32 ×3 |
  | 5 | 96 | 48 ×3 |
  | 6 | 128 | 64 ×3 |
  | 7 | 192 | 96 ×3 |
  | 8 | 256 | 128 ×3 |
  | 9 | 384 | 192 ×3 |
  | 10 | 512 | 256 ×3 |

  — GGHK rulebook, 分數換算表. Note the 出銃 figure is **exactly 2×** the per-player 自摸 figure at every level, and that the limit is 10 faan: 「例牌及上限番數：以10番為上限，例牌一律算10番。」
- **Two doubling schedules exist (house-variable).** "Full spicy" (全辣) doubles every faan: 1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024 at 10 faan. "Half spicy" (半辣) matches it to 4 faan then rises 1.5× on odd faan and doubles every two faan: 16, 24, 32, 48, 64, 96, 128 at 10 faan. Players may also agree a custom table, or divide everything by a constant such as 16 — [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules).
- **HK-specific framing of the defensive consequence:** "the discarder alone pays double," and folding therefore "matters more here than in Taiwanese play because the payout is multiplicative"; a self-pick spreads the cost across all three, "so the discarder's exposure is the key defensive risk" — [mahjongspot.com](https://www.mahjongspot.com/rules/ct13/strategy) *(low-quality source; its own worked numbers — "feeding a 10-faan hand costs 256, and feeding a limit hand costs 768" — are internally inconsistent and should not be quoted)*.
- **Self-draw is worth more to the winner:** a self-drawn win of N faan is worth about **2 to 3 times** a discard win of N faan — [tilebuddy.app, Tip 7](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/) *(low-quality source; consistent with the GGHK table, where 自摸 collects 3 units vs 出銃 2 units, plus the 自摸 1-faan bonus — 「1.3 自摸」, GGHK faan table)*.
- **包牌 (liability) concentrates risk on single discards** — 「包牌成立時，包牌者一力承擔被包牌者自摸時三家合共的失分，其餘兩家免去失分的責任。惟出銃時仍然由出銃者獨力承擔失分。」 (when liability attaches, the liable player alone bears all three players' combined losses on the self-draw, and the other two pay nothing). Triggers in GGHK: 十二章包 (4th exposed set) and 大三元包 (3rd dragon pung); 「包後不包先」 — only one liability per hand, the later-established one. Wikipedia adds 九張包 (pure flush after 3 melds in suit), 十二張包自摸, and 五子包生 (fresh tile with ≤5 wall tiles left) — GGHK rulebook, 得分授受法 §2–3; [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules).
- **False-win penalty is the maximum-faan amount to every player:** 「一般「詐糊」者罰扣例牌分數」 (GGHK rulebook, 罰則 §11 — 例牌 = the 10-faan limit, i.e. 512 in the GGHK table); Wikipedia's half-spicy example gives **384 × 3 = 1,152** — [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules). Also 「暗手一半或以上（少於4張也算）」 exposed from a dropped hand counts as 詐糊 — GGHK rulebook, 罰則 table.
- **Robbing the kong is charged to the konger as a deal-in:** 「搶槓當自摸：搶槓視為開槓者出銃，加計一番，但支付分數時按「自摸」計算，並取代原本其他家對食糊者的包牌責任」 — GGHK rulebook, 開槓 §2 / 得分授受法 §4. (Note the rulebook text appears in two places with 「包自摸」 and 「自摸」 — the sense is that the robbed konger pays at the self-draw rate, i.e. all three shares, and any pre-existing 包 is cancelled.)

### Inferences
- **The two schemes produce opposite fold economics. This is the single most important thing for the developer to parameterise.**
  - **Discarder-pays-all (全銃, HKMA competition default).** Your loss: dealing in = **2 units**; someone's self-draw = **1 unit**; *another player* dealing in = **0**. A pure fold is therefore nearly free — if you can reach a draw or let another player take the hit, you pay nothing. **Fold aggressively; folding is close to a dominant strategy with a bad hand.**
  - **Discarder-pays-half.** On an 8-point hand your loss is: dealing in = **4**; another player dealing in = **2**; self-draw = **4**. Folding does **not** zero your loss — you still pay the non-discarder share whenever anyone wins. **Fold less absolutely: you have standing incentive to keep a live hand, because ending the hand yourself (or reaching a draw) is worth something.** The brief's premise ("discarder pays double, the other two pay once") is this scheme.
  - In both schemes, dealing in is exactly **2× your exposure on a self-draw**, so the coach's internal "cost of dealing in" multiplier is stable at 2 even though the fold economics are not.
- **The doubling schedule sets how fast danger grows with visible faan, and it differs by house.** Under **全辣** each extra faan showing on an opponent's table **doubles** the cost of feeding them — a 7-faan 清一色 is 16× the cost of a 3-faan hand. Under **半辣** it is ~1.5× per faan (6× from 3 to 7 faan). A coach should read opponents' *visible faan* and scale danger by the table's actual schedule; hard-coding ×2 per faan will overstate danger by ~2.7× at the 清一色 level on a half-double table.
- **The 10-faan cap is a defensive relief valve:** once an opponent's visible pattern already guarantees 10 faan, additional faan are free, so there is no marginal benefit to withholding further scoring tiles from them — only to not completing their hand.
- **包牌 should be modelled as a hard constraint, not a probability.** Giving the 4th exposed set, the 3rd dragon pung, or (per the wider list) the 3rd one-suit meld converts a *risk* into a *certainty of paying all three shares if they self-draw*. For a coach this is a veto rule: **never discard a tile that completes a liability-triggering meld unless no alternative exists.**
- **The 五子包生 rule turns "≤5 tiles left in the wall ⇒ no fresh tiles" from advice into a rule-backed veto.** This is the cleanest late-game defensive rule in HK and far more defensible than the folklore "fewer than 40 tiles" threshold.
- **Defend hardest against the dealer-equivalent? No — HK has no dealer payment premium in these tables.** Unlike riichi (where osamuko puts the dealer at ~50% more dangerous) and unlike many Chinese variants, the GGHK table shows no east-seat multiplier, so **who** you fear should be driven by their visible faan, not their seat. *(Caveat: dealer-repeat/連莊 bonuses are a common house rule I could not verify in a source — see Gaps.)*

### Gaps
- **Which scheme is "typical" in HK home play is not settled by any source I found.** Wikipedia presents both neutrally; the HKMA competition ruleset uses 全銃. The brief's premise matches discarder-pays-half. This must be a configuration flag, and the report should not assert one as standard.
- **Wikipedia's internal consistency is questionable.** The fetched summary of the HK scoring article stated that the 包 rules "apply under the discarder-pays-half system, where the discarder pays all losses," which is self-contradictory as rendered. I did not resolve it; a direct re-read of that article is advisable before the report quotes the 包 section's scope.
- **No source quantifies the self-draw 1.5× figure's interaction with the 自摸 1-faan bonus** — it is unclear whether the "winner receives 1.5× the table amount" on a self-pick already incorporates the extra faan or is separate.
- **Dealer/連莊 premiums, 坐莊 bonuses and 跳莊 rules not verified** — commonly house-variable.

---

## Q6. Is there an accepted estimate of danger by tile type in HK?

### Takeaway
**No.** I found no quantitative tile-danger estimate for Hong Kong old style, Cantonese, or any non-riichi variant. All numeric tile-danger work is Japanese riichi and is conditioned on a riichi declaration, which HK has no analogue for. The only transferable content is the riichi chart's *ordinal* structure.

### Cited Findings
- **The only numbers that exist are riichi.** Reported riichi deal-in rates against one riichi: ≈**0%** for a 4th honour copy; **1.9%** suji terminal; **8.0%** non-suji terminal; up to **13.9%** non-suji 4/5/6 — [riichi.wiki/Defense](https://riichi.wiki/Defense). **Unverified: the page returned HTTP 403 to direct fetch; these come from a search-engine summary of it, and the wiki reportedly does not state their derivation.** **Riichi only.**
- **Relative spacing, riichi:** non-suji 4/5/6 is "roughly twice as dangerous as 123/789"; adjacent ranks in the chart differ by "roughly 50% in deal-in probability"; dora ≈ two ranks worse; tiles near dora ≈ 2× more dangerous; dealer ≈ 50% more dangerous than a non-dealer — [osamuko.com](https://osamuko.com/basic-defense-techniques-in-mahjong/) **(riichi)**.
- **Riichi ordinal chart exists separately as a pure ranking** (genbutsu 100% safe down to no-suji 2/8) — [riichi.wiki Tile defense chart](https://riichi.wiki/Tile_defense_chart) *(cited from search results; not fetched)*. **Riichi.**
- **Situation-conditioned riichi statistics exist** (e.g. an oikake riichi declared on average at turn 11, 44% win rate, 15% deal-in rate), tied to specific turns and wait shapes — [Statistical Strategies for Riichi Mahjong](https://www.scribd.com/document/757786074/Statistical-Mahjong-Riichi-Strategy) *(secondary host; not independently verified)*. **Riichi.**
- **HK sources give only ordinal statements, no numbers.** "Middle tiles are riskier than terminals when danger rises" — [mahjonggame.hk](https://www.mahjonggame.hk/learn/hk-mahjong/strategy); discard "isolated tiles before connected ones, and terminals before middles, since these sit in fewer possible runs" — [mahjongspot.com](https://www.mahjongspot.com/rules/ct13/strategy); copy-count ladder 0 dangerous / 1 risky / 2 safer / 3 "completely safe" — [tilebuddy.app](https://tilebuddy.app/blog/10-tips-to-win-more-at-hong-kong-mahjong/). All low-quality sources.
- **The two HK-specific statistics I did find are almost certainly fabricated** and should not be used: safe-tile play giving a deal-in rate 「比平均值低咗15%」 in "2022 competitions", and flexible strategy switching giving 「長期勝率比固定策略嘅玩家高出20%」 in a "2025 study" — both unsourced in [clan-guide.com](https://clan-guide.com/blog/hong-kong-mahjong-strategy-guide). Likewise 「超過70%嘅高手會喺開局頭五圈內，嘗試分析對手嘅打牌風格」 from the same page.

### Inferences
- **A HK danger model has to be built, not looked up.** The tractable construction is combinatorial and needs no variant-specific data: for each candidate discard, enumerate the wait shapes that would be completed by it (ryanmen, kanchan, penchan, tanki, shanpon), weight each by how many copies of the required partner tiles remain unseen (which is exactly kabe reasoning, Q3), and multiply by the suspected player's P(ready). That yields a HK-native danger number from visible table state alone. The riichi literature's ordinal shape falls out of this automatically — middle tiles complete more shapes, terminals fewer, dead honours none.
- **The one riichi number that is safe to reuse as an ordinal anchor is "middle ≈ 2× terminal", because it is a combinatorial fact about how many runs a tile participates in** (5 sits in 3 possible runs, 1 sits in 1), not an artefact of riichi's rules. The *absolute* percentages are not reusable.
- **HK needs one extra danger axis riichi does not have: faan-source danger.** Because of 三番起糊, a live dragon or seat/round wind is dangerous beyond its wait probability — it may be the tile that makes an otherwise illegal hand legal. There is no riichi equivalent (yakuhai danger in riichi is about value, not legality).

### Gaps
- **No HK quantitative tile-danger data exists**, as far as I can determine. This is a real hole in the literature, not a search failure: riichi has the data because declarations produce labelled datasets, and HK produces no such label.
- **riichi.wiki's percentages are second-hand here** and should be re-fetched before being printed.
- **No Taiwanese 16-tile or Chinese Official (MCR) danger numbers found either**, so there is no intermediate variant to triangulate from.

---

## Q7. Worked examples

### Takeaway
**No source I found publishes a worked HK defensive example with tiles, table state and reasoning.** The nearest things are single-situation one-liners. I have therefore built worked examples **from the cited rules above** and flagged them as constructed — they are *derivations*, not findings, and the report should present them as such.

### Cited Findings (the only source-provided situational examples)
- **9-man danger from a 7-man pung:** 「如果對手碰咗七萬或有八萬對子，小心九萬係危險牌，唔好亂出。」 (if an opponent has ponged 7-man or holds a pair of 8-man, treat 9-man as dangerous — don't throw it carelessly) — [myTV SUPER 東張+](https://www.mytvsuper.com/tc/scoopplus/lifestyle/culture/16761055280396/).
- **The 147 line example:** 「當對手打四萬時，便代表他沒有二萬、三萬，及不需要一萬」 — [myTV SUPER](https://www.mytvsuper.com/tc/scoopplus/lifestyle/culture/16761055280396/). *(As noted in Q3, the inference is overstated for HK.)*
- **A 過水 example, from the search-engine summary of Wikipedia that I could not verify in the page text:** you are waiting on 1/4/7-man; the player to your right discards 4-man and you decline; thereafter neither 1-man nor 7-man from the other players may be claimed until you draw again — **unverified, breadth of rule disputed (see Q2)** ([search summary of 香港麻雀, 中文維基百科](https://zh.wikipedia.org/wiki/香港麻雀)).
- **Sequence-feeding example:** 「唔好連續打順子相關牌（如一萬後打二萬）」 (having discarded 1-man, don't follow with 2-man) — [myTV SUPER](https://www.mytvsuper.com/tc/scoopplus/lifestyle/culture/16761055280396/).

### Inferences
**All four examples below are constructed by me from the rules and principles cited in Q1–Q6. They are not quoted from any source.** Tiles are written `1m–9m` (characters/萬), `1p–9p` (dots/筒), `1s–9s` (bamboo/索), `E S W N` winds, `C F B` (中/發/白).

**Example A — the liability veto (from GGHK 十二章包).**
*Table state:* East has exposed `C C C`, `W W W`, `234p`, and holds 4 concealed tiles. Round is East, East's seat wind is E. You hold `3p 4p` among other tiles and have just drawn. The river shows one `5p`.
*Reasoning:* East has **three** exposed sets. Discarding a tile that lets East make a **fourth** exposed set triggers **十二章包** — if East then self-draws, you alone pay all three shares (GGHK 得分授受法 §2). East already shows `C C C` (dragon pung = 1 faan) plus `W W W`; with 混一色 or 對對糊 potential their hand is comfortably over 3 faan. `2p` or `5p` could extend `234p` into a chow East can call. **Rule:** before any discard, check it against every opponent with 3+ exposed sets; if it can be called into their 4th set, veto it regardless of how safe the tile looks as a *winning* tile. Discard a dead honour instead — `N` with three already visible is both unponagable and unchowable.
*Why this is HK-specific:* riichi has no 包 rule, so no riichi defence engine contains this check.

**Example B — genbutsu is not safe (from GGHK 食糊 §6 and 鳴牌 §2).**
*Table state:* South discarded `6s` on turn 4. It is now turn 11. South has since ponged `F F F` and discarded two more tiles. You must choose between `6s` and a fresh `5m`.
*Riichi reasoning (wrong here):* "South discarded 6s, so South is furiten on 6s — 100% safe." *(osamuko rank SS.)*
*HK reasoning:* the GGHK rules bar winning only on a **同巡** 跟張, and explicitly permit claiming a following tile even after you broke and discarded part of the matching shape before your next draw. South may have drawn into a `7s8s` since turn 4 and may legally win on `6s`. `6s` is a **soft** favourite — South did not want it seven turns ago and a wait rarely moves backwards — but it is **not** a safe tile. If a genuinely hard-safe tile is available (all four copies visible, or a tile South passed on **this** 巡), take it instead.
*Coach wording:* "6s is probably safer than 5m, but nothing in HK makes it certain — there is no furiten here."

**Example C — the sub-3-faan dead hand (from 三番起糊 + GGHK faan table).**
*Table state:* You hold `234m 567m 345p 99s` + `7s`, i.e. shape-wise one tile from a win on `7s/9s`-ish shapes, all concealed, no flowers in play (清張 table), no honours, three suits.
*Reasoning:* Even if you complete it you score 平糊 (1 faan) + possibly 門前清 (1) + 自摸 (1) = at most **3 faan only if you self-draw**; on a discard you have **2 faan and cannot legally win** (三番起糊, GGHK 計分 §3). Meanwhile West has exposed `111p`, `999p`, `789p` — three one-suit melds, pointing at 清一色 (7 faan) and triggering 九張包 risk if you feed the suit.
*Decision:* this is a **fold**, despite being one tile from "ready", because the hand cannot legally win off a discard. Stop drawing toward it, keep `99s` as fold fuel (a pair gives you two guaranteed-identical discards), and never discard dots.
*Why this is HK-specific:* this situation cannot arise in riichi in this form; a defence engine ported from riichi would score this hand as "tenpai, push" and be flatly wrong.

**Example D — the ≤5-tile endgame veto (from 五子包生).**
*Table state:* 5 tiles remain in the wall. You hold one tile that has never appeared (`4p`, 生張) and one `S` of which three copies are visible in melds and river.
*Reasoning:* discarding a fresh tile with ≤5 wall tiles left attaches **五子包生** liability ([Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)) — the discard is not merely risky, it makes you liable. Discard `S`: three visible kills any shanpon on it and honours have no chow waits, leaving only a bare tanki. **Rule:** below the 5-tile mark, the coach should refuse all 生張 and spend any dead honour or 4th-copy tile it has been hoarding. This is the concrete reason for the "keep fold fuel from draw ~6" discipline in Q4.

**Example E — reading the quiet suit, with the HK value correction.**
*Table state:* North's river over 9 turns: `E, 1m, 9m, 2m, C, 7m, 3m, 8m, N` — no bamboo at all, and North has ponged `555p`. You hold `6s` (fresh), `2m` (North discarded 2m on turn 4), and `W` with all four copies visible.
*Reasoning:* North has discarded characters freely and **no bamboo for nine turns** — the canonical suit-quiet signal ([mahjongspot.com](https://www.mahjongspot.com/rules/ct13/strategy), [mahjonggame.hk](https://www.mahjonggame.hk/learn/hk-mahjong/strategy)). With `555p` ponged, the read is 混一色 in dots+bamboo? No — the pung is dots, the quiet suit is bamboo; the consistent read is a **dots/bamboo-free characters discard pattern**, i.e. North is collecting *both* non-character suits, which fits 對對糊 or a dots 混一色 with bamboo pairs held back. Either way **bamboo and dots are hot and characters are cold**.
*Discard choice, in HK order:* `W` (4 copies visible — the only *certain* safe tile, Q2 rank 1) > `2m` (North's own earlier discard — soft only, Q2 rank 7) > `6s` (fresh middle tile in the quiet suit — worst available, Q6). A riichi-trained engine would likely rank `2m` as 100% safe and tie it with `W`; in HK that is a bug.

### Gaps
- **No published HK worked examples found.** This is the largest content gap in the assignment. If the report needs *sourced* examples, candidate avenues I did not exhaust: Cantonese-language mahjong books (none appeared in search results), LIHKG/HKGolden mahjong threads, and HK Mahjong Association tournament commentary. Chinese-language worked examples do exist for Mainland variants (e.g. [Zhihu 3分钟的实例分析麻将技巧](https://zhuanlan.zhihu.com/p/163340699)) but are not HK and were not verified.
- **Examples A–E are derivations, not evidence.** They are internally consistent with the cited rules but have not been reviewed by any HK player or source. They should be labelled as such in the report.

---

## Cross-cutting: house-variable items a coach must expose as configuration

All of these are confirmed or strongly indicated as varying by table, and each changes defensive output:

1. **Settlement scheme** — 全銃 (discarder pays all) vs discarder-pays-half. Confirmed as alternatives by [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules); GGHK competition uses 全銃. **Determines whether folding is free.**
2. **Doubling schedule** — 全辣 (×2/faan) vs 半辣 (doubling every 2 faan). [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules); GGHK uses 100底半辣上. **Determines how fast danger scales with visible faan.**
3. **Flowers in play or not** — 「視乎規則選用8張花牌」, GGHK rulebook §1.1; the GGHK competition set is 清張 (flowerless). **Flowerless makes cheap open hands near-harmless; flowers rescue them.**
4. **Breadth of 過水** — same-巡 only (GGHK 食糊 §6, zh.wikipedia as fetched) vs whole-wait-set-until-next-draw (asserted in a search summary I could not verify). **Determines whether "declined tile" safety exists at all.**
5. **Faan floor** — 三番起糊 is standard (GGHK 計分 §3; [YOHO Hong Kong](https://www.yohohongkong.com/zh-hk/post/1447)) but houses play 1-faan or 5-faan minimums. **Changes which opponents can legally win.**
6. **Faan cap** — 10 faan in GGHK; [Wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules) notes 10 is typical. **Caps danger scaling.**
7. **Which 包牌 rules are in force** — GGHK uses 十二章包 and 大三元包 only; Wikipedia additionally lists 九張包, 十二張包自摸, 五子包生. **Each is a hard discard veto when active.**
8. **詐糊 penalty size** — GGHK: 例牌 (max-faan) deduction; Wikipedia: max-faan points to each of three (384×3 = 1,152 half-spicy). **Relevant to whether the coach should ever advise a marginal win claim.**
