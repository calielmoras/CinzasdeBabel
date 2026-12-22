# Babel: Aquele que Traz a Luz

Jogo de plataforma 2D de precisão sobre a Torre de Babel, feito em Godot 4.5 para PC (Windows e Linux).

10 andares, 77 salas, 75 palavras perdidas, quebra-cabeças, personagens que lembram das suas respostas e a luta final contra Sem, o primeiro a crer.

## Rodar

Abra `project.godot` no Godot 4.5 e aperte F5. Para gerar os executáveis: Projeto > Exportar (perfis Windows e Linux já configurados).

## Controles (padrão; mude em Controles, no título ou na pausa)

| Ação | Teclado | Controle |
|---|---|---|
| Andar, mirar, escalar | Setas / WASD | Direcional / analógico |
| Pular | C / Espaço / K | A |
| Impulso de luz | X / J / Shift | X / B |
| Agarrar | Z / L / V | RB / LB / RT |
| Conversar | ↑ | ↑ |
| Pausa | Esc / P | Start |

## Pastas

- `scripts/`: jogo (`main.gd`), física (`phys.gd`) e chefe (`boss.gd`)
- `data/`: salas e história exportadas pelas ferramentas
- `art/`, `audio/`, `fonts/`: arte, sons e fontes
- `tools/`: fonte das salas (`levels.js`), da história (`story.js`), geradores de arte e som, e o robô que prova que cada sala tem saída (`solve.js`)
