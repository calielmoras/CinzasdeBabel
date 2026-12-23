// BABEL — física de Dag e das peças das salas. Referência: scripts/phys.gd segue este arquivo quadro a quadro.
let MARGIN = 0; // folga extra dos perigos (só no robô)
const T = 8;
const K = {
  RUN_MAX: 1.6, ACC_G: 0.32, DEC_G: 0.5, ACC_A: 0.22, DEC_A: 0.12,
  GRAV: 0.22, MAX_FALL: 3.2, FAST_FALL: 4.0, JUMP_V: -3.5, SHORT_MULT: 2.4, APEX: 0.6,
  COYOTE: 6, BUFFER: 6,
  DASH_SPEED: 4.2, DASH_TIME: 10, DASH_END: 2.0, DASH_UP_END: -1.8,
  WALL_SLIDE: 1.1, WJ_X: 2.1, WJ_Y: -3.3, WJ_FORCE: 9,
  CLIMB_UP: -1.0, CLIMB_DOWN: 1.6, STAMINA: 110, CLIMB_COST: 0.75, HOLD_COST: 0.15, CJ_COST: 27,
  SPRING: -5.4, PW: 6, PH: 11, UP_ACC: 0.75, UP_MAX: -2.4,
  CRUMBLE_SHAKE: 24, CRUMBLE_GONE: 140, CRYSTAL_RESPAWN: 150,
  PUSH: 0.8, PULL: 0.7, BLOCK: 16, BOAZ_T: 24, BOAZ_TOP: 24, REACH: 6, LIGHT: 176, PILGRIM: 0.75, PILGRIM_BACK: 300, GALE: 3
};
const DIRS = { R: [1, 0], L: [-1, 0], U: [0, -1], D: [0, 1] };

// ---------- sala ----------
function makeRoom(def) {
  const grid = def.map.map(r => r.split(''));
  const room = {
    def, grid, w: def.map[0].length, h: def.map.length, t: 0, doors: def.doors || [], dark: !!def.dark, solved: false,
    open: true, seals: [], order: def.order || null, prog: 0, tog: false, tp: false, tz: 0, keys: 0, bells: [], keyo: [], locks: [], lockOf: {}, plates: [],
    rotors: def.rotors || [], winds: def.winds || [], movers: (def.movers || []).map(m => ({ ...m, px: m.x * T, py: m.y * T, t: 0 })),
    spawn: { x: 16, y: 16 }, crumbles: {}, springs: [], crystals: [], words: [], enemies: [], npcs: [], lamps: [], gain: [],
    blocks: (def.blocks || []).map(b => ({ x0: b[0] * T, y0: b[1] * T, x: b[0] * T, y: b[1] * T, w: K.BLOCK, h: K.BLOCK, vy: 0 })),
    wplates: (def.plates || []).map(q => ({ x: q[0] * T, y: q[1] * T + 6, w: (q[2] || 2) * T, h: 2, g: q[3] || 0, on: false })),
    gates: (def.gates || []).map(q => ({ x: q.x, y: q.y, w: q.w, h: q.h, g: q.g || 0, inv: !!q.inv, s: q.s === undefined ? !!q.inv : !!q.s, solid: !q.inv })), gateOf: {},
    emit: (def.emit || []).map(q => ({ x: q[0], y: q[1], d: q[2], g: q[3] === undefined ? -1 : q[3] })), mirrors: (def.mirrors || []).map(q => ({ x: q[0], y: q[1], r0: q[2] || 0, r: q[2] || 0, fix: !!q[3] })),
    eyes: (def.eyes || []).map(q => ({ x: q[0], y: q[1], g: q[2] || 0, on: false })), beams: [],
    torches: (def.torches || []).map(q => ({ x: q[0], y: q[1], on0: !!q[2], on: !!q[2], r: q[3] || 8 })), shade: [], shadeOf: {},
    beat: def.beat || 0, beatg: def.beatg === undefined ? -1 : def.beatg, bt: 0,
    hasBoaz: !!def.boaz, boaz: { m: 0, x: 0, y: 0, t: 0 }, echo: def.echo || 0, hist: [], em: 0, grp: []
  };
  let ng = 0; for (const q of room.wplates.concat(room.eyes)) ng = Math.max(ng, q.g + 1);
  for (let i = 0; i < Math.max(ng, 1); i++) room.grp.push(false);
  room.gates.forEach((q, i) => { for (let y = q.y; y < q.y + q.h; y++) for (let x = q.x; x < q.x + q.w; x++) { grid[y][x] = 'g'; room.gateOf[y * room.w + x] = i; } });
  for (let ty = 0; ty < room.h; ty++) for (let tx = 0; tx < room.w; tx++) {
    const c = grid[ty][tx], px = tx * T, py = ty * T, clear = () => { grid[ty][tx] = '.'; };
    if (c === 'P') { room.spawn = { x: px + 1, y: py + T - K.PH }; clear(); }
    else if (c === 'C') room.crumbles[tx + ',' + ty] = { tx, ty, state: 0, t: 0 };
    else if (c === 'S') { room.springs.push({ x: px, y: py + 4, w: 8, h: 4, t: 0 }); clear(); }
    else if (c === 'D') { room.crystals.push({ x: px + 1, y: py + 1, w: 6, h: 6, t: 0 }); clear(); }
    else if (c === '*') { room.words.push({ x: px + 1, y: py + 1, w: 6, h: 6, id: def.id + ':' + tx + ',' + ty, got: false }); clear(); }
    else if (c === 'E' || c === 'R') { room.enemies.push({ kind: c === 'E' ? 'walker' : 'pilgrim', x0: px + 1, y0: py + 1, x: px + 1, y: py + 1, w: 6, h: 7, dir: -1, alive: true, t: 0, vy: 0 }); clear(); }
    else if (c === 'F') { room.enemies.push({ kind: 'floater', x0: px + 1, y0: py + 1, x: px + 1, y: py + 1, w: 6, h: 6, dir: 1, alive: true, t: 0, vy: 0 }); clear(); }
    else if (c === 'N') { room.npcs.push({ x: px, y: py, n: room.npcs.length }); clear(); }
    else if (c === 'K') { room.seals.push({ x: px - 2, y: py - 2, w: 12, h: 12, lit: false }); room.open = false; clear(); }
    else if (c === 'T') { room.bells.push({ x: px - 1, y: py - 1, w: 10, h: 10, cd: 0 }); clear(); }
    else if (c === 'k') { room.keyo.push({ x: px, y: py, w: 8, h: 8, got: false }); clear(); }
    else if (c === 'j') { room.gain.push({ x: px - 2, y: py - 2, w: 12, h: 12, got: false }); clear(); }
    else if (c === 'Q') { room.plates.push({ x: px - 2, y: py + 5, w: 12, h: 3, t: 0 }); clear(); }
    else if (c === '1' || c === '2') { room.shadeOf[ty * room.w + tx] = room.shade.length; room.shade.push({ x: tx, y: ty, lit: c === '2', solid: c === '1' }); }
    else if (c === 'H' && room.lockOf[tx + ',' + ty] === undefined) {             // porta de chave = tiles H ligados
      const id = room.locks.length, q = [[tx, ty]]; room.locks.push({ open: false, x: tx, y: ty, x2: tx, y2: ty }); room.lockOf[tx + ',' + ty] = id;
      while (q.length) {
        const [x, y] = q.pop(), d = room.locks[id]; d.x = Math.min(d.x, x); d.y = Math.min(d.y, y); d.x2 = Math.max(d.x2, x); d.y2 = Math.max(d.y2, y);
        for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const k = (x + a) + ',' + (y + b); if (grid[y + b] && grid[y + b][x + a] === 'H' && room.lockOf[k] === undefined) { room.lockOf[k] = id; q.push([x + a, y + b]); } }
      }
    }
    else if (c === 'o') { room.lamps.push({ x: px + 4, y: py + 4, lit: false, torch: true }); clear(); }
    else if (c === 'L') { room.lamps.push({ x: px + 4, y: py + 4, lit: false }); clear(); }
  }
  // blocos A/B em pé (3 ou mais) são parede; deitados, são ponte. Sala resolvida: a ponte fica, a parede some
  room.tall = new Uint8Array(room.w * room.h);
  for (let tx = 0; tx < room.w; tx++) for (let ty = 0; ty < room.h;) { const c = grid[ty][tx]; let k = ty + 1; while (k < room.h && grid[k][tx] === c) k++; if ((c === 'A' || c === 'B') && k - ty >= 3) for (let y = ty; y < k; y++) room.tall[y * room.w + tx] = 1; ty = k; }
  return room;
}

// plataformas móveis: posição é função pura do tempo (o da sala, ou o próprio quando dependem de peso)
function moverPos(m, t) {
  const per = m.p, ph = ((t + (m.o || 0)) % per) / per, k = 0.5 - 0.5 * Math.cos(ph * 2 * Math.PI);
  return [Math.floor((m.x + (m.dx || 0) * k) * T + 0.5), Math.floor((m.y + (m.dy || 0) * k) * T + 0.5)];
}
const moverT = (room, m) => m.g === undefined ? room.t : m.t;
function setMovers(room) { for (const m of room.movers) [m.px, m.py] = moverPos(m, moverT(room, m)); }
function rotorPos(r, i, t) {
  const a = ((t * (r.d || 1) / r.p) + i / r.n) * 2 * Math.PI;
  return [Math.floor(r.x * T + 4 + Math.cos(a) * r.r * T + 0.5), Math.floor(r.y * T + 4 + Math.sin(a) * r.r * T + 0.5)];
}

// progresso guardado pelas lâmpadas e pela memória da sala
function saveProg(room) {
  return {
    s: room.seals.map(q => q.lit), g: room.prog, o: room.open, k: room.keyo.map(q => q.got), n: room.keys, d: room.locks.map(q => q.open), tog: room.tog,
    b: room.blocks.map(q => [q.x, q.y]), m: room.mirrors.map(q => q.r), to: room.torches.map(q => q.on), ga: room.gates.map(q => q.solid), bz: [room.boaz.m === 2 && !room.solved ? 2 : 0, room.boaz.x, room.boaz.y],
    bt: room.bt, mt: room.movers.map(q => q.t), sh: room.shade.map(q => q.solid), pi: room.enemies.filter(e => e.kind === 'pilgrim').map(e => [e.x, e.y, e.alive]), v: room.solved
  };
}
function loadProg(room, v) {
  room.seals.forEach((q, i) => q.lit = v.s[i]); room.prog = v.g; room.open = v.o; room.keyo.forEach((q, i) => q.got = v.k[i]); room.keys = v.n; room.locks.forEach((q, i) => q.open = v.d[i]); room.tog = v.tog;
  room.blocks.forEach((q, i) => { [q.x, q.y] = v.b[i]; q.vy = 0; }); room.mirrors.forEach((q, i) => q.r = v.m[i]); room.torches.forEach((q, i) => q.on = v.to[i]); room.gates.forEach((q, i) => q.solid = v.ga[i]);
  room.boaz.m = v.bz[0]; room.boaz.x = v.bz[1]; room.boaz.y = v.bz[2]; room.boaz.t = 0; room.bt = v.bt; room.movers.forEach((q, i) => q.t = v.mt[i]); room.shade.forEach((q, i) => q.solid = v.sh[i]);
  room.enemies.filter(e => e.kind === 'pilgrim').forEach((e, i) => { [e.x, e.y, e.alive] = v.pi[i]; e.t = e.alive ? 0 : -K.PILGRIM_BACK; });
  room.solved = v.v; if (room.solved) solve(room);
  setMovers(room);
}
// sala resolvida: tudo o que barrava o caminho fica aberto para sempre
// vento ligado a um grupo: sopra com peso (inv: sopra sem peso, e se cala quando a sala está resolvida)
function windOn(room, w) { return w.g === undefined || (room.solved ? !w.inv : room.grp[w.g] !== !!w.inv); }
function solve(room) { room.solved = true; room.open = true; room.locks.forEach(d => d.open = true); room.gates.forEach(q => q.solid = q.s); }

function resetRoomState(room) {
  room.prog = 0; room.tog = false; room.tp = false; room.tz = 0; room.keys = 0; room.t = 0; room.solved = false; room.bt = 0; room.hist = []; room.em = 0;
  room.bells.forEach(b => b.cd = 0); room.keyo.forEach(k => k.got = false); room.locks.forEach(d => d.open = false); room.plates.forEach(q => q.t = 0); room.seals.forEach(q => { q.in = false; q.lit = false; });
  room.movers.forEach(m => m.t = 0); setMovers(room); room.open = !room.seals.length && !room.def.boss;
  for (const k in room.crumbles) { room.crumbles[k].state = 0; room.crumbles[k].t = 0; }
  room.crystals.forEach(c => c.t = 0); room.springs.forEach(s => s.t = 0);
  room.enemies.forEach(e => { e.x = e.x0; e.y = e.y0; e.alive = true; e.dir = -1; e.t = 0; e.vy = 0; });
  room.blocks.forEach(b => { b.x = b.x0; b.y = b.y0; b.vy = 0; }); room.wplates.forEach(q => q.on = false); room.eyes.forEach(q => q.on = false); room.gates.forEach(q => q.solid = !q.inv);
  room.mirrors.forEach(q => q.r = q.r0); room.torches.forEach(q => q.on = q.on0); Object.assign(room.boaz, { m: 0, x: 0, y: 0, t: 0 });
  for (let i = 0; i < room.grp.length; i++) room.grp[i] = false;
  for (const q of room.shade) q.solid = isLit(room, q.x, q.y) === q.lit;
  castLight(room);
}

// ---------- chão e paredes ----------
function tileAt(room, tx, ty) {
  if (tx >= 0 && ty >= 0 && tx < room.w && ty < room.h) return room.grid[ty][tx];
  const s = tx < 0 ? 'L' : tx >= room.w ? 'R' : ty < 0 ? 'U' : 'D', k = tx < 0 || tx >= room.w ? ty : tx;   // fora do mapa só se passa diante de uma porta
  for (const d of room.doors) if (d.s === s && k >= d.a && k <= d.b) return '.';
  return s === 'D' && k >= 0 && k < room.w && room.grid[room.h - 1][k] === '.' ? '.' : '#';                  // poço sem fundo
}
function isSolidTile(room, tx, ty) {
  const c = tileAt(room, tx, ty);
  switch (c) {
    case '.': case 'b': return false;
    case '#': case 'p': return true;
    case 'g': return room.gates[room.gateOf[ty * room.w + tx]].solid;
    case 'G': return !room.open;
    case 'A': return room.solved ? !room.tall[ty * room.w + tx] : !room.tog;
    case 'B': return room.solved ? !room.tall[ty * room.w + tx] : room.tog;
    case 'Z': return room.tz <= 0 && !room.solved;
    case 'H': return !room.locks[room.lockOf[tx + ',' + ty]].open;
    case 'C': return room.crumbles[tx + ',' + ty].state !== 2;
    case '1': case '2': return room.shade[room.shadeOf[ty * room.w + tx]].solid;
  }
  return false;
}
function overlap(a, b) { return a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y; }
function solidTiles(room, x, y, w, h, grip) {
  const x0 = Math.floor(x / T), x1 = Math.floor((x + w - 1) / T), y0 = Math.floor(y / T), y1 = Math.floor((y + h - 1) / T);
  for (let ty = y0; ty <= y1; ty++) for (let tx = x0; tx <= x1; tx++) if (isSolidTile(room, tx, ty) && !(grip && tileAt(room, tx, ty) === 'p')) return true;
  return false;
}
function solidRect(room, x, y, w, h, skip) {
  if (solidTiles(room, x, y, w, h, false)) return true;
  for (const b of room.blocks) if (b !== skip && x < b.x + b.w && x + w > b.x && y < b.y + b.h && y + h > b.y) return true;
  return false;
}
// parede em que dá para se agarrar: tudo, menos o vidrado
function gripRect(room, x, y, w, h) {
  if (solidTiles(room, x, y, w, h, true)) return true;
  for (const b of room.blocks) if (x < b.x + b.w && x + w > b.x && y < b.y + b.h && y + h > b.y) return true;
  return false;
}
// plataforma de mão única logo abaixo dos pés?
function oneWayBelow(room, x, y, w, h, block) {
  const by = y + h;
  if (!block) for (const m of room.movers) if (by === m.py && x < m.px + m.w * T && x + w > m.px) return true;
  if (room.boaz.m === 2 && by === room.boaz.y - K.BOAZ_TOP && x < room.boaz.x + 8 && x + w > room.boaz.x - 8) return true;
  if (!block) for (const q of room.beams) if (q.h && by === q.y0 * T + 2 && x < (q.x1 + 1) * T && x + w > q.x0 * T) return true;
  if (by % T !== 0) return false;
  const ty = by / T, x0 = Math.floor(x / T), x1 = Math.floor((x + w - 1) / T);
  for (let tx = x0; tx <= x1; tx++) if (tileAt(room, tx, ty) === '=') return true;
  return false;
}

// ---------- Dag ----------
function makePlayer(room, door) {
  const p = {
    x: room.spawn.x, y: room.spawn.y, rx: 0, ry: 0, vx: 0, vy: 0, facing: 1,
    dashes: 1, maxDashes: 1, dashT: 0, dx: 0, dy: 0, refillLock: 0,
    coyote: 0, jumpBuf: 0, wjForce: 0, wjDir: 0, stamina: K.STAMINA,
    climbing: false, onGround: false, pj: false, pd: false, pu: false,
    dead: false, exited: false, door: -1, push: 0, w: K.PW, h: K.PH
  };
  if (room.def.dash === 0) p.dashes = p.maxDashes = 0;
  if (door !== undefined && room.doors[door]) {
    const d = room.doors[door]; p.x = d.p[0] * T + 1; p.y = (d.p[1] + 1) * T - K.PH;
    p.facing = d.s === 'L' ? 1 : d.s === 'R' ? -1 : (p.x + 3 >= (d.a + d.b + 1) * T / 2 ? 1 : -1);
  }
  return p;
}
function onGround(room, p, holdDown) {
  if (p.vy < 0) return false;
  if (solidRect(room, p.x, p.y + 1, p.w, p.h)) return true;
  if (!holdDown && oneWayBelow(room, p.x, p.y, p.w, p.h)) return true;
  return false;
}
function moveX(room, p, amt) {
  p.rx += amt; let m = Math.round(p.rx); p.rx -= m;
  const s = Math.sign(m);
  while (m !== 0) {
    if (!solidRect(room, p.x + s, p.y, p.w, p.h)) { p.x += s; m -= s; continue; }
    let fixed = false;                                     // correção de quina no impulso deitado: sobe até 3px
    if (p.dashT > 0 && p.dy === 0) for (let k = 1; k <= 3; k++) if (!solidRect(room, p.x + s, p.y - k, p.w, p.h)) { p.y -= k; p.x += s; m -= s; fixed = true; break; }
    if (fixed) continue;
    p.vx = 0; p.rx = 0; break;
  }
}
function moveY(room, p, amt, holdDown, ev) {
  p.ry += amt; let m = Math.round(p.ry); p.ry -= m;
  const s = Math.sign(m);
  while (m !== 0) {
    const blocked = solidRect(room, p.x, p.y + s, p.w, p.h) || (s > 0 && !holdDown && oneWayBelow(room, p.x, p.y, p.w, p.h));
    if (!blocked) { p.y += s; m -= s; continue; }
    if (s < 0) {                                           // correção de quina ao bater a cabeça
      let fixed = false;
      for (let k = 1; k <= 3 && !fixed; k++) for (const d of [-1, 1]) if (!solidRect(room, p.x + d * k, p.y - 1, p.w, p.h) && !solidRect(room, p.x + d * k, p.y, p.w, p.h)) { p.x += d * k; fixed = true; break; }
      if (fixed) continue;
      if (p.dashT > 0) p.dashT = 0;
    } else if (p.vy > 2.5 && p.dashT <= 0) ev.push('land');
    p.vy = 0; p.ry = 0; break;
  }
}

// ---------- tijolo solto ----------
function blockBeside(room, p, dir) {                         // tijolo encostado em Dag, no mesmo chão (assentado num buraco, fica)
  for (const b of room.blocks) if (Math.abs(b.y + b.h - p.y - p.h) <= 2 && (dir > 0 ? b.x === p.x + p.w : b.x + b.w === p.x)) return b;
  return null;
}
function boazRect(room) { return { x: room.boaz.x - 5, y: room.boaz.y - 18, w: 10, h: 18 }; }
function blockFree(room, b, dx, p) {
  const n = { x: b.x + dx, y: b.y, w: b.w, h: b.h };
  if (n.x < 2 * T || n.x + n.w > (room.w - 2) * T || solidRect(room, n.x, n.y, n.w, n.h, b) || overlap(n, p)) return false;
  if (room.boaz.m === 2 && (overlap(n, boazRect(room)) || (room.boaz.y === b.y && Math.abs(room.boaz.x - b.x - 8) < 13))) return false;
  for (const o of room.blocks) if (o !== b && o.y + o.h === b.y && o.x < b.x + b.w && o.x + o.w > b.x) return false;
  for (const e of room.enemies) if (e.alive && e.kind !== 'floater' && overlap(n, e)) return false;
  return true;
}
// empurrar e puxar: Dag e o tijolo andam juntos, pixel a pixel. Devolve se houve contato.
function pushBlock(room, p, dir, hold) {
  const pull = hold && dir === -p.facing, b = pull ? hold : blockBeside(room, p, dir);
  if (!b) return false;
  p.vx = dir * (pull ? K.PULL : K.PUSH); p.rx += p.vx; let m = Math.round(p.rx); p.rx -= m;
  p.push = pull ? -1 : 1;
  while (m !== 0) {
    if (pull) { if (solidRect(room, p.x + dir, p.y, p.w, p.h, b)) break; p.x += dir; if (!blockFree(room, b, dir, p)) { p.x -= dir; break; } b.x += dir; }
    else { if (!blockFree(room, b, dir, p)) { p.vx = 0; p.rx = 0; break; } b.x += dir; if (solidRect(room, p.x + dir, p.y, p.w, p.h)) break; p.x += dir; }
    m -= dir;
  }
  return true;
}
function stepBlocks(room, p, ev) {
  for (const b of room.blocks) {
    const held = () => solidRect(room, b.x, b.y + 1, b.w, b.h, b) || oneWayBelow(room, b.x, b.y, b.w, b.h, true) || overlap({ x: b.x, y: b.y + 1, w: b.w, h: b.h }, p);
    if (held()) { b.vy = 0; continue; }
    b.vy = Math.min(K.MAX_FALL, b.vy + K.GRAV); b.ry = (b.ry || 0) + b.vy; let m = Math.round(b.ry); b.ry -= m;
    for (; m > 0; m--) { b.y++; if (held()) { ev.push('thud'); b.vy = 0; b.ry = 0; break; } }
    if (b.y >= room.h * T) { b.y = room.h * T; if (!overlap({ x: b.x0, y: b.y0, w: b.w, h: b.h }, p)) { b.x = b.x0; b.y = b.y0; b.vy = 0; b.ry = 0; ev.push('blockback'); } }   // caiu para fora: volta ao lugar de origem
  }
}

// ---------- interagir: espelho, tocha, Boaz ----------
// alone: Boaz tem botão próprio (é assim no jogo). O robô usa um botão só para as duas coisas
function doUse(room, p, ev, alone) {
  const near = q => overlap({ x: p.x - K.REACH, y: p.y - K.REACH, w: p.w + 2 * K.REACH, h: p.h + 2 * K.REACH }, { x: q.x * T, y: q.y * T, w: T, h: T });
  for (const q of room.mirrors) if (!q.fix && near(q)) { q.r ^= 1; ev.push('mirror'); return; }
  for (const q of room.torches) if (near(q)) { q.on = !q.on; ev.push('torch'); return; }
  if (!alone) doBoaz(room, p, ev);
}
function doBoaz(room, p, ev) {
  if (!room.hasBoaz) return;
  const z = room.boaz;
  if (z.m > 0) { z.m = 0; ev.push('boaz:back'); return; }
  if (!p.onGround || p.dashT > 0 || p.climbing) return;
  if (!firm(room, p.x + 3, p.y + p.h)) { ev.push('boaz:no'); return; }
  z.m = 1; z.t = K.BOAZ_T; z.x = p.x + 3; z.y = p.y + p.h; ev.push('boaz:come');
}
const firm = (room, x, y) => y % T === 0 && '#p='.includes(tileAt(room, Math.floor(x / T), y / T));

// ---------- luz ----------
// o desenho dos raios só depende do que pode barrá-los: guarda por estado, porque o robô repete os mesmos milhares de vezes
function lightKey(room) {
  let k = (room.tog ? 1 : 0) + (room.solved ? 2 : 0) + (room.tz > 0 ? 4 : 0) + (room.open ? 8 : 0) + ';';
  for (const b of room.blocks) k += b.x + ',' + b.y + ';'; if (room.boaz.m === 2) k += 'z' + room.boaz.x + ',' + room.boaz.y;
  for (const q of room.mirrors) k += q.r; k += '/'; for (const q of room.gates) k += q.solid ? 1 : 0; k += '/'; for (const q of room.shade) k += q.solid ? 1 : 0; for (const q of room.locks) k += q.open ? 'o' : 'f'; for (const g of room.grp) k += g ? 1 : 0;
  for (const i in room.crumbles) k += room.crumbles[i].state === 2 ? 'c' : '_'; return k;
}
function castLight(room) {
  if (!room.emit.length) return;
  const key = lightKey(room), memo = room.rays || (room.rays = new Map()), old = memo.get(key);
  if (old) { room.beams = old.beams; room.eyes.forEach((q, i) => q.lit = old.lit[i]); return; }
  room.beams = []; for (const q of room.eyes) q.lit = false;
  const bz = room.boaz.m === 2 ? boazRect(room) : null;
  for (const e of room.emit) {
    if (e.g >= 0 && !room.grp[e.g] && !room.solved) continue;
    let x = e.x, y = e.y, d = e.d, n = 0, seg = null;
    const open = () => { seg = { x0: x, y0: y, x1: x, y1: y, h: DIRS[d][0] !== 0, d }; };
    const close = () => { if (seg.x0 !== seg.x1 || seg.y0 !== seg.y1) room.beams.push({ x0: Math.min(seg.x0, seg.x1), x1: Math.max(seg.x0, seg.x1), y0: Math.min(seg.y0, seg.y1), y1: Math.max(seg.y0, seg.y1), h: seg.h, d: seg.d }); };
    open();
    while (n++ < 400) {
      const [dx, dy] = DIRS[d]; x += dx; y += dy;
      if (x < 0 || y < 0 || x >= room.w || y >= room.h || isSolidTile(room, x, y)) break;
      const cx = x * T + 4, cy = y * T + 4, hit = q => cx >= q.x && cx < q.x + q.w && cy >= q.y && cy < q.y + q.h;
      if (room.blocks.some(hit) || (bz && hit(bz))) break;
      seg.x1 = x; seg.y1 = y;
      const eye = room.eyes.find(q => q.x === x && q.y === y); if (eye) { eye.lit = true; break; }
      const m = room.mirrors.find(q => q.x === x && q.y === y);
      if (m) { close(); d = (m.r ? { R: 'D', D: 'R', L: 'U', U: 'L' } : { R: 'U', U: 'R', L: 'D', D: 'L' })[d]; open(); }
    }
    close();
  }
  if (memo.size > 4000) memo.clear(); memo.set(key, { beams: room.beams, lit: room.eyes.map(q => q.lit) });
}
function litNow(room) {                                        // claro ou escuro em cada tijolo de sombra, guardado por conjunto de tochas acesas
  let k = 0; room.torches.forEach((q, i) => { if (q.on) k |= 1 << i; }); const m = room.litOf || (room.litOf = {});
  return m[k] || (m[k] = room.shade.map(q => isLit(room, q.x, q.y)));
}
function isLit(room, tx, ty) { for (const q of room.torches) if (q.on && (q.x - tx) * (q.x - tx) + (q.y - ty) * (q.y - ty) <= q.r * q.r) return true; return false; }

// ---------- um quadro de Dag ----------
// inp: {x, y, jump, dash, grab, use} e, no jogo, call (só no quadro do aperto)
function step(room, p, inp, ev) {
  ev = ev || [];
  if (p.dead || p.exited) return ev;
  room.t++;
  for (const m of room.movers) {
    if (m.g !== undefined && (room.grp[m.g] || room.solved)) m.t++;
    const ox = m.px, oy = m.py, [nx, ny] = moverPos(m, moverT(room, m)), feet = p.y + p.h;
    const riding = p.x < ox + m.w * T && p.x + p.w > ox && feet === oy && p.vy >= 0 && p.dashT <= 0 && !p.climbing;
    m.px = nx; m.py = ny;
    if (riding) {
      const sx = Math.sign(nx - ox); for (let k = Math.abs(nx - ox); k > 0; k--) if (!solidRect(room, p.x + sx, p.y, p.w, p.h)) p.x += sx;
      const sy = Math.sign(ny - oy); for (let k = Math.abs(ny - oy); k > 0; k--) if (!solidRect(room, p.x, p.y + sy, p.w, p.h)) p.y += sy;
    } else if (p.vy >= 0 && ny < oy && feet <= oy && feet > ny && p.x < nx + m.w * T && p.x + p.w > nx && !solidRect(room, p.x, ny - p.h, p.w, p.h)) p.y = ny - p.h;
  }
  const jumpPressed = inp.jump && !p.pj, dashPressed = inp.dash && !p.pd, usePressed = inp.use && !p.pu;
  p.pj = !!inp.jump; p.pd = !!inp.dash; p.pu = !!inp.use; p.push = 0;
  if (jumpPressed) p.jumpBuf = K.BUFFER; else if (p.jumpBuf > 0) p.jumpBuf--;
  const holdDown = inp.y > 0, grounded = onGround(room, p, holdDown);
  p.onGround = grounded;
  if (p.refillLock > 0) p.refillLock--;
  if (grounded) {
    p.coyote = K.COYOTE; p.stamina = K.STAMINA;
    if (p.dashT <= 0 && p.refillLock <= 0 && p.dashes < p.maxDashes) { p.dashes = p.maxDashes; ev.push('refill'); }
  } else if (p.coyote > 0) p.coyote--;
  if (usePressed) doUse(room, p, ev, inp.call !== undefined);
  if (inp.call) doBoaz(room, p, ev);

  const wallR1 = gripRect(room, p.x + 1, p.y, p.w, p.h), wallL1 = gripRect(room, p.x - 1, p.y, p.w, p.h);
  const wallR2 = gripRect(room, p.x + 2, p.y, p.w, p.h), wallL2 = gripRect(room, p.x - 2, p.y, p.w, p.h);
  const hold = room.blocks.length && inp.grab && grounded && p.dashT <= 0 ? blockBeside(room, p, p.facing) : null;

  // ----- impulso
  if (dashPressed && p.dashes > 0) {
    let dx = inp.x, dy = inp.y;
    if (!dx && !dy) dx = p.facing;
    if (dx && dy) { dx *= Math.SQRT1_2; dy *= Math.SQRT1_2; }
    p.dashes--; p.dashT = K.DASH_TIME; p.dx = dx; p.dy = dy;
    p.vx = dx * K.DASH_SPEED; p.vy = dy * K.DASH_SPEED;
    p.climbing = false; p.wjForce = 0; p.refillLock = 5;
    if (dx) p.facing = Math.sign(dx);
    ev.push('dash');
  }
  if (p.dashT > 0) {
    p.dashT--;
    p.vx = p.dx * K.DASH_SPEED; p.vy = p.dy * K.DASH_SPEED;
    if (p.jumpBuf > 0 && p.coyote > 0 && p.dy >= 0) {        // pulo durante o impulso no chão (super-pulo)
      p.dashT = 0; p.vy = K.JUMP_V; p.vx = (p.dx ? Math.sign(p.dx) : 0) * 2.6; p.jumpBuf = 0; p.coyote = 0; ev.push('jump');
    } else if (p.dashT === 0) {
      p.vx = p.dx * K.DASH_END;
      if (p.dy < 0) p.vy = K.DASH_UP_END * (p.dx ? 0.8 : 1); else if (p.dy === 0) p.vy = 0;
    }
  } else {
    // ----- escalar (segurar)
    let cdir = 0;
    if (inp.grab && p.stamina > 0 && p.vy >= -1.2) {
      if (wallR1 && (p.facing === 1 || !wallL1)) cdir = 1;
      else if (wallL1) cdir = -1;
    }
    if (cdir && !grounded || (cdir && inp.y < 0)) {
      p.climbing = true; p.facing = cdir; p.vx = 0; p.wjForce = 0;
      if (inp.y < 0) {
        if (!solidRect(room, p.x + cdir, p.y - 2, p.w, 3)) {  // chegou ao topo da parede: pulinho por cima
          p.vy = -2.4; p.climbing = false; p.wjForce = 7; p.wjDir = cdir; ev.push('hop');
        } else { p.vy = K.CLIMB_UP; p.stamina -= K.CLIMB_COST; }
      } else if (inp.y > 0) p.vy = K.CLIMB_DOWN;
      else { p.vy = 0; p.stamina -= K.HOLD_COST; }
      if (p.stamina <= 0) { p.climbing = false; ev.push('tired'); }
    } else p.climbing = false;

    if (!p.climbing) {
      let ix = inp.x;
      if (p.wjForce > 0) { ix = p.wjDir; p.wjForce--; }
      const target = ix * K.RUN_MAX;
      let acc = grounded ? (ix ? K.ACC_G : K.DEC_G) : (ix ? K.ACC_A : K.DEC_A);
      if (Math.abs(p.vx) > K.RUN_MAX && Math.sign(p.vx) === ix) acc = 0.06;
      if (p.vx < target) p.vx = Math.min(target, p.vx + acc); else if (p.vx > target) p.vx = Math.max(target, p.vx - acc);
      if (ix && !hold) p.facing = ix;
      let g = K.GRAV;
      if (!inp.jump && p.vy < 0) g *= K.SHORT_MULT; else if (inp.jump && Math.abs(p.vy) < K.APEX) g *= 0.5;
      let maxF = holdDown ? K.FAST_FALL : K.MAX_FALL;
      if (!grounded && p.vy > 0 && ((inp.x > 0 && wallR1) || (inp.x < 0 && wallL1))) maxF = K.WALL_SLIDE;
      p.vy += g; if (p.vy > maxF) p.vy = Math.max(maxF, p.vy - 0.4);
    }
  }

  // ----- pulos
  if (p.jumpBuf > 0 && p.dashT <= 0) {
    if (p.coyote > 0) {
      p.vy = K.JUMP_V; p.vx += inp.x * 0.3; p.jumpBuf = 0; p.coyote = 0; p.climbing = false; ev.push('jump');
    } else if (wallR2 || wallL2) {
      const away = wallR2 && (!wallL2 || p.facing === 1) ? -1 : 1;
      if (p.climbing && inp.x !== away && p.stamina > 0) {
        p.vy = K.JUMP_V; p.stamina -= K.CJ_COST; p.climbing = false; ev.push('jump');
      } else {
        p.vx = away * K.WJ_X; p.vy = K.WJ_Y; p.wjForce = K.WJ_FORCE; p.wjDir = away; p.facing = away; p.climbing = false; ev.push('walljump');
      }
      p.jumpBuf = 0;
    }
  }

  let push = 0;
  if (!p.climbing) {
    const cx = p.x + 3, cy = p.y + 6, dashing = p.dashT > 0;
    for (const w of room.winds) {
      if (!windOn(room, w) || (dashing && (w.up || Math.abs(w.fx) < K.GALE))) continue;            // só o vendaval segura até o impulso
      if (cx < w.x * T || cx >= (w.x + w.w) * T || cy < w.y * T || cy >= (w.y + w.h) * T) continue;
      if (w.up) { if (p.vy > K.UP_MAX) p.vy = Math.max(K.UP_MAX, p.vy - K.UP_ACC); }
      else if (!sheltered(room, p, w)) push += w.fx;
    }
    if (!dashing) for (const q of room.beams) if (!q.h && cx >= q.x0 * T - 2 && cx < q.x0 * T + 10 && cy >= q.y0 * T && cy < (q.y1 + 1) * T && p.vy > K.UP_MAX) p.vy = Math.max(K.UP_MAX, p.vy - K.UP_ACC);   // raio em pé
  }
  if (!(room.blocks.length && grounded && p.dashT <= 0 && !p.climbing && inp.x && p.vy >= 0 && pushBlock(room, p, inp.x, hold))) moveX(room, p, p.vx + push);
  moveY(room, p, p.vy, holdDown, ev);

  // ----- perigos e saídas
  hazards(room, p, ev);
  if (p.dead) return ev;
  let s = '';
  if (p.x > room.w * T - 2) s = 'R'; else if (p.x + p.w < 2) s = 'L'; else if (p.y + p.h < 2) s = 'U'; else if (p.y > room.h * T - 4) s = 'D';
  if (s) {
    const k = Math.floor((s === 'L' || s === 'R' ? p.y + p.h / 2 : p.x + 3) / T);
    room.doors.forEach((d, i) => { if (d.s === s && k >= d.a - 1 && k <= d.b + 1 && p.door < 0) { p.exited = true; p.door = i; } });
    if (!p.exited && s === 'D' && p.y > room.h * T + 4) { p.dead = true; ev.push('die'); }
  }
  return ev;
}
// abrigo: 6 blocos atrás de Boaz parado, ou de um tijolo da mesma altura, o vento deitado não empurra
function sheltered(room, p, w) {
  const z = room.boaz, s = Math.sign(w.fx), c = p.x + 3;
  if (z.m === 2 && Math.abs(p.y + p.h - z.y) <= 24 && (c - z.x) * s >= -4 && (c - z.x) * s < 6 * T) return true;
  return room.blocks.some(b => p.y + p.h > b.y + 2 && p.y < b.y + b.h && (c - b.x - 8) * s >= 4 && (c - b.x - 8) * s < 8 + 6 * T);
}

function hazards(room, p, ev) {
  const x0 = Math.floor(p.x / T), x1 = Math.floor((p.x + p.w - 1) / T);
  const y0 = Math.floor(p.y / T), y1 = Math.floor((p.y + p.h - 1) / T);
  for (let ty = y0; ty <= y1; ty++) for (let tx = x0; tx <= x1; tx++) {
    if (ty < 0 || ty >= room.h || tx < 0 || tx >= room.w) continue;
    const c = room.grid[ty][tx], px = tx * T, py = ty * T;
    let box = null, ok = false;
    if (c === '^') { box = { x: px, y: py + 5, w: 8, h: 3 }; ok = p.vy >= 0; }
    else if (c === 'v') { box = { x: px, y: py, w: 8, h: 3 }; ok = p.vy <= 0; }
    else if (c === '<') { box = { x: px + 5, y: py, w: 3, h: 8 }; ok = p.vx >= 0; }
    else if (c === '>') { box = { x: px, y: py, w: 3, h: 8 }; ok = p.vx <= 0; }
    if (box && MARGIN) box = { x: box.x - MARGIN, y: box.y - MARGIN, w: box.w + 2 * MARGIN, h: box.h + 2 * MARGIN };
    if (box && ok && overlap(p, box)) { p.dead = true; ev.push('die'); return; }
  }
}

// ---------- um quadro das peças ----------
function stepObjects(room, p, ev, withEnemies) {
  for (const s of room.springs) {
    if (s.t > 0) s.t--;
    if (p.vy >= 0 && overlap(p, s)) {
      p.vy = K.SPRING; p.dashT = 0; p.dashes = p.maxDashes; p.stamina = K.STAMINA; p.coyote = 0; p.climbing = false; p.wjForce = 0; p.ry = 0;
      s.t = 10; ev.push('spring');
    }
  }
  for (const c of room.crystals) {
    if (c.t > 0) { c.t--; continue; }
    if (p.dashes < p.maxDashes && overlap(p, c)) { p.dashes = p.maxDashes; p.stamina = K.STAMINA; c.t = K.CRYSTAL_RESPAWN; ev.push('crystal'); }
  }
  for (const q of room.gain) if (!q.got && overlap(p, q)) { q.got = true; p.maxDashes = 1; p.dashes = 1; ev.push('gain'); }
  for (const k in room.crumbles) {
    const cr = room.crumbles[k], box = { x: cr.tx * T, y: cr.ty * T, w: T, h: T };
    if (cr.state === 0) {
      if (overlap({ x: p.x, y: p.y + p.h, w: p.w, h: 1 }, box) || (p.climbing && overlap({ x: p.x - 1, y: p.y, w: p.w + 2, h: p.h }, box))) { cr.state = 1; cr.t = K.CRUMBLE_SHAKE; ev.push('crumble'); }
    } else if (cr.state === 1) { if (--cr.t <= 0) { cr.state = 2; cr.t = K.CRUMBLE_GONE; } }
    else if (--cr.t <= 0) { if (!overlap(p, box)) cr.state = 0; else cr.t = 1; }
  }
  if (!room.open) {
    let all = true;
    room.seals.forEach((q, i) => {
      const o = overlap(p, q);
      if (o && !q.lit && !q.in) {
        if (!room.order || room.order[room.prog] === i) { q.lit = true; room.prog++; ev.push('seal'); }
        else { room.seals.forEach(z => z.lit = false); room.prog = 0; ev.push('wrong'); }
      }
      q.in = o;
    });
    for (const q of room.seals) if (!q.lit) all = false;
    if (all && !room.def.boss) { room.open = true; ev.push('gate'); }
  }
  for (const k of room.keyo) if (!k.got && overlap(p, k)) { k.got = true; room.keys++; ev.push('key'); }
  if (room.keys > 0) for (const d of room.locks) if (!d.open && overlap({ x: p.x - 2, y: p.y - 2, w: p.w + 4, h: p.h + 4 }, { x: d.x * T, y: d.y * T, w: (d.x2 - d.x + 1) * T, h: (d.y2 - d.y + 1) * T })) { d.open = true; room.keys--; ev.push('door'); if (room.keys <= 0) break; }
  for (const b of room.bells) {
    if (b.cd > 0) { b.cd--; continue; }
    if (p.dashT > 0 && overlap(p, b)) { b.cd = 24; room.tp = !room.tp; p.dashes = p.maxDashes; p.stamina = K.STAMINA; ev.push('bell'); }
  }
  if (room.beat > 0 && !room.solved && !(room.beatg >= 0 && room.grp[room.beatg])) { if (++room.bt >= room.beat) { room.bt = 0; room.tp = true; } }
  if (room.tp && !bodyInTiles(room, p, room.tog ? 'A' : 'B')) { room.tp = false; room.tog = !room.tog; ev.push(room.beat ? 'beat' : 'swap'); }
  if (room.tz > 0) { room.tz--; if (room.tz === 0) { if (inTiles(room, p, 'Z')) room.tz = 1; else ev.push('shut'); } }
  for (const q of room.plates) { if (q.t > 0) q.t--; if (p.vy >= 0 && overlap(p, q)) { if (q.t === 0) ev.push('plate'); q.t = 6; room.tz = room.def.tz || 180; } }
  for (const r of room.rotors) for (let i = 0; i < r.n; i++) {
    const [bx, by] = rotorPos(r, i, room.t);
    if (!p.dead && overlap(p, { x: bx - 3 - MARGIN, y: by - 3 - MARGIN, w: 7 + 2 * MARGIN, h: 7 + 2 * MARGIN })) { p.dead = true; ev.push('die'); }
  }
  for (const w of room.words) if (!w.got && overlap(p, w)) { w.got = true; ev.push('word:' + w.id); }
  if (withEnemies) stepEnemies(room, p, ev);
  stepPieces(room, p, ev);
}

// tijolos, Boaz, pesos, luz, grades: o que muda o caminho
function stepPieces(room, p, ev) {
  if (room.blocks.length) stepBlocks(room, p, ev);
  const z = room.boaz;
  if (z.m === 1 && --z.t <= 0) { z.m = 2; ev.push('boaz:hold'); }
  if (z.m === 2 && !firm(room, z.x, z.y)) { z.m = 0; ev.push('boaz:back'); }
  if (room.echo) {                                           // o eco repete, com atraso, os pesos de Dag
    let mask = 0; room.wplates.forEach((q, i) => { if (p.vy >= 0 && overlap(p, q)) mask |= 1 << i; });
    const H = room.hist; if (!H.length || H[H.length - 1][1] !== mask) H.push([room.t, mask]);
    while (H.length > 1 && H[1][0] <= room.t - room.echo) H.shift();
    room.em = H[0][0] <= room.t - room.echo ? H[0][1] : 0;
  }
  if (room.wplates.length) {
    const bz = z.m === 2 ? boazRect(room) : null;
    room.wplates.forEach((q, i) => {
      const on = (p.vy >= 0 && !p.dead && overlap(p, q)) || room.blocks.some(b => overlap(b, q)) || !!(bz && overlap(bz, q)) || !!(room.em >> i & 1) || room.enemies.some(e => e.alive && e.kind !== 'floater' && overlap(e, q));
      if (on !== q.on) { q.on = on; ev.push(on ? 'press' : 'release'); }
    });
  }
  if (room.torches.length) for (let i = 0, L = litNow(room); i < room.shade.length; i++) {
    const q = room.shade[i], want = L[i] === q.lit;
    if (want !== q.solid && !(want && bodyIn(room, p, q.x * T, q.y * T, T, T))) q.solid = want;
  }
  castLight(room);
  for (const q of room.eyes) if (!!q.lit !== q.on) { q.on = !!q.lit; ev.push(q.on ? 'eye' : 'eyeoff'); }
  if (room.wplates.length || room.eyes.length) {
    for (let g = 0; g < room.grp.length; g++) {
      let n = 0, on = 0; for (const q of room.wplates) if (q.g === g) { n++; if (q.on) on++; } for (const q of room.eyes) if (q.g === g) { n++; if (q.on) on++; }
      room.grp[g] = n > 0 && on === n;
    }
    for (const q of room.gates) {
      const want = room.solved ? q.s : q.inv ? room.grp[q.g] : !room.grp[q.g];
      if (want === q.solid || (want && bodyIn(room, p, q.x * T, q.y * T, q.w * T, q.h * T))) continue;
      q.solid = want; ev.push(want ? 'gshut' : 'gopen');
    }
  }
}
function bodyIn(room, p, x, y, w, h) {                        // a grade já espera por Boaz enquanto ele vem
  const r = { x, y, w, h };
  return overlap(p, r) || room.blocks.some(b => overlap(b, r)) || (room.boaz.m > 0 && overlap(boazRect(room), r)) || room.enemies.some(e => e.alive && e.kind !== 'floater' && overlap(e, r));
}
function inTiles(room, r, ch) {
  for (let ty = Math.floor(r.y / T); ty <= Math.floor((r.y + r.h - 1) / T); ty++) for (let tx = Math.floor(r.x / T); tx <= Math.floor((r.x + r.w - 1) / T); tx++) if (tileAt(room, tx, ty) === ch) return true;
  return false;
}
function bodyInTiles(room, p, ch) { return inTiles(room, p, ch) || room.blocks.some(b => inTiles(room, b, ch)) || (room.boaz.m === 2 && inTiles(room, boazRect(room), ch)); }

function stepEnemies(room, p, ev) {
  const bz = room.boaz.m === 2 ? boazRect(room) : null;
  const wall = (x, y, w, h) => solidRect(room, x, y, w, h) || !!(bz && overlap({ x, y, w, h }, bz));
  for (const e of room.enemies) {
    if (!e.alive) {                                          // outro peregrino chega ao mesmo lugar, tempos depois
      if (e.kind === 'pilgrim' && ++e.t >= 0 && !(Math.abs(p.x - e.x0) < 24 && Math.abs(p.y - e.y0) < 24)) { e.x = e.x0; e.y = e.y0; e.vy = 0; e.t = 0; e.alive = true; ev.push('pilgrim'); }
      continue;
    }
    e.t++;
    if (e.kind === 'walker') {
      const nx = e.x + e.dir * 0.5, ahead = e.dir > 0 ? nx + e.w : nx - 1;
      const flr = isSolidTile(room, Math.floor(ahead / T), Math.floor((e.y + e.h + 2) / T));
      if (wall(ahead, e.y + 3, 1, 1) || !flr) e.dir *= -1; else e.x = nx;
    } else if (e.kind === 'pilgrim') {                       // anda para a luz da lanterna; para na beirada; cai se o chão some
      const feet = e.y + e.h;
      if (!solidRect(room, e.x, e.y + 1, e.w, e.h) && !oneWayBelow(room, e.x, e.y, e.w, e.h, true)) { e.vy = Math.min(K.MAX_FALL, e.vy + K.GRAV); for (let m = Math.floor(e.vy + (e.t % 2 ? 0.5 : 0)); m > 0; m--) { e.y++; if (solidRect(room, e.x, e.y + 1, e.w, e.h) || oneWayBelow(room, e.x, e.y, e.w, e.h, true)) { e.vy = 0; break; } } if (e.y > room.h * T) { e.alive = false; e.t = -K.PILGRIM_BACK; } }
      else {
        e.vy = 0; const dx = p.x - e.x;
        if (Math.abs(dx) > 1 && Math.abs(dx) < K.LIGHT && Math.abs(p.y + p.h - feet) < 40) {
          e.dir = Math.sign(dx); const nx = e.x + e.dir * K.PILGRIM, ahead = e.dir > 0 ? nx + e.w - 0.5 : nx, tx = Math.floor(ahead / T);
          const flr = isSolidTile(room, tx, Math.floor(feet / T)) || (feet % T === 0 && tileAt(room, tx, feet / T) === '=') || room.blocks.some(b => b.y === feet && ahead >= b.x && ahead < b.x + b.w);
          if (flr && !wall(Math.floor(nx), e.y, e.w + (nx % 1 ? 1 : 0), e.h)) e.x = nx;
        }
      }
    } else {                                                 // sussurro: persegue devagar
      const dx = (p.x + 3) - (e.x + 3), dy = (p.y + 4) - (e.y + 3), d = Math.sqrt(dx * dx + dy * dy) || 1, sp = d < 120 ? 0.42 : 0.15;
      e.x += dx / d * sp; e.y += dy / d * sp + Math.sin(e.t / 15) * 0.2;
    }
    if (overlap(p, e)) {
      if (p.dashT > 0) { e.alive = false; e.t = -K.PILGRIM_BACK; p.dashes = p.maxDashes; p.dashT = 0; p.vy = -2.6; p.stamina = K.STAMINA; ev.push('free:' + e.x + ',' + e.y); }
      else if (!p.dead) { p.dead = true; ev.push('die'); }
    }
  }
}

// ---------- estado inteiro, para o robô ----------
function snap(room, p) {
  const r = room;
  return {
    p: Object.assign({}, p), t: r.t, sv: r.solved, g: r.prog, o: r.open, n: r.keys, tog: r.tog, tp: r.tp, tz: r.tz, bt: r.bt, em: r.em, wi: r.wi || 0, wt: r.wt || 0,
    se: r.seals.map(q => [q.lit, q.in]), k: r.keyo.map(q => q.got), d: r.locks.map(q => q.open), bc: r.bells.map(b => b.cd), pq: r.plates.map(q => q.t), gn: r.gain.map(q => q.got),
    cr: Object.keys(r.crumbles).map(k => [r.crumbles[k].state, r.crumbles[k].t]), cy: r.crystals.map(c => c.t), sp: r.springs.map(s => s.t), w: r.words.map(w => w.got),
    en: r.enemies.map(e => [e.x, e.y, e.dir, e.alive, e.t, e.vy]), b: r.blocks.map(b => [b.x, b.y, b.vy, b.ry || 0]), wp: r.wplates.map(q => q.on), ey: r.eyes.map(q => q.on), ga: r.gates.map(q => q.solid),
    m: r.mirrors.map(q => q.r), to: r.torches.map(q => q.on), sh: r.shade.map(q => q.solid), mt: r.movers.map(q => q.t), z: [r.boaz.m, r.boaz.x, r.boaz.y, r.boaz.t], gr: r.grp.slice(), hi: r.echo ? r.hist.map(q => [q[0], q[1]]) : null
  };
}
function restore(room, s) {
  const r = room;
  r.t = s.t; r.solved = s.sv; r.prog = s.g; r.open = s.o; r.keys = s.n; r.tog = s.tog; r.tp = s.tp; r.tz = s.tz; r.bt = s.bt; r.em = s.em; r.wi = s.wi; r.wt = s.wt;
  r.seals.forEach((q, i) => { [q.lit, q.in] = s.se[i]; }); r.keyo.forEach((q, i) => q.got = s.k[i]); r.locks.forEach((q, i) => q.open = s.d[i]); r.bells.forEach((q, i) => q.cd = s.bc[i]); r.plates.forEach((q, i) => q.t = s.pq[i]); r.gain.forEach((q, i) => q.got = s.gn[i]);
  Object.keys(r.crumbles).forEach((k, i) => { [r.crumbles[k].state, r.crumbles[k].t] = s.cr[i]; }); r.crystals.forEach((q, i) => q.t = s.cy[i]); r.springs.forEach((q, i) => q.t = s.sp[i]); r.words.forEach((q, i) => q.got = s.w[i]);
  r.enemies.forEach((e, i) => { [e.x, e.y, e.dir, e.alive, e.t, e.vy] = s.en[i]; }); r.blocks.forEach((b, i) => { [b.x, b.y, b.vy, b.ry] = s.b[i]; }); r.wplates.forEach((q, i) => q.on = s.wp[i]); r.eyes.forEach((q, i) => q.on = s.ey[i]); r.gates.forEach((q, i) => q.solid = s.ga[i]);
  r.mirrors.forEach((q, i) => q.r = s.m[i]); r.torches.forEach((q, i) => q.on = s.to[i]); r.shade.forEach((q, i) => q.solid = s.sh[i]); r.movers.forEach((q, i) => q.t = s.mt[i]);
  [r.boaz.m, r.boaz.x, r.boaz.y, r.boaz.t] = s.z; s.gr.forEach((q, i) => r.grp[i] = q); if (r.echo) r.hist = s.hi.map(q => [q[0], q[1]]);
  setMovers(r); castLight(r);
  return Object.assign({}, s.p);
}

// retrato do quadro em números inteiros, para comparar com scripts/phys.gd
function sig(r, p) {
  const R = v => Math.floor(v * 100 + 0.5), n = b => b ? 1 : 0, a = [p.x, p.y, R(p.vx), R(p.vy), p.dashes, n(r.tog), r.boaz.m, r.boaz.x, r.boaz.y, r.em, r.beams.length];
  for (const b of r.blocks) a.push(b.x, b.y); for (const q of r.gates) a.push(n(q.solid)); for (const q of r.grp) a.push(n(q)); for (const q of r.shade) a.push(n(q.solid));
  for (const e of r.enemies) if (e.kind !== 'floater') a.push(Math.trunc(e.x * 4), Math.trunc(e.y * 2), n(e.alive)); for (const m of r.movers) a.push(m.px, m.py);
  return a;
}

module.exports = { sig, T, K, setMargin(m) { MARGIN = m; }, makeRoom, resetRoomState, makePlayer, step, stepObjects, saveProg, loadProg, solve, snap, restore, setMovers, moverPos, rotorPos, castLight, isLit, tileAt, isSolidTile, solidRect, gripRect, overlap };
