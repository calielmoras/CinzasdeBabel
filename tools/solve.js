// BABEL — solver de QA: prova que cada sala é atravessável usando exatamente physics.js.
// Uso: node tools/solve.js [idSala ...] [--nodes=N]
const path = require('path');
const fs = require('fs');
const Phys = require(path.join(__dirname, './phys.js'));
const { FLOORS } = require(path.join(__dirname, './levels.js'));
const { T } = Phys;

const args = process.argv.slice(2);
const only = args.filter(a => !a.startsWith('--'));
const NODE_LIMIT = +((args.find(a => a.startsWith('--nodes=')) || '').split('=')[1] || 300000);
const D = 4;
const W_G = +((args.find(a => a.startsWith('--wg=')) || '').split('=')[1] || 0.3); // peso do custo (frames) no best-first // frames por macro-ação

// ---------- clonagem de estado ----------
let ENEM = false; // simular inimigos?
function snap(room, p) {
  return {
    p: Object.assign({}, p), t: room.t, pg: Phys.saveProg(room), tp: room.tp, tz: room.tz, bc: room.bells.map(b => b.cd), pq: room.plates.map(q => q.t), si: room.seals.map(q => q.in), wi: room.wi || 0,
    cr: Object.keys(room.crumbles).map(k => [room.crumbles[k].state, room.crumbles[k].t]),
    cy: room.crystals.map(c => c.t), sp: room.springs.map(s => s.t), w: room.words.map(w => w.got), se: room.seals.map(q => q.lit),
    en: room.enemies.map(e => [e.x, e.y, e.dir, e.alive, e.t])
  };
}
function restore(room, s) {
  const p = Object.assign({}, s.p);
  room.t = s.t; Phys.loadProg(room, s.pg); room.tp = s.tp; room.tz = s.tz; room.bells.forEach((b, i) => b.cd = s.bc[i]); room.plates.forEach((q, i) => q.t = s.pq[i]); room.seals.forEach((q, i) => q.in = s.si[i]); room.wi = s.wi; Phys.setMovers(room);
  Object.keys(room.crumbles).forEach((k, i) => { room.crumbles[k].state = s.cr[i][0]; room.crumbles[k].t = s.cr[i][1]; });
  room.crystals.forEach((c, i) => c.t = s.cy[i]);
  room.springs.forEach((sp, i) => sp.t = s.sp[i]);
  room.words.forEach((w, i) => w.got = s.w[i]);
  room.enemies.forEach((e, i) => { [e.x, e.y, e.dir, e.alive, e.t] = s.en[i]; });
  return p;
}
let WAY = null; // pontos de passagem (def.way) que guiam a busca nos quebra-cabeças
let NOWORD = args.includes('--noword');
let room_rot = false;
let PERIOD = 0; // período das plataformas móveis (0 = sala sem tempo)
let COARSE = 0; // 0 = fino, 1 = grosso (menos estados, busca mais rápida)
function key(s) {
  const p = s.p, c = COARSE;
  return [c ? p.x >> 1 : p.x, c ? p.y >> 1 : p.y, Math.round(p.vx * (c ? 1 : 2)), Math.round(p.vy * (c ? 1 : 2)), p.dashes, c ? (p.dashT + 3) >> 2 : p.dashT,
    c ? (p.wjForce + 2) >> 2 : p.wjForce, p.wjForce ? p.wjDir : 0,
    Math.min(4, Math.ceil(p.stamina / 28)), p.pj ? 1 : 0, p.pd ? 1 : 0, p.jumpBuf > 0 ? 1 : 0, c ? (p.coyote > 0 ? 1 : 0) : p.coyote, p.climbing ? 1 : 0,
    p.refillLock > 0 ? 1 : 0,
    s.cr.map(q => q[0] + (q[0] ? ':' + (q[1] >> (c ? 5 : 3)) : '')).join(''), s.cy.map(t => t > 0 ? (t >> 4) + 1 : 0).join(''),
    s.w.map(g => g ? 1 : 0).join(''), s.se.map(g => g ? 1 : 0).join(''), (s.wi || 0) + '|' + (s.pg.tog ? 1 : 0) + (s.tp ? 1 : 0) + s.pg.k.map(g => g ? 1 : 0).join('') + s.pg.d.map(g => g ? 1 : 0).join('') + '|' + (s.tz >> 4), PERIOD ? (s.t % PERIOD) >> (c ? (room_rot ? 5 : 4) : 3) : 0,
    ENEM ? s.en.map(e => e[3] ? (e[0] >> 4) + '/' + (e[1] >> 4) + '/' + e[2] : 'x').join(';') : ''].join(',');
}

// ---------- heurística: distância (BFS numa grade de 2px, só evitando '#') até o alvo ----------
const G = 2; let GW = 0, GH = 0;
const setSize = room => { GW = room.w * T / G; GH = room.h * T / G; };
function distMap(room, targets) {
  const dist = new Float32Array(GW * GH).fill(1e9), q = [];
  const free = (x, y) => room.grid[Math.floor(y * G / T)][Math.floor(x * G / T)] !== '#' && !'^v<>'.includes(room.grid[Math.floor(y * G / T)][Math.floor(x * G / T)]);
  for (const [tx, ty] of targets) for (let y = ty * T / G; y < (ty + 1) * T / G; y++) for (let x = tx * T / G; x < (tx + 1) * T / G; x++) { dist[y * GW + x] = 0; q.push(y * GW + x); }
  for (let i = 0; i < q.length; i++) {
    const c = q[i], x = c % GW, y = (c - x) / GW, d = dist[c];
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const nx = x + dx, ny = y + dy;
      if (nx < 0 || ny < 0 || nx >= GW || ny >= GH || !free(nx, ny)) continue;
      if (dist[ny * GW + nx] <= d + G) continue;
      dist[ny * GW + nx] = d + G; q.push(ny * GW + nx);
    }
  }
  return dist;
}
function exitTargets(room) {
  const t = [];
  if (room.exit === 'right') for (let y = 0; y < room.h; y++) if (room.grid[y][room.w - 1] !== '#') t.push([room.w - 1, y]);
  if (room.exit === 'up') for (let x = 0; x < room.w; x++) if (room.grid[0][x] !== '#') t.push([x, 0]);
  return t;
}
function hval(dist, p) {
  const gx = Math.max(0, Math.min(GW - 1, Math.floor((p.x + 3) / G))), gy = Math.max(0, Math.min(GH - 1, Math.floor((p.y + 6) / G)));
  return dist[gy * GW + gx];
}

// ---------- macro-ações ----------
function I(x, y, jump, dash, grab) { return { x, y, jump: !!jump, dash: !!dash, grab: !!grab }; }
const BASIC = [], GRAB = [], DASH = [];
for (const x of [-1, 0, 1]) for (const j of [0, 1]) {
  BASIC.push(Array(D).fill(I(x, 0, j, 0, 0)));
  BASIC.push(Array(D).fill(I(x, 1, j, 0, 0)));
  for (const y of [-1, 0, 1]) GRAB.push(Array(D).fill(I(x, y, j, 0, 1)));
}
// pulo curto: aperta 1 frame e solta
for (const x of [-1, 0, 1]) BASIC.push([I(x, 0, 1, 0, 0), ...Array(D - 1).fill(I(x, 0, 0, 0, 0))]);
for (const dx of [-1, 0, 1]) for (const dy of [-1, 0, 1]) {
  if (!dx && !dy) continue;
  DASH.push([I(dx, dy, 0, 1, 0), ...Array(D - 1).fill(I(dx, dy, 0, 1, 0))]);
  // super-pulo: dash e pulo logo depois
  DASH.push([I(dx, dy, 0, 1, 0), I(dx, dy, 0, 1, 0), I(dx, 0, 1, 1, 0), I(dx, 0, 1, 1, 0)]);
  // dash + grab (para agarrar a parede ao fim)
  DASH.push([I(dx, dy, 0, 1, 1), ...Array(D - 1).fill(I(dx, dy, 0, 1, 1))]);
}
// esperar 16 frames (parado ou agarrado) — necessário para aguardar cristais renascerem
const WAIT = [Array(16).fill(I(0, 0, 0, 0, 0))];
for (const x of [-1, 1]) WAIT.push(Array(16).fill(I(x, 0, 0, 0, 1)));
// variantes curtas (1 frame) para ajuste fino
const FINE = [];
for (const x of [-1, 0, 1]) for (const j of [0, 1]) FINE.push([I(x, 0, j, 0, 0)]);

function actionsFor(room, p) {
  let acts = BASIC.concat(FINE);
  const nearWall = Phys.solidRect(room, p.x + 1, p.y, p.w, p.h) || Phys.solidRect(room, p.x - 1, p.y, p.w, p.h);
  if (nearWall || p.climbing) acts = acts.concat(GRAB);
  if (p.dashes > 0) acts = acts.concat(DASH);
  if ((PERIOD || room.crystals.some(c => c.t > 0) || (ENEM && room.enemies.length)) && (p.onGround || p.climbing)) acts = acts.concat(WAIT);
  return acts;
}

// etapa concluída? cada passo aponta para um objeto (chave, placa, sino, selo, palavra) ou só um lugar
function advance(room, p, ev) {
  while (WAY && (room.wi || 0) < WAY.length) {
    const g = WAY[room.wi || 0], [x, y] = g, at = o => Math.abs(o.x + o.w / 2 - x * T - 4) < 5 && Math.abs(o.y + o.h / 2 - y * T - 4) < 5;
    let o, ok = false;
    if ((o = room.words.find(at))) ok = o.got; else if ((o = room.keyo.find(at))) ok = o.got;
    else if ((o = room.plates.find(at))) ok = o.t === 6; else if ((o = room.bells.find(at))) ok = ev.includes('swap') && o.cd > 0;
    else if ((o = room.seals.find(at))) ok = o.lit;
    else ok = Math.abs(p.x + 3 - x * T - 4) < 9 && Math.abs(p.y + 6 - y * T - 4) < 10;
    if (!ok) break; room.wi = (room.wi || 0) + 1; ev = [];
  }
}
function sim(room, s, acts, onWord) {
  const p = restore(room, s);
  let word = false;
  const ev = [];
  for (let i = 0; i < acts.length; i++) {
    ev.length = 0;
    Phys.step(room, p, acts[i], ev);
    Phys.stepObjects(room, p, ev, ENEM);
    advance(room, p, ev);
    if (ev.some(e => e.startsWith('word:'))) word = true;
    if (p.dead) return { dead: true };
    if (p.exited) return { s: snap(room, p), exited: true, used: i + 1, word };
    if (onWord && word) return { s: snap(room, p), used: i + 1, word };
  }
  return { s: snap(room, p), used: acts.length, word };
}

// ---------- heap ----------
class Heap {
  constructor() { this.a = []; }
  push(v, k) { const a = this.a; a.push([k, v]); let i = a.length - 1; while (i > 0) { const j = (i - 1) >> 1; if (a[j][0] <= a[i][0]) break; [a[i], a[j]] = [a[j], a[i]]; i = j; } }
  pop() { const a = this.a, top = a[0], last = a.pop(); if (a.length) { a[0] = last; let i = 0; for (;;) { let l = 2 * i + 1, r = l + 1, m = i; if (l < a.length && a[l][0] < a[m][0]) m = l; if (r < a.length && a[r][0] < a[m][0]) m = r; if (m === i) break; [a[i], a[m]] = [a[m], a[i]]; i = m; } } return top[1]; }
  get size() { return this.a.length; }
}

// busca best-first. hfn(snap) -> estimativa; needWord: só aceita saída com palavra coletada
function search(room, start, hfn, needWord, limit) {
  const seen = new Set(), level = s => (s.wi || 0) * 100 + s.w.filter(Boolean).length * 10 + s.pg.s.filter(Boolean).length;
  const root = { s: start, parent: null, acts: null, g: 0 };
  // pilha de frentes: ao concluir uma etapa abre-se uma frente nova; se ela emperra, volta à anterior
  const fresh = (n, lv) => { const h = new Heap(); h.push(n, hfn(n.s)); return { h, lv, n: 0 }; };
  let st = [fresh(root, level(start))], nodes = 0, best = root, bestH = hfn(start), bl = level(start);
  const CAP = WAY && WAY.length ? 9000 : 1e9;
  seen.add(key(start));
  while (st.length && nodes < limit) {
    const F = st[st.length - 1];
    if (!F.h.size || F.n > CAP) { if (st.length === 1 && F.h.size) F.n = 0; else { F.n = 0; st.pop(); if (F.h.size) st.unshift(F); continue; } }
    const n = F.h.pop(); nodes++; F.n++;
    const p = restore(room, n.s);
    for (const acts of actionsFor(room, p)) {
      const r = sim(room, n.s, acts, false);
      if (r.dead) continue;
      const child = { s: r.s, parent: n, acts: acts.slice(0, r.used), g: n.g + r.used };
      if (r.exited) { if (!needWord || r.s.w.every(Boolean)) return { ok: true, node: child, nodes }; continue; }
      const k = key(r.s);
      if (seen.has(k)) continue;
      seen.add(k);
      const h = hfn(r.s), lv = level(r.s);
      if (h < bestH) { bestH = h; best = child; }
      if (WAY && WAY.length && lv > F.lv) { st.push(fresh(child, lv)); break; }
      F.h.push(child, h + child.g * W_G);
    }
  }
  return { ok: false, node: best, nodes, bestH };
}
function pathOf(node) { const out = []; while (node && node.acts) { out.unshift(node.acts); node = node.parent; } return [].concat(...out); }

// verificação: reexecuta inputs numa sala nova
function replay(def, inputs, enemies = true, from = null) {
  const room = Phys.makeRoom(def), p = Phys.makePlayer(room);
  Phys.resetRoomState(room);
  if (from) { p.x = from.x; p.y = from.y; Phys.loadProg(room, from.pg); }
  let word = false;
  for (let i = 0; i < inputs.length; i++) {
    const ev = [];
    Phys.step(room, p, inputs[i], ev); if (!p.dead) Phys.stepObjects(room, p, ev, enemies);
    if (ev.some(e => e.startsWith('word:'))) word = true;
    if (p.dead) return { dead: true, frame: i };
    if (p.exited) return { exited: true, frames: i + 1, word };
  }
  return { exited: false, word, p };
}

function printMap(room, p) {
  const ptx = Math.floor((p.x + 3) / T), pty = Math.floor((p.y + 6) / T);
  room.grid.forEach((row, y) => console.log('   ' + row.map((c, x) => (x === ptx && y === pty ? '@' : c)).join('') + ' ' + y));
}

function setup(def, room) {
  // etapas: def.way ('W' = palavra); sem ela, chaves e depois placas
  const wd = room.words[0], wt = wd && [Math.floor((wd.x + 3) / T), Math.floor((wd.y + 3) / T)], tl = o => [Math.floor((o.x + o.w / 2) / T), Math.floor((o.y + o.h / 2) / T)];
  const puzzle = room.keyo.length || room.plates.length || room.bells.length || def.order;
  WAY = def.way ? def.way.slice() : puzzle ? room.keyo.map(tl).concat(room.plates.map(tl)) : null;
  if (WAY && !WAY.includes('W') && wt) WAY.unshift('W');
  if (WAY) WAY = WAY.map(g => g === 'W' ? wt : g).filter(g => g && !(NOWORD && g === wt));
  room.wi = 0; room_rot = room.rotors.length > 0;
}
function solveRoom(def, from) {
  const room = Phys.makeRoom(def); setSize(room); Phys.resetRoomState(room);
  const gcd = (a, b) => b ? gcd(b, a % b) : a;
  PERIOD = room.movers.concat(room.rotors).reduce((a, m) => a ? a * m.p / gcd(a, m.p) : m.p, 0);
  if (PERIOD > 1500) PERIOD = Math.max(...room.movers.concat(room.rotors).map(m => m.p));
  setup(def, room);
  const p0 = Phys.makePlayer(room);
  if (from) { p0.x = from.x; p0.y = from.y; Phys.loadProg(room, from.pg); room.wi = from.wi || 0; room.words.forEach((w, i) => { if (from.w[i]) w.got = true; }); }
  const start = snap(room, p0);
  const dEx = distMap(room, exitTargets(room));
  const tile = o => [Math.floor(o.x / T), Math.floor(o.y / T)];
  const sm = room.seals.map(q => distMap(room, [[Math.floor((q.x + 6) / T), Math.floor((q.y + 6) / T)]])), wm = room.words.map(w => distMap(room, [tile(w)]));
  const ym = WAY ? WAY.map(w => distMap(room, [w])) : [];
  const H = needWord => s => {
    if (WAY && s.wi < WAY.length) return hval(ym[s.wi], s.p) + (room.bells.some(b => Math.abs(b.x + 5 - WAY[s.wi][0] * T - 4) < 5 && Math.abs(b.y + 5 - WAY[s.wi][1] * T - 4) < 5) && !s.p.dashes && s.p.dashT <= 0 ? 70 : 0) + (WAY.length - s.wi + 1) * 600;
    let best = 1e9, n = 0;
    s.se.forEach((g, i) => { if (!g) { n++; best = Math.min(best, hval(sm[i], s.p)); } });
    if (needWord) s.w.forEach((g, i) => { if (!g) { n++; best = Math.min(best, hval(wm[i], s.p)); } });
    return n ? best + n * 600 : hval(dEx, s.p);
  };
  const res = { id: def.id, solved: false, frames: 0, word: room.words.length ? false : null, inputs: null };
  const t0 = Date.now(); let last = null;
  const en = room.enemies.length ? [false, true] : [false];
  outer: for (const needWord of NOWORD ? [false] : room.words.length ? [true, false] : [false]) for (const margin of [1, 0]) for (const e of en) for (const coarse of [1, 0]) {
    if (needWord && !coarse && margin) continue;
    COARSE = coarse; ENEM = e; Phys.setMargin(margin);
    const r = search(room, start, H(needWord), needWord, NODE_LIMIT);
    if (r.ok) {
      Phys.setMargin(0);
      const inputs = pathOf(r.node), v = replay(def, inputs, true, from);
      if (v.exited) { Object.assign(res, { solved: true, frames: v.frames, inputs, word: res.word === null ? null : v.word, mode: 'm' + margin + (e ? '+inimigos' : '') + (coarse ? ' grosso' : ' fino') }); break outer; }
      res.replayFail = v; if (!e && en.length > 1) break;
    } else { last = r; if (args.includes('--fast')) { if (coarse) break outer; } }
  }
  Phys.setMargin(0);
  if (!res.solved && last) { res.best = last.node.s.p; res.bestH = last.bestH; res.nodes = last.nodes; res.got = [last.node.s.w, last.node.s.se]; }
  res.ms = Date.now() - t0;
  return res;
}

// roda uma solução anotando, a cada quadro, o estado do quebra-cabeça (usado por place_lamps.js)
function trace(def, inputs) {
  const room = Phys.makeRoom(def), p = Phys.makePlayer(room), out = []; Phys.resetRoomState(room); setup(def, room);
  for (const i of inputs) { const ev = []; Phys.step(room, p, i, ev); if (!p.dead) Phys.stepObjects(room, p, ev, true); advance(room, p, ev); out.push({ x: p.x, y: p.y, g: p.onGround && !p.climbing, ev, wi: room.wi, w: room.words.map(w => w.got), pg: Phys.saveProg(room), tz: room.tz }); }
  return { room, out };
}
if (require.main !== module) { module.exports = { solveRoom, trace }; return; }
if (args.includes('--verify')) {
  // reexecuta tools/solutions.json contra os mapas atuais (teste de regressão rápido)
  const sol = JSON.parse(fs.readFileSync(path.join(__dirname, 'solutions.json')));
  let fail = 0;
  for (const f of FLOORS) for (const def of f.rooms) {
    if (def.exit === 'none' || def.boss) continue;
    const inp = (sol[def.id] || []).map(a => ({ x: a[0], y: a[1], jump: !!a[2], dash: !!a[3], grab: !!a[4] }));
    const v = replay(def, inp);
    if (!v.exited) fail++;
    console.log(`${def.id.padEnd(5)} ${v.exited ? 'OK' : 'FALHOU'} frames=${v.frames || '-'} palavra=${v.word ? 'sim' : 'não'}`);
  }
  process.exit(fail ? 1 : 0);
}
const results = [];
const solutions = fs.existsSync(path.join(__dirname, 'solutions.json')) ? JSON.parse(fs.readFileSync(path.join(__dirname, 'solutions.json'))) : {};
for (const f of FLOORS) for (const def of f.rooms) {
  if (def.exit === 'none' || def.boss) continue;
  if (only.length && !only.includes(def.id)) continue;
  const r = solveRoom(def);
  results.push(r);
  const wd = r.word === null ? '-' : r.word ? 'sim' : 'não';
  console.log(`${def.id.padEnd(5)} resolvida=${r.solved ? 'sim' : 'NÃO'} frames=${r.frames} palavra=${wd}${r.mode ? ' [' + r.mode + ']' : ''} (${r.ms}ms)`);
  if (r.solved) {
    solutions[def.id] = r.inputs.map(i => [i.x, i.y, i.jump ? 1 : 0, i.dash ? 1 : 0, i.grab ? 1 : 0]);
  } else {
    delete solutions[def.id];
    const room = Phys.makeRoom(def);
    if (r.best) {
      console.log(`   mais perto: x=${r.best.x} y=${r.best.y} (tile ${Math.floor(r.best.x / T)},${Math.floor(r.best.y / T)}) h=${r.bestH} nós=${r.nodes}`);
      console.log('    coletado', JSON.stringify(r.got)); if (!args.includes('--nomap')) printMap(room, r.best);
    } else console.log('   ', r.replayFail);
  }
}
const OUT = (args.find(a => a.startsWith('--out=')) || '').split('=')[1];
if (OUT) { for (const k of only) if (solutions[k]) fs.writeFileSync(path.join(OUT, k + '.json'), JSON.stringify(solutions[k])); }
else fs.writeFileSync(path.join(__dirname, 'solutions.json'), '{\n' + Object.keys(solutions).map(k => `  ${JSON.stringify(k)}: ${JSON.stringify(solutions[k])}`).join(',\n') + '\n}\n');
process.exitCode = results.some(r => !r.solved) ? 1 : 0;
