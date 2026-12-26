// Prova que tools/phys.js e scripts/phys.gd são a mesma física: grava entradas e o resumo de cada quadro; tools/replay.gd refaz e compara.
// Uso: node tools/paridade.js [saida.json] && godot --headless --path . -s tools/replay.gd -- saida.json
const fs = require('fs'), path = require('path'), Phys = require('./phys.js'), { rle, unrle, setup, replay, progOf } = require('./solve.js');
const out = process.argv[2] || path.join(__dirname, 'paridade.json'), M = 2147483648, mix = (h, a) => { for (const v of a) h = ((h * 31 + v) % M + M) % M; return h; };
const cases = [];
// ---------- salas de prova com entradas ao acaso ----------
const L = '#'.repeat(40), V = '#' + '.'.repeat(38) + '#', chao = (...r) => [L, ...Array(15 - r.length).fill(V), ...r, L, L];
const salas = {
  tijolos: { map: chao('#......................................#', '#.....................====.............#', '#..P..............................pp...#', '######.....##########....#######..pp####', '######^^^^^##########^^^^#######..pp####'), blocks: [[4, 10], [14, 10], [24, 8]], plates: [[16, 13, 2, 0]], gates: [{ x: 30, y: 8, w: 1, h: 6, g: 0 }, { x: 6, y: 14, w: 3, h: 1, g: 0, inv: 1 }] },
  abrao: { map: chao('#..........*...........................#', '#...................=====..............#', '#..P...................................#', '#......................................#'), abrao: 1, plates: [[8, 14, 2, 0], [20, 14, 2, 1]], gates: [{ x: 26, y: 6, w: 1, h: 9, g: 0 }], winds: [{ x: 10, y: 4, w: 14, h: 11, fx: 0.7 }, { x: 28, y: 4, w: 4, h: 11, up: 1, g: 1 }], blocks: [[14, 13]], mirrors: [[33, 13, 0, 0]] },
  luz: { map: chao('#......................................#', '#......................................#', '#..P...................................#', '#......................................#'), abrao: 1, emit: [[2, 12, 'R'], [30, 14, 'U'], [36, 3, 'L', 1]], mirrors: [[12, 12, 0, 0], [12, 5, 1, 0], [24, 5, 1, 0], [24, 13, 0, 0]], eyes: [[34, 5, 0], [34, 13, 1]], gates: [{ x: 28, y: 9, w: 1, h: 6, g: 1 }], blocks: [[18, 13]] },
  ritmo: { map: chao('#....AAAA....BBBB....AAAA....BBBB......#', '#......................................#', '#.........AAA......BBB......AAA........#', '#..P...................................#'), beat: 70, beatg: 0, plates: [[30, 14, 2, 0]], blocks: [[8, 13]], abrao: 1 },
  gente: { map: chao('#......................................#', '#....###################...............#', '#..P..R.....E.......R...F..............#', '#######...##############..##############'), plates: [[24, 14, 3, 0], [8, 12, 1, 1]], gates: [{ x: 26, y: 10, w: 1, h: 4, g: 0 }, { x: 8, y: 14, w: 2, h: 1, g: 1 }], abrao: 1, blocks: [[30, 12]] },
  lenta: { map: chao('#......................................#', '#.............C.C.C....................#', '#..P............S......................#', '#......................................#'), slow: 90, plates: [[6, 14, 2, 0], [12, 14, 2, 1], [26, 14, 2, 1]], gates: [{ x: 18, y: 5, w: 1, h: 10, g: 0 }, { x: 28, y: 9, w: 4, h: 1, g: 1, inv: 1 }] },
  sombra: { map: chao('#......1111......2222.......11.........#', '#..............................D.......#', '#..P......111....222...................#', '#......................................#'), torches: [[8, 14, 0, 7], [20, 14, 1, 6]], blocks: [[12, 13]], abrao: 1 },
  peso: { map: chao('#..........................T...........#', '#..............................pppp....#', '#..P................AAA...BBB..........#', '#......................................#'), plates: [[8, 14, 2, 0]], movers: [{ x: 10, y: 12, w: 3, dx: 8, p: 160, g: 0 }, { x: 30, y: 12, w: 3, dy: -6, p: 200 }], winds: [{ x: 22, y: 3, w: 3, h: 12, up: 1, g: 0 }, { x: 34, y: 3, w: 4, h: 12, fx: -0.6, g: 0, inv: 1 }], blocks: [[6, 13]], rotors: [{ x: 25, y: 6, r: 3, n: 2, p: 200, d: -1 }] },
  poco: { map: [L, ...Array(10).fill(V), '#..P...................................#', ...Array(5).fill('#########..#####..#################..###')], blocks: [[5, 10], [13, 10], [22, 10]], plates: [[12, 11, 2, 0]], gates: [{ x: 30, y: 6, w: 1, h: 6, g: 0 }], abrao: 1 },
  andar: { map: [L, V, V, V, V, V, '#...................................####', '#...................................#...', '#..P..........................H.....#...', '#.........k...................H.....G...', '#..Q............Z....K........H.....G...', '#############################..#########', '#############################..#########'], doors: [{ s: 'L', a: 8, b: 10, p: [3, 8], to: 'x', d: 0 }, { s: 'R', a: 7, b: 10, p: [37, 10], to: 'x', d: 0 }, { s: 'D', a: 29, b: 30, p: [28, 10], to: 'y', d: 0 }], tz: 120 }
};
const rng = s => () => { s = (s * 1103515245 + 12345) % M; return s / M; };
for (const [id, def] of Object.entries(salas)) for (let k = 0; k < 6; k++) {
  const r = rng(id.length * 7919 + k * 104729 + 17), d = Object.assign({ id, doors: [] }, def, k === 5 ? { dash: 0 } : {}), { room, p } = setup(d, { from: undefined }), inputs = [], hs = []; let h = 7;
  while (inputs.length < 900 && !p.dead && !p.exited) {
    const i = { x: Math.floor(r() * 3) - 1, y: r() < 0.6 ? 0 : r() < 0.5 ? -1 : 1, jump: r() < 0.45, dash: r() < 0.2, grab: r() < 0.35, use: r() < 0.2 }, n = 1 + Math.floor(r() * 22);
    for (let j = 0; j < n && !p.dead && !p.exited; j++) { const ev = []; Phys.step(room, p, i, ev); if (!p.dead) Phys.stepObjects(room, p, ev, true); inputs.push(i); h = mix(h, Phys.sig(room, p)); hs.push(h); }
  }
  cases.push({ id: id + '#' + k, def: d, i: rle(inputs), h: hs, door: d.doors.length ? 0 : -1, dash: d.dash === 0 ? 0 : 1, last: Phys.sig(room, p) });
}
// ---------- rotas gravadas das salas da torre: ida, volta, retomada, palavra deixada para depois, desvio para a sala escondida ----------
const F = path.join(__dirname, 'solutions.json'), SOL = fs.existsSync(F) ? JSON.parse(fs.readFileSync(F)) : {}, { FLOORS } = require('./levels.js');
for (const f of FLOORS) for (const def of f.rooms) {
  const S = SOL[def.id]; if (!S || !S.i) continue; let pg = null, pv = null;
  const rotas = def.sec ? [['i', { from: 0, to: 0, dash: def.late }]] : [['i', { from: 0, to: 1 }], ['v', { from: 1, to: 0, dash: def.gain }], ['n', { from: 0, to: 1, dash: def.gain }], ['r', { from: 1, to: 1 }], ['p', { from: 0, to: 1, dash: 1 }], ['s', { from: 0, to: 2, dash: 1 }]];
  for (const [k, o] of rotas) {
    if (!S[k]) continue; if (k !== 'i') o.pg = k === 'n' ? pv : pg; let h = 7; const v = replay(def, unrle(S[k]), o, (room, p) => { h = mix(h, Phys.sig(room, p)); }); if (k === 'i') { if (!v.exited) break; pg = progOf(v.room); } if (k === 'v') pv = progOf(v.room);
    cases.push({ id: def.id + ' ' + k, room: def.id, i: S[k], hf: h, door: o.from, pg: o.pg || null, dash: def.dash === 0 && !o.dash ? 0 : 1, ok: !!v.exited });
  }
}
fs.writeFileSync(out, JSON.stringify(cases)); console.log(cases.length + ' casos em ' + out);
