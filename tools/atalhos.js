// Procura atalho: tira uma peça de cada vez (tijolos, Abrão, espelhos e tochas, pedra lenta, peregrinos, pausa do ritmo) e vê se ainda dá para sair.
// Três buscas por peça: direta (corre para a saída), larga (abre o leque) e com o roteiro da solução, só que sem os passos daquela peça.
// "ATALHO" numa peça que a sala não pede é esperado (Abrão anda junto em quase todas). Sala escondida: a saída é a própria entrada, com a palavra na mão.
// Uso: node tools/atalhos.js ids... [--n=20000] [--rota]  ·  node tools/atalhos.js --prova (a busca acusa um atalho proposital?)
const { BY } = require('./levels.js'), { solveRoom, rle } = require('./solve.js');
const args = process.argv.slice(2), N = +(args.find(a => a.startsWith('--n=')) || '--n=20000').slice(4);
const sem = (d, c) => d.map.map(l => l.replace(new RegExp(c, 'g'), '.'));
function pecas(d) {                                          // [nome, sala sem a peça, passos do roteiro que somem, conserta o roteiro]
  const V = [], b = g => g[0] === 'b';
  if (d.blocks && d.blocks.length) { V.push(['sem tijolos', { ...d, blocks: [] }, b]); if (d.blocks.length > 1) d.blocks.forEach((_, i) => V.push(['sem o tijolo ' + i, { ...d, blocks: d.blocks.filter((q, j) => j !== i) }, g => b(g) && g[1] === i, g => b(g) && g[1] > i ? ['b', g[1] - 1, ...g.slice(2)] : g])); }
  if (d.abrao) V.push(['sem Abrão', { ...d, abrao: 0 }, g => g === 'B']);
  if (d.mirrors || d.torches) V.push(['sem girar/acender', { ...d, mirrors: (d.mirrors || []).map(q => [q[0], q[1], q[2], 1]) }, g => g === 'M' || g === 'A']);
  if (d.slow) V.push(['sem pedra lenta', { ...d, slow: 0 }, () => false]);
  if (d.map.some(l => l.includes('T'))) V.push(['sem sino', { ...d, map: sem(d, 'T') }, () => false]);
  if (d.map.some(l => l.includes('R'))) V.push(['sem peregrinos', { ...d, map: sem(d, 'R') }, g => g[0] === 'p' || g[0] === 'f']);
  if (d.beat && d.beatg !== undefined) V.push(['sem parar o ritmo', { ...d, beatg: undefined }, () => false]);
  return V;
}
function procura(d, conta = console.log) {
  const achou = {};
  for (const [nome, q, some, conserta] of pecas(d)) for (const jeito of d.way ? ['direta', 'larga', 'roteiro'] : ['direta', 'larga']) {
    const t = Date.now(), guiada = jeito === 'roteiro', so = g => !some(g) && g[0] !== 'on' && g[0] !== 'off', way = guiada ? d.way.filter(so).map(conserta || (g => g)).filter(g => d.sec || g !== 'W') : d.sec ? ['W'] : [], n = guiada ? Math.round(N * 0.8) : N;
    const r = solveRoom(d.sec ? q : { ...q, noword: 1 }, { from: 0, to: d.sec ? 0 : 1, way, nowords: d.sec ? 0 : 1, dash: d.late, margins: [0], nodes: n, wg: jeito === 'larga' ? 1.4 : 0.3, canUse: !guiada && nome !== 'sem girar/acender' && !!(q.abrao || q.mirrors || q.torches) });
    if (r.solved) achou[nome] = 1;
    conta(d.id.padEnd(6), `${nome} (${jeito})`.padEnd(30), r.solved ? `ATALHO em ${r.frames}q` : `fechada (${r.nodes} nós${r.nodes < n ? ', tudo visto' : ''}${guiada ? ', etapa ' + r.best.wi + '/' + r.way.length : ''})`, (Date.now() - t) + 'ms');
    if (r.solved && args.includes('--rota')) conta(JSON.stringify(rle(r.inputs)));
  }
  return achou;
}
if (args.includes('--prova')) {                              // o mesmo tijolo diante de um degrau de três linhas (sobe-se pulando) e de um de cinco (só com o tijolo)
  const sala = h => ({ id: 'deg' + h, dash: 0, w: 40, h: 23, blocks: [[12, 17]], way: [['b', 0, 22]], doors: [{ s: 'L', a: 15, b: 18, p: [3, 18], to: 'x', d: 0 }, { s: 'R', a: 15 - h, b: 18 - h, p: [37, 18 - h], to: 'y', d: 0 }],
    map: Array.from({ length: 23 }, (_, y) => Array.from({ length: 40 }, (_, x) => y < 2 || y > 18 ? '#' : x === 0 ? (y > 14 ? '.' : '#') : x === 39 ? (y < 19 - h && y > 14 - h ? '.' : '#') : x === 3 && y === 18 ? 'P' : x >= 24 && y >= 19 - h ? (x === 24 ? 'p' : '#') : '.').join('')) });
  const inteira = h => { const r = solveRoom({ ...sala(h), noword: 1 }, { from: 0, to: 1, way: sala(h).way, nowords: 1, nodes: 12000 }); console.log('com o tijolo, degrau de', h, r.solved ? `sai em ${r.frames}q` : 'não sai'); return r.solved; }, baixo = procura(sala(3)), alto = procura(sala(5)), ok = inteira(3) && inteira(5) && baixo['sem tijolos'] && !alto['sem tijolos'];
  console.log(ok ? 'certo: acusa o degrau baixo e só ele' : 'ERRADO: a busca de atalhos não distingue as duas salas'); process.exit(ok ? 0 : 1);
}
for (const id of args.filter(a => !a.startsWith('--'))) if (BY[id]) procura(BY[id]); else console.log(id, 'não existe');
