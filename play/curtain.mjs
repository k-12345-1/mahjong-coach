/* The end of a hand, played out on the table itself.
   Nothing moves. Every tile stays exactly where it was laid, the felt goes dark, and
   the hands are turned face up one after another where they lie -- the winner first,
   then the rest in order of what they were worth. The hand being read is lit above the
   dark and is the only one open: it is turned back over when the reading moves on, so
   what is face up is always what is being talked about. The hand being read comes up
   off the felt into one line across the middle, big enough to read, turns face up
   there, and goes back down to its own seat when the reading moves on.
   While a hand is lit, the tiles each faan was counted on are ringed in gold, one
   reason at a time, in place in that hand.
   Nothing moves on its own: every reason waits for a tap, so a hand can be read for as
   long as it takes to read it.
   The tiles you see are stand-ins: the real ones are measured and copied into a layer
   over the board, so turning one over or lighting it cannot disturb the board's own
   grid. */

const BACK = 'tile-art/back.webp';
const wait = ms => new Promise(r => setTimeout(r, ms));

export async function endCurtain(root, rows) {
  const board = root && root.querySelector('.practice-board');
  if (!board || board.querySelector('.curtain') || !rows || !rows.length) return;
  const br = board.getBoundingClientRect();
  if (!br.width) return;

  const layer = document.createElement('div');
  layer.className = 'curtain';
  board.append(layer);

  /* the table itself, darkened, so the hand that is lit reads as the one to look at */
  const dim = document.createElement('div');
  dim.className = 'curtain-dim';
  layer.append(dim);

  /* A tile is copied at the size it is laid out at, not the size its box measures: the
     hands at the sides are turned a quarter turn, so their boxes read the other way
     round, and a copy made from those comes out stretched. The turn is carried over as
     a transform instead, which is also what the stand-in is flipped about. */
  const copy = im => {
    const r = im.getBoundingClientRect();
    const m = new DOMMatrixReadOnly(getComputedStyle(im).transform);
    const spin = Math.round(Math.atan2(m.b, m.a) * 180 / Math.PI);
    const el = document.createElement('img');
    el.className = 'curtain-tile';
    el._face = im.getAttribute('src');
    el.src = el._face;
    el._w = im.offsetWidth || r.width;
    el._h = im.offsetHeight || r.height;
    /* only a quarter turn swaps a tile's axes; the seat across lies at half a turn */
    el._spin = spin;
    el._turned = Math.abs(spin) % 180 === 90;
    el._base = spin ? 'rotate(' + spin + 'deg)' : '';
    /* where the tile is standing now: on its seat to begin with, and in the line
       across the middle once it has been brought in. Turning one over is done about
       wherever it is standing, so this is what a flip is composed with. */
    el._now = el._base;
    el._cx = r.left + r.width / 2 - br.left;
    el._cy = r.top + r.height / 2 - br.top;
    el.style.left = (el._cx - el._w / 2) + 'px';
    el.style.top = (el._cy - el._h / 2) + 'px';
    el.style.width = el._w + 'px';
    el.style.height = el._h + 'px';
    el.style.transform = el._base || 'none';
    layer.append(el);
    return el;
  };

  /* A run with more tiles than its edge holds is scrolled, and what is scrolled out of
     it is not on the table: it is behind the edge of its own strip. Copying those would
     put tiles past the end of the board, because the copy keeps where they would have
     been rather than where they are seen. */
  const onFelt = im => {
    const box = im.closest('.practice-exposed, .practice-river');
    if (!box || getComputedStyle(box).overflow === 'visible') return true;
    const b = box.getBoundingClientRect(), r = im.getBoundingClientRect();
    return r.right > b.left + .5 && r.left < b.right - .5
        && r.bottom > b.top + .5 && r.top < b.bottom - .5;
  };

  const seats = [...board.querySelectorAll('.practice-seat')].map(s => ({
    p: Number((s.className.match(/\bp(\d)\b/) || [])[1]),
    tiles: [...s.querySelectorAll('.practice-hand img, .practice-exposed img')]
      .filter(onFelt).map(copy),
  }));
  const handOf = p => (seats.find(s => s.p === p) || { tiles: [] }).tiles;
  /* The discards are copied too, and stay face down throughout: while a hand is being
     read the rest of the table is green side up, so nothing else is showing. */
  const thrown = [...board.querySelectorAll('.practice-river img')].filter(onFelt).map(copy);
  if (!seats.some(s => s.tiles.length)) { layer.remove(); return; }
  board.classList.add('curtained');

  const caption = document.createElement('div');
  caption.className = 'curtain-say';
  caption.innerHTML = '<b></b><em></em>';
  layer.append(caption);
  const tap = document.createElement('div');
  tap.className = 'curtain-tap';
  tap.textContent = 'Tap to continue';
  layer.append(tap);
  const head = caption.querySelector('b'), reason = caption.querySelector('em');
  const say = (who, why) => {
    head.textContent = who || '';
    reason.textContent = why || '';
    const on = !!(who || why);
    caption.classList.toggle('in', on);
    tap.classList.toggle('in', on);
  };

  /* One ring around the tiles a faan is counted on, drawn round them where they lie.
     A hand along the side of the table reads up the screen rather than across it, so
     the ring is whatever box those tiles actually cover. */
  const ring = document.createElement('div');
  ring.className = 'curtain-ring';
  layer.append(ring);
  const circle = (tiles, at) => {
    const idx = (at || []).filter(i => tiles[i]);
    if (!idx.length) { ring.classList.remove('in'); return; }
    let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity, w = 0;
    for (const i of idx) {
      const el = tiles[i];
      /* a hand that has come into the middle is read where it is now, not where it lay */
      const up = el._lw != null;
      const cx = up ? el._lx : el._cx, cy = up ? el._ly : el._cy;
      const fw = up ? el._lw : (el._turned ? el._h : el._w);
      const fh = up ? el._lh : (el._turned ? el._w : el._h);
      w = Math.max(w, Math.min(fw, fh));
      x0 = Math.min(x0, cx - fw / 2); x1 = Math.max(x1, cx + fw / 2);
      y0 = Math.min(y0, cy - fh / 2); y1 = Math.max(y1, cy + fh / 2);
    }
    /* A hand in the middle is drawn to the width of the felt, so the ring stands
       close in against it rather than outside the table. */
    const pad = Math.max(2, w * (tiles[idx[0]]._lw != null ? .06 : .13));
    ring.style.borderRadius = (w * .3) + 'px';
    ring.style.left = (x0 - pad) + 'px';
    ring.style.top = (y0 - pad) + 'px';
    ring.style.width = (x1 - x0 + pad * 2) + 'px';
    ring.style.height = (y1 - y0 + pad * 2) + 'px';
    ring.classList.add('in');
  };

  /* Nothing happens until the screen is touched. The listener goes on the page rather
     than the table, because the table itself is redrawn from time to time and a listener
     left on it would go with it, and the sequence would wait for a tap that never came. */
  const tapped = () => new Promise(res => {
    const on = () => { root.removeEventListener('click', on); clearInterval(watch); res(); };
    /* If the board is redrawn under us the layer goes with it and the tap can never
       come. Letting the wait end there is what releases whoever is waiting on the
       count -- the table's own controls are held back until it finishes. */
    const watch = setInterval(() => { if (!layer.isConnected) on(); }, 400);
    root.addEventListener('click', on);
  });

  /* turning tiles over where they stand: each narrows to nothing, changes face, and
     opens out again, one after another along the hand -- either way round */
  const turn = async (tiles, up) => {
    const move = tiles.filter(el => !!el._up !== up);
    if (!move.length) return;
    const step = 24;
    move.forEach((el, i) => setTimeout(() => {
      el._up = up;
      el.style.transition = 'transform .15s linear';
      el.style.transform = (el._now + ' scaleX(0)').trim();
      setTimeout(() => {
        el.src = up ? el._face : BACK;
        el.style.transform = el._now || 'none';
      }, 165);
    }, i * step));
    await wait(move.length * step + 400);
  };
  /* The opponents' tiles are drawn face down on the board, so their copies start face
     down too; yours start open, as it is, and are turned over with the rest. */
  for (const s of seats) s.tiles.forEach(el => { el._up = s.p === 0; if (!el._up) el.src = BACK; });
  thrown.forEach(el => { el._up = false; el.src = BACK; });

  const light = (tiles, on) => tiles.forEach(el => el.classList.toggle('up', on));

  /* The winning hand, brought up off the felt into one row across the middle. Transforms
     turn about the middle of a tile, so the row is made by moving centres; it comes up
     square, whichever way round the hand was lying. */
  /* One tile size for every hand read in the middle, set by the longest of the four:
     the widest line is the width of the table, and none of the others is a different
     size from it. */
  const longest = Math.max(...seats.map(s => s.tiles.length), 1);
  const bring = tiles => {
    const n = tiles.length || 1, one = tiles[0];
    const ratio = one._turned ? one._w / one._h : one._h / one._w;
    /* Drawn up close: a hand being read is one row of tiles to look at, so the pitch
       between them is half what it is at a seat and every point saved goes into the
       size of the tile. */
    const gap = Math.max(2, br.width * .0025);
    const w = Math.min(br.height * .22,
                       (br.width * .985 - (longest - 1) * gap) / longest), h = w * ratio;
    const x0 = (br.width - (n * w + (n - 1) * gap)) / 2, y0 = (br.height - h) / 2;
    tiles.forEach((el, i) => {
      el._lx = x0 + i * (w + gap) + w / 2; el._ly = y0 + h / 2;
      el._lw = w; el._lh = h;
      el._now = 'translate(' + (el._lx - el._cx) + 'px,' + (el._ly - el._cy)
        + 'px) scale(' + (w / el._w) + ',' + (h / el._h) + ')';
      el.style.transition = 'transform .62s cubic-bezier(.22,.72,.2,1)';
      el.style.transform = el._now;
    });
    /* what is said about the hand stands above it, and what to do next below it */
    caption.style.bottom = (br.height - y0 + w * .22) + 'px';
    tap.style.top = (y0 + h + w * .26) + 'px';
  };
  const putBack = tiles => {
    tiles.forEach(el => {
      el._now = el._base;
      el.style.transition = 'transform .55s cubic-bezier(.22,.72,.2,1)';
      el.style.transform = el._now || 'none';
      el._lw = null;
    });
    caption.style.bottom = '';
    tap.style.top = '';
  };

  requestAnimationFrame(() => dim.classList.add('in'));
  await wait(620);
  /* The table goes green side up, your own hand with it: from here the only tiles
     showing a face are the ones being read. */
  await turn(handOf(0), false);

  /* The call. The felt has just gone dark, and this is what it went dark for -- said
     once, before any hand is turned. A drawn hand has nothing to call. */
  const champ = rows[0] && rows[0].won ? rows[0] : null;
  if (champ) {
    const call = document.createElement('div');
    call.className = 'curtain-call';
    call.innerHTML = '<b>Mahjong</b>';
    layer.append(call);
    await wait(60);
    call.classList.add('in');
    await wait(1450);
    call.classList.remove('in');
    await wait(460);
    call.remove();
  }

  /* Each hand is turned up where it lies and lit, worth first and then a reason at a
     time. rows comes in already in the order they should be read: the hand that won,
     then the rest by what they were worth. */
  for (const row of rows) {
    const tiles = handOf(row.p);
    if (!tiles.length) continue;
    /* The hand on show comes in off the felt into one line -- what was held and what
       was showing -- and is turned over once it is lying in a row, so it is seen to be
       revealed rather than arriving already open. */
    light(tiles, true);
    bring(tiles);
    await wait(700);
    await turn(tiles, true);
    const worth = row.faan ? row.score : '0 faan';
    /* The hand that won says so: the call named nobody, so the name lands here. */
    const who = row.won ? row.name + ' · Mahjong · ' + worth : row.name + ' · ' + worth;
    say(who, '');
    await wait(420);
    const reasons = (row.wins && row.wins.length) ? row.wins
      : [{ why: 'Nothing here scores' + (row.note ? ' — ' + row.note : ''), faan: 0, at: [] }];
    for (const why of reasons) {
      circle(tiles, why.at);
      say(who, why.faan ? why.why + ' — ' + why.faan + ' faan' : why.why);
      await tapped();
      circle(tiles, []);
      await wait(120);
    }
    /* And it goes back down and over as it came: only the hand being read is ever
       open, and only in front of its own seat once the reading has moved on. */
    say('', '');
    putBack(tiles);
    await wait(600);
    light(tiles, false);
    /* Yours goes back over with the rest: under the curtain it is one hand among four,
       and the only tiles showing a face are the ones being read. */
    await turn(tiles, false);
    await wait(120);
  }
}
