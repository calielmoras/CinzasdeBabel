# Babel, versão 5: menos gente, mais jogo

## Por quê
O autor jogou a versão 4 e sentiu três coisas: acaba rápido, tem texto demais e apresenta todo mundo de uma vez. As medidas confirmam:
- a rota sem erros por todas as salas dura 5,9 minutos; 50 das 75 salas da torre não têm quebra-cabeça e 23 das outras 25 se resolvem em até três acionamentos;
- 11 dos 13 personagens falam na cidade, com 46 caixas de texto obrigatórias antes da primeira sala da torre;
- as 5 inscrições da profecia abrem sozinhas numa caixa de diálogo.

Leitura nossa do objetivo: a curiosidade puxa o jogador para cima, e o jogo dura o bastante para valer a compra na Steam.

## Decidido pelo autor
- Um só companheiro: **Boaz**.
- Menos personagens, apresentados aos poucos. O jeito dos diálogos fica. A música fica.
- Mais salas, quebra-cabeças mais difíceis e mais inteligentes, jogo mais longo. Pode reconstruir salas e criar mecânicas.
- A profecia precisa ser descoberta, não aparecer do nada.
- **B** (controle de Xbox) começa a conversa; **A** pula.
- Desenho novo de Dag caindo na abertura.
- **As salas se ligam entre si, como em Celeste:** ao mudar de sala, a porta continua lá e dá para voltar.
- Da versão 4, continua valendo: Dag não tem pais e a origem nunca é explicada; Deus não existe, as pessoas é que o procuram; a torre cresce com a fé, está viva e não fala; Sem a começou; vencê-lo derruba a torre; cidade em ruínas habitada por gente no limite.

## Metas que dá para medir
| | versão 4 | meta |
|---|---|---|
| salas na torre | 75 | cerca de 120 |
| salas com quebra-cabeça | 25 | cerca de 70 |
| rota sem erros, medida pelo robô | 5,9 min | pelo menos 18 min |
| palavras de conversa | 2.900 | cerca de 1.000 |
| caixas obrigatórias antes da torre | 46 | até 12 |
| quem fala, além de Dag | 13 | 5 |
| salas em que dá para voltar pela porta | só na cidade | todas |

## Não é objetivo
Mudar a luta contra Sem, trocar a trilha, traduzir, conquistas da Steam (dependem do App ID). O salvamento da versão 4 não é aproveitado.

## Seria um fracasso se
- um quebra-cabeça pudesse ser pulado escalando ou com um impulso sortudo;
- desse para ficar preso sem saída (sempre há a porta de entrada, o "Recomeçar sala" e as lâmpadas);
- a dificuldade viesse de adivinhar regra escondida. Toda regra nova é ensinada numa sala em que só ela existe.

## Abordagens
**Fases.** (1) Encaixar salas novas entre as atuais: rápido, mas deixa o jogo longo sem deixá-lo inteligente. (2) **Reconstruir em torno de uma ideia por andar, aproveitando as boas salas de travessia (escolhida).** (3) Refazer tudo do zero: joga fora salas que funcionam.

**Ligação entre as salas.** (1) Um mapa único por andar: exigiria refazer desenho, física e provas. (2) **Salas separadas, com portas alinhadas num mapa comum e câmera que desliza de uma para a outra (escolhida).** Para quem joga é um lugar só, e cada sala continua podendo ser provada sozinha. (3) Só um menu de viagem: já existe e não é o que foi pedido.

## Salas ligadas
- Cada sala tem portas nos lados. Uma ligação une a porta de uma sala à porta da vizinha; a posição no mapa do andar sai desse encaixe.
- Atravessar a porta: a física para, a câmera desliza cerca de 25 quadros com as duas salas desenhadas, e Dag segue com a mesma velocidade. Subindo por um vão do teto, Dag salta sozinho para a beirada da sala de cima. Caindo pelo vão, cai na sala de baixo.
- Cada porta tem o seu ponto de retorno. Quem morre volta à porta por onde entrou ou à última lâmpada.
- Sala resolvida fica resolvida: portões abertos, chaves usadas, tijolos onde ficaram. Sala deixada pela metade recomeça.
- Toda sala pode ser atravessada de volta, da saída até a entrada. O robô prova isso também.
- Entre andares a tela fecha em tijolos e aparece o nome do andar só na primeira vez. A porta de volta continua existindo.
- Algumas salas têm porta lateral para uma sala escondida. Algumas palavras dos andares 1 e 2 só se alcançam com o impulso, que vem no andar 3: há motivo para voltar.
- O menu de pausa ganha um mapa do andar: salas visitadas, portas e palavras que faltam.

## Mecânicas novas
1. **Tijolo solto** (andar 1). Empurra-se andando, puxa-se segurando Agarrar. Cai, serve de degrau, cobre espinhos, pesa em placa, barra a luz. *Pedra polida*: parede que não se agarra, para que altura volte a ser obstáculo.
2. **Boaz segura** (andar 2). Em cima de qualquer chão firme, B manda Boaz ficar ali; B de novo, de qualquer lugar, chama-o de volta. Parado, ele pesa na placa, a porta às costas vira degrau, faz sombra na luz e corta o vento.
   Placa de peso abre a grade da mesma cor *enquanto* há peso. Também existe a grade ao contrário e a ponte que só existe com a placa apertada.
3. **Luz firme** (andar 3). Um farol lança um raio. Deitado, o raio é ponte; em pé, carrega para cima. B gira espelhos. Um olho de pedra iluminado aciona grades.
   O impulso só é aprendido aqui.
4. **Ritmo das preces** (andar 4). Tijolos que existem em tempos alternados. Uma placa pode parar o ritmo.
5. **Peregrinos** (andar 5). Calados que andam na direção da lanterna, param na beirada, pesam em placas e não passam por Boaz.
6. **Pedra lenta** (andar 6, sem Boaz). A pedra de peso leva um tempo para subir depois que Dag sai de cima; um pavio de luz mostra quanto falta. (Substitui o eco, a sombra de Dag que pesava nas placas: o autor pediu para tirá-la, por não ter explicação na história.)
7. **Ordem escondida** (andar 7). A ordem dos selos está desenhada no cenário, às vezes na sala anterior.
8. **Vento que se abre e fecha** (andar 8). Placas ligam e desligam o vento; Boaz faz abrigo.
9. **Tijolo de sombra e tijolo de luz** (andar 9). Um só existe no escuro, o outro só no claro. B acende e apaga tochas.
10. O andar 10 mistura tudo.

Continuam: molas, cristais, sinos, chaves, placas de tempo, andaimes que caem, barcaças, brasas, vento, Calados, Sussurros.

Cada andar tem cerca de 12 salas: ensina a ideia sozinha, complica, mistura com as anteriores, alterna com travessias de reflexo e termina numa sala grande.

## Profecia
Um mural de oito pedaços, só imagem. Na sala grande de cada andar, do 1 ao 8, resolver o quebra-cabeça leva luz a uma parede escura e revela um pedaço:
1. gente ajoelhada, mãos para cima; 2. tijolos subindo das mãos; 3. um homem com uma lâmpada põe o primeiro tijolo; 4. gente subindo e virando pedra; 5. os de pedra voltados para uma luz pequena; 6. uma criança caindo do céu, sozinha; 7. a criança com a lanterna no alto da torre; 8. a torre partida, e o sol embaixo dela.
Os pedaços vistos ficam no diário. Quem explica em poucas frases é Icabode, no andar 8: não é ordem, é pedido de gente cansada.

## Quem aparece, e quando
| onde | quem | papel |
|---|---|---|
| cidade | **Lia** | acha Dag na cratera. Única pessoa que fala na chegada |
| cidade | moradores | sem nome e sem fala, cada um preso a um gesto: lavar as mãos num poço seco, pôr a mesa para ninguém. Os gestos mudam conforme a subida |
| portão e andar 2 | **Boaz** | sentado com a porta às costas. Entra no jogo segurando a primeira placa |
| 3 e 4 | **Sem** | no 3, um vulto acende lâmpadas ao longe; no 4, fala |
| 5 | Natã | irmão de Boaz, de pedra. Não fala, bate |
| 6 | ninguém | Boaz fica com o irmão. Dag sobe sem companhia |
| 7 | **Noa** | vende certezas; a resposta que ela vende está ao contrário. Boaz volta |
| 8 | **Icabode** | o último pedaço da profecia. Sem conta que não há ninguém lá em cima |
| 10 | Boaz, Sem | despedida, luta, cume vazio, desabamento |

Só quatro cenas abrem sozinhas: acordar, antes da luta, rendição e cume. As outras pedem B.

## Controles
Xbox: A pula e passa a fala; **segurar A pula a conversa inteira**; X impulso; **B interage** (conversar, girar, acender, mandar e chamar Boaz); gatilhos e ombros agarram. Teclado: E interage. Nos outros controles vale a mesma posição do botão. Tudo pode ser trocado.

## Queda de abertura
Continua com 8 segundos. Dag cai de costas, corpo solto, com cabelo, roupa e cachecol puxados pelo vento. A lanterna escapa da mão; Dag abre os olhos, se estica e a alcança antes do chão. Cerca de 16 desenhos, em tamanho maior, com um plano aberto no começo para dar altura.

## Qualidade
- A física de referência em JavaScript e a do jogo mudam juntas, quadro a quadro.
- O robô prova ida e volta de cada sala; as soluções são rejogadas dentro do jogo exportado.
- Para cada quebra-cabeça, uma busca sem as dicas procura atalho.
- Fluxo do título aos créditos, portas nos dois sentidos, salvamento, controles e comandos ao acaso.

## Escolhas de quem constrói
Boaz fica com a porta até o fim (ela vira peça de jogo): Natã manda levá-la, porque "porta é para passar gente". Os moradores perdem nome e fala. O mapa do andar entra porque, com salas ligadas, faz falta. Números de salas são meta, não promessa: sala ruim não entra para completar conta.
