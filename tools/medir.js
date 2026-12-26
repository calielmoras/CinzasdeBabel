// Mede a torre pela rota do robô: salas, minutos sem errar e peças de quebra-cabeça. Uso: node tools/medir.js
const { FLOORS } = require('./levels.js'), SOL = require('./solutions.json');
const quadros = r => (r || []).reduce((a, q) => a + (q[6] || 1), 0), min = q => (q / 3600).toFixed(1).replace('.', ','), tem = (d, re) => (d.map || []).some(l => re.test(l));
const pecas = d => [['tijolo', d.blocks && d.blocks.length], ['luz', d.mirrors && d.mirrors.length || d.emit && d.emit.length], ['tocha', d.torches && d.torches.length], ['Abrão', d.way && d.way.includes('B')], ['ritmo', d.beat], ['pedra lenta', d.slow],
  ['ordem', d.order], ['peregrino', tem(d, /R/)], ['sino', tem(d, /T/)], ['chave', tem(d, /[kK]/)]].filter(q => q[1]).map(q => q[0]);
const andar = {}, conta = {}; let cidade = 0, escondidas = 0, ne = 0, salas = 0, com = 0, duas = 0;
for (const d of FLOORS.flatMap(f => f.rooms)) {
  const f = +d.id.split('-')[0], q = quadros((SOL[d.id] || {}).s && d.sec ? SOL[d.id].s : (SOL[d.id] || {}).i); if (!f) { cidade += q; continue; } if (!SOL[d.id]) continue;      // chefe e cume não têm rota
  salas++; const p = pecas(d); com += p.length > 0; duas += p.length > 1; for (const k of p) conta[k] = (conta[k] || 0) + 1;
  if (d.sec) { escondidas += q; ne++; } else andar[f] = (andar[f] || 0) + q;
}
const torre = Object.values(andar).reduce((a, b) => a + b, 0);
console.log(`${salas} salas de torre (${ne} escondidas), ${com} com peça de quebra-cabeça, ${duas} com duas ou mais`);
console.log('peças:', Object.entries(conta).sort((a, b) => b[1] - a[1]).map(q => q.join(' ')).join(', '));
console.log(`rota sem errar: cidade ${min(cidade)} + torre ${min(torre)} + escondidas ${min(escondidas)} = ${min(cidade + torre + escondidas)} min, sem contar a luta e as conversas`);
console.log('por andar:', Object.entries(andar).map(q => q[0] + ': ' + min(q[1])).join('  '));
