// Verificador de mapas: espinho preso em algo, gente e lâmpada em chão firme, uma entrada só, portas costuradas, palavras e murais no lugar.
// Uso: node tools/lint.js   (sai com 1 se achar problema)
const { FLOORS, problems } = require('./levels.js'), LAMPS = require('./lamps.json'), ST = require('./story.js'); let bad = 0, n = 0, area = 0, lamps = 0, words = 0; const ids = new Set(), murals = new Set();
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
for (let k = 1; k <= 8; k++) if (!murals.has(k)) { bad++; console.log('falta o mural', k); }
for (const k in LAMPS) if (!ids.has(k)) { bad++; console.log('lâmpada em sala que não existe', k); }
if (ST.WORDS && ST.WORDS.length < words) { bad++; console.log('palavras no mapa', words, 'mas só', ST.WORDS.length, 'na lista'); }
bad += problems.length; problems.forEach(q => console.log(q)); console.log(n, 'salas, área =', area.toFixed(1), 'telas,', lamps, 'lâmpadas,', words, 'palavras, problemas:', bad); process.exit(bad ? 1 : 0);
