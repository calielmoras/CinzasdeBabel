// Escolhe onde ficam as lâmpadas (pontos de retorno) e prova que dá para terminar a sala a partir de cada uma, com o progresso que se tem ao chegar.
// Regras: só em sala maior que uma tela; chão firme de três blocos; longe da entrada, de espinho, brasa, vento, grade, placa, tijolo e peregrino; nunca duas coladas.
// Uso: node tools/lampadas.js [ids] [--so-conferir] [--tentar=x,y;x,y] [--nos=N]   (grava tools/lamps.json, menos quando só confere ou tenta)
const fs = require('fs'), path = require('path'), F = path.join(__dirname, 'lamps.json');
const { FLOORS } = require('./levels.js'), Sv = require('./solve.js'), SOL = require('./solutions.json'), T = 8, args = process.argv.slice(2), only = args.filter(a => !a.startsWith('--')), check = args.includes('--so-conferir');
const NOS = +((args.find(a => a.startsWith('--nos=')) || '').slice(6)) || 0, TENTAR = (args.find(a => a.startsWith('--tentar=')) || '').slice(9);
let folga = 0;                                                 // segunda passada, mais perto das coisas, só para sala longa que ficou sem nenhuma
const near = (x, y, q, m) => x >= q.x - m && x < q.x + q.w + m && y >= q.y - m && y < q.y + q.h + m;
function places(r, tr) {                                       // onde a rota pisa e cabe uma lâmpada
  const m = r.map, at = (x, y) => (m[y] || '')[x] || '#', firm = c => c === '#' || c === '=' || c === 'p', free = c => '.b*P'.includes(c), out = [], seen = {}, P = r.doors[0].p;
  const bad = (x, y) => {
    for (let i = -1; i <= 1; i++) if (!firm(at(x + i, y + 1)) || !free(at(x + i, y)) || !free(at(x + i, y - 1))) return 1;
    for (let i = -2 + folga; i <= 2 - folga; i++) for (let j = -2; j <= 1; j++) if ('^v<>'.includes(at(x + i, y + j))) return 1;
    if (Math.hypot(x - P[0], y - P[1]) < 13 - 5 * folga) return 1; const D = r.doors[1]; if (D && Math.hypot(x - D.p[0], y - D.p[1]) < 5) return 1;
    for (const q of r.rotors || []) if (Math.hypot(q.x - x, q.y - y) < q.r + 2 - folga) return 1;
    for (const q of r.winds || []) if (near(x, y, q, 1 - folga)) return 1; for (const q of r.gates || []) if (near(x, y, q, 1)) return 1; for (const q of r.plates || []) if (near(x, y, { x: q[0], y: q[1], w: q[2], h: 1 }, 1 - folga)) return 1;
    for (const q of r.movers || []) { const a = Math.min(0, q.dx || 0), b = Math.min(0, q.dy || 0); if (near(x, y, { x: q.x + a, y: q.y + b, w: q.w + Math.abs(q.dx || 0), h: 1 + Math.abs(q.dy || 0) }, 1)) return 1; }
    for (const q of r.blocks || []) if (near(x, y, { x: q[0], y: q[1], w: 2, h: 2 }, 1)) return 1; for (const q of [...(r.mirrors || []), ...(r.torches || [])]) if (Math.abs(q[0] - x) < 2 && Math.abs(q[1] - y) < 2) return 1;
    for (let k = -14 + 5 * folga; k <= 14 - 5 * folga; k++) if ('ER'.includes(at(x + k, y)) || 'QTkZKN'.includes(at(x + k, y)) && Math.abs(k) < 2) return 1; return 0;
  };
  tr.forEach((q, i) => { if (!q.g || q.tz > 0) return; const x = Math.floor((q.x + 3) / T), y = Math.floor((q.y + 10) / T), k = x + ',' + y; if (!bad(x, y)) { if (seen[k]) seen[k].i = i; else out.push(seen[k] = { x, y, i }); } }); return out;
}
function proof(r, tr, q, nos = NOS) {
  let best = 0; const d = s => Math.hypot(s.x + 3 - q.x * T - 4, s.y + 6 - q.y * T - 4); tr.forEach((s, i) => { if (d(s) <= d(tr[best]) + 0.01) best = i; }); const s = tr[best];
  const o = { from: { x: q.x * T + 1, y: (q.y + 1) * T - 11, pg: s.pg, wi: s.wi, w: s.w }, to: 1, way: r.way, dash: r.gain && best > tr.findIndex(e => e.ev.includes('gain')) ? 1 : 0, nodes: nos || (folga ? 20000 : 16000), fine: false };
  if (!r.segs) return Sv.solveRoom(r, o);
  let pre = []; o.adv = 1; o.nodes = nos || 40000;                    // sala longa: um trecho de cada vez, como na prova da sala
  for (const stop of r.segs.filter(k => k > s.wi)) { const z = Sv.solveRoom(r, Object.assign({}, o, { pre, stop })); if (!z.solved) return z; pre = z.inputs; }
  return Sv.solveRoom(r, Object.assign({}, o, { pre }));
}
const old = fs.existsSync(F) ? JSON.parse(fs.readFileSync(F)) : {}, out = {}; let bad = 0;
for (const f of FLOORS) for (const r of f.rooms) {
  if (only.length && !only.includes(r.id)) continue; if (!r.doors[1] || r.boss || r.final || r.safe || !SOL[r.id]) { out[r.id] = []; continue; }
  const W = r.map[0].length, H = r.map.length, flip = f.flip && r.flip0 !== 0, X = x => flip ? W - 1 - x : x, tr = Sv.trace(r, Sv.unrle(SOL[r.id].i), { way: r.way }).out, n = tr.length; out[r.id] = [];
  if (check || TENTAR) { for (const [x, y] of TENTAR ? TENTAR.split(';').map(q => q.split(',').map(Number)) : old[r.id] || []) { let s = proof(r, tr, { x: X(x), y }); if (!s.solved && !NOS) s = proof(r, tr, { x: X(x), y }, 80000); if (!s.solved) bad++;      // antes de reprovar, procura com mais fôlego
    console.log(r.id.padEnd(6), `lâmpada ${x},${y}`.padEnd(16), s.solved ? `termina em ${s.frames}q` : 'SEM SAÍDA'); } continue; }
  if (W * H < 1200 || n < 300) continue;
  const want = Math.min(4, Math.max(1, Math.round(n / 270) - 1)); let got = [], C = [], no = 0;
  for (folga = 0; folga < (n >= 400 ? 2 : 1) && !got.length; folga++) {
    C = places(r, tr); const fail = new Set();
    for (let k = 1; k <= want; k++) {
      const goal = n * k / (want + 1), S = C.filter(q => !fail.has(q) && Math.abs(q.i - goal) < n / (want + 1) * (folga ? 0.75 : 0.6) && got.every(g => Math.hypot(g.x - q.x, g.y - q.y) >= 12)).sort((a, b) => Math.abs(a.i - goal) - Math.abs(b.i - goal));
      for (const q of S.slice(0, folga ? 5 : 6)) { const s = proof(r, tr, q); if (s.solved) { got.push(q); break; } fail.add(q); no++; }
    }
  }
  out[r.id] = got.sort((a, b) => a.i - b.i).map(q => [X(q.x), q.y]); console.log(r.id.padEnd(6), `${W}x${H} rota ${n}q, queria ${want}, lugares ${C.length}${folga > 1 ? ' (folga)' : ''}:`, JSON.stringify(out[r.id]), got.map(q => Math.round(q.i / n * 100) + '%').join(' '), no ? 'recusadas ' + no : '');
}
if (!check && !TENTAR) { const o = Object.assign({}, old, out), ids = FLOORS.flatMap(f => f.rooms.map(r => r.id)); fs.writeFileSync(args.find(a => a.startsWith('--saida=')) ? args.find(a => a.startsWith('--saida=')).slice(8) : F, '{\n' + ids.filter(i => o[i]).map(i => JSON.stringify(i) + ': ' + JSON.stringify(o[i])).join(',\n') + '\n}\n'); }
process.exit(bad ? 1 : 0);
