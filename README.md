# Babel: Aquele que Traz a Luz

Jogo de plataforma 2D de precisão sobre a Torre de Babel, feito em Godot 4.5 para PC (Windows e Linux).

Dag cai do céu numa cidade em ruínas, sem lembrar de nada. Acima dela, uma torre que ninguém constrói cresce com a fé de quem pede socorro.

Uma cidade habitada, dez andares, 157 salas ligadas entre si, 152 palavras perdidas, um companheiro que segura a porta, um mural para descobrir aos pedaços e a luta final contra Sem, o primeiro a crer.

Cada andar tem uma ideia: tijolo solto, o peso de Abrão, luz e espelhos, ritmo, peregrinos, pedras que demoram a subir, ordem escondida, vento, luz e sombra, e um andar final que mistura tudo. As salas são um lugar só: a porta por onde Dag entrou continua lá, o que foi resolvido fica resolvido e dá para descer da torre até a cidade.

## Rodar

Abra `project.godot` no Godot 4.5 e aperte F5. Para gerar os executáveis: Projeto > Exportar (perfis Windows e Linux já configurados).

## Controles (padrão; mude em Opções > Teclas e botões)

| Ação | Teclado | Controle (Xbox) |
|---|---|---|
| Andar, mirar, escalar | Setas / WASD | Direcional / analógico |
| Pular, passar a fala | C / Espaço / K | A |
| Pular a conversa inteira | segurar o botão de pular | segurar A |
| Conversar, girar, acender | E / F | B |
| Chamar Abrão: ele fica no lugar; de novo, ele volta | Q / R | B, longe de gente e de peças |
| Impulso de luz (a partir do andar 3) | X / J / Shift | X |
| Agarrar | Z / L / V | RB / LB / RT |
| Pausa, mapa do andar, diário | Esc / P | Start |

O jogo reconhece controles de Xbox, PlayStation, Switch e genéricos e mostra os símbolos de cada um. Dá para fixar o tipo em Opções. A força da vibração vai de 0 a 10 em Opções (5 é a de fábrica). Com a pausa aberta, a música continua baixa e com som de rádio. Quem ficar sem saída numa sala tem "Recomeçar sala" na pausa.

Há três jornadas. "Nova jornada" pergunta em qual começar e só apaga uma ocupada depois de confirmar. A jornada 1 usa o mesmo arquivo das versões 5.x (`save5.json`), então o progresso antigo aparece nela; as outras ficam em `save5_2.json` e `save5_3.json`.

## Pastas

- `scripts/`: jogo (`main.gd`), física (`phys.gd`), peças dos quebra-cabeças (`pecas.gd`), Abrão (`abrao.gd`), o que responde a Dag na cidade (`cidade.gd`), luta contra Sem (regras em `boss.gd`, desenho em `boss_draw.gd`), cenas (`cine.gd` a queda e o desabamento, `cenas.gd` o prólogo e as cenas do meio da jornada), controles (`pad.gd`) e provas (`teste.gd`, `teste_fluxo.gd`)
- `data/`: salas e história exportadas pelas ferramentas
- `art/`, `audio/`, `fonts/`: arte, sons e fontes
- `tools/salas/`: fonte das salas, um arquivo por andar; `tools/levels.js` junta e liga as portas
- `tools/story.js`: falas, palavras e dicas
- `docs/roteiro.md`: a história inteira, as pistas e todas as falas. Sai de `docs/roteiro-historia.md` e de `tools/story.js` com `node tools/roteiro.js`
- `tools/art_rostos.py`: as outras expressões dos retratos
- `tools/art_cenas.py`: os desenhos de perto das cenas
- `tools/phys.js`, `tools/solve.js`: a mesma física em JavaScript e o robô que prova que cada sala tem saída
- `tools/atalhos.js`: tira uma peça da sala e procura um jeito de sair sem ela
- `tools/lampadas.js`: escolhe os pontos de retorno e prova que dá para terminar a sala a partir de cada um
- `tools/art_cidade.py`: urubus, ratos, sino grande, balde e peixe da cidade
- `tools/boss_bot.gd`: o robô que vence Sem e prova que cada golpe tem saída
- `tools/art_*.py`: geradores da arte
- `tools/musica/`: a trilha. `baixar_amostras.py` baixa os instrumentos (CC0, uns 2 GB), `preparar.py` afina, `coro.py` calcula as vozes, `compor.py` compõe e grava os `.ogg`, `cenas.py` faz a música das cenas e `conferir.py` confere emendas e volume. Rode nessa ordem. `boss`, `boss2` e `boss3` são as três partes da luta: precisam ter o mesmo tamanho, porque o jogo troca de uma para outra no meio do compasso
- `docs/superpowers/specs/`: decisões de história e desenho da versão 5. `docs/v4-desenho.md`: as da versão 4

## Mudou uma sala?

```
node tools/lint.js                              # regras das salas
node tools/solve.js 3-7 --out=rotas             # procura a ida, a volta, a segunda ida e a retomada
node tools/atalhos.js 3-7                       # dá para sair sem o tijolo, sem Abrão, sem girar o espelho?
node tools/export.js                            # grava data/
python3 tools/art_tiles.py 3-7                  # pinta a sala
```

## Testes

```
node tools/test_phys.js                         # casos da física
node tools/paridade.js casos.json               # grava entradas e o resumo de cada quadro
godot --headless --path . -s tools/replay.gd -- casos.json     # a física do jogo dá o mesmo resultado, quadro a quadro?
godot --headless --path . -s tools/boss_bot.gd -- 2     # mudou a luta? vence Sem sem cair; a gravação vai para tools/boss_solution.json
node tools/lampadas.js --so-conferir            # toda lâmpada tem saída
node tools/atalhos.js --prova                   # a busca de atalhos acusa um atalho posto de propósito?
godot --path . --fixed-fps 60 -- --autotest=PASTA                    # atravessa a torre toda pelas portas (--rooms=1-1..3-4 para um trecho)
godot --path . --fixed-fps 60 -- --autotest=PASTA --abrao             # a mesma travessia, medindo se Abrão troca de sala junto, atrasa ou corre demais
godot --path . --fixed-fps 60 -- --autotest=PASTA --volta            # desce do cume até a cidade
godot --path . --fixed-fps 60 -- --autotest=PASTA --denovo           # sobe outra vez, com tudo já resolvido
godot --path . --fixed-fps 60 -- --autotest=PASTA --flow             # do título aos créditos: menus, conversas, gravação, chefe
godot --path . --fixed-fps 60 -- --autotest=PASTA --cine=chama --ate=690 --cada=30    # fotografa uma cena: fall, torre, boaz, chama, mural, despedida, collapse
godot --path . --fixed-fps 60 -- --autotest=PASTA --fuzz=1           # comandos ao acaso
```

Os testes usam a pasta de dados do jogo e apagam a jornada salva: rode com outro usuário ou outro `HOME`.

Licenças de terceiros em `LICENCAS.txt`.
