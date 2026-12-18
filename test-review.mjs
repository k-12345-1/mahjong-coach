/* The hand read back: what the review calls a mistake, and in what order.
   Run with: node test-review.mjs */
import { judgeCall, judgeDiscard, judgePass, summary, NARROW, KINDS, result } from './play/review.mjs';

let checks = 0;
const ok = (cond, what) => { checks++; if (!cond) { console.error('FAIL: ' + what); process.exit(1); } };

/* a throw the coach agrees with, which every case below bends one way or another */
const fine = {
  turn: 1, tile: 5, tileName: '6 characters', best: 5, bestName: '6 characters', why: 'it costs the hand least',
  distance: 2, bestDistance: 2, copies: 10, bestCopies: 10,
  ceiling: 7, ceilingBefore: 7, minFaan: 3,
};
const bend = extra => ({ ...fine, ...extra });

ok(judgeDiscard(fine) === null, 'the coach\u2019s own tile is not a mistake');

/* the floor is the whole of Hong Kong, so losing it outranks every shape fault */
const dead = judgeDiscard(bend({ ceiling: 1, tile: 31, tileName: 'red dragon', best: 5 }));
ok(dead.kind === 'dead', 'a throw that drops the hand under the minimum is dead');
ok(/cannot be declared/.test(dead.line), 'and says so in words');
/* the tiles are the lesson, so every fault has to carry them */
ok(dead.tiles.length === 2 && dead.tiles[0].tile === 31 && dead.tiles[1].tile === 5,
   'the tile that went out comes first, the coach\u2019s second');
ok(dead.tiles[0].caption === 'You threw' && /coach/.test(dead.tiles[1].caption),
   'and each is captioned for what it was');
ok(judgeDiscard(bend({ best: 5, distance: 3 })).tiles.length === 1,
   'a throw the coach agreed with shows one tile, not the same tile twice');
ok(judgeDiscard(bend({ ceiling: 1, minFaan: 0 })) === null,
   'with no minimum in force there is no floor to lose');
ok(judgeDiscard(bend({ ceiling: 1, ceilingBefore: 1 })) === null,
   'a hand already under the floor was not killed by this throw');

const back = judgeDiscard(bend({ distance: 3, best: 7, bestName: '8 characters' }));
ok(back.kind === 'back', 'a throw that leaves the hand further from ready steps back');
ok(/It wanted 8 characters/.test(back.line) && back.tiles[1].name === '8 characters',
   'the better tile is named, and shown');
ok(dead.cost > back.cost, 'dead outranks a step back');

const value = judgeDiscard(bend({ brokePair: true, tile: 32, tileName: 'green dragon' }));
ok(value.kind === 'value', 'breaking a value pair is its own fault');
ok(judgeDiscard(bend({ brokePair: true, minFaan: 0 })) === null,
   'with no minimum a value pair is just a pair');

const lane = judgeDiscard(bend({ laneSuit: 'dots' }));
ok(lane.kind === 'lane' && /dots/.test(lane.line), 'throwing the suit you are collecting is named');
ok(back.cost > value.cost && value.cost > lane.cost, 'the order is dead, back, value, lane');

ok(judgeDiscard(bend({ copies: 10 - NARROW })).kind === 'narrow', 'four draws lost is worth saying');
ok(judgeDiscard(bend({ copies: 10 - NARROW + 1 })) === null, 'three is noise');
ok(lane.cost > judgeDiscard(bend({ copies: 0 })).cost, 'a narrowed wait is the quietest fault');

ok(judgePass({ turn: 4, text: 'Passed on 3 dots.', advised: '' }) === null,
   'a pass the coach did not want is not a mistake');
const passed = judgePass({ turn: 4, tile: 11, tileName: '3 dots', advised: 'it leaves you ready' });
ok(passed.kind === 'call', 'a pass the coach wanted taken is');
ok(passed.tiles.length === 1 && passed.tiles[0].tile === 11 && passed.tiles[0].caption === 'You passed',
   'and the tile that was passed is shown');

/* a whole hand, read back */
const hand = [
  bend({ turn: 2, laneSuit: 'dots' }),
  bend({ turn: 3, laneSuit: 'dots' }),
  bend({ turn: 4, ceiling: 1 }),
  fine,
  { kind: 'call', turn: 5, text: 'Called Pung on 9 bamboo.', efficient: true },
].map(d => ({ kind: 'discard', ...d }));
const read = summary(hand, { minFaan: 3, hands: 1, wins: 0 });
ok(read.work.length === 3, 'three faults at the most');
ok(read.work[0].kind === 'dead', 'the worst is first whenever it happened');
ok(/2 turns went the same way/.test(read.pattern), 'the repeated fault is called a habit');
ok(read.well.some(w => /discard/.test(w)), 'the throws that were right are counted too');
ok(read.faults === 3 && read.read === 5, 'every decision is read, not only the faulty ones');

const clean = summary([{ kind: 'discard', ...fine }, { kind: 'discard', ...fine, turn: 2 }],
                      { minFaan: 3, hands: 1, wins: 1 });
ok(clean.clear && !clean.work.length, 'a hand with nothing wrong says nothing is wrong');
ok(/won 1 hand/.test(clean.well[0]), 'and the win leads what went well');

ok(Object.keys(KINDS).length === 6, 'six kinds of mistake, no more');


/* the review is of your play: it never names another seat's score */
ok(result({ won: true, faan: 4, had: 'all pungs' }) === 'You won the hand on 4 faan: all pungs.',
   'a win is read back with the faan it was worth');
ok(/3 tiles from ready/.test(result({ away: 3 })), 'a hand that did not get there says how far off it was');
ok(!/South|West|North/.test(result({ away: 3 })), 'and names no other seat');
ok(/You won 2 hands of 4/.test(result({ hands: 4, wins: 2 })), 'a match counts your hands only');


/* a call that kills the minimum is the worst thing in the hand, not a footnote under it */
const killer = judgeCall({ turn: 7, tile: 9, tileName: '1 bamboo', told: 'Called Pung on 1 bamboo.', dead: true });
ok(killer.kind === 'dead' && killer.label === KINDS.dead.label,
   'a call that puts the minimum out of reach ranks as dead');
ok(killer.cost > judgeDiscard(bend({ distance: 5, bestDistance: 1 })).cost,
   'and outranks any number of steps back from ready');
ok(judgeCall({ turn: 7, tile: 9, told: 'Called Chow.' }).kind === 'call',
   'a call that only opens the hand still ranks as a call');

console.log(checks + ' checks passed');
