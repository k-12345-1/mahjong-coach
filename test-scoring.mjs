/* The faan table, checked against the worked combinations on
   mahjonggame.hk/learn/hk-mahjong/scoring.  Run: node test-scoring.mjs
   Tiles: 0-8 characters, 9-17 dots, 18-26 bamboo, 27-30 winds E S W N,
   31-33 dragons, 34-37 flowers, 38-41 seasons.
   Unless a case says otherwise the hand has one set open -- a bamboo run -- so that
   the faan for never opening the hand does not quietly sit on top of every figure. */
import assert from 'node:assert';
import { faanFor, nextDeal, faces } from './play/practice.mjs';
import { scoreShown } from './play/gpt.mjs';

const pung = t => [t, t, t];
const chow = t => [t, t + 1, t + 2];
const score = (concealed, opts = {}) => faanFor({
  concealed, exposed: [chow(18)], bonuses: [35], seatWind: 0, won: true, selfDraw: false, ...opts,
});
let n = 0;
const check = (name, got, want) => {
  assert.strictEqual(got.faan, want,
    name + ': got ' + got.faan + ' faan (' + got.had.join(', ') + '), wanted ' + want);
  n++;
};

/* "Great Three Dragons + Half Flush = 11", which the thirteen-faan limit pays in full.
   It was held at ten while the limit was ten. */
check('great three dragons in one suit',
  score([...pung(31), ...pung(32), ...pung(33), 22, 22]), 11);

/* "Small Three Dragons + Half Flush = 8" */
check('small three dragons in one suit',
  score([...pung(31), ...pung(32), 33, 33, ...chow(21)]), 8);

/* "All Chows + Concealed + Self-Draw = 3" -- two suits, so no flush. */
check('all chows, concealed, self-drawn',
  score([...chow(0), ...chow(3), ...chow(9), ...chow(12), 6, 6],
    { exposed: [], selfDraw: true }), 3);

/* "Full Flush + All Pungs = 10" */
check('full flush and all pungs',
  score([...pung(0), ...pung(3), ...pung(6), 8, 8], { exposed: [pung(5)] }), 10);

/* Four concealed pungs replaces both all pungs and concealed: 10, plus the flush's 7,
   which comes to more than any hand may pay and is held at the limit. */
check('four concealed pungs in one suit',
  score([...pung(0), ...pung(3), ...pung(5), ...pung(7), 1, 1], { exposed: [] }), 13);

/* A pung of East held by East counts twice: seat wind and round wind. */
check('east holding a pung of east',
  score([...pung(27), ...chow(0), ...chow(9), 4, 4]), 2);
/* flower-2 is South's own, so South is given West's instead. */
check('south holding a pung of east',
  score([...pung(27), ...chow(0), ...chow(9), 4, 4], { seatWind: 1, bonuses: [36] }), 1);

/* The prevailing wind is the round, so the same pung is worth different things in
   different rounds. seatWind and roundWind are both 0 (East) unless given. */
check('south holding a pung of south in the south round',
  score([...pung(28), ...chow(0), ...chow(9), 4, 4], { seatWind: 1, roundWind: 1, bonuses: [36] }), 2);
check('east holding a pung of east in the south round',
  score([...pung(27), ...chow(0), ...chow(9), 4, 4], { roundWind: 1 }), 1);
/* Neither seat nor round wind now, so there is nothing in the hand at all: a chicken
   hand, which is named in the reading and pays nothing. It paid 1 while a hand with
   nothing in it was still called a plain hand and given a faan for turning up. */
check('south holding a pung of east in the south round',
  score([...pung(27), ...chow(0), ...chow(9), 4, 4], { seatWind: 1, roundWind: 1, bonuses: [36] }), 0);

/* Mixed terminals contains all pungs, so all pungs is not counted again. */
/* The honour set is North, which East scores nothing for, so the 1 stands alone. The list
   gives mixed orphans a single faan; it was scored at 4 here, which is the figure for the
   pure version that has no honours in it. */
check('mixed terminals',
  score([...pung(0), ...pung(8), ...pung(30), 9, 9], { exposed: [pung(26)] }), 1);
check('mixed terminals with a dragon pung on top',
  score([...pung(0), ...pung(8), ...pung(31), 9, 9], { exposed: [pung(26)] }), 2);

/* Thirteen orphans stands alone, paid at the limit, which is thirteen. */
check('thirteen orphans',
  score([0, 8, 9, 17, 18, 26, 27, 28, 29, 30, 31, 32, 33, 0], { exposed: [] }), 13);

/* Flowers: a full set is scored instead of the seat flower inside it. */
const chows = [...chow(0), ...chow(3), ...chow(9), 6, 6];
check('a full set of flowers', score(chows, { bonuses: [34, 35, 36, 37] }), 3);
check('your own flower alone', score(chows, { bonuses: [34] }), 2);
check('a flower that is not yours', score(chows, { bonuses: [35] }), 1);
check('no flowers at all', score(chows, { bonuses: [] }), 2);

/* A hand that is not finished scores only what its tiles already show. */
check('an unfinished hand with nothing in it',
  score([0, 2, 4, 9, 11, 13, 18, 20, 22, 27, 28, 29, 31], { exposed: [], won: false }), 0);
check('an unfinished hand holding a dragon pung',
  score([...pung(31), 0, 2, 4, 9, 11, 13, 18, 20, 22], { exposed: [], won: false }), 1);

/* ---- the shape of a match: four rounds, the deal passing each hand ------------- */
const play = wins => {               /* wins: the winner of each hand, in order */
  let s = { dealer: 0, round: 0, dealt: 0 }, hands = 0, over = false;
  for (const winner of wins) {
    const r = nextDeal({ ...s, winner });
    s = { dealer: r.dealer, round: r.round, dealt: r.dealt };
    hands++; over = r.over;
    if (over) break;
  }
  return { ...s, hands, over };
};
/* Nobody holds the deal, so the match is exactly sixteen hands. */
const passing = Array.from({ length: 20 }, (_, i) => (i % 4 + 1) % 4);
let m = play(passing);
assert.strictEqual(m.hands, 16, 'a match where the deal always passes is 16 hands, got ' + m.hands);
assert.ok(m.over, 'that match should be over');
n++;
/* Fifteen hands in, it is the North round and still running. */
m = play(passing.slice(0, 15));
assert.strictEqual(m.round, 3, 'the fifteenth hand should be in the North round, got ' + m.round);
assert.ok(!m.over, 'fifteen hands is not a whole match');
n++;
/* East keeping the deal makes the match longer, and never moves the round on. */
m = play([0, 0, 0]);
assert.deepStrictEqual([m.dealer, m.round, m.dealt], [0, 0, 0], 'East winning three times keeps everything where it was');
n++;
m = play([0, 0, 1]);
assert.deepStrictEqual([m.dealer, m.round, m.dealt], [1, 0, 1], 'the deal passes only when East loses it');
n++;
/* A draw passes the deal: winner is undefined, which is nobody's seat. */
m = play([undefined, undefined, undefined, undefined]);
assert.deepStrictEqual([m.round, m.dealt], [1, 0], 'four drawn hands finish the East round');
n++;

/* ---- the chat counts the hand it just drew -------------------------------------------
   "How many faan is that worth" used to be answered with the page on how faan is counted.
   The tiles of the last answer are scored instead, by the same faanFor as above. */
{
  const groups = str => str.trim().split('|').map(g => g.trim().split(/\s+/).map(f => faces.indexOf(f)));
  const of = str => { const g = groups(str); return scoreShown({ groups: g, all: g.flat() }); };

  /* all pungs, laid out as four sets and a pair: three for the shape, one for no flowers */
  const pungs = of('characters-3 characters-3 characters-3 | dots-7 dots-7 dots-7 |'
    + ' bamboo-9 bamboo-9 bamboo-9 | west west west | dots-2 dots-2');
  assert.match(pungs, /^4 faan: /);
  assert.match(pungs, /every set a pung is 3/);
  assert.match(pungs, /no flowers is 1/);
  n++;

  /* the three dragons, and the count says what earned it */
  const dragons = of('red-dragon red-dragon red-dragon | green-dragon green-dragon green-dragon |'
    + ' white-dragon white-dragon white-dragon | bamboo-4 bamboo-5 bamboo-6 | characters-9 characters-9');
  assert.match(dragons, /^9 faan: /);
  assert.match(dragons, /all three dragons/i);
  n++;

  /* three tiles are not a hand, and it says so rather than putting a number on them */
  assert.match(of('dots-2 dots-3 dots-4'), /not a whole hand/);
  /* fourteen tiles that do not make four sets and a pair are not a hand either */
  assert.match(of('dots-2 dots-3 dots-5 | dots-7 dots-8 dots-9 | bamboo-1 bamboo-3 bamboo-5 |'
    + ' west west north | east east'), /not a whole hand/);
  /* nothing drawn yet, nothing to count */
  assert.equal(scoreShown(null), null);
  n++;
}

/* ---- the hands the table gained, kept in step with the app's own checks ---- */

/* Seven pairs makes no sets, so the partition returns nothing for it and every shape
   measured off the sets passes it by: it has to be counted off the tiles. */
check('seven pairs',
  faanFor({ concealed: [0, 0, 3, 3, 10, 10, 17, 17, 22, 22, 27, 27, 31, 31],
            exposed: [], bonuses: [], seatWind: 0, won: true, selfDraw: false }),
  4 + 1 + 1);   // and 1 each for concealed and no flowers

/* 1112345678999 in one suit with a tile of that suit over it: a limit of its own, counted
   alone rather than as the full flush and the rest that it contains. */
const gates = faanFor({ concealed: [18, 18, 18, 19, 20, 21, 22, 23, 24, 25, 26, 26, 26, 22],
                        exposed: [], bonuses: [], seatWind: 0, won: true, selfDraw: false });
assert.deepStrictEqual(gates.had, ['nine gates'], 'the nine gates is counted alone');
assert.strictEqual(gates.faan, 13, 'and pays the limit');
n += 2;

/* All eight bonus tiles is a limit, and it replaces the two full sets inside it. */
const eight = faanFor({ concealed: [...pung(0), ...chow(3), ...chow(9), ...chow(18), 8, 8].slice(0, 14),
                        exposed: [], bonuses: [34, 35, 36, 37, 38, 39, 40, 41],
                        seatWind: 0, won: true, selfDraw: false });
assert.ok(eight.had.includes('eight immortals'), 'all eight bonus tiles is counted');
assert.ok(!eight.had.includes('a full set'), 'and the full sets inside it are not counted again');
assert.strictEqual(eight.faan, 13, 'and it pays the limit');
n += 3;

/* A chicken hand is named, so the reading says why it is worth nothing, and pays nothing.
   Three runs and a pung, opened, in three suits, with a flower that is not this seat's. */
const chicken = faanFor({ concealed: [8, 8],
                          exposed: [chow(1), chow(12), chow(23), pung(16)],
                          bonuses: [35], seatWind: 0, won: true, selfDraw: false });
assert.ok(chicken.had.includes('a chicken hand'), 'a hand with nothing in it is named');
assert.strictEqual(chicken.faan, 0, 'and pays nothing at all');
n += 2;

/* The faan that is not in the tiles but in how the hand ended. The same hand is scored
   several ways, so what each flag is worth is read off the difference. */
const ending = (finish, selfDraw = true) => faanFor({
  concealed: [8, 8], exposed: [chow(1), chow(3), chow(12), chow(23)],
  bonuses: [35], seatWind: 0, won: true, selfDraw, finish });
const plainly = ending([]).faan;
assert.strictEqual(plainly, 2, 'all chows and a self-draw, ending plainly: 2');
assert.strictEqual(ending(['lastTile']).faan, plainly + 1, 'the last tile in play pays 1 more');
assert.strictEqual(ending(['afterKong']).faan, plainly + 1, "a kong's replacement pays 1 more");
assert.strictEqual(ending(['afterTwoKongs']).faan, plainly + 8, 'a second kong running pays 8');
assert.strictEqual(ending(['afterKong', 'afterTwoKongs']).faan, plainly + 8,
  'and pays instead of the first kong, not as well as it');
assert.strictEqual(ending(['robbedKong']).faan, plainly + 1, 'robbing a kong pays 1 more');
assert.strictEqual(ending(['robbedFlower']).faan, plainly + 5, 'the eighth bonus tile pays 5 more');
n += 7;

/* The two that are over before the hand starts are limits, and counted alone. */
const heaven = ending(['heavenly']);
assert.deepStrictEqual(heaven.had, ['heavenly hand'], 'a heavenly hand is counted alone');
assert.strictEqual(heaven.faan, 13, 'and pays the limit');
const earth = ending(['earthly'], false);
assert.deepStrictEqual(earth.had, ['earthly hand'], 'an earthly hand is counted alone');
assert.strictEqual(earth.faan, 13, 'and pays the limit');
n += 4;

console.log(n + ' checks passed');
/* practice.mjs is a page module and leaves the loop alive; the checks are done. */
process.exit(0);
