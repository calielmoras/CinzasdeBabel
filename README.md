# Babel: Aquele que Traz a Luz

Jogo de plataforma 2D de precisão sobre a Torre de Babel, feito em Godot 4.5 para PC (Windows e Linux).

Dag cai do céu numa cidade em ruínas, sem lembrar de nada. Acima dela, uma torre que ninguém constrói cresce com a fé de quem pede socorro.

Uma cidade habitada, 10 andares, 82 salas, 78 palavras perdidas, quebra-cabeças, três companheiros que sobem junto e a luta final contra Sem, o primeiro a crer.

## Rodar

Abra `project.godot` no Godot 4.5 e aperte F5. Para gerar os executáveis: Projeto > Exportar (perfis Windows e Linux já configurados).

## Controles (padrão; mude em Opções > Teclas e botões)

| Ação | Teclado | Controle |
|---|---|---|
| Andar, mirar, escalar | Setas / WASD | Direcional / analógico |
| Pular | C / Espaço / K | A |
| Impulso de luz | X / J / Shift | X / B |
| Agarrar | Z / L / V | RB / LB / RT |
| Conversar | ↑ | ↑ |
| Pausa | Esc / P | Start |

O jogo reconhece controles de Xbox, PlayStation, Switch e genéricos e mostra os símbolos de cada um. Dá para fixar o tipo em Opções.

## Pastas

- `scripts/`: jogo (`main.gd`), física (`phys.gd`), chefe (`boss.gd`), companheiros (`party.gd`), cenas (`cine.gd`) e controles (`pad.gd`)
- `data/`: salas e história exportadas pelas ferramentas
- `art/`, `audio/`, `fonts/`: arte, sons e fontes
- `tools/`: fonte das salas (`levels.js`), da história (`story.js`), geradores de arte e som, e o robô que prova que cada sala tem saída (`solve.js`)
- `tools/musica/`: a trilha. `baixar_amostras.py` baixa os instrumentos (CC0), `preparar.py` afina, `compor.py` compõe e grava os `.ogg`, `conferir.py` confere emendas e volume
- `docs/v4-desenho.md`: decisões de história e desenho

## Testes

```
node tools/lint.js              # regras das salas
node tools/solve.js --verify    # refaz a solução de cada sala
godot --path . --fixed-fps 60 -- --autotest=PASTA --rooms=0-81 --party   # joga tudo
godot --path . --fixed-fps 60 -- --autotest=PASTA --flow                 # do título aos créditos
godot --path . --fixed-fps 60 -- --autotest=PASTA --fuzz=1               # comandos ao acaso
```

Os testes usam a pasta de dados do jogo e apagam a jornada salva: rode com outro usuário ou outro `HOME`.

Licenças de terceiros em `LICENCAS.txt`.
