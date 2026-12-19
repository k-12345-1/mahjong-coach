/* ---- what went wrong, named -------------------------------------------------------
   The coach already says, at every one of your turns, which tile it would throw and
   why. A hand is therefore its own record: beside each tile you threw is the tile it
   wanted, and the difference between the two is the lesson. All this file does is name
   that difference and put the worst of them first.

   A fault comes out as the tiles it is about and a short line under them. The lesson is
   which tile went out instead of which, and two tiles side by side say that at a glance
   where the paragraph it used to be did not.

   It holds no tiles and no table, only the few numbers a decision was taken on, so the
   page, the app and the test can all ask it the same question and get the same answer.
   The app keeps its own copy in Engine/Review.swift, kind for kind and word for word. */

/* Tying on distance and losing a handful of draws is the quietest mistake in the game,
   and below four tiles it is noise rather than a lesson. */
export const NARROW = 4;

/* The order is the order they are worth hearing in, not the order they happen in: a
   hand that can no longer be declared is a different size of mistake from a wait a
   little narrower than it had to be. */
export const KINDS = {
  dead:   { rank: 6, label: 'Put the minimum out of reach' },
  back:   { rank: 5, label: 'Stepped back from ready' },
  value:  { rank: 4, label: 'Broke a value pair' },
  lane:   { rank: 3, label: 'Threw the suit you were collecting' },
  call:   { rank: 2, label: 'Opened the hand for nothing' },
  narrow: { rank: 1, label: 'Narrowed the wait' },
};

const plural = (n, one, many) => n + ' ' + (n === 1 ? one : many);

/* The hand as it stood at that moment, every tile of it, with the one that went out
   ringed and the one the coach wanted ringed differently. A single tile out of context
   teaches nothing: what you have to see is the hand you were choosing from. */
function row(hand = [], melded = [], mark = {}) {
  const out = [];
  let threw = false, coached = false;
  for (const tile of hand) {
    if (!threw && tile === mark.threw) { out.push({ tile, mark: 'threw' }); threw = true; }
    else if (!coached && mark.coach !== undefined && tile === mark.coach) {
      out.push({ tile, mark: 'coach' }); coached = true;
    } else out.push({ tile, mark: '' });
  }
  for (const tile of melded) out.push({ tile, mark: 'meld' });
  return out;
}

/* One discard of yours, judged. Everything it needs was measured at the moment the tile
   left the hand -- afterwards the wall has moved on and the question cannot be asked
   again. Returns null for a throw with nothing to say about it. */
export function judgeDiscard(d) {
  const { turn = 0, tile, tileName, best, bestName, why = '',
          distance, bestDistance, copies, bestCopies,
          ceiling = 99, ceilingBefore = 99, minFaan = 0,
          brokePair = false, laneSuit = '', hand = [], melded = [] } = d;

  const tiles = row(hand, melded, { threw: tile, coach: tile === best ? undefined : best });
  const coach = tile === best ? '' : 'It wanted ' + bestName + ': ' + why + '.';
  const say = (kind, weight, told) => {
    /* The tiles say which one went out and which was wanted; the words say why. */
    const said = told + (coach ? ' ' + coach : '');
    return {
      kind, label: KINDS[kind].label, turn, tile, best, tiles, said,
      cost: KINDS[kind].rank * 1000 + Math.min(999, Math.round(weight)),
      line: 'Turn ' + turn + ': you threw ' + tileName + '. ' + said,
    };
  };

  if (minFaan && ceilingBefore >= minFaan && ceiling < minFaan)
    return say('dead', 999, 'The last route to ' + minFaan
      + ' faan went with it, and a hand under the minimum cannot be declared at all.');
  if (distance > bestDistance)
    return say('back', (distance - bestDistance) * 200,
      plural(distance - bestDistance, 'step', 'steps') + ' further from ready than it had to be.');
  if (brokePair && minFaan)
    return say('value', 300, 'That pair was the cheapest faan on the table, and it is broken now.');
  if (laneSuit)
    return say('lane', 200, 'It came out of the ' + laneSuit + ' you were collecting.');
  if (bestCopies - copies >= NARROW)
    return say('narrow', bestCopies - copies,
      'It leaves ' + plural(copies, 'tile', 'tiles') + ' that improve the hand, where the gold one'
      + ' would have left ' + bestCopies + '.');
  return null;
}

/* A call is judged on the one thing a call cannot be taken back from: the set goes face
   up, and what it costs is counted in faan before it is counted in shape. */
export function judgeCall(d) {
  const { turn = 0, tile = -1, told = '', dead = false, efficient = false,
          hand = [], melded = [] } = d;
  if (efficient) return null;
  /* A call that puts the table's minimum out of reach is the same mistake as the throw
     that does it, and ranks with it: a hand that cannot be declared is the worst thing
     that can happen to one, and it should not sit under three narrow waits. */
  const kind = dead ? 'dead' : 'call';
  const tiles = row(hand, melded);
  if (tile >= 0) tiles.push({ tile, mark: 'called' });
  return { kind, label: KINDS[kind].label, turn, tile, best: tile, tiles, said: told,
           cost: KINDS[kind].rank * 1000 + (dead ? 999 : 100),
           line: 'Turn ' + turn + ': ' + told };
}

/* A pass is only a mistake where the coach, asked at that moment, said to take it. */
export function judgePass(d) {
  const { turn = 0, tile = -1, tileName = '', advised = '', hand = [], melded = [] } = d;
  if (!advised) return null;
  const said = 'Worth taking: ' + advised + '.';
  const tiles = row(hand, melded);
  if (tile >= 0) tiles.push({ tile, mark: 'passed' });
  return { kind: 'call', label: 'Passed a set worth taking', turn, tile, best: tile,
           tiles, said, cost: KINDS.call.rank * 1000 + 500,
           line: 'Turn ' + turn + ': you passed ' + tileName + '. ' + said };
}

/* The hand read back as it went for YOU. The table's own closing line names every
   seat's score; this one does not. A review is of your play, and a column of other
   people's results at the head of it is the first thing the eye stops on. */
export function result({ won = false, faan = 0, had = '', away = 0, hands = 1, wins = 0 } = {}) {
  if (hands > 1) return wins
    ? 'You won ' + plural(wins, 'hand', 'hands') + ' of ' + hands + '.'
    : 'You did not win a hand in ' + hands + '.';
  if (won) return 'You won the hand' + (faan ? ' on ' + faan + ' faan' : '')
    + (had ? ': ' + had + '.' : '.');
  if (away > 0) return 'You did not win this one — '
    + plural(away, 'tile', 'tiles') + ' from ready when it ended.';
  return 'You did not win this one, though the hand was there at the end.';
}

/* The whole of a hand, or of a match, read back. `work` is what went wrong, worst
   first and never more than three, because a list of eleven faults teaches nothing. */
export function summary(decisions, opts = {}) {
  const { minFaan = 0, hands = 1, wins = 0, most = 5 } = opts;
  const mine = decisions.filter(d => d.kind === 'discard');
  const faults = [
    ...mine.map(judgeDiscard),
    ...decisions.filter(d => d.kind === 'call').map(judgeCall),
    ...decisions.filter(d => d.kind === 'pass').map(judgePass),
  ].filter(Boolean).sort((a, b) => b.cost - a.cost || a.turn - b.turn);

  const clean = mine.length - mine.filter(judgeDiscard).length;
  const well = [];
  if (wins) well.push('You won ' + plural(wins, 'hand', 'hands') + '.');
  if (clean) well.push(plural(clean, 'discard was', 'discards were')
    + ' the tile the coach would have thrown, or as good as.');
  const efficient = decisions.find(d => d.kind === 'call' && d.efficient);
  if (efficient) well.push(efficient.text);

  /* The same mistake twice is worth more than two mistakes, because it is a habit and
     a habit is the thing a player can actually go away and change. */
  const counts = {};
  for (const f of faults) counts[f.kind] = (counts[f.kind] || 0) + 1;
  const repeated = Object.entries(counts).filter(([, n]) => n >= 2)
    .sort((a, b) => b[1] - a[1] || KINDS[b[0]].rank - KINDS[a[0]].rank)[0];
  const pattern = repeated
    ? plural(repeated[1], 'turn', 'turns') + ' went the same way: '
      + KINDS[repeated[0]].label.toLowerCase() + '.'
    : '';

  return {
    well: well.length ? well : ['Nothing stood out yet — the hand was over too quickly to read much into it.'],
    work: faults.slice(0, most),
    pattern,
    faults: faults.length,
    read: mine.length + decisions.filter(d => d.kind !== 'discard').length,
    hands,
    clear: !faults.length,
    minFaan,
  };
}
