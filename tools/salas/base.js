// Construtor das salas. Coordenadas em blocos de 8 px; a sala padrão tem 40x23 (uma tela) e borda de 2 blocos.
// Letras do mapa: # sólido  p vidrado (não se agarra)  b fundo  . vazio  ^ v < > espinhos  = mão única  C desmorona  S mola  D cristal
//  * palavra  P chegada  E Calado  R peregrino  F Sussurro  N personagem  L lâmpada (ponto de retorno)  o tocha de enfeite  j chama do impulso
//  T sino  A/B blocos do sino ou do ritmo  k chave  H porta de chave  Q placa de tempo  Z grade de tempo  K selo  G portão dos selos  1/2 sólido no escuro/no claro
const R = s => s.trim().split('\n').map(l => l.trim());
function B(id, exit, opts, fn) {
  const W = opts.w || 40, H = opts.h || 23, g = [...Array(H)].map(() => Array(W).fill('.')), def = { id, exit }, put = (k, v) => { (def[k] = def[k] || []).push(v); return api; };
  const api = {
    f(x, y, w, h, c = '#') { for (let j = y; j < y + h; j++) for (let i = x; i < x + w; i++) if (i >= 0 && i < W && j >= 0 && j < H && !(c === 'b' && g[j][i] !== '.')) g[j][i] = c; return api; },
    a(x, y, c) { g[y][x] = c; return api; },
    pit: (x, w, y = 19) => api.f(x, y + 1, w, H - y - 1).f(x, y, w, 1, '^'),      // espinhos na linha y, com base firme
    // peças: grupo g liga placas e olhos às grades, balsas, ventos e faróis de mesma cor
    blk: (x, y) => put('blocks', [x, y]),                                            // tijolo solto 2x2 (canto de cima à esquerda)
    pl: (x, y, g = 0, w = 2) => put('plates', [x, y, w, g]),                         // placa de peso (y = linha acima do chão)
    gate: (x, y, w, h, g = 0, o = {}) => put('gates', { x, y, w, h, g, ...o }),      // inv: só existe com peso; s: como fica depois de resolvida
    em: (x, y, d, g) => put('emit', g === undefined ? [x, y, d] : [x, y, d, g]), mir: (x, y, r = 0, fix = 0) => put('mirrors', [x, y, r, fix]), eye: (x, y, g = 0) => put('eyes', [x, y, g]),
    tor: (x, y, on = 0, r = 8) => put('torches', [x, y, on, r]),
    mv: o => put('movers', o), wind: o => put('winds', o), rot: (x, y, r, n, p, d = 1) => put('rotors', { x, y, r, n, p, d })
  };
  for (const k of ['movers', 'winds', 'rotors']) if (opts[k]) def[k] = opts[k].slice();
  api.f(0, 0, W, 2).f(0, H - 2, W, 2).f(0, 0, 2, H).f(W - 2, 0, 2, H);
  fn(api);
  def.map = g.map(r => r.join(''));
  return Object.assign({}, opts, def);
}
// lâmpada pendurada desce até o chão
function dropLamps(r) {
  const g = r.map.map(l => l.split(''));
  for (let y = 0; y < g.length; y++) for (let x = 0; x < g[0].length; x++) if (g[y][x] === 'L') { let k = y; while (g[k + 1] && '.b'.includes(g[k + 1][x])) k++; if (k !== y && g[k + 1] && '#p='.includes(g[k + 1][x])) { g[y][x] = '.'; g[k][x] = 'l'; } }
  r.map = g.map(l => l.join('').replace(/l/g, 'L'));
}
const scan = (map, c) => { const o = []; map.forEach((l, y) => [...l].forEach((q, x) => { if (q === c) o.push([x, y]); })); return o; };
// espelha a sala inteira: andares alternados sobem em zigue-zague
function flip(r) {
  const W = r.map[0].length, sw = { '<': '>', '>': '<' }, X = x => W - 1 - x, XW = (x, w) => W - x - w, oldK = scan(r.map, 'K');
  r.map = r.map.map(l => [...l].reverse().map(c => sw[c] || c).join(''));
  if (r.order) { const nk = scan(r.map, 'K'), m = oldK.map(([x, y]) => nk.findIndex(q => q[0] === X(x) && q[1] === y)); r.order = r.order.map(i => m[i]); }
  r.exit = { right: 'left', left: 'right' }[r.exit] || r.exit;
  const map = (k, fn) => { if (r[k]) r[k] = r[k].map(fn); };
  map('movers', m => ({ ...m, x: XW(m.x, m.w), dx: -(m.dx || 0) })); map('winds', q => ({ ...q, x: XW(q.x, q.w), ...(q.fx ? { fx: -q.fx } : {}) })); map('rotors', q => ({ ...q, x: X(q.x), d: -(q.d || 1) }));
  map('blocks', q => [XW(q[0], 2), q[1]]); map('plates', q => [XW(q[0], q[2]), q[1], q[2], q[3]]); map('gates', q => ({ ...q, x: XW(q.x, q.w) }));
  map('emit', q => [X(q[0]), q[1], { R: 'L', L: 'R' }[q[2]] || q[2], ...q.slice(3)]); map('mirrors', q => [X(q[0]), q[1], 1 - q[2], q[3]]); map('eyes', q => [X(q[0]), q[1], q[2]]); map('torches', q => [X(q[0]), ...q.slice(1)]);
  for (const k of ['way', 'vway', 'sway', 'nway']) map(k, q => Array.isArray(q) ? (q[0] === 'b' || q[0] === 'p' ? [q[0], q[1], W - 2 - q[2], ...q.slice(3)] : typeof q[0] === 'number' ? [X(q[0]), ...q.slice(1)] : q) : q);
  if (r.clue) r.clue = [XW(r.clue[0], Math.ceil((r.order.length * 17 + 2) / 8)), r.clue[1]];
  if (r.mural) r.mural = { ...r.mural, x: XW(r.mural.x, r.mural.w) };
  if (r.hole !== undefined) r.hole = XW(r.hole, r.holew || 3);
  if (r.ret) r.ret = [X(r.ret[0]), r.ret[1]];
  return r;
}
module.exports = { B, R, flip, dropLamps, scan };
