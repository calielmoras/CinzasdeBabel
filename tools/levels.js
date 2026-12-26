// Monta a torre: junta os andares, costura as portas de uma sala na outra e calcula onde cada sala fica no mundo.
const { B, R, flip, dropLamps, scan } = require('./salas/base.js');
let LAMPS = {}; try { LAMPS = require('./lamps.json'); } catch (e) {}
const FLOORS = [], BY = {}, problems = [];
for (let n = 0; n <= 10; n++) {
  const f = require('./salas/andar' + n + '.js')({ B, R }), find = k => { const r = f.rooms.find(q => q.id === n + '-' + k); if (!r) throw Error('falta a sala ' + n + '-' + k); return r; };
  const main = f.ordem.split(' ').map(find), side = f.rooms.filter(r => r.sec); f.rooms = main.concat(side); delete f.ordem;
  for (const r of f.rooms) {
    dropLamps(r);
    // o L desenhado no mapa é só rascunho: as lâmpadas de verdade saem de lamps.json (tools/lampadas.js)
    const g = r.map.map(l => l.replace(/L/g, r.dark ? 'o' : '.').split(''));
    for (const [x, y] of LAMPS[r.id] || []) g[y][x] = 'L';
    r.map = g.map(l => l.join(''));
    if (f.dash === 0 && r.dash === undefined) r.dash = 0;
    if (f.abrao && r.abrao === undefined && !r.boss && !r.final) r.abrao = 1; if (r.abrao === 0) delete r.abrao;
    if (f.flip && r.flip !== 0) flip(r); else if (f.flip) r.flip0 = 0; delete r.flip; BY[r.id] = r;
  }
  FLOORS.push(f);
}
// ---------- portas ----------
const OPP = { L: 'R', R: 'L', U: 'D', D: 'U' }, SIDE = { right: 'R', left: 'L', up: 'U', down: 'D' };
const closed = c => c === '#' || c === 'p', line = (r, s) => s === 'L' ? r.map.map(l => l[0]) : s === 'R' ? r.map.map(l => l[l.length - 1]) : [...(s === 'U' ? r.map[0] : r.map[r.map.length - 1])];
function opening(r, s, near) {                               // trecho aberto da borda (o mais perto de near)
  const l = line(r, s), out = []; l.forEach((c, i) => { if (!closed(c)) { const q = out[out.length - 1]; if (q && q[1] === i - 1) q[1] = i; else out.push([i, i]); } });
  if (near !== undefined) out.sort((p, q) => Math.abs((p[0] + p[1]) / 2 - near) - Math.abs((q[0] + q[1]) / 2 - near)); return out[0];
}
const carve = (r, x, y, w, h) => { const g = r.map.map(l => l.split('')); for (let j = y; j < y + h; j++) for (let i = x; i < x + w; i++) if (g[j] && closed(g[j][i])) g[j][i] = '.'; r.map = g.map(l => l.join('')); };
const at = (r, x, y) => (r.map[y] || '')[x] || '#', firm = c => c === '#' || c === 'p' || c === '=', free = c => !'#p^v<>=ABCGHZg12'.includes(c);
const stand = (r, x, y) => firm(at(r, x, y + 1)) && free(at(r, x, y)) && free(at(r, x, y - 1)) && ![[-1, 0], [1, 0], [0, -1]].some(([a, b]) => '^v<>'.includes(at(r, x + a, y + b)));
// chão firme mais perto de uma abertura, seguindo o vazio
function nearestGround(r, s, a, b) {
  const W = r.map[0].length, H = r.map.length, q = [], seen = {}; for (let i = a; i <= b; i++) q.push(s === 'L' ? [0, i] : s === 'R' ? [W - 1, i] : s === 'U' ? [i, 0] : [i, H - 1]);
  for (let i = 0; i < q.length; i++) {
    const [x, y] = q[i], k = x + ',' + y; if (seen[k] || x < 0 || y < 0 || x >= W || y >= H || (!free(at(r, x, y)) && !'GHZg='.includes(at(r, x, y)))) continue; seen[k] = 1;
    if (x > 1 && x < W - 2 && y > 1 && stand(r, x, y) && !((r.blocks || []).some(t => x >= t[0] - 1 && x <= t[0] + 2 && y >= t[1] - 1 && y <= t[1] + 1))) return [x, y];
    q.push([x, y + 1], [x - 1, y], [x + 1, y], [x, y - 1]);
  }
  return null;
}
function doorAt(r, s, near) {
  const o = opening(r, s, near); if (!o) { problems.push(r.id + ': sem abertura no lado ' + s); return { s, a: 0, b: -1, p: [2, 2] }; }
  let [a, b] = o; const W = r.map[0].length, H = r.map.length;
  if (s === 'L' || s === 'R') { while (b > a && b - a > 5 && a === 0) a++; const x = s === 'L' ? [2, 1] : [W - 3, W - 2]; return { s, a: o[0], b, p: [stand(r, x[0], b) ? x[0] : x[1], b] }; }
  return { s, a, b, p: r.ret && s === SIDE[r.exit] ? r.ret : nearestGround(r, s, a, b) || [a, s === 'U' ? 2 : H - 3] };
}
const path = FLOORS.flatMap(f => f.rooms.filter(r => !r.sec));
path.forEach((r, i) => {
  const [px, py] = scan(r.map, 'P')[0], prev = path[i - 1]; r.doors = [{ s: '', a: 0, b: -1, p: [px, py] }];
  if (!prev) return;
  const s = OPP[SIDE[prev.exit]], o = opening(prev, SIDE[prev.exit]); if (!o) { problems.push(prev.id + ': sem saída'); return; }
  if (s === 'L' || s === 'R') {
    const n = Math.min(o[1] - o[0] + 1, py - 1); if (!r.safe) carve(r, s === 'L' ? 0 : r.map[0].length - 2, py - n + 1, 2, n);
    const W = r.map[0].length, far = s === 'L' ? px > 4 : px < W - 5, by = [...Array(W).keys()].map(k => s === 'L' ? k + 1 : W - 2 - k).find(x => stand(r, x, py));
    r.doors[0] = { s, a: r.safe ? 0 : py - n + 1, b: py, p: [far && by !== undefined && !r.boss ? by : px, py] };     // quem entra aparece junto da porta
  } else {
    const W = r.holew || 3, hx = r.hole === undefined ? (px < r.map[0].length / 2 ? 2 : r.map[0].length - 2 - W) : r.hole; carve(r, hx, py + 1, W, r.map.length - py - 1);
    const side = px < r.map[0].length / 2, near = [2, 1, 3, 4, 5, 6].map(k => side ? hx + W - 1 + k : hx - k).find(x => stand(r, x, py)); if (near === undefined) problems.push(r.id + ': sem chão ao lado do vão');
    r.doors[0] = { s, a: hx, b: hx + W - 1, p: [near === undefined ? px : near, py] };             // quem sobe pelo vão pousa ao lado dele
  }
});
path.forEach((r, i) => { const n = path[i + 1]; if (!n || !SIDE[r.exit]) return; const d = doorAt(r, SIDE[r.exit]); d.to = n.id; d.d = 0; r.doors.push(d); n.doors[0].to = r.id; n.doors[0].d = 1; });
// salas escondidas: { sec: ['2-4', 'L', linha] } = porta lateral da sala 2-4; a escondida só tem a própria entrada
for (const f of FLOORS) for (const r of f.rooms) if (r.sec) {
  const [id, s, near] = r.sec, h = BY[id], [px, py] = scan(r.map, 'P')[0], d = doorAt(h, s, near), n = d.b - d.a + 1, o = OPP[s];
  if (o === 'L' || o === 'R') carve(r, o === 'L' ? 0 : r.map[0].length - 2, py - n + 1, 2, n);
  r.doors = [{ s: o, a: py - n + 1, b: py, p: [px, py], to: id, d: h.doors.length }]; d.to = r.id; d.d = 0; h.doors.push(d); r.sec = 1;
}
// ---------- posição no mundo ----------
const mid = d => (d.a + d.b + 1) / 2;
function place(r, h, dh, dr) {                               // encaixa a porta dr de r na porta dh de h
  const W = r.map[0].length, H = r.map.length, [X, Y] = h.at, hW = h.map[0].length, hH = h.map.length;
  r.at = dh.s === 'R' ? [X + hW, Y + dh.b - dr.b] : dh.s === 'L' ? [X - W, Y + dh.b - dr.b] : dh.s === 'U' ? [Math.round(X + mid(dh) - mid(dr)), Y - H] : [Math.round(X + mid(dh) - mid(dr)), Y + hH];
}
path[0].at = [0, 0]; path.forEach((r, i) => { if (i) place(r, path[i - 1], path[i - 1].doors[1], r.doors[0]); });
for (const f of FLOORS) for (const r of f.rooms) if (r.sec) place(r, BY[r.doors[0].to], BY[r.doors[0].to].doors[r.doors[0].d], r.doors[0]);
module.exports = { FLOORS, BY, path, problems, stand, at };
