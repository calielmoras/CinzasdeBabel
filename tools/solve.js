// BABEL — o robô. Prova, com a própria física do jogo, que cada sala tem ida (entrada -> saída), volta (saída -> entrada, já resolvida)
// (depois de voltar) a travessia de novo, com a sala já resolvida, e a retomada (entrou pela saída e saiu por ela). Uso: node tools/solve.js [ids] [--dir=ida,volta,re] [--nodes=N] [--out=pasta] [--verify]
// Passos de def.way: [x,y] lugar ou objeto ([x,y,'ar']: sem precisar de chão; [x,y,'chão']: só parado em cima de algo, como um raio; [x,y,'imp']: no ar, ainda com o impulso) · 'W' palavra · 'B' chamar ou soltar Boaz · 'M' girar espelho · 'A' acender ou apagar · ['b',i,x,y?] tijolo i na coluna x · ['p',i,x,y?] peregrino i na coluna x · ['f',i] peregrino i solto · ['m',i] em cima da balsa i · ['w',n] esperar n quadros · ['on',g] / ['off',g] grupo · ['tog',0|1] compasso com os blocos A ou B sólidos
const path = require('path'), fs = require('fs'), Phys = require('./phys.js'), { T } = Phys;
const args = process.argv.slice(2), opt = (k, d) => { const a = args.find(q => q.startsWith('--' + k + '=')); return a ? a.slice(k.length + 3) : d; };
const NODES = +opt('nodes', 60000), WG = +opt('wg', 0.3), D = 4;

// ---------- entradas ----------
const I = (x, y, jump, dash, grab, use) => ({ x, y, jump: !!jump, dash: !!dash, grab: !!grab, use: !!use }), rep = (n, i) => Array(n).fill(i), IDLE = I(0, 0);
const BASIC = [], GRAB = [], DASH = [], WAIT = [rep(16, IDLE)], RUN = [], FINE = [], PULL = [];
for (const x of [-1, 0, 1]) for (const j of [0, 1]) { BASIC.push(rep(D, I(x, 0, j)), rep(D, I(x, 1, j))); for (const y of [-1, 0, 1]) GRAB.push(rep(D, I(x, y, j, 0, 1))); FINE.push([I(x, 0, j)]); }
for (const x of [-1, 0, 1]) BASIC.push([I(x, 0, 1), ...rep(D - 1, I(x, 0))]);                                            // pulo curto
for (const dx of [-1, 0, 1]) for (const dy of [-1, 0, 1]) if (dx || dy) DASH.push(rep(D, I(dx, dy, 0, 1)), [I(dx, dy, 0, 1), I(dx, dy, 0, 1), I(dx, 0, 1, 1), I(dx, 0, 1, 1)], rep(D, I(dx, dy, 0, 1, 1)));
for (const x of [-1, 1]) { WAIT.push(rep(16, I(x, 0, 0, 0, 1))); RUN.push(rep(16, I(x, 0))); PULL.push(rep(8, I(x, 0, 0, 0, 1)), rep(2, I(x, 0, 0, 0, 1))); }
for (const a of WAIT) a.cost = 3;                                                                                         // esperar custa pouco na busca
const USE = [[I(0, 0, 0, 0, 0, 1), IDLE]], USEJ = [-1, 0, 1].map(x => [I(x, 0, 1, 0, 0, 1), I(x, 0, 1)]);
const rle = a => { const o = []; for (const i of a) { const k = [i.x, i.y, +i.jump, +i.dash, +i.grab, +i.use], l = o[o.length - 1]; if (l && k.every((v, j) => v === l[j])) l[6]++; else o.push([...k, 1]); } return o; };
const unrle = a => a.flatMap(q => rep(q[6], I(q[0], q[1], q[2], q[3], q[4], q[5])));

// ---------- distância numa grade de 2 px para o centro de Dag (o corpo tem de caber) ----------
const G = 2, MASK = new Map();
const block = (m, GW, GH, x, y, w, h, bx, up, dn) => {       // proíbe os centros cujo corpo encostaria no retângulo
  const x0 = Math.max(0, Math.floor((x - bx) / G) + 1), x1 = Math.min(GW - 1, Math.ceil((x + w + bx) / G) - 1), y0 = Math.max(0, Math.floor((y - up) / G) + 1), y1 = Math.min(GH - 1, Math.ceil((y + h + dn) / G) - 1);
  for (let j = y0; j <= y1; j++) for (let i = x0; i <= x1; i++) m[j * GW + i] = 1;
};
function mask(room, tog) {                                    // tog: conta também a parede do ritmo que está fechada nessa batida
  const key = tog === undefined ? room.def : room.def.id + tog; let m = MASK.get(key); if (m) return m; const GW = room.w * T / G, GH = room.h * T / G; m = new Uint8Array(GW * GH);
  for (let y = 0; y < room.h; y++) for (let x = 0; x < room.w; x++) { const c = room.grid[y][x]; if (c === '#' || c === 'p' || (tog !== undefined && c === (tog ? 'B' : 'A') && room.tall[y * room.w + x])) block(m, GW, GH, x * T, y * T, T, T, 3, 5, 6); else if ('^v<>'.includes(c)) block(m, GW, GH, x * T, y * T, T, T, 0, 0, 0); }
  MASK.set(key, m); return m;
}
function distMap(room, targets, bricks, points, tog) {
  const GW = room.w * T / G, GH = room.h * T / G, dist = new Float32Array(GW * GH).fill(1e9), q = []; let shut = mask(room, tog);
  if (bricks) { shut = shut.slice(); for (const [x, y] of bricks) block(shut, GW, GH, x, y, 16, 16, 3, 5, 6); }
  const put = (x, y) => { if (x >= 0 && y >= 0 && x < GW && y < GH) { dist[y * GW + x] = 0; q.push(y * GW + x); } };
  for (const [tx, ty] of targets) for (let y = ty * T / G; y < (ty + 1) * T / G; y++) for (let x = tx * T / G; x < (tx + 1) * T / G; x++) put(x, y);
  for (const [px, py] of points || []) put(Math.floor(px / G), Math.floor(py / G));
  for (let i = 0; i < q.length; i++) {
    const c = q[i], x = c % GW, y = (c - x) / GW, d = dist[c] + G;
    if (x > 0 && !shut[c - 1] && dist[c - 1] > d) { dist[c - 1] = d; q.push(c - 1); } if (x < GW - 1 && !shut[c + 1] && dist[c + 1] > d) { dist[c + 1] = d; q.push(c + 1); }
    if (y > 0 && !shut[c - GW] && dist[c - GW] > d) { dist[c - GW] = d; q.push(c - GW); } if (y < GH - 1 && !shut[c + GW] && dist[c + GW] > d) { dist[c + GW] = d; q.push(c + GW); }
  }
  return p => {
    const gx = Math.max(0, Math.min(GW - 1, Math.floor((p.x + 3) / G))), gy = Math.max(0, Math.min(GH - 1, Math.floor((p.y + 6) / G))); let d = dist[gy * GW + gx];
    if (d > 1e8) for (let j = Math.max(0, gy - 2); j <= Math.min(GH - 1, gy + 2); j++) for (let i = Math.max(0, gx - 2); i <= Math.min(GW - 1, gx + 2); i++) d = Math.min(d, dist[j * GW + i] + 6);
    return d;
  };
}
const doorTiles = (room, d) => { const o = []; for (let i = d.a; i <= d.b; i++) o.push(d.s === 'L' ? [0, i] : d.s === 'R' ? [room.w - 1, i] : d.s === 'U' ? [i, 0] : [i, room.h - 1]); return o; };

// ---------- etapas ----------
const USES = { B: 'boaz:come', V: 'boaz:back', M: 'mirror', A: 'torch' };             // V: soltar Boaz (o segundo, o quarto... 'B' de def.way)
function resolveWay(def, room, way) {
  const wd = room.words[0], wt = wd && [Math.floor((wd.x + 3) / T), Math.floor((wd.y + 3) / T)], tl = o => [Math.floor((o.x + o.w / 2) / T), Math.floor((o.y + o.h / 2) / T)];
  let W = way ? way.slice() : room.keyo.length || room.plates.length || room.bells.length || def.order ? room.keyo.map(tl).concat(room.plates.map(tl)) : [];
  if (!W.includes('W') && wt && !def.noword && !def.late) W.unshift('W');
  let held = false; return W.map(g => g === 'W' ? wt && [...wt, 'W'] : g === 'B' ? ((held = !held) ? 'B' : 'V') : g).filter(Boolean);
}
// onde o tijolo b assenta na coluna do passo g
function restY(room, g, b) { if (g[3] !== undefined) return g[3] * T; const hard = c => c === '#' || c === 'p' || c === '='; let y = Math.floor(b[1] / T) + 2; while (y < room.h - 1 && !hard(room.grid[y][g[2]]) && !hard(room.grid[y][g[2] + 1])) y++; return (y - 2) * T; }
function advance(room, p, ev, way) {
  while (room.wi < way.length) {
    const g = way[room.wi]; let ok = false, o;
    if (USES[g]) { const b = way[room.wi - 1]; ok = ev.includes(USES[g]) && (g === 'V' || !b || typeof b[0] !== 'number' || Math.abs(p.x + 3 - b[0] * T - 4) < (g === 'B' ? 7 : 14)); }
    else if (g[0] === 'b') { const b = room.blocks[g[1]]; ok = Math.abs(b.x - g[2] * T) <= (g[4] === undefined ? 3 : g[4]) && b.y === restY(room, g, [b.x, b.y]) && b.vy === 0; }
    else if (g[0] === 'p') { const e = room.enemies.filter(q => q.kind === 'pilgrim')[g[1]]; ok = e.alive && Math.abs(e.x + 3 - g[2] * T - 8) < (g[4] || 5) && (g[3] === undefined || Math.abs(e.y + e.h - (g[3] + 1) * T) < 3); }
    else if (g[0] === 'm') { const m = room.movers[g[1]]; ok = p.onGround && p.dashT <= 0 && Math.abs(p.y + p.h - m.py) < 3 && p.x + 6 > m.px && p.x < m.px + m.w * T; }
    else if (g[0] === 'f') ok = !room.enemies.filter(q => q.kind === 'pilgrim')[g[1]].alive;
    else if (g[0] === 'w') { ok = ++room.wt > g[1]; if (!ok) break; room.wt = 0; }
    else if (g[0] === 'on') ok = room.grp[g[1]]; else if (g[0] === 'off') ok = !room.grp[g[1]]; else if (g[0] === 'tog') ok = room.tog === !!g[1];
    else {
      const [x, y] = g, at = q => Math.abs(q.x + q.w / 2 - x * T - 4) < 5 && Math.abs(q.y + q.h / 2 - y * T - 4) < 5;
      if ((o = room.words.find(at)) || (o = room.keyo.find(at)) || (o = room.gain.find(at))) ok = o.got; else if ((o = room.plates.find(at))) ok = o.t === 6; else if ((o = room.bells.find(at))) ok = ev.includes('swap') && o.cd > 0; else if ((o = room.seals.find(at))) ok = o.lit;
      else { const nx = way[room.wi + 1], plant = g[2] !== 'ar' && g[2] !== 'imp' && nx && (USES[nx] || nx[0] === 'w'); ok = Math.abs(p.x + 3 - x * T - 4) < (typeof g[2] === 'number' ? g[2] : plant ? 5 : 9) && Math.abs(p.y + 6 - y * T - 4) < 10 && (!plant || (p.onGround && !p.climbing && p.dashT <= 0 && p.vy >= 0 && (USES[nx] || Math.abs(p.vx) < 0.8))) && (g[2] !== 'imp' || p.dashes > 0 && p.dashT <= 0) && (p.onGround || g[2] === 'ar' || g[2] === 'imp' || g[2] !== 'chão' && !'#p=ABC12'.includes((room.grid[y + 1] || '')[x] || '.')); }
    }
    if (!ok) break; room.wi++; ev = [];
  }
}

// ---------- busca ----------
class Heap {
  constructor() { this.a = []; }
  push(v, k) { const a = this.a; a.push([k, v]); let i = a.length - 1; while (i > 0) { const j = (i - 1) >> 1; if (a[j][0] <= a[i][0]) break; [a[i], a[j]] = [a[j], a[i]]; i = j; } }
  pop() { const a = this.a, top = a[0], last = a.pop(); if (a.length) { a[0] = last; let i = 0; for (;;) { let l = 2 * i + 1, r = l + 1, m = i; if (l < a.length && a[l][0] < a[m][0]) m = l; if (r < a.length && a[r][0] < a[m][0]) m = r; if (m === i) break; [a[i], a[m]] = [a[m], a[i]]; i = m; } } return top[1]; }
  get size() { return this.a.length; }
}
function makeKey(room, enem, per, c) {
  const rot = room.rotors.length > 0;
  return s => {
    const p = s.p, o = [c ? p.x >> 1 : p.x, c ? p.y >> 1 : p.y, Math.round(p.vx * (c ? 1 : 2)), Math.round(p.vy * (c ? 1 : 2)), p.dashes, c ? (p.dashT + 3) >> 2 : p.dashT, c ? (p.wjForce + 2) >> 2 : p.wjForce, p.wjForce ? p.wjDir : 0,
      Math.min(4, Math.ceil(p.stamina / 28)), (p.pj ? 1 : 0) + (p.pd ? 2 : 0) + (p.pu ? 4 : 0) + (p.jumpBuf > 0 ? 8 : 0) + (p.climbing ? 16 : 0) + (p.refillLock > 0 ? 32 : 0), c ? (p.coyote > 0 ? 1 : 0) : p.coyote, s.wi, s.wt >> 3, s.n, s.g, (s.tog ? 1 : 0) + (s.tp ? 2 : 0) + (s.o ? 4 : 0)];
    if (s.cr.length) o.push(s.cr.map(q => q[0] + (q[0] ? ':' + (q[1] >> (c ? 5 : 3)) : '')).join('')); if (s.cy.length) o.push(s.cy.map(t => t > 0 ? (t >> 4) + 1 : 0).join(''));
    if (s.w.length + s.se.length + s.k.length + s.d.length) o.push([s.w, s.se.map(q => q[0]), s.k, s.d].map(q => q.map(g => g ? 1 : 0).join('')).join('/')); if (s.tz) o.push('z' + (s.tz >> 4));
    if (per) o.push((s.t % per) >> (c ? (rot ? 5 : 4) : 3)); if (room.beat) o.push('r' + (s.bt >> (c ? 4 : 3)));
    if (s.b.length) o.push(s.b.map(b => c ? (b[0] >> 1) + ':' + (b[1] >> 1) : b[0] + ':' + b[1]).join(';'), Math.round(p.rx * 2)); if (s.mt.length) o.push(s.mt.map(q => q >> 3).join(';'));
    if (room.hasBoaz) o.push(s.z[0], s.z[0] ? s.z[1] >> 1 : 0, s.z[0] ? s.z[2] : 0, s.z[3] >> 2); if (s.m.length + s.to.length) o.push(s.m.join('') + s.to.map(q => q ? 1 : 0).join('')); if (s.ga.length) o.push(s.ga.map(q => q ? 1 : 0).join(''));
    if (s.hi) o.push(s.hi.map(q => ((s.t - q[0]) >> 3) + ':' + q[1]).join(';'));
    if (enem) o.push(s.en.map(e => e[3] ? (e[0] >> 4) + '/' + (e[1] >> 4) + '/' + e[2] : 'x').join(';')); else if (room.enemies.some(e => e.kind === 'pilgrim')) o.push(s.en.map(e => (e[0] >> 3) + '/' + (e[1] >> 3)).join(';'));
    return o.join(',');
  };
}
function search(room, start, cfg) {                            // busca pelo melhor primeiro, com uma frente nova a cada etapa vencida
  const { h: hfn, way, enem, per, coarse, to, limit, canUse } = cfg, wg = cfg.wg === undefined ? WG : cfg.wg, key = makeKey(room, enem, per, coarse), seen = new Set(), wordN = s => s.w.filter(Boolean).length;
  const level = s => s.wi * 100 + wordN(s) * 10 + s.se.filter(q => q[0]).length, timed = per || room.beat || room.echo || room.gates.length || room.crystals.length || room.enemies.length || room.movers.length;
  const acts = p => {
    const g = way[room.wi]; if (g && g[0] === 'w') return [rep(8, IDLE)];
    let a = USES[g] ? (p.onGround ? USE.concat(BASIC, FINE) : USE.concat(BASIC, USEJ)) : BASIC.concat(FINE); const near = Phys.solidRect(room, p.x + 1, p.y, p.w, p.h) || Phys.solidRect(room, p.x - 1, p.y, p.w, p.h);
    if (near || p.climbing) a = a.concat(GRAB); if (room.blocks.length && near && p.onGround) a = a.concat(PULL, RUN); if (p.dashes > 0) a = a.concat(DASH); if (timed && (p.onGround || p.climbing)) a = a.concat(WAIT); if (canUse) a = a.concat(USE); return a;
  };
  const sim = (s, list) => {
    const p = Phys.restore(room, s), ev = [], w0 = room.wi;
    for (let i = 0; i < list.length; i++) {
      ev.length = 0; Phys.step(room, p, list[i], ev); if (p.dead) return null; Phys.stepObjects(room, p, ev, enem || room.enemies.some(e => e.kind === 'pilgrim')); if (p.dead) return null;
      advance(room, p, ev, way);
      if (p.exited) return p.door === to ? { s: Phys.snap(room, p), exited: true, used: i + 1 } : null;
      if (cfg.stop && room.wi >= cfg.stop && p.onGround && !p.climbing && p.dashT <= 0 && p.dashes === p.maxDashes) return { s: Phys.snap(room, p), stop: true, used: i + 1 };     // fim do trecho
      if (room.wi > w0) return { s: Phys.snap(room, p), used: i + 1 };                          // venceu a etapa: decide de novo já deste quadro
    }
    return { s: Phys.snap(room, p), used: list.length };
  };
  const root = { s: start, parent: null, acts: null, g: 0, q: 0 }, fresh = (n, lv) => { const h = new Heap(); h.push(n, hfn(n.s)); return { h, lv, n: 0 }; };
  let st = [fresh(root, level(start))], nodes = 0, best = root, bestH = hfn(start), CAP = way.length ? cfg.cap || 1800 : 1e9; seen.add(key(start));
  while (st.length && nodes < limit) {
    const F = st[st.length - 1];
    if (!F.h.size || F.n > CAP) { if (st.length === 1 && F.h.size) F.n = 0; else { F.n = 0; st.pop(); if (F.h.size) st.unshift(F); CAP *= 1.15; continue; } }
    const n = F.h.pop(); nodes++; F.n++; const p = Phys.restore(room, n.s);
    for (const a of acts(p)) {
      const r = sim(n.s, a); if (!r) continue;
      const child = { s: r.s, parent: n, acts: a.slice(0, r.used), g: n.g + (a.cost || r.used), q: n.q + r.used };
      if (r.stop) return { ok: true, node: child, nodes }; if (r.exited) { if (r.s.wi >= way.length) return { ok: true, node: child, nodes }; continue; }
      const k = key(r.s); if (seen.has(k)) continue; seen.add(k);
      const h = hfn(r.s), lv = level(r.s); if (h < bestH) { bestH = h; best = child; }
      if (way.length && lv > F.lv) { if (args.includes('--etapas')) console.log('   etapa', r.s.wi, JSON.stringify(way[r.s.wi] || 'saída'), 'nós', nodes, 'quadro', child.q, 'em', r.s.p.x + ',' + r.s.p.y); st.push(fresh(child, lv)); break; }
      F.h.push(child, h + child.g * wg);
    }
  }
  return { ok: false, node: best, nodes, bestH };
}
const pathOf = n => { const o = []; while (n && n.acts) { o.unshift(n.acts); n = n.parent; } return [].concat(...o); };

// ---------- montar e repetir ----------
// o: {from: porta ou {x,y,pg,wi,w}, to: porta, pg: progresso ao entrar, way}
function setup(def, o) {
  const room = Phys.makeRoom(def); Phys.resetRoomState(room); const st = o.from && typeof o.from === 'object' ? o.from : null, p = Phys.makePlayer(room, st ? 0 : o.from || 0);
  if (o.dash) p.dashes = p.maxDashes = 1;
  if (o.pg) Phys.loadProg(room, JSON.parse(JSON.stringify(o.pg)));
  room.wi = room.wt = 0; if (st) { p.x = st.x; p.y = st.y; if (st.pg) Phys.loadProg(room, JSON.parse(JSON.stringify(st.pg))); room.wi = st.wi || 0; (st.w || []).forEach((g, i) => { room.words[i].got = g; }); }
  Phys.castLight(room); return { room, p };
}
function replay(def, inputs, o, each) {
  const { room, p } = setup(def, o); let word = false;
  for (let i = 0; i < inputs.length; i++) {
    const ev = []; Phys.step(room, p, inputs[i], ev); if (!p.dead) Phys.stepObjects(room, p, ev, true); if (ev.some(e => e.startsWith('word:'))) word = true;
    if (each) each(room, p, ev, i);
    if (p.dead) return { dead: true, frames: i + 1, x: p.x, y: p.y, room };
    if (p.exited) return { exited: p.door === o.to, door: p.door, frames: i + 1, word, room, p };
  }
  return { exited: false, frames: inputs.length, x: p.x, y: p.y, word, room, p };
}
function solveRoom(def, o = {}) {
  o = Object.assign({ from: 0, to: 1 }, o); const { room, p } = setup(def, o), gcd = (a, b) => b ? gcd(b, a % b) : a, timers = room.movers.filter(m => m.g === undefined).concat(room.rotors);
  let per = timers.reduce((a, m) => a ? a * m.p / gcd(a, m.p) : m.p, 0); if (per > 1500) per = Math.max(...timers.map(m => m.p));
  const way = resolveWay(def, room, o.way); if (o.nowords) for (let i = way.length - 1; i >= 0; i--) if (way[i][2] === 'W') way.splice(i, 1);
  for (const i of o.pre || []) { const ev = []; Phys.step(room, p, i, ev); Phys.stepObjects(room, p, ev, true); if (o.adv) advance(room, p, ev, way); }          // começo já conhecido (de outra rota)
  room.wi = Math.min(room.wi, way.length); const start = Phys.snap(room, p), exit = distMap(room, doorTiles(room, room.doors[o.to])), maps = way.map(g => typeof g[0] === 'number' ? distMap(room, [g]) : null);
  const nextPos = way.map((g, i) => { for (let k = i; k < way.length; k++) if (maps[k]) return maps[k]; return exit; });
  // ritmo: se a parede da vez fecha o caminho, ou o andaime de destino ainda não existe, vale esperar no chão a batida
  const wall = room.beat && !room.solved && room.tall.some(Boolean), under = way.map(g => typeof g[0] === 'number' && room.beat && !room.solved ? (room.grid[g[1] + 1] || '')[g[0]] : ''), byTog = [];
  const rhythm = (i, s, d) => {
    if (!room.beat || room.solved) return d; let need = under[i] === (s.tog ? 'A' : 'B');
    if (wall) { const T2 = byTog[i] || (byTog[i] = [0, 1].map(t => distMap(room, i < way.length ? [way[i]] : doorTiles(room, room.doors[o.to]), null, null, t))), q = T2[+s.tog](s.p); if (q > 1e8) need = true; else if (!s.b.length) d = q; }
    if (!need) return d; const until = room.beatg >= 0 && s.gr[room.beatg] ? 120 : room.beat - s.bt; return until < 34 ? d : d + until * 0.5 + (s.p.onGround || s.p.climbing ? 0 : 150);
  };
  const pil = room.enemies.map((e, i) => e.kind === 'pilgrim' ? i : -1).filter(i => i >= 0);
  const seals = room.seals.map(q => distMap(room, [[Math.floor((q.x + 6) / T), Math.floor((q.y + 6) / T)]]));
  const cache = new Map(), around = (k, s, targets, points) => {                 // mesma distância, com os tijolos no caminho
    const bs = s.b.map(b => [b[0] & ~1, b[1] & ~1]), key = k + '|' + bs.join(';'); let m = cache.get(key); if (!m) { m = distMap(room, targets, bs, points); if (cache.size > 6000) cache.clear(); cache.set(key, m); } return m(s.p);
  };
  const doorT = doorTiles(room, room.doors[o.to]), goal = (k, s, targets, plain) => { if (!s.b.length) return plain(s.p); const d = around(k, s, targets); return d < 1e8 ? d : plain(s.p) + 400; };
  const H = s => {
    if (s.wi < way.length) {
      const g = way[s.wi], left = (way.length - s.wi + 1) * 600;
      if (maps[s.wi]) return rhythm(s.wi, s, goal(s.wi, s, [g], maps[s.wi])) + (!s.p.dashes && (g[2] === 'imp' || s.p.dashT <= 0 && room.bells.some(b => Math.abs(b.x + 5 - g[0] * T - 4) < 5 && Math.abs(b.y + 5 - g[1] * T - 4) < 5)) ? 70 : 0) + (g[2] === 'chão' && !room.beams.some(q => q.h && q.y0 === g[1] + 1 && g[0] >= q.x0 && g[0] <= q.x1) ? (s.p.onGround ? 60 : 210) : 0) + left;   // o raio ainda não está lá: melhor esperar no chão
      if (g[0] === 'b') {                                      // empurra pelo lado de trás; se não dá para chegar lá, puxa
        const b = s.b[g[1]], d = g[2] * T - b[0], y = b[1] + 10, L = [b[0] - 3, y], Rr = [b[0] + 18, y], push = d > 0 ? L : Rr, pull = d > 0 ? Rr : L, a = around('b' + g[1] + (d > 0), s, [], [push]);
        return Math.min(595, Math.abs(d) * 1.2 + Math.max(0, restY(room, g, b) - b[1]) * 1.5 + 0.5 * (b[2] ? 0 : a < 1e8 ? a : ((c) => c < 1e8 ? c + 60 : 160)(around('p' + g[1] + (d > 0), s, [], [pull])))) + left;
      }
      const back = maps[s.wi - 1] ? maps[s.wi - 1](s.p) : 0;
      if (g[0] === 'p') { const e = s.en[pil[g[1]]], tx = g[2] * T + 8; return left + (e[3] ? Math.min(500, Math.abs(e[0] + 3 - tx) * 1.2 + Math.abs(s.p.x + 3 - tx) * 0.2 + (g[3] === undefined ? 0 : Math.abs(e[1] + 7 - (g[3] + 1) * T) * 0.5)) : 420 + Math.min(140, -e[4] * 0.45)); }
      if (g[0] === 'm') { const [mx, my] = Phys.moverPos(room.movers[g[1]], room.movers[g[1]].g === undefined ? s.t : s.mt[g[1]]), w = room.movers[g[1]].w * T; return left + Math.min(500, Math.max(0, mx - s.p.x, s.p.x + 6 - mx - w) + Math.abs(my - s.p.y - 11) + (s.p.y + 11 > my + 4 ? 24 : 0)); }
      if (g[0] === 'f') { const e = s.en[pil[g[1]]]; return left + Math.min(500, Math.abs(e[0] - s.p.x) + Math.abs(e[1] - s.p.y - 2) + (s.p.dashes || s.p.dashT > 0 ? 0 : 60)); }
      if (g[0] === 'tog') return left + (s.tog === !!g[1] ? 0 : (room.beat - s.bt) * 0.6);
      if (g[0] === 'on' && (pil.length || s.hi)) {              // falta peso: quanto tempo até o eco pisar ali, ou quão longe está o peregrino
        let d = 0; room.wplates.forEach((q, i) => {
          if (q.g !== g[1] || s.wp[i]) return; let e = 240; if (s.hi) for (const [t0, m] of s.hi) if (m >> i & 1 && t0 + room.echo > s.t) e = Math.min(e, (t0 + room.echo - s.t) * 0.9);
          d += e < 240 ? e : pil.length ? Math.min(200, ...pil.map(k => Math.abs(s.en[k][0] + 3 - q.x - q.w / 2))) : e;
        }); return left + Math.min(560, d + back * 0.2);
      }
      return left + (USES[g] ? 20 + (maps[s.wi - 1] ? maps[s.wi - 1](s.p) : 0) : 40);
    }
    let best = 1e9, n = 0; s.se.forEach((q, i) => { if (!q[0]) { n++; best = Math.min(best, seals[i](s.p)); } }); return n ? best + n * 600 : rhythm(way.length, s, goal('x', s, doorT, exit));
  };
  const res = { id: def.id, solved: false, frames: 0, inputs: null }, t0 = Date.now(); let last = null; const en = room.enemies.some(e => e.kind !== 'pilgrim') ? [false, true] : [false];
  outer: for (const margin of o.margins || [1, 0]) for (const e of en) for (const coarse of o.fine ? [1, 0] : [1]) {
    Phys.setMargin(margin); const r = search(room, start, { h: H, way, enem: e, per, coarse, to: o.to, limit: o.nodes || NODES, canUse: o.canUse, cap: o.cap, stop: o.stop, wg: o.wg });
    if (r.ok && o.stop) { Phys.setMargin(0); const inputs = (o.pre || []).concat(pathOf(r.node)); if (replay(def, inputs, o).dead) continue; Object.assign(res, { solved: true, inputs, nodes: r.nodes }); break outer; }
    if (r.ok) {
      Phys.setMargin(0); const inputs = (o.pre || []).concat(pathOf(r.node)), v = replay(def, inputs, o);
      if (v.exited) { Object.assign(res, { solved: true, frames: v.frames, inputs, word: v.word, mode: 'm' + margin + (e ? ' inimigos' : '') + (coarse ? '' : ' fino'), nodes: r.nodes, end: v.room }); break outer; }
      res.replayFail = v; if (!e && en.length > 1) break;
    } else last = r;
  }
  Phys.setMargin(0); if (!res.solved && last) { const s = last.node.s; res.best = s; res.h = last.bestH; res.nodes = last.nodes; res.way = way; res.partial = pathOf(last.node); }
  res.ms = Date.now() - t0; return res;
}
const progOf = room => { room.solved = true; return Phys.saveProg(room); };
// quadro a quadro: usado para colocar lâmpadas e conferir a versão em GDScript
function trace(def, inputs, o = {}) {
  o = Object.assign({ from: 0, to: 1 }, o); const out = [], way = resolveWay(def, Phys.makeRoom(def), o.way || def.way); const r = replay(def, inputs, o, (room, p, ev) => { advance(room, p, ev, way); out.push({ x: p.x, y: p.y, g: p.onGround && !p.climbing, ev, wi: room.wi, w: room.words.map(w => w.got), pg: Phys.saveProg(room), tz: room.tz }); }); return { room: r.room, out };
}
function mapa(room, s) { const p = s.p, px = Math.floor((p.x + 3) / T), py = Math.floor((p.y + 6) / T), g = room.grid.map(r => r.slice()); s.b.forEach((b, i) => { for (const [a, c] of [[0, 0], [1, 0], [0, 1], [1, 1]]) { const q = g[Math.floor((b[1] + 4) / T) + c]; if (q) q[Math.floor((b[0] + 4) / T) + a] = String.fromCharCode(945 + i); } }); if (s.z[0]) g[s.z[2] / T - 1][Math.floor(s.z[1] / T)] = 'Z'; if (g[py]) g[py][px] = '@'; return g.map((r, y) => '   ' + r.join('') + ' ' + y).join('\n'); }
module.exports = { solveRoom, replay, trace, rle, unrle, progOf, setup, mapa, distMap, doorTiles };
if (require.main !== module) return;

const { FLOORS } = require('./levels.js'), only = args.filter(a => !a.startsWith('--')), OUT = opt('out', ''), FILE = path.join(__dirname, 'solutions.json');
const SOL = fs.existsSync(FILE) ? JSON.parse(fs.readFileSync(FILE)) : {}, dirs = opt('dir', 'ida,volta,denovo,re,palavra').split(','); let fail = 0;
for (const f of FLOORS) for (const def of f.rooms) {
  if (only.length ? !only.includes(def.id) : false) continue;
  if (def.boss || def.final) continue;
  const file = OUT && path.join(OUT, def.id + '.json'), S = file && fs.existsSync(file) ? JSON.parse(fs.readFileSync(file)) : Array.isArray(SOL[def.id]) ? {} : SOL[def.id] || {};
  const run = (k, name, o) => {
    if (args.includes('--verify')) { const v = S[k] ? replay(def, unrle(S[k]), o) : {}; if (!v.exited) { fail++; console.log(def.id.padEnd(6), name.padEnd(6), 'FALHOU', S[k] ? (v.dead ? 'morreu' : 'parou') + ` em ${v.x},${v.y} quadro ${v.frames}` : 'sem solução'); } return v.exited ? v : null; }
    if (!dirs.includes(name)) { if (!S[k]) return null; const v = replay(def, unrle(S[k]), o); return v.exited ? v : null; }
    if (k === 'n' && S.i) { const v = replay(def, unrle(S.i), o); if (v.exited) { S.n = S.i; console.log(def.id.padEnd(6), name.padEnd(6), `ok ${v.frames}q, a mesma rota da ida`); return v; } }
    // sala longa (segs: etapas em que Dag já está em chão firme): prova um trecho de cada vez, sempre a partir de onde o anterior parou
    const segs = k === 'i' ? def.segs : k === 'n' ? def.nsegs : null; if (segs) { let pre = [], bad = 0; for (const stop of segs) { const q = solveRoom(def, Object.assign({ fine: false }, o, { pre, stop, adv: 1 })); if (!q.solved) { bad = stop; break; } pre = q.inputs; if (args.includes('--etapas')) console.log('   trecho até', stop, pre.length + 'q', 'nós', q.nodes); } if (bad) console.log('   trecho que faltou: até a etapa', bad); else o = Object.assign({}, o, { pre, adv: 1 }); }
    const r = solveRoom(def, Object.assign({ fine: !args.includes('--fast') }, o)); console.log(def.id.padEnd(6), name.padEnd(6), r.solved ? `ok ${r.frames}q [${r.mode}] nós ${r.nodes}${r.word ? ' palavra' : ''}` : 'NÃO', `(${r.ms}ms)`);
    if (r.solved) { S[k] = rle(r.inputs); return { room: r.end }; }
    fail++; if (S[k] && !replay(def, unrle(S[k]), o).exited) delete S[k]; if (r.best) { console.log(`   parou na etapa ${r.best.wi}/${r.way.length} ${JSON.stringify(r.way[r.best.wi] || 'saída')} em ${r.best.p.x},${r.best.p.y}, h=${Math.round(r.h)}`); if (!args.includes('--nomap')) console.log(mapa(Phys.makeRoom(def), r.best)); } else console.log('   repetição falhou', JSON.stringify({ ...r.replayFail, room: 0, p: 0 })); return null;
  };
  if (def.sec) { run('i', 'ida', { from: 0, to: 0, way: def.way, dash: def.late }); if (file) fs.writeFileSync(file, JSON.stringify(S)); else if (!args.includes('--verify')) SOL[def.id] = S; continue; }   // sala escondida: entra, acha as palavras e sai por onde entrou
  const ida = run('i', 'ida', { from: 0, to: 1, way: def.way }); if (ida) { const pg = progOf(ida.room); if (def.doors[0].s) { const volta = run('v', 'volta', { from: 1, to: 0, pg, way: def.vway || [], nowords: 1, dash: def.gain }); if (volta) run('n', 'denovo', { from: 0, to: 1, pg: progOf(volta.room), way: def.nway || (def.way || []).filter(g => typeof g[0] === 'number' || g === 'B' || g[0] === 'm'), nowords: 1, dash: def.gain }); } run('r', 're', { from: 1, to: 1, pg, way: [], nowords: 1 }); if (def.late) run('p', 'palavra', { from: 0, to: 1, pg, way: ['W'], dash: 1 }); if (def.doors[2]) run('s', 'lado', { from: 0, to: 2, pg, way: def.sway || [], nowords: 1, dash: 1, pre: def.spre ? unrle(S.i).slice(0, def.spre) : null }); }   // palavra que só se alcança depois de aprender o impulso
  if (file) fs.writeFileSync(file, JSON.stringify(S)); else if (!args.includes('--verify')) SOL[def.id] = S;
}
if (!OUT && !args.includes('--verify')) fs.writeFileSync(FILE, '{\n' + Object.keys(SOL).map(k => JSON.stringify(k) + ':' + JSON.stringify(SOL[k])).join(',\n') + '\n}\n');
if (args.includes('--verify')) console.log(fail ? fail + ' falhas' : 'todas as rotas conferem');
process.exitCode = fail ? 1 : 0;
