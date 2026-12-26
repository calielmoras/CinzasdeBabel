// Verificador de mapas e de texto: espinho preso em algo, gente e lâmpada em chão firme, uma entrada só, portas costuradas, palavras e murais no lugar, pouca gente falando.
// Uso: node tools/lint.js   (sai com 1 se achar problema)
const { FLOORS, BY, problems } = require('./levels.js'), LAMPS = require('./lamps.json'), ST = require('./story.js'); let bad = 0, n = 0, area = 0, lamps = 0, words = 0; const ids = new Set(), murals = new Set();
for (const f of FLOORS) for (const r of f.rooms) {
  const m = r.map, W = m[0].length, H = m.length, at = (x, y) => (m[y] || '')[x] || '#', firm = c => '#p=ABCHZ12'.includes(c), B = (k, x, y) => { bad++; console.log(r.id, k, x + ',' + y); }; n++; area += W * H / 920;
  if (ids.has(r.id)) B('sala repetida', 0, 0); ids.add(r.id); if (m.some(l => l.length !== W)) B('linha de outra largura', 0, 0); if (W < 40 || H < 23) B('menor que a tela', W, H);
  if (m.join('').split('P').length > 2) B('mais de um P', 0, 0); if (!r.doors.length && !r.final) B('sala sem porta', 0, 0);
  for (const d of r.doors) if (!firm(at(d.p[0], d.p[1] + 1)) || firm(at(d.p[0], d.p[1]))) B('porta ' + (d.s || '-') + ' não deixa ficar em pé', d.p[0], d.p[1]);
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const c = at(x, y); if (c === '*') words++;
    if (c === '^' && !firm(at(x, y + 1)) || c === 'v' && !firm(at(x, y - 1)) || c === '<' && !firm(at(x + 1, y)) || c === '>' && !firm(at(x - 1, y))) B('espinho solto', x, y);
    if ('NES'.includes(c) && !firm(at(x, y + 1)) && !(r.gates || []).some(g => x >= g.x && x < g.x + g.w && y + 1 === g.y)) B(c + ' sem chão', x, y);
    if (c === 'L') { lamps++; for (const k of [-1, 0, 1]) if (!firm(at(x + k, y + 1)) || firm(at(x + k, y))) B('lâmpada sem apoio de três blocos', x, y); for (const i of [-1, 0, 1]) for (const j of [-1, 0]) if ('^v<>'.includes(at(x + i, y + j))) B('lâmpada junto de espinho', x, y); }
  }
  for (const w of r.who || []) for (const x of [].concat(w[1])) { let y = w[2] === undefined ? H - 1 : w[2]; if (x < 0) continue; while (y > 0 && at(x, y) === '#') y--;      // o jogo também sobe até sair do chão
     if (!firm(at(x, y + 1))) B(w[0] + ' sem chão', x, y); if ('#p'.includes(at(x, y)) || '#p'.includes(at(x, y - 1))) B(w[0] + ' dentro da parede', x, y); }
  if (r.mural) { murals.add(r.mural.n); for (let y = r.mural.y; y < r.mural.y + 7; y++) for (let x = r.mural.x; x < r.mural.x + 12; x++) if ('#p'.includes(at(x, y))) { B('mural atrás de parede', x, y); y = 99; break; } }
}
// portas em par, do mesmo tamanho e encostadas; salas do andar sem uma em cima da outra no mapa
for (const f of FLOORS) f.rooms.forEach((r, i) => {
  const cai = (x, y) => { bad++; console.log(r.id, x, y); }, W = r.map[0].length, H = r.map.length;
  r.doors.forEach((d, k) => { const o = d.to && BY[d.to], q = o && o.doors[d.d]; if (!d.to) return; if (!q || q.to !== r.id || o.doors[d.d] === d) return cai('porta sem par para', d.to);
    if ('LR'.includes(d.s)) { if (r.at[1] + d.b !== o.at[1] + q.b) cai('degrau na porta para', d.to); if ((d.s === 'R' ? r.at[0] + W : r.at[0]) !== (d.s === 'R' ? o.at[0] : o.at[0] + o.map[0].length)) cai('vão entre a sala e', d.to); } });
  for (const o of f.rooms.slice(i + 1)) if (Math.min(r.at[0] + W, o.at[0] + o.map[0].length) > Math.max(r.at[0], o.at[0]) && Math.min(r.at[1] + H, o.at[1] + o.map.length) > Math.max(r.at[1], o.at[1])) cai('em cima de', o.id);
});
for (let k = 1; k <= 8; k++) if (!murals.has(k)) { bad++; console.log('falta o mural', k); }
for (const k in LAMPS) if (!ids.has(k)) { bad++; console.log('lâmpada em sala que não existe', k); }
// texto: as catorze vozes além de Dag, pouca fala antes da torre, só sete cenas abrem sozinhas, condições e retratos que existem, ninguém cita quem saiu da história
const pal = t => t.split(/\s+/).filter(Boolean).length, falam = new Set(), regra = (ok, ...k) => { if (!ok) { bad++; console.log('texto:', ...k); } }; let txt = 0;
const cond = c => c.split('&').every(k => k === '#0' || k === '#1' || (/^!?@/.test(k) ? k.replace(/^!?@/, '') in ST.DIALOGS : /^\w+=\d$/.test(k)));
const fala = q => { const [quem, humor] = q[0].split(':'); if (quem && quem !== '*') { falam.add(quem); regra(quem in ST.FACE && (!humor || (ST.MOODS[quem] || []).includes(humor)), 'sem retrato:', q[0]); } if (q[2] !== undefined) regra(cond(q[2]), 'condição que não existe:', q[2]); };
const conta = l => l.forEach(q => { if (q[0] === '?') q[2].forEach(o => { txt += pal(o[0]); conta(o[1]); }); else { fala(q); txt += pal(q[1]); } });
Object.values(ST.DIALOGS).forEach(conta); falam.delete('DAG'); const falas = txt, dicas = pal(Object.values(ST.HINTS).join(' ')), tudo = JSON.stringify([ST.DIALOGS, ST.HINTS, ST.PEOPLE.map(q => [q.name, q.steps]), ST.ENDING, ST.ENDING_ALL, ST.ENDING_SOME]);
regra([...falam].sort().join() === 'ABRÃO,ADINA,ARFAXADE,HÉBER,ISCÁ,NAOR,OFIR,PELEGUE,REÚ,SALÁ,SEM,SERUGUE,TERÁ,TORRE', 'quem fala mudou:', [...falam].join()); regra(ST.DIALOGS.acordar.length <= 13, 'caixas demais antes da torre:', ST.DIALOGS.acordar.length);
regra(falas + dicas <= 4150, 'palavras demais:', falas + dicas); for (const k in ST.DIALOGS) regra(ST.DIALOGS[k].filter(q => !/^!@/.test(q[2] || '')).length <= 17, 'conversa comprida demais:', k);
for (const l of ST.ENDING) regra(!l[1] || cond(l[1]), 'condição que não existe no final:', l[1]);
for (const id in ST.FIRES) { const r = BY[id]; regra(r && r.map.join('').includes('N'), 'não há fogueira em', id); }
regra(!Object.keys(ST.DIALOGS).some(k => !['luta', 'rende'].includes(k) && ST.DIALOGS[k].some(q => q[0].startsWith('SEM'))), 'Sem só aparece no final'); regra(!Object.keys(ST.DIALOGS).some(k => k !== 'cume' && ST.DIALOGS[k].some(q => q[0].startsWith('TORRE'))), 'a torre só fala no cume'); for (const k in ST.PERTO) regra(ST.TALK[k] && ST.AUTO.includes(ST.PERTO[k]), 'quem puxa conversa sem ter o que dizer:', k); regra(!/piche|barco|dilúvio|\barca\b/i.test(tudo), 'sobrou o barco ou o piche');
regra(ST.AUTO.join() === 'acordar,voz,ofir5,sala8,luta,rende,cume', 'cenas que abrem sozinhas:', ST.AUTO.join());
for (const nome of ['Hadassa', 'Zimri', 'Tirza', 'Ofer', 'Judite', 'Abner', 'Jubal', 'Boaz', 'Natã', 'Milca', 'Noa', 'Icabode', 'Lia', 'Elifaz']) regra(!new RegExp('(^|[^\\p{L}])' + nome + '(?!\\p{L})', 'u').test(tudo), 'ainda cita', nome);
if (ST.WORDS && ST.WORDS.length < words) { bad++; console.log('palavras no mapa', words, 'mas só', ST.WORDS.length, 'na lista'); }
bad += problems.length; problems.forEach(q => console.log(q)); console.log(n, 'salas, área =', area.toFixed(1), 'telas,', lamps, 'lâmpadas,', words, 'palavras perdidas,', falas, 'palavras de conversa, problemas:', bad); process.exit(bad ? 1 : 0);
