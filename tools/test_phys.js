// Uma prova por regra da física nova, em salas mínimas. Uso: node tools/test_phys.js [filtro]
const Phys = require('./phys.js'), { T } = Phys;
const only = process.argv[2] || ''; let ok = 0, bad = 0;
const N = { x: 0, y: 0, jump: false, dash: false, grab: false, use: false };
// mapa em ASCII; a borda não é acrescentada
function sala(rows, o = {}) {
  const def = Object.assign({ id: 't', map: rows, doors: [] }, o), room = Phys.makeRoom(def); Phys.resetRoomState(room);
  const p = Phys.makePlayer(room), log = [];
  const run = (n, i = {}) => { for (let k = 0; k < n && !p.dead && !p.exited; k++) { const ev = [], j = typeof i === 'function' ? i(k) : i; Phys.step(room, p, Object.assign({}, N, j), ev); if (!p.dead) Phys.stepObjects(room, p, ev, true); log.push(...ev); } return api; };
  const api = { room, p, log, run, use: () => run(1, { use: true }).run(1), at: (tx, ty) => { p.x = tx * T + 1; p.y = (ty + 1) * T - p.h; p.vx = p.vy = 0; return api; } };
  return api;
}
function t(name, fn) { if (!name.includes(only)) return; try { const r = fn(); if (r === true) { ok++; console.log('  ok     ' + name); } else { bad++; console.log('  FALHOU ' + name + '  ->', r); } } catch (e) { bad++; console.log('  ERRO   ' + name + '  ->', e.message.split('\n')[0]); } }
const eq = (a, b, m) => JSON.stringify(a) === JSON.stringify(b) ? true : `${m || ''} obtido ${JSON.stringify(a)}, esperado ${JSON.stringify(b)}`;
const all = (...q) => q.find(x => x !== true) || true;
const S = '########################';                               // 24 colunas
const chao = (l, o) => sala([S, '#......................#', '#......................#', '#......................#', '#......................#', l, S], o);

console.log('PORTAS');
const corredor = { doors: [{ s: 'L', a: 3, b: 5, p: [1, 5], to: 'x', d: 1 }, { s: 'R', a: 3, b: 5, p: [22, 5], to: 'y', d: 0 }] };
const cor = [S, S, S, '........................', '........................', '.P......................', S];
t('sai pela direita pela porta 1', () => { const s = sala(cor, corredor).run(200, { x: 1 }); return all(eq(s.p.exited, true), eq(s.p.door, 1)); });
t('sai pela esquerda pela porta 0, sem morrer', () => { const s = sala(cor, corredor).run(60, { x: -1 }); return all(eq(s.p.exited, true), eq(s.p.door, 0), eq(s.p.dead, false)); });
t('sem porta, a borda do mapa é parede', () => { const s = sala(cor, { doors: [corredor.doors[1]] }).run(60, { x: -1 }); return all(eq(s.p.exited, false), s.p.x >= 0 || 'x=' + s.p.x); });
t('nasce na porta escolhida, virada para dentro', () => { const r = Phys.makeRoom(Object.assign({ id: 't', map: cor }, corredor)), p = Phys.makePlayer(r, 1); return all(eq(p.x, 22 * T + 1), eq(p.facing, -1)); });
const poco = ['####..##################', '#......................#', '#......................#', '#..........P...........#', '############...#########', '############...#########'];
const vaos = { doors: [{ s: 'D', a: 12, b: 14, p: [11, 3], to: 'x', d: 1 }, { s: 'U', a: 4, b: 5, p: [6, 3], to: 'y', d: 0 }] };
t('cair pelo vão do chão é sair, não morrer', () => { const s = sala(poco, vaos).run(120, { x: 1 }); return all(eq(s.p.exited, true), eq(s.p.door, 0), eq(s.p.dead, false)); });
t('sai pelo vão do teto', () => { const s = sala(poco, vaos); s.p.x = 4 * T + 5; s.p.y = 8; s.p.vy = -3; s.run(20, { jump: true }); return all(eq(s.p.exited, true), eq(s.p.door, 1)); });

console.log('IMPULSO APRENDIDO');
t('sem impulso, X não faz nada', () => { const s = chao('#.P....................#', { dash: 0 }).run(5, { x: 1, dash: true }); return all(eq(s.log.includes('dash'), false), eq(s.p.maxDashes, 0)); });
t('a chama ensina o impulso', () => { const s = chao('#.P...j................#', { dash: 0 }).run(40, { x: 1 }); return all(eq(s.log.includes('gain'), true), eq(s.p.maxDashes, 1), eq(s.p.dashes, 1)); });
t('o cristal empresta um impulso a quem não aprendeu', () => { const s = chao('#.P...D................#', { dash: 0 }).run(30, { x: 1 }); const d = s.p.dashes; s.run(1, { x: 1, dash: true }); return all(eq(d, 1), eq(s.log.includes('dash'), true), eq(s.p.dashes, 0), eq(s.p.maxDashes, 0)); });
t('gasto o impulso do cristal, o chão não devolve outro', () => { const s = chao('#.P...D................#', { dash: 0 }).run(30, { x: 1 }).run(1, { x: 1, dash: true }).run(60); return all(eq(s.p.onGround, true), eq(s.p.dashes, 0)); });

console.log('TIJOLO SOLTO');
t('empurra a 0,8 px por quadro', () => { const s = chao('#.P....................#', { blocks: [[4, 4]] }); s.run(10, { x: 1 }); const x = s.room.blocks[0].x, d = s.run(50, { x: 1 }).room.blocks[0].x - x; return all(eq(d, 40), eq(s.p.x + 6, s.room.blocks[0].x)); });
t('para na parede', () => { const s = chao('#.P....................#', { blocks: [[17, 4]] }); s.at(15, 5).run(120, { x: 1 }); return eq(s.room.blocks[0].x, 20 * T); });
t('puxa segurando Agarrar', () => { const s = chao('#.P....................#', { blocks: [[10, 4]] }); s.at(9, 5).run(4, { x: 1, grab: true }); const x = s.room.blocks[0].x; s.run(40, { x: -1, grab: true }); const d = x - s.room.blocks[0].x; return all(d >= 26 && d <= 29 || 'andou ' + d, eq(s.p.facing, 1), eq(s.p.x + 6, s.room.blocks[0].x)); });
t('sem Agarrar, andar para trás larga o tijolo', () => { const s = chao('#.P....................#', { blocks: [[10, 4]] }); s.at(9, 5).run(4, { x: 1 }); const x = s.room.blocks[0].x; s.run(20, { x: -1 }); return eq(s.room.blocks[0].x, x); });
t('cai da beirada e cobre o espinho', () => { const s = sala([S, '#......................#', '#......................#', '#.P....................#', '########^^^.############', '########################'], { blocks: [[5, 2]] }); s.run(90, { x: 1 }); const b = s.room.blocks[0]; return all(eq(b.y + 16, 5 * T), eq(s.p.dead, false)); });
t('dá para ficar em cima', () => { const s = chao('#.P....................#', { blocks: [[6, 4]] }); s.p.x = 6 * T + 4; s.p.y = 10; s.run(60); return all(eq(s.p.y + 11, 4 * T), eq(s.p.onGround, true)); });
t('não anda com outro tijolo em cima', () => { const s = chao('#.P....................#', { blocks: [[5, 4], [5, 2]] }); s.run(60, { x: 1 }); return eq(s.room.blocks.map(b => b.x), [40, 40]); });
t('caindo, para na cabeça de Dag', () => { const s = chao('#.P....................#', { blocks: [[3, 1]] }); s.at(3, 5).run(60); return all(eq(s.p.dead, false), eq(s.room.blocks[0].y + 16, s.p.y)); });
t('tijolo perdido no vão volta ao lugar', () => { const s = sala(['########################', '#......................#', '#......................#', '#.P....................#', '############...#########', '############...#########'], { blocks: [[9, 2]], doors: [{ s: 'D', a: 12, b: 14, p: [11, 3], to: 'x', d: 1 }] }); s.at(7, 3).run(60, k => ({ x: k < 45 ? 1 : 0 })).run(60); return eq([s.room.blocks[0].x, s.room.blocks[0].y], [72, 16]); });
t('não sai pela porta', () => { const s = sala(cor, Object.assign({ blocks: [[18, 4]] }, corredor)); s.at(16, 5).run(200, { x: 1 }); return eq(s.room.blocks[0].x, 20 * T); });

console.log('VIDRADO');
const muro = c => [S, '#......................#', `#.........${c}${c}...........#`, `#.........${c}${c}...........#`, `#.........${c}${c}...........#`, `#.P.......${c}${c}...........#`, S];
t('parede comum se escala', () => { const s = sala(muro('#')).at(9, 5).run(3, { x: 1 }).run(60, { x: 1, y: -1, grab: true }); return s.p.y < 3 * T || 'y=' + s.p.y; });
t('vidrado não se escala', () => { const s = sala(muro('p')).at(9, 5).run(3, { x: 1 }).run(60, { x: 1, y: -1, grab: true }); return eq(s.p.y, 48 - 11); });
t('vidrado não dá salto de parede', () => { const s = sala(muro('p')).at(9, 5).run(3, { x: 1 }).run(14, { x: 1, jump: true }).run(2, { x: 1 }).run(4, { x: 1, jump: true }); return eq(s.log.includes('walljump'), false); });

console.log('PESO E GRADE');
const comGrade = (o) => chao('#.P.......gg...........#', Object.assign({ gates: [{ x: 10, y: 1, w: 2, h: 5, g: 0 }] }, o));
const grade = ['#.........gg...........#'];
const G = o => sala([S, ...Array(4).fill(grade[0]), '#.P.......gg...........#', S], Object.assign({ gates: [{ x: 10, y: 1, w: 2, h: 5, g: 0 }], plates: [[5, 5, 2, 0]] }, o));
t('grade fechada barra', () => { const s = G({ plates: [[20, 5, 2, 0]] }).run(100, { x: 1 }); return eq(s.p.x + 6, 80); });
t('Dag na placa abre, ao sair fecha', () => { const s = G().at(5, 5).run(3); const a = s.room.gates[0].solid; s.at(2, 5).run(3); return all(eq(a, false, 'em cima'), eq(s.room.gates[0].solid, true, 'fora')); });
t('tijolo na placa mantém aberta', () => { const s = G({ blocks: [[5, 4]] }).run(5); return eq(s.room.gates[0].solid, false); });
t('duas placas do mesmo grupo: precisa das duas', () => { const s = G({ plates: [[5, 5, 2, 0], [14, 5, 2, 0]], blocks: [[5, 4]] }).run(5); const a = s.room.gates[0].solid; s.at(14, 5).run(3); return all(eq(a, true), eq(s.room.gates[0].solid, false)); });
t('grade invertida é ponte que só existe com peso', () => { const s = G({ gates: [{ x: 10, y: 1, w: 2, h: 5, g: 0, inv: 1 }] }).run(3); const a = s.room.gates[0].solid; s.at(5, 5).run(3); return all(eq(a, false), eq(s.room.gates[0].solid, true)); });
t('nunca fecha em cima de alguém', () => { const s = G({ blocks: [[5, 4]] }).run(3).at(10, 5); s.room.blocks[0].x = 17 * T; s.run(30); const a = s.room.gates[0].solid; s.at(14, 5).run(3); return all(eq(a, false), eq(s.room.gates[0].solid, true), eq(s.p.dead, false)); });
t('sala resolvida fica aberta', () => { const s = G(); s.room.solved = true; Phys.loadProg(s.room, Phys.saveProg(s.room)); s.run(3); return eq(s.room.gates[0].solid, false); });

console.log('ABRAO');
t('chega em 24 quadros e pesa na placa', () => { const s = G({ abrao: 1 }).at(5, 5).run(2).run(1, { use: true }); s.run(22); const a = s.room.abrao.m; s.run(3); const b = s.room.abrao.m; s.at(2, 5).run(5); return all(eq(a, 1), eq(b, 2), eq(s.room.gates[0].solid, false)); });
t('atende de longe, na mesma hora', () => { const s = G({ abrao: 1 }).at(5, 5).run(2).use().run(30).at(14, 5).run(2); const a = s.room.gates[0].solid; s.use().run(1); return all(eq(a, false), eq(s.room.abrao.m, 0), eq(s.room.gates[0].solid, true)); });
t('no ar não fica parado em lugar nenhum', () => { const s = G({ abrao: 1 }); s.p.y -= 12; s.use(); return eq(s.room.abrao.m, 0); });
t('no ar ainda dá para chamar de volta', () => { const s = G({ abrao: 1 }).at(5, 5).run(2).use().run(30); s.run(6, { jump: true }).use(); return eq(s.room.abrao.m, 0); });
t('a porta serve de degrau a 24 px', () => { const s = chao('#.P....................#', { abrao: 1 }).at(8, 5).run(2).use().run(30).run(30, { jump: true }).run(20); return all(eq(s.p.y + 11, 6 * T - 24), eq(s.p.onGround, true)); });
t('sem Abrão na sala, B não faz nada', () => { const s = G().at(5, 5).run(2).use().run(30); return eq(s.room.abrao.m, 0); });

console.log('LUZ FIRME');
const vazio = o => sala([S, ...Array(8).fill('#......................#'), '#.P....................#', S], o);
t('raio atravessa a sala e acende o olho', () => { const s = vazio({ emit: [[2, 4, 'R']], eyes: [[20, 4, 0]] }).run(2); return all(eq(s.room.eyes[0].on, true), eq(s.room.grp[0], true)); });
t('espelho desvia, e B gira', () => { const s = vazio({ emit: [[2, 8, 'R']], mirrors: [[12, 8, 1]], eyes: [[12, 1, 0]] }).run(2); const a = s.room.eyes[0].on; s.at(12, 9).run(2).use(); return all(eq(a, false), eq(s.room.eyes[0].on, true)); });
t('raio deitado é ponte', () => { const s = vazio({ emit: [[2, 6, 'R']] }).run(2); s.p.x = 80; s.p.y = 20; s.run(80); return all(eq(s.p.y + 11, 6 * T + 2), eq(s.p.onGround, true)); });
t('para baixo desce da ponte de luz', () => { const s = vazio({ emit: [[2, 6, 'R']] }).run(2); s.p.x = 80; s.p.y = 20; s.run(80).run(60, { y: 1 }); return eq(s.p.y + 11, 10 * T); });
t('raio em pé carrega para cima', () => { const s = vazio({ emit: [[10, 9, 'U']] }).run(2).at(10, 9).run(40); return s.p.y < 5 * T || 'y=' + s.p.y; });
t('tijolo barra a luz', () => { const s = vazio({ emit: [[2, 8, 'R']], eyes: [[20, 8, 0]], blocks: [[10, 8]] }).run(2); return eq(s.room.eyes[0].on, false); });
t('Abrão barra a luz', () => { const s = vazio({ emit: [[2, 8, 'R']], eyes: [[20, 8, 0]], abrao: 1 }).run(2); const a = s.room.eyes[0].on; s.at(10, 9).run(2).use().run(30); return all(eq(a, true), eq(s.room.eyes[0].on, false)); });
t('dois espelhos em laço não travam', () => { const s = vazio({ emit: [[2, 4, 'R']], mirrors: [[10, 4, 1], [10, 8, 0], [5, 8, 1], [5, 4, 0]] }).run(2); return true; });

console.log('RITMO');
t('alterna sozinho', () => { const s = chao('#.P......A......B......#', { beat: 40 }); const a = s.room.tog; s.run(41); const b = s.room.tog; s.run(40); return eq([a, b, s.room.tog], [false, true, false]); });
t('o peso para o ritmo', () => { const s = chao('#.P......A......B......#', { beat: 40, beatg: 0, plates: [[5, 5, 2, 0]], blocks: [[5, 4]] }).run(200); return eq(s.room.tog, false); });
t('não aparece dentro de Dag', () => { const s = chao('#.P......A......B......#', { beat: 40 }).at(16, 5).run(100); const a = s.room.tog; s.at(14, 5).run(2); return all(eq(a, false), eq(s.room.tog, true)); });

console.log('PEREGRINO');
const pg = (l, o) => chao(l, o);
t('anda na direção da luz', () => { const s = pg('#.P...............R....#').run(60); return s.room.enemies[0].x < 18 * T - 20 || s.room.enemies[0].x; });
t('para na beirada', () => { const s = sala([S, '#......................#', '#......................#', '#.................R....#', '#..............#########', '#.P............#########', S]).run(300); return all(eq(Math.floor(s.room.enemies[0].x / T), 15), eq(s.p.dead, false)); });
t('não passa por Abrão', () => { const s = pg('#.P...............R....#', { abrao: 1 }).at(8, 5).run(2).use().run(30).at(2, 5).run(200); return all(s.room.enemies[0].x >= 9 * T || s.room.enemies[0].x, eq(s.p.dead, false)); });
t('pesa na placa', () => { const s = sala([S, ...Array(4).fill(grade[0]), '#.P.......gg.....R.....#', S], { gates: [{ x: 10, y: 1, w: 2, h: 5, g: 0 }], plates: [[12, 5, 2, 0]] }).run(200, k => ({})); return s.log.includes('gopen') || 'grade não abriu'; });
t('toque mata, impulso liberta', () => { const a = pg('#.P.....R..............#').run(120); const b = pg('#.P.....R..............#').run(30).run(20, { x: 1, dash: true }); return all(eq(a.p.dead, true), eq(b.p.dead, false), eq(b.room.enemies[0].alive, false)); });
t('cai se o chão some, e pesa lá embaixo', () => { const s = sala([S, '#.P....................#', '#######................#', '#.................R....#', '#................ggg...#', '#......................#', '#......................#', S], { gates: [{ x: 17, y: 4, w: 3, h: 1, g: 0 }], plates: [[4, 1, 2, 0], [17, 6, 3, 1]] }).at(4, 1).run(60); return eq([s.room.gates[0].solid, s.room.wplates[1].on], [false, true]); });

console.log('PEDRA LENTA');
t('continua apertada pelo tempo dado, depois sobe', () => { const s = G({ slow: 60 }).at(5, 5).run(20).at(2, 5); s.run(55); const a = s.room.gates[0].solid; s.run(10); return eq([a, s.room.gates[0].solid], [false, true]); });
t('pisar de novo recomeça a conta', () => { const s = G({ slow: 60 }).at(5, 5).run(5).at(2, 5).run(50).at(5, 5).run(2).at(2, 5).run(50); return eq(s.room.gates[0].solid, false); });
t('vale para Abrão e para o tijolo', () => { const s = G({ slow: 60, blocks: [[5, 4]] }).run(5); s.room.blocks[0].x = 15 * T; s.run(50); const a = s.room.gates[0].solid; s.run(15); return eq([a, s.room.gates[0].solid], [false, true]); });

console.log('SOMBRA E CLARO');
const sh = o => chao('#.P...1..........2.....#', o);
t('no escuro, 1 é sólido e 2 não', () => { const s = sh({ torches: [[10, 5, 0, 9]] }).run(2); return eq([6, 17].map(x => Phys.isSolidTile(s.room, x, 5)), [true, false]); });
t('B acende a tocha e troca', () => { const s = sh({ torches: [[10, 5, 0, 9]] }).at(10, 5).run(2).use().run(2); return eq([6, 17].map(x => Phys.isSolidTile(s.room, x, 5)), [false, true]); });
t('a luz só chega ao raio da tocha', () => { const s = sh({ torches: [[10, 5, 1, 5]] }).run(2); return eq([6, 17].map(x => Phys.isSolidTile(s.room, x, 5)), [false, false]); });
t('não prende quem está dentro', () => { const s = sh({ torches: [[16, 5, 0, 9]] }).at(17, 5).run(2).use().run(20); const a = Phys.isSolidTile(s.room, 17, 5); s.at(12, 5).run(2); return eq([a, Phys.isSolidTile(s.room, 17, 5)], [false, true]); });

console.log('LIGADO AO PESO');
t('balsa só anda com peso', () => { const o = { movers: [{ x: 12, y: 3, w: 3, dx: 6, p: 100, g: 0 }], plates: [[5, 5, 2, 0]] }; const s = chao('#.P....................#', o).run(30); const a = s.room.movers[0].px; s.at(5, 5).run(30); const b = s.room.movers[0].px; s.at(2, 5).run(3); const c = s.room.movers[0].px; s.run(30); return all(eq(a, 96), b > 100 || b, eq(s.room.movers[0].px, c)); });
t('vento só sopra com peso', () => { const o = { winds: [{ x: 10, y: 1, w: 3, h: 5, up: 1, g: 0 }], plates: [[5, 5, 2, 0]], blocks: [] }; const a = chao('#.P....................#', o).at(11, 5).run(30); const b = chao('#.P....................#', Object.assign({}, o, { blocks: [[5, 4]] })).at(11, 5).run(30); return all(eq(a.p.onGround, true), b.p.y < 3 * T || b.p.y); });
t('sala resolvida: vento que barrava se cala, vento que ajudava fica', () => { const d = (inv) => ({ winds: [{ x: 10, y: 1, w: 3, h: 5, up: 1, g: 0, inv }], plates: [[5, 5, 2, 0]] }); const a = chao('#.P....................#', d(1)).at(11, 5), b = chao('#.P....................#', d(0)).at(11, 5); Phys.solve(a.room); Phys.solve(b.room); a.run(30); b.run(30); return all(a.p.y > 30 || 'o vento contrário ainda sopra: y=' + a.p.y, b.p.y < 30 || 'o vento a favor parou: y=' + b.p.y); });

console.log('VENDAVAL');
const vend = (o, l) => chao(l || '#.P....................#', { winds: [{ x: 6, y: 1, w: 16, h: 5, fx: -4.4 }], ...o });
t('nem correndo nem no impulso se passa contra ele', () => { const s = vend().run(400, k => ({ x: 1, dash: k % 14 < 2, jump: k % 40 < 12 })); return s.p.x < 9 * T || 'x=' + s.p.x; });
t('vento fraco não segura o impulso', () => { const s = vend({ winds: [{ x: 6, y: 1, w: 16, h: 5, fx: -0.6 }] }).run(400, k => ({ x: 1, dash: k % 14 < 2 })); return s.p.x > 18 * T || 'x=' + s.p.x; });
t('atrás do tijolo dá para ir contra', () => { const s = vend({ blocks: [[5, 4]] }).run(250, { x: 1 }); return s.p.x > 18 * T || 'x=' + s.p.x; });
t('Abrão faz abrigo só atrás dele', () => { const s = vend({ abrao: 1 }); s.room.abrao = { m: 2, x: 14 * T, y: 6 * T, t: 0 }; s.at(10, 5).run(30); const a = s.p.x; s.at(16, 5).run(30); return all(eq(a, 81, 'atrás'), s.p.x < 121 || 'na frente x=' + s.p.x); });
t('agarrado na parede ninguém é levado', () => { const s = sala([S, '#......................#', '#.........#............#', '#.........#............#', '#.P.......#............#', '#.........#............#', S], { winds: [{ x: 1, y: 1, w: 21, h: 5, fx: 4.4 }] }).at(11, 3); s.p.x = 88; s.p.facing = -1; s.run(40, { x: -1, grab: true }); return eq(s.p.x, 88); });

console.log('MEMÓRIA');
t('guarda e devolve tijolos, espelhos, tochas e Abrão', () => { const o = { blocks: [[6, 4]], mirrors: [[14, 5, 0]], torches: [[18, 5, 0, 5]], abrao: 1 }; const s = chao('#.P....................#', o).run(40, { x: 1 }); s.at(14, 5).run(2).use().at(18, 5).run(2).use().at(11, 5).run(2).use().run(30); const v = JSON.parse(JSON.stringify(Phys.saveProg(s.room))); const q = chao('#.P....................#', o); Phys.loadProg(q.room, v); return all(eq(q.room.blocks[0].x, s.room.blocks[0].x), eq(q.room.mirrors[0].r, 1), eq(q.room.torches[0].on, true), eq(q.room.abrao.m, 2)); });
t('estado inteiro volta igual (snap e restore)', () => { const o = { blocks: [[6, 4]], abrao: 1, slow: 50, beat: 30, plates: [[6, 5, 2, 0]], gates: [{ x: 15, y: 5, w: 1, h: 1, g: 0 }] }; const s = chao('#.P............g...R...#', o).run(20, { x: 1 }); const v = Phys.snap(s.room, s.p); const go = () => { const p = Phys.restore(s.room, v), out = []; for (let k = 0; k < 90; k++) { const ev = []; Phys.step(s.room, p, Object.assign({}, N, { x: k % 30 < 20 ? 1 : -1, jump: k % 25 < 6, use: k === 40 }), ev); if (!p.dead) Phys.stepObjects(s.room, p, ev, true); out.push([p.x, p.y, s.room.blocks[0].x, s.room.tog, s.room.grp[0], s.room.enemies[0].x]); } return out; }; return eq(go(), go()); });
console.log(`\n${ok} certas, ${bad} erradas`); process.exit(bad ? 1 : 0);
