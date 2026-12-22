// Pontos de retorno (tools/lamps.json): prova que dá para terminar a sala a partir de cada lâmpada, com o progresso que se tem ao chegar nela.
// Uso: node tools/check_lamps.js [ids]
const { FLOORS } = require('./levels.js'), { solveRoom, trace } = require('./solve.js'), sols = require('./solutions.json'), LAMPS = require('./lamps.json'), T = 8;
const only = process.argv.slice(2).filter(a => !a.startsWith('--')); let bad = 0;
for (const f of FLOORS) for (const r of f.rooms) for (const [x, y] of (!only.length || only.includes(r.id)) && LAMPS[r.id] || []) {
  const tr = trace(r, sols[r.id].map(a => ({ x: a[0], y: a[1], jump: !!a[2], dash: !!a[3], grab: !!a[4] }))).out;
  const d = q => Math.hypot(q.x + 3 - x * T - 4, q.y + 6 - y * T - 4); let best = 0; tr.forEach((q, i) => { if (d(q) <= d(tr[best]) + 0.01) best = i; });
  const q = tr[best], from = { x: x * T + 1, y: (y + 1) * T - 11, pg: q.pg, wi: q.wi, w: q.w }, s = solveRoom(r, from);
  if (!s.solved) bad++;
  console.log(r.id.padEnd(5), `lâmpada ${x},${y}`.padEnd(15), `rota passa a ${(d(q) / T).toFixed(1)} blocos, em ${(best / tr.length * 100).toFixed(0)}% do trajeto`, s.solved ? `OK termina em ${s.frames}q` : 'SEM SAÍDA');
}
process.exit(bad ? 1 : 0);
