# Kong (槓) and Flower (花) Decisions in Hong Kong Old Style Mahjong

**Source-quality note up front.** The single best primary source found is the Hong Kong Mahjong Association (香港麻雀協會 / GGHK) tournament rulebook, *GGHK 麻雀大賽 十三張清張麻雀規則* ("13-tile Clean-Hand Hong Kong Mahjong Rules"), a PDF published by the association itself — [GGHK Classical Hong Kong Mahjong Rulebook (CN)](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). Its text was extracted locally with `pdftotext`; all Chinese quotations below are from that extraction. Important caveat for the writer: this rulebook is **清章 ("clean") tournament HK mahjong, which plays without flower faan** — its faan table contains no flower entries at all. It is therefore authoritative on kongs and near-silent on flower scoring. Flower scoring had to be sourced from Wikipedia (EN and ZH), a UK HK-mahjong league faan table, and secondary rule sites, which disagree with each other.

I found **very little published, attributable HK-specific *strategy* writing on kong timing** — far less than on the rules. This is flagged repeatedly in the Gaps sections and is itself a finding.

---

## Q1. When is declaring a kong right? When is it better to keep four tiles as pung + spare, or not declare at all? What do strong players actually say?

### Takeaway
Declaring is always optional, but the key structural fact is that **four identical tiles left undeclared do not form a set** — they count as a pung plus one dead floater, so you are choosing between "kong now, locked and exposed" and "pung + a tile that can only be discarded or used in a chow". Published HK-specific strategic guidance on the timing decision is thin to nonexistent; the concrete advice I could find with numeric thresholds comes from non-HK or variant-unspecified sources and must be labelled as such.

### Cited Findings
- Declaring is optional and the undeclared four tiles are **not** a kong: "四張暗手同款牌，若不開槓，則不算槓子" (four identical tiles in the concealed hand, if not declared, do not count as a kong set) — [GGHK rulebook, §面子 definitions](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- Same point stated explicitly for players in English, with the consequence spelled out: "if you wish to use a concealed kong as one of your sets but you do not declare it, then you will not have enough tiles to complete the four sets and the pair you need to win" — [Old Hong Kong Mahjong rules, Tabletopia](https://c.tabletopia.com/games/old-hong-kong-mahjong/rules/mahjong-rules/en)
- It is "not compulsory to call a kong once it can be formed", and a player "can even break it into a chow by discarding one of the tiles" — [Hong Kong Mahjong rules & strategy, CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/)
- **You do not have to declare on the turn you draw the fourth tile.** For both the concealed kong and the added kong: "You can declare a concealed kong on any of your turns, but only immediately after you draw a tile from the wall or a replacement tile" — [Tabletopia](https://c.tabletopia.com/games/old-hong-kong-mahjong/rules/mahjong-rules/en). GGHK places both in the 整理階段 (tidy/arrange phase, i.e. after drawing, before discarding): "暗槓：整理階段，若暗手裡有四張相同的牌，可以拿出來開暗槓" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- **Two hard timing restrictions in GGHK:** (a) you cannot kong on a turn where you chowed or punged — "惟吃、碰了牌後不能（同時）開槓"; (b) once the fourth tile has gone to the pond you cannot retrieve it to add-kong — "一旦選手把牌打到牌河，便不能取回來加槓" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- Numeric endgame thresholds (variant **not** HK — see caveat): "Under 15 tiles left: Be careful. Each Kong draw shortens the live wall." / "Under 10 tiles left: High risk... Skip the Kong unless you are already in tenpai" and the draw could complete the hand — [Mahjong Kong Guide, realmahjong.ai](https://www.realmahjong.ai/guides/mahjong-kong-guide). The same guide ranks risk by kong type: concealed = lowest risk, "best when your hand is well ahead"; open kong from a discard = low risk, "best when opponents discard freely"; promoted/added kong = **medium risk because the tile can be stolen**. It also says to skip an added kong when "the promoted tile is a middle tile (4, 5, or 6) that fits many possible waits", and to skip when "an opponent looks close to tenpai on that tile".
  - **Caveat on that source:** the page names no rule set except Blood Battle Mahjong (a Sichuan variant), and its "void suit" language is Sichuan-specific. Its tenpai/wall-count reasoning is generic enough to transfer to HK in principle, but it is not an HK source and should be presented as such.
- General concealment advice from an HK rules page: "Keeping your hand concealed is recommended for beginners, since it makes your hand harder for opponents to read" — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/)
- Tile-counting advice relevant to the opposite side of the decision (reading others' kongs): "once one is called, drawing another copy becomes much less likely. Plan around revealed tiles and adjust your hand toward other winning patterns" — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/)

### Inferences
- The decision is genuinely binary and asymmetric in HK: because four undeclared tiles are only a pung + floater, *not* declaring costs you nothing in hand shape (you still have your four sets and a pair available using three of the four), but it costs you the replacement draw, the kong faan, and the set-count bonus. Declaring buys a draw and faan but locks the tiles permanently (see Q3).
- The GGHK rule that you may declare on *any* later turn makes "kong later" a real option a coach should surface: a player can hold four tiles as a concealed pung + spare, keep the spare as a safe discard or a chow component, and still kong on a later turn if the hand turns out to want the extra draw.
- The restriction "cannot kong on the turn you chowed or punged" means a coach must suppress the kong prompt on claim-turns.

### Gaps
- **No attributable Hong Kong strategy literature on kong timing.** Searches in English and Chinese (including 香港麻雀 槓 時機 策略) returned rule pages, faan tables, and casino/affiliate SEO content, not tactical writing. A search for Reddit/forum discussion of HK kong decisions returned hotel listings and app pages — no usable threads.
- No book-length Cantonese/HK tactics source surfaced. Chinese-language tactical material that did surface was Taiwanese (uptogo.com.tw) or Japanese riichi; one Taiwanese article directly titled "摸到4張一樣的牌該不該開槓？" ("should you kong when you draw four identical tiles?") returned HTTP 403 and could not be read, so nothing from it is cited here.
- No quantitative data (win-rate or EV studies) on kong decisions in HK rules was found at all.

---

## Q2. Exactly what does a kong gain in HK old style? Replacement tile, faan, scoring effects — standard vs house-variable, by kong type

### Takeaway
A kong buys exactly one extra tile (a replacement from the wall tail) and makes the four tiles count as one set; **the kong itself carries no faan in HK old style** — the faan come only from winning *on* the replacement tile (槓上開花/槓上自摸), from kong-specific limit hands, or from pattern faan the kong happens to satisfy. This is the single biggest difference from riichi, where a kong adds a dora indicator and fu.

### Cited Findings
**Mechanics (all three types), from the association rulebook:**
- Three types, with the grouping: "「開槓」有「暗槓」、「加槓」與「大明槓」三種。開槓者應聲明「槓」。「加槓」與「大明槓」同屬「明槓」" — i.e. 加槓 (added) and 大明槓 (kong from a discard) are both species of 明槓 (exposed kong); 暗槓 is the concealed kong. The declarer must say "kong" aloud — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- 大明槓 definition: "他家打出的牌，與自家手上的暗刻相同，便可以喊「槓」" — requires a *concealed* pung in hand plus another player's discard. Confirmed in English: "If you want to use the most recently discarded tile in a kong, you must already have a concealed pung in your hand that matches the discard" — [Tabletopia](https://c.tabletopia.com/games/old-hong-kong-mahjong/rules/mahjong-rules/en)
- 加槓 definition: adding a fourth tile from hand to **your own already-exposed pung** — "若暗手裡有一張與自己的明刻相同的牌，可以拿出來開槓" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). English rule sets note the fourth tile must be self-drawn, never claimed from a discard — [Hong Kong mahjong kong strategy search summary, mahjonggame.hk et al.](https://www.mahjonggame.hk/learn/hk-mahjong/rules)
- Replacement procedure: "補槓：開了槓後，要進行「補槓」，從「牌尾」摸一張" — draw one tile from the **wall tail** (牌尾); "補槓完後，跳過摸牌階段，進入或繼續整理階段" — the draw phase is then skipped, and you remain in the arrange phase (so you may kong again off the replacement). You must reveal all four tiles **before** taking the replacement: "必須要先亮明槓子的四張牌，確認清楚後才可以補槓。禁止先補槓後亮牌" — violation can be ruled 大相公 (dead hand) — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- Forgetting the replacement is unrecoverable once play has moved on: "如果開槓後忘記補牌，在下家摸牌並混入喑手或鳴牌者打牌後，便不能更正，須以小相公繼續該局" — you continue with a short hand (小相公), which cannot win — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- Claim priority: "優先順序由高至低為：榮和（食糊）＞碰牌或開槓＞吃牌（上牌）" — win beats pung/kong beats chow. Consequently a 大明槓 is void if someone wins on the same discard: "對於大明槓，按照「鳴牌優先規條」，和了優先，大明槓不成立" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- Where the tail comes from: at the deal the dice-determined 開門數 number of stacks is pushed aside in front of the 開門人 as the "槓尾/牆尾"; the remainder is the live wall (牆頭) — "從右到左（順時針方向）撥走開門數的數目的牌墩作為「槓尾/牆尾」" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). English sources call this the "Dead Wall" and say kong replacements come from it — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/)

**Faan from kongs:**
- **The kong meld itself: no faan.** GGHK's complete faan table (1番 through 例牌/十番) has no entry for declaring a kong of any type — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). Compare riichi, where a kong adds fu and flips a new dora indicator — that does **not** transfer to HK, which has no dora.
- 槓上自摸 / 槓上開花 (win on the replacement tile): GGHK lists it at **1 faan** ("1.8 槓上自摸：槓後補牌馬上自摸") — and 自摸 is a separate 1 faan ("1.3 自摸"), so **2 faan total** — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). Chinese Wikipedia states the combined figure directly and extends it to all three kong types: "明槓／暗槓／加槓的槓上開花計兩番自摸" — [香港麻雀常用番種, zh.wikipedia](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE). English Wikipedia gives "Win by Kong 1 faan ... implies self-pick, which adds 1 more faan" and notes the replacement tile may be **either** a kong replacement **or** a bonus-tile (flower) replacement — [Hong Kong mahjong scoring rules, en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules). A UK league table agrees on +1: 槓上自摸 "adds 1 faan" — [牌型及番數, ml-uk.org](https://www.ml-uk.org/faan-points)
- **搶槓 (robbing the kong): 1 faan** — consistent across GGHK ("1.7 搶槓"), [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules), [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE) and [ml-uk.org](https://www.ml-uk.org/faan-points). Details in Q3.
- **槓上槓 (kong on kong) — sources disagree sharply, 1 to 13 faan:**
  - GGHK: listed as a **例牌 (limit hand, 10 faan on its scale)** — "6.10 槓上槓自摸：連續開兩個槓之後食糊" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
  - English Wikipedia: "Win by Double-Kong (槓上槓), 8 faan", plus 1 more for self-pick — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
  - Chinese Wikipedia: listed under 八番 (限定/例牌) but explicitly notes other rule sets score it **2 to 4 faan 自摸** — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE)
  - ml-uk.org disagrees outright: 槓上槓自摸 "只計槓上自摸（加 1 番）" — **only 1 faan** — [ml-uk.org](https://www.ml-uk.org/faan-points)
  - **Chain conditions (ZH Wikipedia):** the second kong must be made with the *replacement tile from the first kong*, otherwise it is scored as an ordinary 槓上開花; and an intervening **flower replacement breaks the chain** so the sequence no longer counts — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE) and [搶槓/槓 search summary](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80)
- **Four kongs (十八羅漢 / 四槓子): limit hand.** GGHK: "6.5 十八羅漢：手牌有四個槓", in the 例牌 (10 faan) tier, and the winning hand must physically contain 18 tiles — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). ml-uk.org also lists 十八羅漢 at 10 faan — [ml-uk.org](https://www.ml-uk.org/faan-points). English Wikipedia gives "All Kongs (四槓子...), limit hand, 13 faan" and notes "Flower and wind faan do not apply" — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
- **Faan cap is house-variable:** English Wikipedia notes "A common cap is 10, and the Hong Kong Mahjong Association sets 10" while the article's own tables run to 13 — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules). GGHK's payment table runs 3 to 10 faan at "100底半辣上" (base 100, doubling every faan): 3 faan = 32 on a discard / 16×3 self-drawn, 10 faan = 512 / 256×3 — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)

### Inferences
- **What is standard:** three kong types with those names and definitions; one replacement tile from the wall tail; chaining allowed (kong off the replacement); kong meld worth no faan by itself; win-on-replacement ≈ 2 faan with self-draw; robbing the kong 1 faan; four kongs a limit hand.
- **What is house-variable:** the value of 槓上槓 (1 / 2–4 / 8 / 10 / 13 faan depending on source — the widest disagreement found anywhere in this research); the faan cap (10 vs 13); whether 四槓 triggers liability (Q3); and, downstream, whether a concealed kong breaks 門前清 (Q5).
- For a coach, the EV of a kong in HK is almost entirely "one extra draw + a ~2 faan lottery ticket on that draw", not "faan for the kong". That is a materially different calculus from riichi and should be stated to the user in those terms.

### Gaps
- Whether the tail/dead wall is **replenished** from the live wall after each kong (as riichi does, keeping 14) is **not stated** in the GGHK extraction, nor in any source read. HK old style is generally understood to simply draw from the tail without replenishment — but I could not source that, so the exact bookkeeping is unresolved. This matters for the wall-shortening analysis in Q3 and should be flagged to the user as needing confirmation.
- No source read states a rule forbidding a kong when the tail/dead wall is exhausted. A search summary attributed such a rule to CoolOldGames, but on fetching the page it explicitly does **not** say it. Treat "no kong when no replacement tiles remain" as **unverified**.
- GGHK's own faan table does not list 平糊-style exclusions for kongs beyond what is quoted; whether a kong blocks 平糊 (all-chows) is trivially yes by definition but is not separately spelled out.

---

## Q3. Risks: dangerous replacement draw, information leakage, lost flexibility, wall shortening, and robbing the kong

### Takeaway
The dominant HK-specific risk is not the replacement draw — it is **liability (包牌/baau)**: under common HK rules the player whose discard was konged pays for everyone if the konger wins on the replacement tile, and a **robbed added kong makes the konger pay the entire self-draw amount alone**. Both are far larger penalties than the faan at stake, and both are attached specifically to *exposed* kongs.

### Cited Findings
**搶槓 — robbing the kong:**
- Definition and the one type it applies to: "搶槓：當對手「加槓」時，槓的牌正好是自己所聽的牌，便可以喊「榮（食糊）」並取該牌和了" — and crucially: "只有加槓可以搶槓，暗槓不可以搶槓，惟清章麻雀規則允許「十三么九」搶喑槓" — **only the added kong (加槓) can be robbed; the concealed kong cannot, except that Thirteen Orphans may rob a concealed kong under 清章 rules** — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). Confirmed independently: "可以搶加槓", concealed kong not robbable, "只有十三么例外" — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE); and [zh.wikipedia 香港麻雀](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80) — "If the kong is concealed (暗槓), only 十三幺 can rob it."
- A 大明槓 (kong from a discard) is **not** robbed — it simply loses to the higher-priority win on that discard and is void: "對於大明槓，按照「鳴牌優先規條」，和了優先，大明槓不成立" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- **Payment: the robbed konger pays everything.** "搶槓算作開槓者出銃" (counts as the konger discarding into the win), and then: "搶槓當自摸：搶槓視為開槓者出銃，加計一番，但支付分數時按「包自摸」計算，並取代原本其他家對食糊者的包牌責任（因為視為出銃，所以原有包則不成立）" — +1 faan, and the konger alone pays the **self-draw** total (i.e. all three players' shares), and this *replaces* any pre-existing baau liability another player had — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). On GGHK's own payment table, 3 faan is 32 on a discard vs 16×3 = 48 self-drawn, so this converts a 32-point loss into a 48-point loss *and* adds a faan — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- **Timing:** the rob must be called the instant the tile is placed on the exposed pung, not after the replacement is drawn — "對手把牌加到明刻時，便可以立即喊「榮（食糊）」搶槓，不應在對手補槓後才喊", and the konger must pause a reasonable time to confirm nobody is robbing before taking the replacement — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). Calling too late is penalised as 空和/鳴牌取消 — "他家摸槓後食糊：…在加槓者補槓後宣告搶槓…會被判" a penalty — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- **Ambiguous table action is ruled against the konger:** "打牌者如只是想把牌打出而不是想開槓，必須把牌清楚放到暗手前方的牌河位置，不可放到暗手後方的明張範圍，否則不論喊「槓」與否，均可視為搶槓" — if you place a tile in the melds area rather than the pond, it can be treated as an added kong and robbed **whether or not you said "kong"** — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)

**包牌 / liability attached to kongs:**
- **槓上開花 liability:** "明槓出槓者包" — the player who supplied the tile for an exposed kong pays if the konger wins on the replacement — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE). Stated more fully: "如果一家副露了大明槓，導致槓上開花，則給他開槓的人要包牌" — and flagged house-variable: "（部分地方麻雀則是單純以一般自摸處理，不設包牌）" (some local rules treat it as a plain self-draw with no liability) — [包牌, zh.wikipedia](https://zh.wikipedia.org/zh-hk/%E5%8C%85%E7%89%8C)
- **槓上槓 liability:** if the *first* kong in the chain was an exposed kong, it is treated as that player discarding into the win and scored as 包自摸; the same applies for three- and four-kong chains — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE)
- **Four kongs on the table:** "四槓落地包自摸" — once four kongs are exposed, that supplier/exposer is liable for the self-draw amount; some rule sets instead make them liable for half a discard loss — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE). The 包牌 article calls four-kong liability rare and disputed: "因此四槓子的包責設立相當少見，屬於有爭議規則" — [包牌, zh.wikipedia](https://zh.wikipedia.org/zh-hk/%E5%8C%85%E7%89%8C)
- **A concealed kong cancels the opponent's liability — against you.** GGHK's 大三元包: "當某家的明章組合有齊中、發、白的坎子/槓子時，供給第三副三元牌的一家包付自摸分數。若第三個明章三元牌組合為暗槓，則沒有人需要包" — if your *third* dragon set is a **concealed kong**, nobody is liable. The same structure applies to GGHK's 十二章包: "供給第四個明章組合的一家包付自摸分數。若第四個明章組合為暗槓，則沒有人需要包" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)

**Flexibility / locking:**
- "所有槓子均須放置在規則規定的明張範圍。四張牌一旦組成槓子後，便被鎖定，以後不得收回暗手或改作其他組合" — once the four tiles form a kong they are **locked**; they cannot be taken back into the hand or reused as a different combination — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- The alternative being given up: a player may "break it into a chow by discarding one of the tiles" — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/)
- Even a concealed kong must be shown in HK (unlike Taiwanese mahjong): "Unlike Taiwanese mahjong, the set must be shown to the other players" — [zh.wikipedia 香港麻雀](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80). GGHK requires all kongs including concealed ones to sit in the melds area: "所有鳴牌牌組及暗槓均須置於明張範圍" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). (Tabletopia says a concealed kong is laid "face-down" — [Tabletopia](https://c.tabletopia.com/games/old-hong-kong-mahjong/rules/mahjong-rules/en) — so whether the identity of a concealed kong is revealed is **house-variable**.)

**Information leakage (non-HK sources, reasoning partly transferable):**
- Exposing a kong reveals how many tiles remain in your concealed hand and which tile you are using, and reduces the tiles you have available for defence — 「4枚組を卓上にさらすため、残りの手牌枚数と使っている牌が相手に分かります。守備に使える牌も減りやすくなります」 — [麻雀の大明槓はなぜ危険？, danceinthememories](https://danceinthememories.hatenablog.com/entry/mahjong-daiminkan-risk) (**Japanese riichi source**)
- Same source: a kong raises all three opponents' potential scores via the new dora. **This does not transfer to HK** — HK old style has no dora indicator, so this specific riichi argument against konging is absent in HK. Its place is taken by the baau rules above.
- Even a concealed kong leaks the fact that you hold four of that tile — 「4枚持っている事実は公開されます」 — [danceinthememories](https://danceinthememories.hatenablog.com/entry/mahjong-daiminkan-risk) (riichi source; consistent with the HK requirement that concealed kongs be placed in the melds area)
- Exposed sets generally "can make your hand more predictable if you call them openly" — [Hong Kong Mahjong rules search summary, mahjonggame.hk](https://www.mahjonggame.hk/learn/hk-mahjong/rules)

**Wall shortening:**
- The replacement comes off the tail, so each kong consumes a tile that would otherwise have been drawn: "Each Kong draw shortens the live wall" — [realmahjong.ai](https://www.realmahjong.ai/guides/mahjong-kong-guide) (non-HK source)
- HK has a faan for the last tile: "1.9 海底撈月：自摸牌牆最後一張牌食糊" (1 faan) — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)

### Inferences
- **Risk ordering by kong type in HK, derived from the cited rules:** 加槓 (added kong) is the most dangerous — it is the *only* type that can be robbed, and being robbed costs +1 faan *and* the full self-draw payment alone. 大明槓 is next — it cannot be robbed, but it carries 槓上開花 liability for the *discarder*, and from the konger's side it maximally exposes the hand and loses outright if someone wins on that discard. 暗槓 is safest from both — unrobbable (bar Thirteen Orphans), creates no liability for anyone, and leaks only the tile's identity/count.
- The coach's single sharpest rule follows directly: **do not 加槓 when any opponent could be waiting on that tile** — the downside is not "losing the discard", it is paying triple plus a faan. Conversely, 暗槓 has no robbing exposure at all.
- The baau rules invert the usual intuition in one place: if you are assembling 大三元 (or any four-exposed-set hand under 十二章包), **concealed-konging the completing set destroys your guaranteed payer**. A coach aiming at 大三元 should prefer to pung the third dragon (keeping someone liable) over concealed-konging it, even though the kong gives a free draw.
- The wall-shortening cost is shared but asymmetric: a kong by you consumes one tile and *also* skips your own normal draw this turn (GGHK: 補槓完後，跳過摸牌階段), so you net zero extra draws for *this* turn and the table collectively loses one future draw. The player most hurt is whoever would have reached a win on the tiles now cut off — so konging late when you are behind in readiness hurts you and helps nobody, while konging late when you alone are ready shortens the game in your favour. This is an inference from the mechanics, not a sourced claim.
- Each kong also shifts *who* receives the final tile, which can hand or deny 海底撈月 — a small but real parity effect a coach could model.

### Gaps
- **No frequency data on how often robbing the kong actually occurs** in HK play. No source gave a rate, and I found no HK hand databases. The user's question "how often does it matter" cannot be answered with evidence; it should be reported as unmeasured. (Qualitatively it requires an opponent to be waiting precisely on the tile you are adding to an already-exposed pung, which is rare, but no source quantifies it.)
- Whether 包 for 槓上開花 is applied at casual HK tables at all is unclear — the only source for it being optional is the general zh.wikipedia 包牌 article, which frames the no-liability version as "部分地方麻雀" (some local mahjong), not specifically HK.
- Whether concealed kongs are laid face-down or face-up differs between sources (Tabletopia: face-down; GGHK/zh.wikipedia: shown) and no source explains the HK norm for casual play.

---

## Q4. Is there a standard rule about not konging when an opponent looks ready, or when you are about to fold?

### Takeaway
**No — I found no codified rule and no HK-specific published convention to this effect.** The only explicit "don't kong when an opponent looks ready" advice located comes from a non-HK (variant-unspecified / Sichuan-flavoured) guide. In HK the *rules* supply a strong reason for the same behaviour via robbing-the-kong and baau, but the advice itself is not written down in any HK source I could reach.

### Cited Findings
- The clearest statement of the principle, from a non-HK source: skip the promoted (added) kong "if an opponent looks close to tenpai on that tile. It's safer when opponents are quiet"; and skip when "the promoted tile is a middle tile (4, 5, or 6) that fits many possible waits" — [realmahjong.ai](https://www.realmahjong.ai/guides/mahjong-kong-guide). The same page lists "Wall runs out while you're not in tenpai: You pay the players who are" as a reason to avoid shortening the wall — **note that paying players who are ready at an exhaustive draw is not a standard HK old style rule** and appears to be from a different variant; do not transfer it.
- The HK rules that make the advice bite anyway (already cited in Q3): only the added kong can be robbed; a robbed konger pays the full self-draw amount plus a faan — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf); and the discarder whose tile was konged is liable if the konger wins on the replacement — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE)
- Konging reduces your stock of defensive tiles (riichi source, mechanism transfers): "守備に使える牌も減りやすくなります" — [danceinthememories](https://danceinthememories.hatenablog.com/entry/mahjong-daiminkan-risk)
- General HK-page speed-over-value advice, which cuts the other way: beginner guides argue "fast hands frequently outperform greedy ones" and that when the game is advancing it can be better to take the win than chase a higher score — [Hong Kong Mahjong guides search summary, mahjonggame.hk / mahjmahj.co](https://www.mahjonggame.hk/learn/hk-mahjong/how-to-play)

### Inferences
- There is no *rule* prohibiting a kong while folding; the constraint is purely tactical. A coach should therefore present it as a recommendation, not as a rule, and should attribute the strongest form of it to the HK liability structure rather than to any HK authority's advice.
- Folding is a stronger argument against konging in HK than the generic one, because a kong locks tiles (GGHK: 便被鎖定) that a folding player would otherwise want available as safe discards — if the four tiles are a safe honour, konging them throws away up to one safe discard (three of the four were already going to stay in hand; the fourth was your spare safe tile).
- The one case where konging while folding is clearly fine: a **concealed** kong of a tile you were never going to discard anyway, late, when you have other safe tiles — it cannot be robbed, creates no liability, and buys a draw. The one case that is clearly bad: an **added** kong onto an exposed pung while an opponent is visibly ready.

### Gaps
- No HK source (association rulebook, Chinese Wikipedia, HK league table, or HK strategy page) states a convention about not konging when opponents look ready, or when folding. If the report wants to assert this as "what strong players say", it must be labelled as transferred reasoning plus rules-derived inference, not as sourced HK convention.
- No source discusses how a coach should *read* "opponent looks ready" in HK terms (HK has no riichi declaration, so readiness must be inferred from melds and discards). Nothing found.

---

## Q5. Does a kong help or hurt a hand aiming at all pungs, a flush, or value tiles?

### Takeaway
Kongs count as pungs for every pung-based pattern (對對糊, 三元牌, 風牌, 小/大三元, 小/大四喜), so they are free there — **but under the association's rules a kong, including a concealed one, destroys 門前清, 坎坎糊 (four concealed pungs, a 10-faan limit hand), 天糊 and 地糊.** That makes "kong or not" a direct trade of a 1-faan draw against up to a limit hand.

### Cited Findings
**Kongs count as pungs for pattern faan (GGHK's own wording uses 坎/槓 throughout):**
- 對對糊 (all pungs, 3 faan): "手牌有四個坎/槓﹐沒有順子" — kongs explicitly count — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- 小三元 (3+2 = 5 faan effective): "有二個坎∕槓的三元牌﹐再加上一對三元牌做眼" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- 大三元 (5+3 = 8 faan effective): "有三個坎/槓的三元牌" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- 小四喜 / 大四喜 (例牌, 10 faan): "有三個坎∕槓的風牌" / "有四個坎∕槓的風牌" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- 三元牌 / 風牌 (1 faan each; 門風+圈風 overlap = 2 faan): defined as 坎子 of dragons/winds — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)

**Kongs that destroy value:**
- **門前清 (fully concealed, 1 faan) is destroyed even by a concealed kong:** "食糊時所有手牌皆為暗手，沒有明章。（暗槓屬於明章）" — the parenthesis states that a concealed kong *is* an exposed set for this purpose — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). **This is the opposite of Japanese riichi**, where a concealed kong preserves a closed hand — a transfer error a coach must avoid. Treat it as house-variable outside GGHK.
- **坎坎糊 / 四暗刻 (例牌, 10 faan) forbids kongs outright:** "6.4 坎坎糊：又稱四喑坎，有四個暗坎的糊。可理解為門前清的對對糊，**不可有槓**，單吊可以食出銃，對碰必須自摸" — no kongs allowed; a single-tile wait may win on a discard, a shanpon/double-pung wait must be self-drawn — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- **天糊 and 地糊 are voided by a concealed kong:** "6.7 天糊：東家配牌直接食糊，**暗槓後不算天糊**" and "6.8 地糊：…東家若開了暗槓﹐便不算數" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- **Seven pairs:** "some variants do not allow Kongs in the Seven Pairs hand" — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules) (house-variable; note 七對子 is not in GGHK's faan table at all)
- **Flush hands:** 清一色 (7 faan) is "只有一種花式（筒、索或萬），沒有番子的糊牌"; 混一色 (3 faan) is "手牌全由一色的數牌加上番子組成" — neither mentions kongs, so a kong of a tile in the suit (or an honour, for 混一色) is simply one of the sets — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- **Flower faan excluded from limit hands:** "Flower faan are not counted for limit hands, and the total is capped at 13" — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules); for 四槓子 specifically, "Flower and wind faan do not apply" — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)

### Inferences
- **All pungs (對對糊):** a kong is neutral-to-good. It satisfies one of the four required 坎/槓 and buys a draw, with no faan lost — *unless* the hand is actually within reach of 坎坎糊 (concealed version, 10 faan under GGHK vs 3 faan for plain 對對糊). The coach rule is sharp and codable: **if the hand has or could have four concealed pungs, konging any of them trades 10 faan for 1.** That is the largest single kong mistake available in HK.
- **Flush (清一色 / 混一色):** a kong is neutral on the pattern, and mildly positive in that it converts a 4-of-a-kind (which would otherwise be a pung plus a dead duplicate in the suit) into a scoring set plus a draw. It is negative only via 門前清 (1 faan) and via the exposure risk of an *open* kong, which in a flush hand is unusually costly because a flush is already the most readable hand type at the table (inference, not sourced).
- **Value tiles (dragons/winds):** konging is positive for the pattern (counts as the 坎) and gets a draw, but the GGHK baau rules mean a *concealed* kong of the third dragon forfeits 大三元包 — the guaranteed payer. For a 大三元 hand the ordering is therefore: pung the third dragon (keeps a payer on the hook) > concealed-kong it (no payer) — and for 十二章包 the same logic applies to the fourth exposed set.
- Because flower faan are excluded from limit hands, pursuing a kong-based limit hand (十八羅漢, 坎坎糊, 大四喜) makes accumulated flower faan worthless — a consideration when choosing between a 3-faan flowers-boosted hand and a limit attempt (inference from the en.wikipedia exclusion).

### Gaps
- Whether the "concealed kong breaks 門前清" rule is normal at casual HK tables, or is a GGHK tournament-specific choice, is **unresolved**. No second source addressed it. This should be flagged to the user as a must-confirm house rule, because it flips the value of concealed kongs in closed hands.
- No source quantifies how much a kong raises or lowers win probability in any of these hand types.

---

## Q6. Standard handling of flowers and seasons in HK old style

### Takeaway
Eight bonus tiles (四季 + 四君子), one per seat per set, never part of the hand, revealed immediately on sight with a replacement drawn from the wall tail — and in the *competitive* HK rule set, often not used at all.

### Cited Findings
- The eight tiles and their seat mapping: 春、夏、秋、冬 and 梅、蘭、菊、竹; 春+梅 = East, 夏+蘭 = South, 秋+菊 = West, 冬+竹 = North — [zh.wikipedia 香港麻雀](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80). Numbered 1–4 in Arabic numerals on many sets, "1 = East; 2 = South; 3 = West; 4 = North" — [Tabletopia](https://c.tabletopia.com/games/old-hong-kong-mahjong/rules/mahjong-rules/en). There is one of each, so no duplicates — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/)
- They are not hand tiles: "In Chinese forms of mahjong, they serve no purpose towards completing a hand; you cannot chow, pung, or kong flowers. Instead they act as bonus points" — [Tabletopia](https://c.tabletopia.com/games/old-hong-kong-mahjong/rules/mahjong-rules/en)
- **補花 at the deal, exact order (association rulebook):** "東家開始補花，把花拔出，從槓尾補足手牌，東家補完後再請示南家補花，南家補完後請示西家補花，如此類推" → then "若補回來的同樣是花，應等待其他家補完花後，再由東家開始進行第二輪補花" → "如是者，南、西、北家都補完花後，東家打牌" — dealer first, then S, W, N; if a replacement is itself a flower you **wait** for everyone to finish before a second round starting again from East — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf). Chinese Wikipedia agrees on dealer-first and notes "Some rule sets have the other players replace before the dealer repeats" — **house-variable ordering** — [zh.wikipedia 香港麻雀](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80)
- **During play:** a drawn flower must be revealed whether or not it matches your seat, and replaced immediately from the wall tail — [zh.wikipedia 香港麻雀](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80). "Drawn Flower or Season tiles are declared immediately and placed face up to the side... Each one is replaced by a tile from the Dead Wall. This applies at any point in the game, not just the deal" — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/)
- **Flowers are optional and often omitted.** With flowers the set is 144 tiles; "Playing without flowers: Remove two flower tiles before shuffling, leaving 136 tiles instead of 144" [sic — remove both sets of four] — [zh.wikipedia 香港麻雀](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80). The association rulebook: "採用一副136張的麻雀牌，視乎規則選用8張花牌" — a 136-tile set, with the 8 flowers used depending on the rule set — and its complete faan table contains **no flower entries**, consistent with 清章 ("clean-hand") play — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- Wall construction differs accordingly: "each player makes a wall 18 tiles (if playing with flowers, 17 if not) across and 2 tiles high" — [Tabletopia](https://c.tabletopia.com/games/old-hong-kong-mahjong/rules/mahjong-rules/en)
- Flowers are excluded when judging a concealed hand under some rules: "花牌不計算在內，判断门前清时不把花牌算进去" (flowers are not counted when judging 門前清), and separately "打花牌時通常不計「門前清」" (when playing with flowers, 門前清 usually isn't scored at all) — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE); the first phrasing also appears in a search summary of [HK rules articles](https://www.yohohongkong.com/en-us/post/1447-hong-kong-mahjong-rules)

### Inferences
- A coach for "HK old style" must branch on a setup flag: flowers on (144 tiles, 18-stack walls, flower faan live) vs flowers off (136 tiles, 17-stack walls, the tournament/清章 configuration). The association's own tournament rules are the flowerless branch, so "HK old style" and "HK tournament rules" are not the same game for flower purposes.
- Winning on a *flower* replacement tile can score as 槓上開花 under at least one rule statement ("The winning tile is from a replacement tile due to a Kong **or a Bonus Tile**" — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)), which means flowers are not purely passive: they are extra lottery tickets on that ~2-faan bonus. Note this conflicts with the ZH Wikipedia rule that a flower replacement *breaks* a 槓上槓 chain — the two are compatible (a flower replacement can win, but does not continue a kong chain) but the writer should present them carefully.

### Gaps
- Nothing found on whether the tail is replenished after a flower replacement (same unresolved bookkeeping question as for kongs, Q2).

---

## Q7. Flower faan values and which arrangements score extra — and where that is house-variable

### Takeaway
Only two values are near-universal: **own-seat flower = 1 faan** and **no flowers at all = 1 faan**. Everything else — whether seasons score separately, what a full set of four is worth, what seven or eight flowers do — differs materially between every source checked, and one widely-cited table (the Macau 16-tile variant) is a different game entirely and should not be mixed in.

### Cited Findings
**Own-seat flower / season:**
- "正花（一番）：花牌號數與坐位吻合" (own flower, 1 faan, when the flower's number matches your seat) and "無花（一番）：沒有任何花牌" (no flowers, 1 faan) — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE); same in [zh.wikipedia 香港麻雀](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80) — "正花也計一番，無花也計一番"
- 正花 +1 and 無花 +1 — [ml-uk.org](https://www.ml-uk.org/faan-points)
- "Flower or season of own wind: 1 faan **each**" and "No flowers or seasons: 1 faan" — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules); "Flower or Season matching the player's own Wind: 1 fan" and "No Flowers or Seasons: 1 fan" — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/); "A flower or season matching your seat adds 1 faan each. A player with both gets a 2-faan head start" — [therulebook.com](https://therulebook.com/board-games/hong-kong-mahjong/)
- Only your *own* flowers score: East counts only 春 and 梅, 每花一番, and 無花也算一番 — [香港麻将的规则, mj.91y.com](https://mj.91y.com/mjgz416.html) (secondary source, lower quality)

**Full sets:**
- 一台花 = **2 faan**, and it replaces (does not stack with) 正花: "集齊同一系列（梅蘭菊竹 或 春夏秋冬）的花牌，不再計正花" — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE)
- "All flowers, or all seasons: 2 faan each", and the all-flowers bonus "does not stack with Flower of Own Wind" — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules); "All Flowers or Seasons: 2 fan" (the page does not say whether this means four or eight) — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/)
- **Contradiction:** therulebook.com lists all four flowers or all four seasons as a **"Limit"** hand, not 2 faan — [therulebook.com](https://therulebook.com/board-games/hong-kong-mahjong/)
- ml-uk.org lists **no separate seasons entry and no four-flower entry at all** — only 正花, 無花, seven flowers, and 大花糊 — [ml-uk.org](https://www.ml-uk.org/faan-points)

**Seven and eight flowers:**
- 花糊 (seven flowers) = "集齊七隻花牌，當三番自摸" (counts as a 3-faan self-draw) — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE); "集齊 7 隻花牌，為 3 番" — [ml-uk.org](https://www.ml-uk.org/faan-points)
- **花糊 timing rule (important and concrete):** you may decline to take it, but "補咗花後就不可以食" — once you have drawn the replacement for the seventh flower you can no longer declare the flower win — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE). It also bypasses the normal hand-shape requirement — GGHK's fraud rule excepts it: "或食糊（花糊除外）" — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- 大花糊 (all eight) — **four different answers:** "當四番、八番或例牌自摸" (4 faan, 8 faan, or a limit self-draw, depending on rules) — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE); **10 faan** — [ml-uk.org](https://www.ml-uk.org/faan-points); "a player who draws all 8 a **13-faan** win", with 7 bonus tiles as a 3-faan instant win, both labelled custom rules — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
- Historical/regional spread: under 三三制 花糊 = 3 faan; under the older 二二制 花糊 = **2 faan**; and in some New Territories villages 一臺花 = 3 faan and a seven-flower win = 4 faan — [zh.wikipedia 香港麻雀](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80)
- Flower faan are excluded from limit hands and the total capped: "Flower faan are not counted for limit hands, and the total is capped at 13" — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)

**Do not mix in (different games):**
- **Macau/HK 16-tile mahjong** (十六張麻將, a *different* variant): 正花 2 faan, 爛花 (non-matching flower) 1 faan, 一台花 10 faan, all eight 40 faan — [十六張麻將 (港澳), zh.wikipedia](https://zh.wikipedia.org/zh-hant/%E5%8D%81%E5%85%AD%E5%BC%B5%E9%BA%BB%E5%B0%87_(%E6%B8%AF%E6%BE%B3)). These numbers are on a different scale and must not be presented as HK old style.
- **港式台灣麻將** (a HK/Taiwanese hybrid): 無花 1, 正花 1, 一台花 2, 3-faan minimum — [港式台湾麻将牌型, 知乎](https://zhuanlan.zhihu.com/p/690651789). Flag as hybrid.

### Inferences
- Safe defaults for an implementation: own-seat flower 1, own-seat season 1 (so up to 2), no-flowers 1, one complete set of four = 2 (replacing the own-flower faan rather than adding to it), seven flowers = 3-faan self-draw win, eight = configurable (4 / 8 / 10 / limit). Every one of these except the first two needs a house-rule switch.
- The 一台花 no-stacking rule matters numerically: four flowers at 2 faan is only +1 over the 1 faan the own-flower already gave, so the marginal value of completing a set is small on most scales. A coach should not treat flower collection as a goal.
- The 花糊 declare-or-lose-it rule ("once you've drawn the replacement you can't claim it") is a genuine decision point a coach must surface in real time at the seventh flower, before the replacement draw — the only moment in the game where flowers require a *decision* rather than a reflex.

### Gaps
- No source reconciles whether "all flowers" means four or eight (CoolOldGames explicitly leaves it ambiguous). This ambiguity propagates into any faan table built from English sources.
- Whether seasons score separately from flowers is unstated in both ZH Wikipedia faan tables and in ml-uk.org, while the English sources treat them as separate 1-faan items. This is a real and unresolved divergence between the English and Chinese source traditions.

---

## Q8. Do flowers affect strategy beyond the automatic replacement? Information, wall length, advice about a player with several flowers

### Takeaway
Mechanically yes — every flower is a visible, public extra draw, so a player with four flowers laid out has drawn four more tiles than their position in the turn order suggests — but **I found no HK (or other) source that gives strategic advice about this**, including nothing about how to treat an opponent showing several flowers. The information effect is real and derivable from the rules; the tactical advice does not exist in the literature I could reach.

### Cited Findings
- Flowers are always public: declared immediately and placed face up to the side — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/); must be revealed whether or not they match your seat — [zh.wikipedia 香港麻雀](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80)
- Each one consumes a replacement from the wall tail, at any point in the game — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/); [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf) (補花 from 槓尾)
- A flower replacement **breaks a 槓上槓 chain**: "中間若補花就不算數" — [zh.wikipedia / 香港麻雀 kong rules](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80)
- A flower replacement **can itself be a winning tile scoring as 槓上開花**: the winning tile may come "from a replacement tile due to a Kong or a Bonus Tile" — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
- Playing with flowers adds one stack per wall (18 vs 17) — [Tabletopia](https://c.tabletopia.com/games/old-hong-kong-mahjong/rules/mahjong-rules/en)
- Flowers are excluded from 門前清 judgement, or 門前清 is simply not scored when flowers are in play — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE)
- Generic tile-counting advice that applies to flowers by extension: track what is revealed and "Plan around revealed tiles and adjust your hand toward other winning patterns" — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/)

### Inferences
These are reasoned from the cited mechanics, not sourced as advice — the report should mark them as such:
- **Information:** a laid-out flower count is an exact, public count of a player's extra draws. A player showing 3 flowers has seen 3 more tiles than a player showing 0 by the same point in the turn order, which (all else equal) makes them more likely to be further along. It is the only perfectly reliable "progress" signal on an HK table, since HK has no readiness declaration.
- **A player with several flowers is both more advanced and more valuable to win against**, because their own-seat flowers may already have them at 1–2 faan, raising the faan of any hand they win and therefore the payment. Both reasons point the same way: tighten up against a player showing flowers, especially own-seat ones.
- **Effective wall length:** with flowers in play the wall is 8 tiles longer (144 vs 136) but 8 tiles will be consumed as flower replacements, so the number of *useful* draws is roughly unchanged — flowers do not meaningfully lengthen or shorten the game on average. What they do is make the remaining-draws count unpredictable turn-to-turn, which degrades any endgame rule that keys off a fixed tile count (relevant to importing the "<15 / <10 tiles" thresholds from Q1).
- **Flowers are free extra chances at 槓上開花** (given the en.wikipedia rule), so unlike a kong a flower carries no cost — there is nothing to decide and no risk to weigh. The only flower decision in the game is whether to claim 花糊 at the seventh flower.
- **A flower's replacement breaking a kong chain** means a coach chasing 槓上槓 should note that a flower drawn as the replacement ends the attempt.

### Gaps
- **No source of any provenance gives advice about playing against a player who has laid down several flowers.** Nothing in HK, Chinese, or English material. If the report asserts anything here it must be labelled inference.
- No source quantifies the information value of flower counts, or whether experienced HK players actually use it.

---

## Q9. Flowers and the table minimum: do flower faan count towards clearing 3 faan?

### Takeaway
**The majority and better-reasoned position is no — flower faan are bonus faan that do not help you reach the minimum** — but sources genuinely disagree, at least one explicitly says they do count, and the association's own tournament rules sidestep the question by not using flowers. This must be presented to the user as a configurable rule with a recommended default of "excluded".

### Cited Findings
**Excluded (flowers do not count towards the minimum):**
- The most explicit statement found, from an Old Hong Kong rules document: "The flowers never count towards the points necesary for a minimum hand. This means that, while though a flower may give you an extra faan in Hong Kong mahjong... they do not contribute to having the minimum 3 faan which is common in Hong Kong mahjong... They are strictly bonus points." — [Old Hong Kong Mahjong rules, Tabletopia](https://c.tabletopia.com/games/old-hong-kong-mahjong/rules/mahjong-rules/en)
- "Flower and season tiles score extra but never count toward the hand or the table minimum", with the minimum "commonly ~3 faan" and set per table — [Hong Kong Mahjong rules, tiles & scoring, mahjiku.com](https://www.mahjiku.com/mahjong/hong-kong.html)
- A web search across HK rules sites reported the same conclusion from several further pages (mahjongcompare.com, promlogo.com and others), summarised as "flowers boost your score but generally can't get you to the minimum by themselves" — [search summary covering mahjongcompare.com / promlogo.com](https://mahjongcompare.com/styles/hong-kong). **Caveat:** I did not fetch those pages individually, and the same summary notes promlogo.com is internally inconsistent (it answers "Yes" to whether flowers count, then says they don't substitute for the minimum). Do not cite promlogo as settling anything.

**Counted (flowers do help clear the minimum):**
- "Your hand must be worth at least 3 faan to declare a valid win", and the page's FAQ states that a seat-matching flower or season **counts toward that 3-faan minimum** — [Hong Kong Mahjong Rules: Complete Guide with Scoring (Faan), therulebook.com](https://therulebook.com/board-games/hong-kong-mahjong/). This is a direct contradiction of the two sources above.

**Silent or moot:**
- The association's tournament rulebook defines 詐糊 (false win) partly as winning without enough faan but has **no flower faan in its table at all**, so the question does not arise in 清章 play — [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)
- English Wikipedia lists the flower faan and notes "most games require 3 faan to win" but does not say whether flowers count — [en.wikipedia](https://en.wikipedia.org/wiki/Hong_Kong_mahjong_scoring_rules)
- Chinese Wikipedia's faan table likewise does not state it; it defines 詐糊 as "食糊不夠起糊番數（通常係三番）" — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE)
- **The strongest indirect evidence that flowers were historically treated as real faan:** Chinese Wikipedia explains that flowers made 1 faan easy to obtain, which is *why* the 起糊 minimum rose from 1 faan to 2 or 3 — [zh.wikipedia 香港麻雀](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80)
- Minimums themselves vary: commonly 3 faan, but some groups play 1 or 2 — [search summary over en.wikipedia Three-player mahjong and HK rules pages](https://en.wikipedia.org/wiki/Three-player_mahjong); one HK rules page gives the base requirement as 1 faan — [CoolOldGames](https://www.coololdgames.com/tile-games/mahjong/hong-kong/)
- 花糊 (seven flowers) is itself scored as 3 faan and is explicitly exempted from the hand-shape requirement, so it clears a 3-faan minimum on its own regardless of the flower-faan question — [zh.wikipedia 常用番種](https://zh.wikipedia.org/zh-hk/%E9%A6%99%E6%B8%AF%E9%BA%BB%E9%9B%80%E5%B8%B8%E7%94%A8%E7%95%AA%E7%A8%AE); [GGHK](https://gghk-assets.oss-cn-shanghai.aliyuncs.com/assets/pdf/GGHK-Classical-Hong-Kong-Mahjong-Rulebook-CN.pdf)

### Inferences
- The ZH Wikipedia history point is the key to the disagreement and the writer should use it: **the minimum was raised to 2–3 faan precisely because flowers made 1 faan trivial.** That is consistent with flowers counting arithmetically but the threshold being raised to compensate — which is a third position distinct from both "counted" and "excluded", and plausibly the historical HK old style one. A coach should therefore treat "flowers count, minimum is 3" and "flowers excluded, minimum is 3" as two genuinely different house rules in circulation, not one of them as an error.
- Practical implication either way: a player should not plan a hand around flower faan. Under the exclusion rule they are worthless for qualifying; under the counting rule they contribute at most 2 (own flower + own season), which still leaves 1 faan to find. The usual qualifying routes remain pattern faan — 對對糊 and 混一色 at 3 faan each.
- This is the rule most worth making an explicit, user-visible setting in a coach, because it changes which hands are legal wins — and therefore every discard recommendation in a marginal hand.

### Gaps
- **I could not find an authoritative HK source (association, published book, or HK-based league) that states the rule either way.** Both of the explicit English statements come from rules-aggregator sites; the association rulebook avoids the issue by playing flowerless. This question is genuinely unsettled in the accessible literature and the report should say so plainly rather than pick a side.
- No source addresses the related edge case: whether 無花 (1 faan for no flowers) counts toward the minimum. Logically it is the same kind of faan, but nothing states it.
- No Cantonese-language HK gambling-house or club rule sheet was located, which is where the casual-play convention would actually be codified.

---

## Cross-cutting notes for the report writer

### Variant attributions (per the constraints)
- **Hong Kong old style** — GGHK association rulebook, both Wikipedias' HK articles, ml-uk.org, CoolOldGames, Tabletopia "Old Hong Kong", mahjiku, therulebook. Note GGHK = 清章/flowerless tournament HK.
- **Japanese riichi** — [danceinthememories](https://danceinthememories.hatenablog.com/entry/mahjong-daiminkan-risk) and the 搶槓 Japanese sources surfaced in search. **Transfers:** the information-leakage argument against open kongs, the "concealed kong still reveals you hold four" point, the loss of defensive tiles. **Does not transfer:** everything about dora (HK has no dora, so the single biggest riichi argument against konging is absent), and the rule that a concealed kong preserves a closed hand (GGHK says 暗槓屬於明章 — it breaks 門前清).
- **Sichuan / Blood Battle** — [realmahjong.ai](https://www.realmahjong.ai/guides/mahjong-kong-guide) kong guide. **Transfers:** wall-count caution, the readiness-based skip rule for added kongs, the kong-type risk ordering. **Does not transfer:** void-suit reasoning, immediate kong payments, and "pay the ready players at an exhaustive draw".
- **Macau/HK 16-tile (十六張麻將)** — flower faan of 2 / 1 / 10 / 40. A different game; must not be blended into an HK old style faan table.
- **港式台灣麻將 hybrid** — 知乎 article; flag as hybrid.

### The highest-value codable rules found (all HK-sourced)
1. Four undeclared identical tiles are **not** a set — kong or treat as pung + floater. (GGHK, Tabletopia)
2. Only **加槓** can be robbed; 暗槓 cannot (bar 十三么九); 大明槓 just loses to the win. (GGHK)
3. A robbed konger pays **the full self-draw amount alone, plus 1 faan**, and it cancels other players' baau. (GGHK)
4. Kongs are **locked** once declared. (GGHK)
5. You may declare a concealed or added kong on **any** later turn, but not on a turn you chowed/punged, and not after the tile has reached the pond. (GGHK, Tabletopia)
6. A kong — **including a concealed one** — breaks 門前清, 坎坎糊, 天糊 and 地糊 under GGHK. 坎坎糊 explicitly 不可有槓. (GGHK)
7. Kongs **do** count as pungs for 對對糊, 三元牌, 風牌, 小/大三元, 小/大四喜. (GGHK)
8. A **concealed** kong as the completing set **cancels** 大三元包 / 十二章包 liability. (GGHK)
9. At the seventh flower, 花糊 must be claimed **before** taking the replacement. (zh.wikipedia)
10. A flower replacement breaks a 槓上槓 chain but can itself be a 槓上開花 winning tile. (zh.wikipedia; en.wikipedia)

### The rules that most need a house-rule switch
槓上槓 value (1 / 2–4 / 8 / 10 / 13 faan); whether flower faan clear the table minimum; the minimum itself (1 / 2 / 3); 大花糊 value (4 / 8 / 10 / limit); whether a concealed kong breaks 門前清; whether 槓上開花 creates 包 for the discarder; whether four exposed kongs create 包; the faan cap (10 vs 13); flowers on or off at all; 補花 ordering at the deal; whether concealed kongs are shown face-up.
