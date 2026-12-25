// BABEL — roteiro e textos (versão 6.0). A história inteira, com as pistas e onde cada uma se paga, está em docs/roteiro.md.
// Doze anos antes, numa noite de tempestade, um menino que segurava a luz da obra caiu da torre. Todo mundo viu, o rei Sem mandou continuar, e ninguém disse nada. O menino é Dag.
// O peso: desde aquela noite, as pessoas sentem inteiro o que fizeram. Cada culpa vira tijolo, e o tijolo vira torre. A culpa fica na parede, e quem mora dentro enlouquece: os monstros são essas pessoas.
// Dag nunca recupera a memória. Descobre quem era pelo que a mão sabe, pelos outros e pelo que ficou nas paredes. Deus não existe: as pessoas é que o procuram.
// Sem só aparece no andar 10. Antes disso, só se fala dele.
// As cenas que abrem sozinhas (AUTO) contam o essencial; as outras conversas esperam o botão.
(function (root) {
  // {k:acao} vira a tecla ou o botão que a pessoa configurou
  const HINTS = {
    '0-1': '{k:left} {k:right}  andar      {k:jump}  pular',
    '0-2': 'Dá para subir nos telhados pelos toldos. {k:down} desce por eles',
    '1-1': '{k:jump}  pular. Segure para pular mais alto',
    '1-2': 'Segure {k:grab} para se agarrar à parede   {k:up} {k:down} escalar',
    '1-3': 'Pule contra uma parede para saltar de novo',
    '1-4': 'Lâmpada acesa é ponto de retorno: se cair, você volta para ela',
    '1-7': 'Parede azul é lisa: não dá para agarrar. O tijolo dá para empurrar',
    '1-10': 'Junto do tijolo, segure {k:grab} e ande para puxar',
    '1-15': 'O cristal empresta um impulso: no ar, direção + {k:dash}',
    '5-12': 'Peregrino parado em cima de você? {k:up} + {k:dash} solta ele'
  };

  const D = 'DAG', B = 'BOAZ', N = 'NOA', I = 'ICABODE', S = 'SEM', L = 'LIA', M = 'MILCA', _ = '', TOC = '*';
  // Cada fala: [quem, texto, condição]. "QUEM:humor" troca o retrato (humores em MOODS). '' é narração, '*' é uma batida na madeira.
  // No texto, | é uma pausa. {quedas} vira "uma vez", "12 vezes".
  // Condição: 'resposta=1' (escolha feita), '@conversa' (já ouvida), '!@conversa' (não ouvida), '#0' (nunca caiu), '#1' (já caiu). '&' junta duas.
  // ['?', id, [[resposta, [linhas...]], ...]] é uma escolha: fica guardada.
  const DIALOGS = {
    // ---------- a cidade
    'acordar': [
      [L, 'Não se mexe. Estou vendo se você quebrou.'],
      [L, 'Dedo, dedo, dedo... braço... | É. Veio inteiro.'],
      [D + ':susto', '...Onde eu...?'],
      [L, 'Sinar. Você caiu do céu e errou a minha cabeça por isto aqui, ó. | Obrigada.'],
      [L, 'Eu sou a Lia. E você é... D, A, G. Está riscado na lanterna.'],
      [D, 'Dag. | ...Acho que sou eu. Não lembro de nada antes de cair.'],
      [L, 'Não conta isso para os grandes. Aqui é proibido falar de quem cai.'],
      [D, 'Proibido por quê?'],
      [L, 'Sei lá. Eles baixam a cabeça e vão fazer outro tijolo. | É um tijolo para cada coisa ruim que a pessoa fez.'],
      [D, 'E o que fazem com tanto tijolo?'],
      [L, 'A torre. O rei Sem falou que, quando ela encostar no céu, ninguém mais vai sentir o peso.'],
      [L, 'Foi de lá que você caiu. Se alguém sabe quem você é, está lá dentro.']
    ],
    'lia0': [
      [L, 'Eu guardo tudo o que cai. Colher, sandália, um sino sem badalo. Gente é a primeira vez.'],
      [L, 'Lanterna igual à sua eu já tenho quatro.'],
      [D, 'Quatro?'],
      [L, 'Estavam enterradas perto da torre. Todas com as mesmas letras. D, A, G.'],
      [D + ':susto', '...Então não é o meu nome?'],
      [L, 'Agora é. | Os outros não vieram buscar.'],
      [D, 'Que outros?'],
      [L, 'Eu perguntei. Me mandaram dormir.'],
      [L, 'Se descobrir, volta e me conta? | Ninguém nunca volta para contar.']
    ],
    'lia4': [
      [L, 'Você voltou! | Espera. É você mesmo? Saiu daqui com outra cara.'],
      [D, 'Eu só tenho esta.'],
      [L, 'Ninguém volta! Eu já tinha até arrumado o seu lugar na cratera.'],
      [D, 'O meu lugar?'],
      [L, 'Para quando você cair de novo. Tirei as pedras e separei a toalha grande.'],
      [D, 'Eu não vou cair de novo.'],
      [L, 'Isso é o que diz todo mundo que cai.']
    ],
    'lia8': [
      [L, 'Agora cai tijolo. Antes era só colher.'],
      [L, 'E os grandes estão esquisitos. Ontem um homem parou no meio da rua e disse o nome de uma pessoa. Só o nome.'],
      [D, 'E o que fizeram?'],
      [L, 'Uma mulher sentou no chão e disse outro. | Aí ficou todo mundo ali, sem ninguém ir buscar tijolo.'],
      [D, 'Você está com medo?'],
      [L, 'Estou. Mas aconteceu uma coisa boa. A moça do poço perguntou o meu.']
    ],
    'boaz0': [
      [B, 'Cuidado com a porta.'],
      [D, 'A da torre?'],
      [B, 'A minha.'],
      [D, 'Por que você carrega uma porta?'],
      [B, 'É pesada.'],
      [D, 'Não foi isso que eu perguntei.'],
      [B, 'Eu sei.'],
      [D, '...Você vai subir?'],
      [B, 'Faz doze anos que eu vou subir.'],
      [B + ':triste', 'Meu irmão está lá dentro. Eu fico aqui, caso ele saia.'],
      [_, 'Ele olha para o cachecol de Dag. Olha por tempo demais.'],
      [D, 'O que foi?'],
      [B, 'Nada. | Está desamarrado.']
    ],
    // ---------- a torre
    'fogo1': [
      [_, 'Na tampa da lanterna tem um rosto. Dag leva um susto.'],
      [D, '...Oi.'],
      [D, 'Você é mais novo do que eu pensava.'],
      [_, 'Por dentro da tampa há riscos pequenos, em fila. Um para cada noite. São mais de duzentos.'],
      [D, 'Fui eu que fiz? | A letra é torta igual à minha.'],
      [D, 'A minha mão sabe segurar isto no escuro. Só que eu não lembro de ter aprendido.'],
      [D + ':triste', 'O que é que eu fiz duzentas noites seguidas?']
    ],
    'boaz2': [
      [D + ':susto', 'O homem da porta! Você não ia ficar lá embaixo?', '@boaz0'],
      [D + ':susto', 'Isso nas suas costas é uma porta?', '!@boaz0'],
      [B, 'Ia. | Aí passou uma criança com uma lanterna, e entrou sem nem amarrar o cachecol.', '@boaz0'],
      [B, 'É. E isso no seu pescoço é um cachecol desamarrado. Vi você entrar assim na torre.', '!@boaz0'],
      [D, 'Você subiu por causa do meu cachecol?'],
      [B, 'Alguém podia tropeçar.'],
      [B, 'Olhe ali. A grade só abre com peso em cima da pedra. Saiu o peso, ela fecha.'],
      [D, 'E você é pesado?'],
      [B, 'Eu, não. A porta.'],
      [B, 'Mostre onde, e eu fico. Chame, e eu vou. | Ficar parado é a coisa que eu faço melhor.'],
      [D, 'Eu sou Dag.'],
      [B, 'Boaz. | ...Amarre isso aí, Dag.']
    ],
    'fogo2': [
      [B, 'Senta um pouco. A escada não vai a lugar nenhum.'],
      [D, 'Se a porta pesa tanto, por que você não larga?'],
      [B, 'É o meu tijolo. Cada um carrega o que fez.'],
      [D, 'E o que uma porta fez?'],
      [B + ':triste', '...Ficou fechada.'],
      [_, 'Dag espera o resto. O resto não vem. Sem pensar, ele bate com o dedo na tampa da lanterna.'],
      [TOC, 'Toc. || Toc, toc.'],
      [B, 'Onde você aprendeu isso?'],
      [D, 'Isso o quê?'],
      [B, 'Essa batida. Uma, espera, duas.'],
      [D, 'Não sei. A minha mão fez sozinha.'],
      [B, 'É a batida do meu irmão. A gente inventou quando era pequeno. Mais ninguém conhece.'],
      [D, 'É uma batida boa.'],
      [B + ':riso', 'É uma batida muito boba.'],
      [_, 'Mas ele fica olhando para a lanterna até o fogo baixar.']
    ],
    'fogo3': [
      [B, 'Nunca mais faça aquilo.'],
      [D + ':riso', 'O impulso? Boaz, eu VOEI!'],
      [B, 'Eu vi. Foi horrível.'],
      [B, 'Você não tem medo de cair?'],
      ['?', 'medo', [
        ['Tenho. Por isso eu não olho.', [[B, 'Então deixa que eu olho por você.']]],
        ['Cair eu já sei. O resto é que não.', [[B, '...O resto ninguém sabe. A gente vai aprendendo no caminho.']]]]],
      [D, 'A sua porta está toda arranhada.'],
      [B, 'É velha.'],
      [_, 'São riscos de unha, só do lado de fora. Uns altos. Outros, baixinhos.'],
      [_, 'Dag põe a mão em cima dos baixinhos. Serve direitinho.'],
      [D, 'Foi um bicho?'],
      [B + ':triste', '...Dorme, Dag.']
    ],
    'milca4': [
      [M, 'Não chegue perto. Hoje eu ainda sei o meu nome.'],
      [D, 'Qual é?'],
      [M, 'Milca. | Milca. Se eu paro de dizer, ele vai embora.'],
      [D + ':susto', 'Os bichos daqui... eram gente?'],
      [M, 'São gente. Todo mundo põe a culpa no tijolo e vai dormir. Mas a culpa fica na parede, falando.'],
      [M, 'Quem mora aqui dentro escuta tudo o que cada um fez. Um dia a cabeça não aguenta.'],
      [B, 'O que você fez ou o que os outros fizeram?'],
      [M, 'No fim não dá mais para saber qual é o seu.'],
      [D, 'E o que você fez?'],
      [M, 'Eu contava os tijolos. Quando caía um, eu chorava. Juro. Levava uma semana para subir outro.'],
      [M, 'Uma noite caiu um menino da luz, com um tijolo na mão. | Eu perguntei do tijolo.'],
      [_, 'A barriga de Dag gela, e ele não sabe por quê.'],
      [M, 'Vai embora. Mil... Milca. Milca. Milca.']
    ],
    'fogo4': [
      [D, 'Aquela mulher perguntou do tijolo.', '@milca4'],
      [B, 'Todo mundo perguntou do tijolo, Dag.', '@milca4'],
      [D, 'Os homens de barro também eram gente, não eram?', '!@milca4'],
      [B, 'São.', '!@milca4'],
      [D, 'Você conheceu alguém que caiu?'],
      [B, 'É tarde.'],
      [D, 'Você faz isso.'],
      [B, 'O quê?'],
      [D, 'Eu falo uma coisa e você responde outra. Desde o primeiro dia.'],
      [B, '...'],
      [B + ':triste', 'Teve uma noite de tempestade. O meu irmão estava do lado de fora, no andaime.'],
      [D, 'E você?'],
      [B + ':triste', 'Do lado de dentro.'],
      [B, 'Come alguma coisa. Amanhã tem mais escada.'],
      [D, '...'],
      [D, 'Tudo bem. Você me conta quando der.']
    ],
    'fogo_martelo': [
      [B, 'Você disse para eu contar quando desse.', '@fogo4'],
      [B, 'Aquilo ainda não dá. Mas tem uma parte de antes que dá.', '@fogo4'],
      [D, 'Boaz, como era o seu irmão?', '!@fogo4'],
      [B, 'A gente tinha uma oficina com duas camas no fundo. O Natã media, eu pregava.'],
      [B + ':riso', 'Ele media cantando. Por isso saía tudo meio torto.'],
      [B, 'O martelo era do nosso pai. Um dia quebrou o cabo, e o Natã fez outro. Depois rachou a cabeça, e eu troquei.'],
      [D, 'Então não sobrou nada do martelo do seu pai.'],
      [B, 'Foi o que eu disse! O Natã jurava que era o mesmo. A gente brigou até a sopa esfriar.'],
      [D, 'E o seu pai achava o quê?'],
      [B, 'Que a sopa estava fria.'],
      ['?', 'martelo', [
        ['É o mesmo martelo.', [[B, 'Você ia se dar bem com o Natã. | Ele também não sabia explicar.']]],
        ['Já é outro.', [[B, 'Pois é. | Só que eu continuei chamando de "martelo do pai".']]]]],
      [D, 'Queria ter visto a briga.'],
      [B + ':triste', 'Eu queria ter deixado ele ganhar.']
    ],
    'fogo5': [
      [D, 'Você está olhando o rosto de cada um deles.'],
      [B, 'Procuro o nariz do meu pai. Ficou para nós dois.'],
      [D, 'Será que dói, virar pedra?'],
      [B, 'Acho que é para parar de doer. | Uns viram bicho. Uns viram pedra.'],
      [D, 'E uns carregam porta.'],
      [B, '...E uns carregam porta.'],
      [D, 'Por que eles andam atrás da minha lanterna?'],
      [B, 'De noite tinha sempre uma dessas na obra. Devem lembrar que era bom enxergar.'],
      [D, 'Se você parasse, eu ia te esperar.'],
      [B, 'Não. Se eu parar, você me empurra.'],
      [D, 'Com força?'],
      [B + ':riso', 'Eu carrego uma porta, Dag. Com bastante força.']
    ],
    'nata5': [
      [B + ':triste', '...Natã.'],
      [D + ':susto', 'É o seu irmão?'],
      [B + ':triste', 'Na noite da tempestade, o rei mandou trancar tudo. Se o vento entrasse, a torre caía.'],
      [B + ':triste', 'O Natã ficou do lado de fora. Eu, do lado de dentro, com as costas nesta porta.'],
      [B + ':triste', 'Ele bateu. Uma. | Espera. | Duas.'],
      [D, 'E você não ouviu.'],
      [B + ':triste', 'Ouvi. | E segurei.'],
      [B + ':triste', 'De manhã eu abri. Ele estava em pé na beirada, com a mão aberta, olhando para baixo. Nunca mais falou.'],
      [D, 'Olhando o quê?'],
      [B + ':triste', '...'],
      [_, 'A mão de pedra se mexe. Devagar, ela segura a ponta do cachecol de Dag.'],
      [D + ':susto', 'Boaz. | Por que ele conhece o meu cachecol?'],
      [B + ':triste', 'Porque era dele.'],
      [D + ':triste', '...'],
      [B + ':triste', 'Eu não posso subir agora. Não vou deixar ele do lado de fora outra vez.'],
      [D + ':triste', 'E eu?'],
      [B + ':triste', '...']
    ],
    'boaz5': [[B + ':triste', 'Se você bater, eu escuto.']],
    'fogo6': [
      [D, 'Boaz, segura a...'],
      [D + ':triste', '...'],
      [D, 'Tinha mais alguém do lado de fora naquela noite. Alguém pequeno.'],
      [D, 'A minha mão serve nos riscos.', '@fogo3'],
      [D + ':triste', 'Eu bati. | E ele não abriu.'],
      [D, 'Eu queria ficar com raiva dele. Mas toda hora olho para trás, para ver se ele vem.'],
      [_, 'Dag encosta a orelha na parede. Depois, o nó do dedo.'],
      [TOC, 'Toc. || Toc, toc.'],
      [_, 'Ninguém responde.'],
      [D + ':triste', '...De novo.']
    ],
    'boaz7': [
      [TOC, 'Toc. || Toc, toc.'],
      [D + ':susto', 'Boaz?!'],
      [B, 'Eu ouvi você bater. | Desta vez eu vim.', '@fogo6'],
      [B, 'Você não bateu. Fiquei com medo de você nunca mais bater em porta nenhuma.', '!@fogo6'],
      [D, 'Eram dois do lado de fora.'],
      [B + ':triste', 'Eram. O Natã, e o menino que segurava a luz para ele trabalhar.'],
      [B + ':triste', 'O vento levou o menino. O Natã segurou até a mão não aguentar. | Eu escutei tudo pela madeira.'],
      [D, 'Era eu.'],
      [B + ':triste', 'Quando vi o cachecol, eu soube. Devia ter falado lá embaixo. | Falei do nó.'],
      ['?', 'raiva', [
        ['Estou com raiva de você.', [[B, 'Pode ficar. Eu aguento. Só não sobe sem mim.']]],
        ['Você demorou.', [[B + ':triste', 'Doze anos.'], [D, 'E um andar.']]]]],
      [D, 'E o Natã? Ficou sem ninguém?'],
      [B, 'Contei tudo para ele, sem mudar de assunto. Aí ele pôs as duas mãos na porta e me empurrou.'],
      [B, 'Para cima. | Para cá.'],
      [_, 'Dag encosta a mão nos riscos da porta. Depois, na mão de Boaz.'],
      [B, '...Cuidado. Tem farpa.']
    ],
    'noa7': [
      [N, 'Certezas! Certezas frescas, aprovadas pelo rei! Sem uma dúvida dentro!'],
      [D, 'Para que serve uma certeza?'],
      [N, 'Para dormir! Quem tem dúvida fica ouvindo a parede.'],
      [N, 'Olha esta: a ordem dos selos da sala lá dentro. Está no meu cartaz, da esquerda para a direita.'],
      [B, 'Quanto custa?'],
      [N, 'Para vocês, nada.'],
      [B, 'Então tem defeito.'],
      [N + ':susto', 'Que ofensa! O cartaz é ótimo! Ele só está... | ao contrário.'],
      [N, 'Espera. Vira a lanterna. D, A, G... Faz tempo que eu não vejo uma dessas.'],
      [D, 'É o meu nome.'],
      [N + ':susto', 'Nome? | Isso é "peixe". Era como chamavam as crianças da luz. Passavam em qualquer buraco e vinham em cardume.'],
      [D, 'Todas elas?'],
      [N, 'Era mais fácil do que aprender um por um.'],
      [D + ':triste', '...'],
      [N, 'Toma. Leva uma certeza, de graça. | ...Não. Não tenho nenhuma que sirva.']
    ],
    'noa8': [
      [N, 'Acabou o estoque. Com esse tanto de tijolo caindo, ninguém compra mais certeza.'],
      [N, 'Agora só me pedem "talvez". Talvez dê tempo. Talvez me perdoem.'],
      [D, 'Você já vendeu certeza de quem a pessoa é?'],
      [N, 'Já! Vendia bem. | Devolviam em uma semana. Diziam que não servia mais.'],
      [N, 'Talvez dá mais trabalho. Certeza eu fazia igual para todo mundo. Talvez tem que ser um por um.']
    ],
    'fogo7': [
      [D, 'Boaz, como eu era?'],
      [B + ':triste', '...'],
      [B + ':triste', 'Você segurava a luz a noite inteira, e a gente assentava tijolo. Foram uns duzentos dias.'],
      [B + ':triste', 'Eu não lembro do seu rosto. Nunca virei para olhar. | Eu olhava para onde a luz batia.'],
      [D, 'Eu também não lembro do seu.'],
      [B, 'Então estamos quites?'],
      [D, 'Não.'],
      [B, '...É. Não.'],
      [D, 'Mas agora você já viu. O meu rosto.'],
      [B, 'Agora eu já vi.'],
      [D, 'Dag nem é nome. É "peixe". Era a marca de todo mundo.', '@noa7'],
      [B, 'Quer outro?', '@noa7'],
      [D, 'Não. Este eu carreguei até aqui.', '@noa7'],
      [B + ':riso', 'Boa noite, Peixe.', '@noa7'],
      [B + ':riso', 'Boa noite, Dag.', '!@noa7']
    ],
    'fogo8': [
      [B, 'Ando pensando naquele martelo.', '@fogo_martelo'],
      [B, 'Meu pai tinha um martelo. O Natã trocou o cabo, eu troquei a cabeça. Nunca soubemos se ainda era o mesmo.', '!@fogo_martelo'],
      [B + ':triste', 'O homem que segurou a porta. Tem noite em que eu digo para mim que aquele era outro.'],
      [D, 'E ajuda?'],
      [B, 'Dá para dormir. | Aí eu lembro que quem pregava tábua com o Natã também era ele. E esse eu não quero mandar embora.'],
      [D, 'Comigo é o contrário. Todo mundo sabe quem eu fui, menos eu.'],
      [D + ':triste', 'O menino que caiu... ele morreu, Boaz? | Ou sou eu?'],
      [B, '...'],
      [B, 'O que você acha?'],
      ['?', 'antes', [
        ['Sou eu.', [[B, 'Mesmo sem lembrar de nada?'], [D, 'A minha mão lembra.']]],
        ['Ele morreu. Eu vim depois.', [[B, 'Então quem foi que bateu na minha porta?'], [D + ':triste', 'Alguém que ninguém lembrou. | Eu lembro por ele.']]]]],
      [B, 'Eu não tenho resposta para isso, Dag.'],
      [D, 'Eu sei. Só não queria ficar com a pergunta sem ninguém.']
    ],
    'icabode8': [
      [I, 'Não encoste! São doze anos limpando essa parede, sempre com o mesmo pincel! | Só troquei os pelos. E o cabo.'],
      [_, 'Dag olha para Boaz. Boaz olha para o teto.', '@fogo_martelo'],
      [D, 'São os desenhos dos outros andares.'],
      [I, 'E este é o último. A profecia: uma criança cai do céu, sobe com uma luz, e a torre se parte.'],
      ['?', 'profecia', [
        ['Sou eu?', [[I, 'Eu ensinei que sim. Fiz a cidade inteira esperar por você. | Aí terminei de limpar o canto.']]],
        ['E se eu não quiser?', [[I, 'Eu ia dizer que profecia não pergunta. | Aí terminei de limpar o canto.']]]]],
      [I, 'Tem uma data ali, embaixo da poeira. É de doze anos atrás.'],
      [I, 'Isto não é o que vai acontecer, menino. | É o que aconteceu.'],
      [I, 'Alguém viu você cair e pintou, com o dedo e carvão, em todos os andares. E a gente ajoelhou na frente e chamou de profecia.'],
      [D, 'Quem pintou?'],
      [B + ':triste', '...O Natã sempre desenhou as mãos grandes demais.'],
      [I, 'É mais fácil esperar por uma criança do que lembrar de uma.'],
      [D, 'E a torre se partindo? Isso não aconteceu.'],
      [I, 'Não. | Isso ele estava pedindo.']
    ],
    'milca8': [
      [_, 'É uma mulher de barro. Os lábios ainda se mexem.'],
      [M + ':barro', 'Tijolo. Tijolo. Caiu um tijolo.'],
      [D + ':susto', 'Milca?', '@milca4'],
      [D, 'Você disse que não podia parar de dizer. Milca. Milca. Milca!', '@milca4'],
      [D, 'Moça? Como é o seu nome?', '!@milca4'],
      [M + ':barro', 'Caiu um tijolo. Quem vai subir outro?'],
      [D + ':triste', 'Não foi um tijolo. | Fui eu.'],
      [M + ':barro', '...'],
      [M, 'Menino?'],
      [_, 'Por um instante, ela olha para ele. Os olhos ficam molhados, e o barro escorre. Depois, secam.'],
      [M + ':barro', 'Tijolo. Tijolo.'],
      [B + ':triste', 'Vem, Dag.'],
      [D + ':triste', 'O nome dela é Milca. | Alguém tem que ficar dizendo.', '@milca4'],
      [D + ':triste', 'Alguém deve saber o nome dela.', '!@milca4']
    ],
    'boaz9': [
      [D, 'Abrão, Terá, Naor, Serugue... Os andares têm nome de gente.'],
      [B, 'De quem caiu fazendo cada um. O rei mandou escrever. Disse que era homenagem.'],
      [D, 'Um por andar? Só caiu um por andar?'],
      [B, 'Só contaram um por andar.'],
      [D + ':triste', 'A Lia tem quatro lanternas iguais à minha.', '@lia0'],
      [B + ':triste', '...'],
      [D, 'E o último andar?'],
      [B, 'A torre cresce por baixo. O último é o mais velho. Foi onde tudo aconteceu.'],
      [D, 'Como ele se chama?'],
      [B + ':triste', 'O rei perguntou como o menino se chamava, para mandar escrever. | Ninguém sabia.'],
      [D, '...'],
      [D, 'Nem eu.']
    ],
    'fogo9': [
      [B, 'Não estou vendo a minha mão.'],
      [_, 'Dag põe a lanterna no chão, entre os dois.'],
      [B + ':triste', 'Na noite antes de você cair do céu, eu falei em voz alta. No meio da rua. "Tinha um menino do lado de fora."'],
      [D, 'E o que fizeram?'],
      [B, 'Baixaram a cabeça. | De manhã, você estava na cratera.'],
      [D, 'Doze anos depois.'],
      [B, 'Acho que você ainda não tinha chegado ao chão. Ninguém tinha dito que você caiu.'],
      [D, '...'],
      [D, 'Quando isso acabar, o que você vai fazer?'],
      [B, 'Uma casa. Já tenho a porta.'],
      [B, 'E o martelo do meu pai.', '@fogo_martelo'],
      [B, 'Um quarto para o Natã. E, nos fundos, um tanque.'],
      [D, 'Tanque para quê?'],
      [B, 'Para peixe.'],
      [D + ':susto', '...Isso foi uma piada?'],
      [B + ':riso', 'Foi. | E foi um convite.']
    ],
    'boaz10': [
      [B, 'Daqui eu não passo. A porta não cabe no vão.'],
      [D, 'Você podia deixar ela aqui.'],
      [B, 'Podia. Hoje eu até podia.'],
      [B, 'Mas esta torre é feita do que ninguém disse. Quando você disser, ela cai.'],
      [D, 'Comigo em cima.'],
      [B, 'Por isso eu desço. Vou batendo de porta em porta. Da outra vez, ninguém parou para olhar. | Desta vez vai parar todo mundo.'],
      [D, 'E se não pararem?'],
      [B, 'Eu paro.'],
      [B, 'E a sua amiga já separou a toalha.', '@lia4'],
      [B, 'E a menina que guarda as coisas deve ter um pano grande.', '!@lia4'],
      [D + ':triste', 'Boaz. | Eu não queria ir sem você.'],
      [B + ':triste', 'Eu sei. | Eu também não.'],
      [B, 'Não precisa olhar para baixo. Eu olho por você.', '@fogo3&medo=0'],
      [B, 'Cair você já sabe. O resto a gente vê no caminho.', '@fogo3&medo=1'],
      [B, 'Uma, espera, duas. | Eu abro.'],
      [D, '...Até já, Boaz.'],
      [B + ':riso', 'Até já, Peixe.', '@noa7'],
      [B + ':riso', 'Até já, Dag. Amarre o cachecol.', '!@noa7']
    ],
    // ---------- o rei
    'luta': [
      [_, 'Um velho assenta um tijolo, com muito cuidado. Ele não se vira.'],
      [S, 'Um momento, por favor. Só falta este.'],
      [S, '...Pronto. Desculpe. Quem chega até aqui costuma chegar gritando.'],
      [_, 'Ele se vira. Vê o cachecol. Vê a lanterna.'],
      [S + ':medo', '...Ah.'],
      [S + ':triste', 'Você está do mesmo tamanho.'],
      [D, 'Você sabe quem eu sou?'],
      [S + ':triste', 'Eu estava na janela. Vi o vento levar você. | E disse para os homens: "Não parem."'],
      [S + ':triste', 'No outro dia, avisei à cidade que tinha caído uma lanterna.'],
      ['?', 'rei', [
        ['Qual era o meu nome?', [[S + ':triste', '... | Eu não sei. Doze anos, e eu nunca tive coragem de dizer que não sabia.']]],
        ['Você também não dorme.', [[S + ':triste', 'Não faça isso. | Me odeie, menino. É mais fácil.']]]]],
      [S + ':triste', 'Foi quando o peso começou. As pessoas arrancavam o cabelo no meio da rua. Então eu inventei os tijolos, e o céu que perdoa.'],
      [D, 'E o céu perdoa?'],
      [S + ':triste', 'Eu moro aqui em cima. | Não tem ninguém.'],
      [S + ':triste', 'Se você disser isso lá do alto, eles vão sentir tudo de uma vez. São milhares. | E você é um só.'],
      [D, 'Foi o que você pensou da outra vez.'],
      [S + ':medo', '...'],
      [S + ':triste', 'Foi. | Feche os olhos, por favor. Eu não consegui fechar os meus.']
    ],
    'rende': [
      [S + ':triste', '...'],
      [_, 'De muito longe, lá do pé da torre:'],
      [TOC, 'Toc. || Toc, toc.'],
      [S + ':medo', 'Essa batida. | Foi essa, naquela noite.'],
      [D, 'É o Boaz. Agora é ele que está batendo.'],
      [TOC, 'Toc, toc, toc. Toc, toc. Toc.'],
      [S + ':medo', 'São muitos.'],
      [D, 'É a cidade. Eles pararam.'],
      [S + ':triste', 'Pararam. | ...Era só isso. Era só eu ter dito para parar.'],
      ['?', 'perdao', [
        ['Eu não te perdoo.', [[S, 'Obrigado. | Você é o primeiro que me diz a verdade.']]],
        ['Diz o que caiu.', [[S + ':triste', 'Caiu um... | Caiu um menino. Caiu um menino, e eu mandei continuar.']]]]],
      [S, 'O último andar está sem nome. Como eu escrevo?'],
      [D, 'Dag. | Era a marca de todos. Então serve para todos.'],
      [S, 'Suba. É só mais um lance. Eu seguro as paredes até você dizer o que tem para dizer.'],
      [D, 'E você?'],
      [S + ':triste', 'Eu mandei continuar. | Eu fico.']
    ],
    'cume': [
      [D, 'Oi?'],
      [D, '...'],
      [_, 'O fim de um andaime velho. Num prego torto, um fio cor de laranja. É do cachecol.'],
      [D, 'Foi aqui.'],
      [D, 'Eu segurava a luz. Fazia frio. O Natã amarrou isto no meu pescoço e disse... | e disse...'],
      [D + ':triste', '...Não. Eu não lembro. | Eu só queria lembrar.'],
      [D, 'Ninguém vai me dizer quem eu era, né?'],
      [D, 'Eu segurava a luz para os outros enxergarem. | Isso eu ainda sei fazer.'],
      [D, 'EI! VOCÊS AÍ EMBAIXO!'],
      [D, 'NÃO FOI UMA LANTERNA! | CAIU UM MENINO!'],
      [D + ':riso', 'FUI EU!']
    ]
  };
  // Abrem sem apertar nada. nata5 entrou na versão 5.2: Boaz não pode sumir sem que se entenda por quê.
  const AUTO = ['acordar', 'nata5', 'luta', 'rende', 'cume'];
  // Fogueiras onde Dag e Boaz se sentam para conversar (na sala, a letra N marca a fogueira). Quem não quiser parar, passa direto.
  const FIRES = { '1-6': 'fogo1', '2-6': 'fogo2', '3-6': 'fogo3', '4-8': 'fogo4', '5-1': 'fogo_martelo', '5-6': 'fogo5', '6-8': 'fogo6', '7-6': 'fogo7', '8-6': 'fogo8', '9-6': 'fogo9' };

  // quem conversa: [a partir de que andar já alcançado, conversa]; vale a última que servir
  const TALK = {
    lia: [[0, 'lia0'], [4, 'lia4'], [8, 'lia8']], boaz0: [[0, 'boaz0']], boaz2: [[0, 'boaz2']], milca4: [[0, 'milca4']], nata: [[0, 'nata5']], boaz5: [[0, 'boaz5']], boaz7: [[0, 'boaz7']],
    noa: [[0, 'noa7'], [8, 'noa8']], icabode: [[0, 'icabode8']], milca8: [[0, 'milca8']], boaz9: [[0, 'boaz9']], boaz10: [[0, 'boaz10']]
  };
  for (const f of Object.values(FIRES)) TALK[f] = [[0, f]];
  const FACE = { 'DAG': 'dag', 'BOAZ': 'boaz', 'NOA': 'noa', 'ICABODE': 'icabode', 'SEM': 'sem', 'MILCA': 'milca', 'LIA': 'lia' };
  // retratos com outra expressão: art/spr/face_<quem>_<humor>.png, feitos por tools/art_rostos.py
  const MOODS = { 'DAG': ['triste', 'riso', 'susto'], 'BOAZ': ['triste', 'riso'], 'SEM': ['triste', 'medo'], 'NOA': ['susto'], 'MILCA': ['barro'] };
  // altura da voz de cada um
  const VOICE = { 'DAG': 1.25, 'BOAZ': 0.62, 'NOA': 1.45, 'ICABODE': 0.85, 'SEM': 0.7, 'MILCA': 1.05, 'LIA': 1.7 };

  // diário: [conversa, texto]; vale o último passo já visto
  const PEOPLE = [
    { face: 'dag', name: 'Dag', steps: [['acordar', 'Caí do céu. Não lembro de nada antes.'], ['fogo1', 'Mais de duzentos riscos na tampa da lanterna.'], ['nata5', 'O meu cachecol era do irmão de Boaz.'], ['boaz7', 'Eu segurava a luz. Eu caí daqui.'], ['noa7', 'Dag quer dizer peixe. Era a marca de todos nós.'], ['icabode8', 'O mural não é profecia. É lembrança.'], ['cume', 'Não lembro quem eu era. Mas disse o que aconteceu.']] },
    { face: 'lia', name: 'Lia', steps: [['acordar', 'Guarda tudo o que cai. Ninguém responde às perguntas dela.'], ['lia0', 'Tem quatro lanternas iguais à minha.'], ['lia4', 'Separou uma toalha, caso eu caia de novo.'], ['lia8', 'Perguntaram o nome dela.']] },
    { face: 'boaz', name: 'Boaz', steps: [['boaz0', 'Carrega uma porta. Muda de assunto.'], ['boaz2', 'Subiu por causa do meu cachecol.'], ['fogo2', 'Conhece a batida que a minha mão sabe.'], ['fogo4', 'Teve uma tempestade. Falta contar o resto.'], ['fogo_martelo', 'Trocou a cabeça do martelo do pai. Natã, o cabo.'], ['nata5', 'Ouviu bater e segurou a porta. Ficou com Natã.'], ['boaz7', 'Desta vez ele veio.'], ['fogo9', 'Quer fazer uma casa. Com um tanque.']] },
    { face: 'milca', name: 'Milca', steps: [['milca4', 'Repete o próprio nome para não perder.'], ['milca8', 'Perdeu. Alguém tem que ficar dizendo.']] },
    { face: 'noa', name: 'Noa', steps: [['noa7', 'Vende certezas. Estão ao contrário.'], ['noa8', 'Agora faz "talvez", um por um.']] },
    { face: 'icabode', name: 'Icabode', steps: [['icabode8', 'Limpou o mural e achou uma data.']] },
    { face: 'sem', name: 'Sem', steps: [['luta', 'O rei. Viu tudo da janela e mandou continuar.'], ['rende', 'Ficou para segurar as paredes.']] }
  ];

  const WORDS = [
    ['ÔR', 'luz'], ['BAYIT', 'casa'], ['OR', 'pele'], ['SHEM', 'nome'], ['MAYIM', 'água'], ['LECHEM', 'pão'], ['ACH', 'irmão'],
    ['YAD', 'mão'], ['QOL', 'voz'], ['ROSH', 'cabeça'], ['DEREKH', 'caminho'], ['ERETS', 'terra'], ['RUACH', 'sopro'], ['LEV', 'coração'],
    ['SHAMAYIM', 'céu'], ['TIKVAH', 'esperança'], ['EMUNAH', 'fé'], ['ADAM', 'gente'], ['AHAVAH', 'amor'], ['SHALOM', 'paz'], ['ZAKHAR', 'lembrar'],
    ['NEFESH', 'alma'], ['DAVAR', 'palavra'], ['OLAM', 'mundo'], ['BERAKHAH', 'bênção'], ['ESH', 'fogo'], ['EVEN', 'pedra'], ['ETS', 'árvore'],
    ['YELED', 'criança'], ['SHIR', 'canção'], ['CHALOM', 'sonho'], ['KOKHAV', 'estrela'], ['YAREACH', 'lua'], ['SHEMESH', 'sol'], ['TSIPOR', 'pássaro'],
    ['DEVASH', 'mel'], ['YAYIN', 'vinho'], ['SHAAR', 'portão'], ['GAN', 'jardim'], ['PERACH', 'flor'], ['CHAVER', 'amigo'], ['ACHOT', 'irmã'],
    ['LAYLAH', 'noite'], ['BOQER', 'manhã'], ['TSECHOQ', 'riso'], ['DIMAH', 'lágrima'], ['EMET', 'verdade'], ['CHAYIM', 'vida'], ['REGEL', 'pé'],
    ['AYIN', 'olho'], ['MAFTEACH', 'chave'], ['PAAMON', 'sino'], ['NER', 'vela'], ['SHEMEN', 'azeite'], ['MASA', 'fardo'], ['SHEM TOV', 'bom nome'],
    ['KATAN', 'pequeno'], ['SULLAM', 'escada'], ['GESHER', 'ponte'], ['DELET', 'porta'], ['CHALON', 'janela'], ['KEN', 'ninho'], ['ZERA', 'semente'],
    ['PRI', 'fruto'], ['GESHEM', 'chuva'], ['KESHET', 'arco-íris'], ['CHOL', 'areia'], ['HAR', 'monte'], ['NAHAR', 'rio'], ['YAM', 'mar'],
    ['SEFER', 'livro'], ['MAPAH', 'mapa'], ['KOFER', 'resgate'], ['MENUCHAH', 'descanso'], ['TODAH', 'obrigado'], ['SLICHAH', 'desculpa'], ['IR', 'cidade'],
    ['CHET', 'culpa'], ['EFER', 'cinza'], ['NAVI', 'profeta'], ['LEVENAH', 'tijolo'], ['CHOMER', 'argila'], ['QIR', 'parede'], ['GAG', 'telhado'],
    ['SHULCHAN', 'mesa'], ['PIGUM', 'andaime'], ['MITAH', 'cama'], ['KOS', 'copo'], ['MELACH', 'sal'], ['CHALAV', 'leite'], ['CHITAH', 'trigo'],
    ['TEENAH', 'figo'], ['RIMON', 'romã'], ['ZAYIT', 'azeitona'], ['TAMAR', 'tâmara'], ['KELEV', 'cão'], ['CHATUL', 'gato'], ['CHAMOR', 'jumento'],
    ['EZ', 'cabra'], ['YONAH', 'pomba'], ['NEMALAH', 'formiga'], ['DEVORAH', 'abelha'], ['PARPAR', 'borboleta'], ['SEARAH', 'tempestade'], ['OZEN', 'orelha'],
    ['PEH', 'boca'], ['ETSBA', 'dedo'], ['BEREKH', 'joelho'], ['KATEF', 'ombro'], ['SEAR', 'cabelo'], ['BEGED', 'roupa'], ['NAAL', 'sapato'],
    ['DAG', 'peixe'], ['CHUT', 'fio'], ['BUBAH', 'boneca'], ['KADUR', 'bola'], ['MISCHAQ', 'brincadeira'], ['MACHOL', 'dança'], ['MANGINAH', 'melodia'],
    ['BEER', 'poço'], ['ASHAN', 'fumaça'], ['ANAN', 'nuvem'], ['TAL', 'orvalho'], ['SHELEG', 'neve'], ['AVIV', 'primavera'], ['TSEL', 'sombra'],
    ['SOD', 'segredo'], ['PACHAD', 'medo'], ['KOACH', 'força'], ['SIPUR', 'história'], ['SHEELAH', 'pergunta'], ['ZIKARON', 'lembrança'], ['OT', 'letra'],
    ['SABA', 'avô'], ['SAVTA', 'avó'], ['SHAKHEN', 'vizinho'], ['OREACH', 'visita'], ['MAQOM', 'lugar'], ['SHENAH', 'sono'], ['SHEQET', 'silêncio'],
    ['MIGDAL', 'torre'], ['TSAAD', 'passo'], ['NESHIMAH', 'respiração'], ['CHIBUQ', 'abraço'], ['MATANAH', 'presente'], ['SIMCHAH', 'alegria'], ['CHERUT', 'liberdade'],
    ['YACHAD', 'junto'], ['MACHAR', 'amanhã'], ['MISHKAL', 'peso'], ['EDER', 'rebanho'], ['KANAF', 'asa'], ['NESHER', 'águia'], ['SHAON', 'relógio']
  ];
  // [texto, condição], com as mesmas condições das falas
  const ENDING = [
    ['Quatro pontas de uma toalha. Boaz numa delas. Em volta, a cidade inteira, parada, olhando para cima.'],
    ['Lia tinha acertado o lugar. Ela ainda comenta.', '@lia4'],
    ['Quando a poeira baixou, havia céu onde antes havia torre. Sem não desceu.'],
    ['O peso não foi embora. Veio inteiro, de uma vez, e muita gente caiu de joelhos. Mas agora havia alguém do lado.'],
    ['Toda tarde, na praça, leem os nomes de quem caiu. Quando ninguém sabe o nome, dizem "Dag", e todo mundo para.'],
    ['Milca voltou devagar. Tem dia em que ela esquece o próprio nome. Aí alguém diz.', '@milca4'],
    ['Natã não acordou. Boaz pôs ele na varanda, com a mão aberta virada para a rua.'],
    ['Numa noite de tempestade, Dag encaixou a mão na dele. A pedra fechou os dedos. Só um pouco.'],
    ['O cabo do martelo quebrou no meio da obra. Boaz fez outro e foi contar na varanda: "É o mesmo. Você ganhou."', '@fogo_martelo'],
    ['Nos fundos tem um tanque. O peixe dorme no quarto ao lado.', '@fogo9'],
    ['Dag nunca lembrou de quem era. Algumas noites, sai de casa só para poder voltar.'],
    ['Uma batida. Uma espera comprida. Depois, duas.'],
    ['E Boaz abre.']
  ];
  // legendas das cenas (scripts/cenas.gd): [começa, termina, texto], em segundos. As outras cenas não têm texto.
  const CENAS = {
    fall: [
      [6.8, 10.2, 'Uma noite, caiu alguma coisa da torre.'],
      [11.0, 14.0, 'Foi uma lanterna, disse o rei.'],
      [15.0, 18.0, 'No outro dia, o peso começou.'],
      [18.5, 21.0, 'Cada um fez um tijolo da sua culpa.'],
      [22.0, 25.8, 'E pôs na torre, para não sentir mais.'],
      [26.6, 30.6, 'Quem morava lá dentro começou a ouvir as paredes.'],
      [31.6, 34.8, 'Uns viraram pedra. Outros, bicho.'],
      [35.4, 38.4, 'E ninguém disse o que tinha caído.'],
      [39.6, 43.0, 'Doze anos depois, alguém disse.']
    ],
    boaz: [[0.7, 3.4, 'Doze anos sem dar um passo.'], [7.6, 9.6, 'Aí, um.']],
    chama: [[0.7, 2.7, 'Não queima.'], [5.1, 7.6, 'Parece que estava esperando.']]
  };
  const ENDING_ALL = 'Todas as palavras da torre voltaram para a cidade. No começo, a mais usada foi "desculpa". Depois, "entra".';
  const ENDING_SOME = 'Algumas palavras ainda estão entre os tijolos caídos. Dá para voltar e procurar.';
  const CREDITS = [
    ['BABEL: AQUELE QUE TRAZ A LUZ', ''], ['Criação e direção', 'calielmoras'], ['Roteiro, código, arte, música e testes', 'feitos com Claude, da Anthropic'],
    ['Instrumentos gravados', 'Versilian Community Sample Library e VSCO 2 CE (CC0)'], ['Fontes', 'Pixelify Sans e VT323 (SIL Open Font License 1.1)'], ['Motor', 'Godot Engine, licença MIT'],
    ['', '© 2014-presente Godot Engine contributors. © 2007-2014 Juan Linietsky, Ariel Manzur.'], ['', 'Textos completos das licenças na pasta do jogo, em LICENCAS.txt']
  ];

  const api = { HINTS, DIALOGS, AUTO, FIRES, TALK, FACE, MOODS, VOICE, PEOPLE, WORDS, ENDING, ENDING_ALL, ENDING_SOME, CENAS, CREDITS };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Story = api;
})(typeof window !== 'undefined' ? window : globalThis);
