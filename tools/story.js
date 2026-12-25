// BABEL — roteiro e textos (versão 5.9). A história inteira, com as pistas e onde cada uma se paga, está em docs/roteiro.md.
// Regras da história: Dag não tem pais e a origem nunca é explicada. Deus não existe: as pessoas é que o procuram.
// A torre está viva, mas não fala. A profecia é só imagem: um mural em oito pedaços, achado aos poucos.
// A regra da torre: cada um sobe para fazer uma pergunta a Deus. Quem espera a resposta não envelhece e acaba virando pedra. É a espera que segura a torre: quem desiste de esperar desce, e um tijolo cai.
// As cenas que abrem sozinhas contam o essencial. As fogueiras aprofundam, mas ninguém precisa delas para entender o final.
// A dúvida que atravessa o jogo: se tudo em alguém muda, ainda é a mesma pessoa? E quem responde pelo que ela fez? Cada um diz uma coisa, e ninguém fecha a questão.
// Pouca gente, uma pessoa de cada vez. Só cinco cenas abrem sozinhas (AUTO); as outras esperam o botão de conversar.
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
    '5-12': 'Peregrino parado em cima de você? {k:up} + {k:dash} solta ele',
    '10-5': 'Quando brilhar dourado, atravesse com o impulso'
  };

  const D = 'DAG', B = 'BOAZ', N = 'NOA', I = 'ICABODE', S = 'SEM', L = 'LIA', _ = '', TOC = '*';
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
      [L, 'Nem da sua mãe?'],
      [D + ':triste', '...Nem se eu tinha uma.'],
      [L, 'Hum. | Quando eu perco uma coisa, procuro no lugar de onde ela caiu. Você caiu lá de cima, do lado da torre.'],
      [D, 'O que tem lá em cima?'],
      [L, 'Dizem que é Deus. Todo mundo sobe para perguntar alguma coisa. | Ninguém desceu ainda para contar a resposta.'],
      [D, 'Então eu vou perguntar de onde eu vim.']
    ],
    'lia0': [
      [L, 'Eu guardo tudo o que cai. Colher, sandália, um sino sem badalo. Gente é a primeira vez.'],
      [D, 'Cai muita coisa?'],
      [L, 'Todo dia. A torre vai subindo, e as coisas vão escorregando dela.'],
      [L, 'Sabia que a porta dela já foi outra? A de quando eu era pequena agora é uma janela, láááá no alto.'],
      [D, 'Como é que uma porta vira janela?'],
      [L, 'Sei lá. Todo mundo só olha para cima. Ninguém repara no que acontece embaixo.'],
      [D, 'Mas aí ainda é a mesma torre?'],
      [L, '...Boa pergunta. | Fica no lugar da mesma torre.'],
      [L, 'Se descobrir de onde você caiu, volta e me conta? | As pessoas sobem e esquecem de voltar.']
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
      [D, 'Desde quando?'],
      [L, 'Desde que começou a descer gente. Saem da torre piscando, com poeira na cabeça, e perguntam que ano é.'],
      [D, 'Você está com medo?'],
      [L, 'Estou. Mas aconteceu uma coisa boa. A moça do poço perguntou o meu nome.'],
      [L, 'Ela mora aqui do lado desde que eu nasci.']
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
      [B, 'Faz três anos que eu vou subir.'],
      [B + ':triste', 'Meu irmão entrou por ali com uma pergunta. Eu fico aqui, caso ele saia.'],
      [D, 'Eu posso procurar por ele. Como ele é?'],
      [B, 'Natã. Igual a mim. | Só que ria mais.']
    ],
    // ---------- a torre
    'fogo1': [
      [_, 'Na tampa da lanterna tem um rosto. Dag leva um susto.'],
      [D, '...Oi.'],
      [D, 'Você é mais novo do que eu pensava.'],
      [_, 'Dag mexe a boca. O rosto também.'],
      [D, 'A minha mão sabe segurar isto no escuro. Só que eu não lembro de ter aprendido.'],
      [D + ':triste', 'Se tem alguém me procurando, está procurando o de antes. | Será que eu sirvo?'],
      [_, 'O rosto na tampa faz cara de quem também queria saber.']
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
      [B, 'Se o meu irmão voltar, vai precisar ter onde bater.'],
      [D, 'Ele pode bater em outra.'],
      [B, 'Pode. | Mas esta ele conhece.'],
      [D, 'O que ele foi perguntar lá em cima?'],
      [B + ':triste', 'Por que o nosso pai morreu.'],
      [D, 'E se ele bater, como você vai saber que é ele?'],
      [B, 'A gente tem uma batida. Desde pequeno. Uma, espera, e depois duas.'],
      [TOC, 'Toc. || Toc, toc.'],
      [D, 'E se for alguém imitando?'],
      [B, 'Ninguém ia imitar. É uma batida muito boba.'],
      [_, 'Dag bate com o dedo na tampa da lanterna.'],
      [TOC, 'Toc. Toc, toc.'],
      [B, 'Errou a espera. É mais comprida.'],
      [TOC, 'Toc. || Toc, toc.'],
      [B + ':riso', '...Isso.']
    ],
    'fogo3': [
      [B, 'Nunca mais faça aquilo.'],
      [D + ':riso', 'O impulso? Boaz, eu VOEI!'],
      [B, 'Eu vi. Foi horrível.'],
      [B, 'Você não tem medo de cair?'],
      ['?', 'medo', [
        ['Tenho. Por isso eu não olho.', [[B, 'Então deixa que eu olho por você.']]],
        ['Cair eu já sei. O resto é que não.', [[B, '...O resto ninguém sabe. A gente vai aprendendo no caminho.']]]]],
      [D, 'A sua porta tem cheiro de barco.'],
      [B, 'Você já esteve num barco?'],
      [D, '...Não sei. Mas é cheiro de barco.'],
      [B, 'É piche. Meu pai comprou essa madeira já velha. Veio com o piche e com os riscos.'],
      [_, 'São riscos fundos, só do lado de fora. Muitos. Todos na altura de uma mão.'],
      [D, 'Parece que alguém queria entrar.'],
      [B + ':triste', '...Dorme, Dag.']
    ],
    'sem4': [
      [S, 'Não precisa correr. A lâmpada não vai apagar.'],
      [D, 'É você que acende todas elas?'],
      [S, 'Alguém podia pisar em falso no escuro. Meu nome é Sem.'],
      [D, 'As suas mãos estão pretas.'],
      [S, 'Piche. Não sai. Faz tempo que eu parei de tentar.'],
      [S, 'Você subiu sem tijolo. Todo mundo traz um, e a pergunta junto.'],
      [B, 'Meu irmão trouxe. Natã. Faz três anos.'],
      [S, 'Então está mais acima, esperando a resposta. Não se preocupe. Quem espera aqui dentro não envelhece.'],
      [D, 'E você, está esperando há quanto tempo?'],
      [S, 'Falta pouco.'],
      [_, 'Sem repara na porta. Demora demais olhando para ela.'],
      [S + ':medo', '...Onde você arranjou essa madeira?'],
      [B, 'Era da casa do meu pai.'],
      [S + ':triste', 'Deixe aqui. É peso demais para uma subida.'],
      [B, 'Já me disseram.'],
      [S, 'Boa subida, criança. Se você cair, eu acendo outra.']
    ],
    'fogo4': [
      [D, 'O homem das lâmpadas ficou com medo da sua porta.', '@sem4'],
      [D, 'Boaz, por que essa porta tem riscos do lado de fora?', '!@sem4'],
      [B, 'É uma porta grande.'],
      [D, 'Você faz isso.'],
      [B, 'O quê?'],
      [D, 'Eu falo uma coisa e você responde outra. Desde o primeiro dia.'],
      [B, '...'],
      [B + ':triste', 'O Natã voltou.'],
      [D + ':susto', 'Voltou? Quando?'],
      [B + ':triste', 'Eu contei que ele entrou na torre e eu fiquei. É verdade. Só que, uma noite, ele voltou.'],
      [D, 'Então por que ele está aqui em cima?'],
      [B, 'Come alguma coisa. Amanhã tem mais escada.'],
      [D, '...'],
      [D, 'Tudo bem. Você me conta quando der.']
    ],
    'fogo_martelo': [
      [B, 'Você disse para eu contar quando desse.', '@fogo4'],
      [B, 'Aquilo ainda não dá. Mas tem uma parte de antes que dá.', '@fogo4'],
      [D, 'Boaz, como era a sua casa?', '!@fogo4'],
      [B, 'Era uma oficina com duas camas no fundo. O Natã media, eu pregava.'],
      [B + ':riso', 'Ele media cantando. Por isso saía tudo meio torto.'],
      [B, 'O martelo era do nosso pai. Um dia quebrou o cabo, e o Natã fez outro. Depois rachou a cabeça, e eu troquei.'],
      [D, 'Então não sobrou nada do martelo do seu pai.'],
      [B, 'Foi o que eu disse! O Natã jurava que era o mesmo. A gente brigou até a sopa esfriar.'],
      [D, 'E o seu pai achava o quê?'],
      [B, 'Que a sopa estava fria.'],
      ['?', 'martelo', [
        ['É o mesmo martelo.', [[B, 'Você ia se dar bem com o Natã. | Ele também não sabia explicar.']]],
        ['Já é outro.', [[B, 'Pois é. | Só que eu continuei chamando de "martelo do pai".']]]]],
      [B, 'No fim daquele inverno, o pai morreu. O martelo ficou.'],
      [B + ':triste', 'Eu devia ter deixado o Natã ganhar.']
    ],
    'fogo5': [
      [D, 'Você está olhando o rosto de cada um deles.'],
      [B, 'Procuro o nariz do meu pai. Ficou para nós dois.'],
      [D, 'Será que dói, virar pedra?'],
      [B, 'Acho que não. A pessoa faz a pergunta e para um pouquinho para esperar a resposta. | Depois espera mais um pouquinho.'],
      [D, 'E por que eles andam atrás da minha lanterna? Eu não tenho resposta nenhuma.'],
      [B, 'Não. Mas você vira a cabeça quando eles passam. Deve fazer tempo que ninguém vira.'],
      [_, 'Um deles pisca, sacode a poeira e começa a descer. Em algum lugar da torre, cai um tijolo.'],
      [D + ':susto', 'Fui eu?'],
      [B, 'Foi ele. Cansou de esperar.'],
      [D, 'Se você parasse, eu ia te esperar.'],
      [B, 'Não. Se eu parar, você me empurra.'],
      [D, 'Com força?'],
      [B + ':riso', 'Eu carrego uma porta, Dag. Com bastante força.']
    ],
    'nata5': [
      [B + ':triste', '...Natã.'],
      [D + ':susto', 'É o seu irmão?'],
      [B + ':triste', 'Nosso pai morreu, e ele quis subir para perguntar por quê. Eu disse que, se ele fosse, não precisava mais voltar para casa.'],
      [B + ':triste', 'Ele foi. | Aí, uma noite, os fornos pegaram fogo. Ele desceu correndo atrás de mim e bateu nesta porta.'],
      [B + ':triste', 'Uma. | Espera. | Duas. É a nossa batida, desde pequenos.'],
      [D, 'E você não ouviu.'],
      [B + ':triste', 'Ouvi. Eu estava encostado nela. | Quis que ele batesse mais uma vez. Só mais uma, e eu abria.'],
      [B + ':triste', 'Ele não bateu.'],
      [B + ':triste', 'De manhã só tinha as pegadas dele na cinza, voltando para cá.'],
      [TOC, 'Toc. || Toc, toc.'],
      [D + ':susto', 'Boaz. | A mão dele.'],
      [B + ':triste', '...No meu ombro. A espera comprida e tudo.'],
      [B + ':triste', 'Eu não posso subir agora. Não vou deixar ele do lado de fora de novo.'],
      [D + ':triste', 'Eu sei. Fica.'],
      [B, 'E você?'],
      [D, 'Se precisar, eu bato. Uma, espera, duas.']
    ],
    'boaz5': [[B, 'Vai, Dag. Daqui eu escuto.']],
    'fogo6': [
      [D, 'Boaz, segura a...'],
      [D + ':triste', '...'],
      [D, 'As pedras deste andar demoram para esquecer que eu pisei nelas.'],
      [D, 'Antes de cair, eu não lembrava de nada, e não doía. | Porque não faltava ninguém.'],
      [D + ':triste', 'Agora falta.'],
      [_, 'Dag encosta a orelha na parede. Depois, o nó do dedo.'],
      [TOC, 'Toc. || Toc, toc.'],
      [_, 'Ninguém responde.'],
      [D + ':triste', '...A espera estava certa.']
    ],
    'boaz7': [
      [TOC, 'Toc. || Toc, toc.'],
      [D + ':susto', 'Boaz?!'],
      [B, 'Você bateu. | Demorei. Era bastante escada.', '@fogo6'],
      [D, 'Você ouviu? Lá de baixo?', '@fogo6'],
      [B, 'Encostei a cabeça na porta para dormir. Veio pela madeira.', '@fogo6'],
      [B, 'Você não bateu.', '!@fogo6'],
      [D, 'Eu não queria atrapalhar vocês dois.', '!@fogo6'],
      [B, 'Fiquei sentado, esperando você bater. Aí pensei: eu já esperei demais atrás desta porta.', '!@fogo6'],
      [D, 'E o Natã?'],
      [B, 'Pedi desculpa. Contei tudo desde o começo, sem mudar de assunto.'],
      [B + ':triste', 'Quando acabei, ele pôs as duas mãos na porta e me empurrou.'],
      [D + ':triste', 'Ele está com raiva de você?'],
      [B, 'Foi o que eu achei. Levei a noite inteira para reparar em que direção ele empurrava.'],
      [B + ':riso', 'Era para cima. | Era para cá.'],
      [_, 'Dag abraça a porta, que é a parte de Boaz que os braços alcançam.'],
      [B, '...Cuidado. Tem farpa.']
    ],
    'noa7': [
      [N, 'Certezas! Certezas frescas! Colhidas hoje, sem uma dúvida dentro!'],
      [D, 'Para que serve uma certeza?'],
      [N, 'Para parar de perguntar! É o que mais sai.'],
      [N, 'Olha esta: a ordem dos selos da sala lá dentro. Está no meu cartaz, da esquerda para a direita.'],
      [B, 'Quanto custa?'],
      [N, 'Para vocês, nada.'],
      [B, 'Então tem defeito.'],
      [N + ':susto', 'Que ofensa! O cartaz é ótimo! Ele só está... | ao contrário.'],
      [N, 'Espera. Vira a lanterna. D, A, G... Isso não é rabisco, é palavra velha. Eu vendo dessas.'],
      [D + ':susto', 'Você sabe o que quer dizer?!'],
      [N, 'Sei. | "Peixe".'],
      [D, '...Peixe.'],
      [N, 'Um peixe que caiu do céu. Eu não conseguia vender essa nem se fosse mentira.'],
      [_, 'Boaz faz um barulho esquisito. Dag demora para entender que é uma risada.']
    ],
    'noa8': [
      [N, 'Acabou o estoque. Com esse tanto de tijolo caindo, ninguém compra mais certeza.'],
      [N, 'Agora só me pedem "talvez". Talvez dê tempo. Talvez ele volte.'],
      [D, 'Você já vendeu certeza de quem a pessoa é?'],
      [N, 'Já! Vendia bem. | Devolviam em uma semana. Diziam que não servia mais.'],
      [N, 'Talvez dá mais trabalho. Certeza eu fazia igual para todo mundo. Talvez tem que ser um por um.']
    ],
    'fogo7': [
      [B, 'Boa noite, Peixe.', '@noa7'],
      [D, 'Não.', '@noa7'],
      [B + ':riso', 'Não o quê, Peixe?', '@noa7'],
      [D, 'É a única coisa que eu sei de mim, e é um bicho.', '@noa7'],
      [B, 'É um bom bicho.', '@noa7'],
      [D, 'Boaz, conta uma história.', '!@noa7'],
      [B, 'Meu pai contava da água grande. Levou boi, levou casa, levou gente. Peixe, não.'],
      [D, 'Por que peixe não?'],
      [B, 'Para o peixe não era o fim do mundo. Era só mais lugar.'],
      [D, 'E as pessoas?'],
      [B, 'Uma família tinha um barco. O barco tinha uma porta só. Dizem que foi Deus quem fechou.'],
      [D, 'E se não foi?'],
      [B + ':triste', '...Aí foi alguém que estava perto da porta.'],
      [D, '...'],
      [D, 'Boa noite, Boaz.'],
      [B, 'Boa noite, Peixe.', '@noa7'],
      [B, 'Boa noite, Dag.', '!@noa7']
    ],
    'fogo8': [
      [B, 'Ando pensando naquele martelo.', '@fogo_martelo'],
      [B, 'Meu pai tinha um martelo. O Natã trocou o cabo, eu troquei a cabeça. Nunca soubemos se ainda era o mesmo.', '!@fogo_martelo'],
      [B + ':triste', 'O homem que segurou a porta. Tem noite em que eu digo para mim que aquele era outro.'],
      [D, 'E ajuda?'],
      [B, 'Dá para dormir. | Aí eu lembro que quem pregava tábua com o Natã também era ele. E esse eu não quero mandar embora.'],
      [D, 'Não dá para ficar só com um?'],
      [B, 'Já tentei. Eles vêm juntos.'],
      [D + ':triste', 'Comigo não veio nenhum.'],
      [D + ':triste', 'Boaz... e se antes de cair eu fiz uma coisa ruim? Eu não lembro. | Ainda fui eu?'],
      [B, '...'],
      [B, 'Se alguém batesse na sua porta para cobrar, o que você ia dizer?'],
      ['?', 'antes', [
        ['Ia pedir desculpa.', [[B, 'Por uma coisa que você nem lembra?'], [D, 'Quem bateu lembra.']]],
        ['Ia dizer que não fui eu.', [[B, 'E ia ser verdade?'], [D + ':triste', 'Não sei. | Acho que eu ia ficar com a mão na porta.']]]]],
      [B, 'Eu não tenho resposta para isso, Dag.'],
      [D, 'Eu sei. Só não queria ficar com a pergunta sem ninguém.']
    ],
    'icabode8': [
      [I, 'Não encoste! São quarenta anos limpando essa parede, sempre com o mesmo pincel! | Só troquei os pelos. E o cabo.'],
      [_, 'Dag olha para Boaz. Boaz olha para o teto.', '@fogo_martelo'],
      [D, 'São os desenhos dos outros andares.'],
      [I, 'E este é o último. Uma criança que não é de ninguém cai do céu, sobe com uma luz, e a torre se parte.'],
      [D + ':triste', 'Que não é de ninguém...'],
      ['?', 'profecia', [
        ['Sou eu?', [[I, 'Você tem a lanterna e o tamanho. O resto é com você. Parede não escolhe ninguém.']]],
        ['E se eu não quiser?', [[I, 'Aí fica sendo só tinta. | Passei quarenta anos com medo de alguém me perguntar isso.']]]]],
      [I, 'Eu ensinava que a mão de Deus pintou isto. Aí, debaixo da poeira, achei marca de dedo. De gente, grosso de piche.'],
      [D + ':susto', 'O Sem tem a mão assim.', '@sem4'],
      [I, 'E o último pedaço, essa pessoa repintou tantas vezes que gastou a pedra.'],
      [D, 'Por que só o último?'],
      [I, 'Também me perguntei. Quem dá um aviso, pinta uma vez.'],
      [I, 'Quem repete assim não está avisando. | Está pedindo.'],
      [B, 'Pedindo o quê?'],
      [I, 'Que alguém venha.']
    ],
    'sem8': [
      [S, 'Você caiu {quedas} até aqui. Eu contei.', '#1'],
      [D, 'E toda vez tinha uma luz acesa quando eu levantava.', '#1'],
      [S, 'Você não caiu nenhuma vez. Fiquei o caminho todo com o pavio na mão, esperando.', '#0'],
      [D, 'Sem. Quem está lá em cima?'],
      [S + ':triste', '...'],
      [S + ':triste', 'Vento.'],
      [S + ':triste', 'Eu fui o primeiro a subir. Tinha uma pergunta só. Esperei a noite inteira, e ninguém respondeu.'],
      [S + ':triste', 'Quando desci, estavam todos na escada, me olhando. Eu disse que faltava pouco. | Faz quinhentos anos que falta pouco.'],
      ['?', 'mentira', [
        ['Conta para eles.', [[S, 'E deixo o quê no lugar? É essa espera que segura a torre de pé. E eles moram nela.']]],
        ['Você guardou isso sem ninguém?', [[S + ':triste', 'Não me olhe assim, criança. Guarde essa cara para quem merece.']]]]],
      [B, 'Meu irmão virou pedra esperando essa resposta.'],
      [_, 'Sem estende a mão para a porta de Boaz. A mão treme. Ele não encosta.'],
      [S + ':medo', '...Vocês também ouvem? As batidas?'],
      [B, 'Que batidas?'],
      [S + ':triste', 'Nada. É o vento.'],
      [S + ':triste', 'Volte daqui. Por favor. Se você chegar lá em cima, vai contar para todo mundo. E eu não vou poder deixar.'],
      [D, 'Eu preciso ver. Ainda não fiz a minha pergunta.']
    ],
    'fogo9': [
      [B, 'Não estou vendo a minha mão.'],
      [_, 'Dag põe a lanterna no chão, entre os dois.'],
      [D, 'Quando isso acabar, o que você vai fazer?'],
      [B, 'Uma casa. Já tenho a porta.', '!@fogo_martelo'],
      [B, 'Uma casa. Já tenho a porta. E o martelo do meu pai.', '@fogo_martelo'],
      [D + ':riso', 'Então agora ele é do seu pai?', '@fogo_martelo&martelo=1'],
      [D + ':riso', 'Então ele é mesmo do seu pai!', '@fogo_martelo&martelo=0'],
      [B, '...Hoje é.', '@fogo_martelo'],
      [D + ':riso', 'Ha!', '!@fogo_martelo'],
      [B, 'É sério. A porta é a parte mais difícil.', '!@fogo_martelo'],
      [B, 'Um quarto para o Natã, se ele quiser. E, nos fundos, um tanque.'],
      [D, 'Tanque para quê?'],
      [B, 'Para peixe.'],
      [D + ':susto', '...'],
      [D, 'Isso foi uma piada?'],
      [B + ':riso', 'Foi. | E foi um convite.']
    ],
    'boaz9': [
      [D, 'Abrão, Terá, Naor, Serugue... Os andares têm nome de gente.'],
      [B, 'De quem estava vivo quando o andar foi feito. Repare: cada um é o pai do que está embaixo.'],
      [D, 'O mais velho não devia ficar no chão?'],
      [B, 'Numa casa, sim. Mas esta aqui cresce por baixo. O tijolo novo entra pelos fornos e empurra o resto.'],
      [D, 'Por isso a porta da Lia virou janela!', '@lia0'],
      [D, 'E por que agora ela está caindo?'],
      [B, 'Cada um que cansa de esperar e desce, solta um tijolo. Venho reparando desde o andar 5.'],
      [D, 'Então o que segura a torre não é o barro.'],
      [B, 'Não. É a espera.'],
      [D, 'Este andar é Arfaxade. Falta um nome.'],
      [B, 'É. | Falta o pai dele. O que começou.']
    ],
    'boaz10': [
      [B, 'Daqui eu não passo. A porta não cabe no vão.'],
      [D, 'Você podia deixar ela aqui.'],
      [B, 'Podia. Hoje eu até podia.'],
      [B, 'Mas, quando você contar que não tem ninguém lá em cima, ela cai. E tem gente morando embaixo.', '@sem8'],
      [B, 'Mas ela está se soltando. Se cair de uma vez, tem gente morando embaixo.', '!@sem8'],
      [B, 'Alguém precisa ir batendo de porta em porta.'],
      [D, 'E eu, que vou estar no alto?'],
      [B, 'Você cai, e eu vou estar embaixo.'],
      [D, 'Você nem sabe onde eu vou cair.'],
      [B, 'A sua amiga sabe. Ela tirou até as pedras.', '@lia4'],
      [B, 'Vou perguntar para a menina que guarda as coisas. Ela deve ter isso anotado.', '!@lia4'],
      [D + ':triste', 'Boaz. | Eu não queria ir sem você.'],
      [B + ':triste', 'Eu sei. | Eu também não.'],
      [B, 'Não precisa olhar para baixo. Eu olho por você.', '@fogo3&medo=0'],
      [B, 'Cair você já sabe. O resto a gente vê no caminho.', '@fogo3&medo=1'],
      [B, 'Uma, espera, duas. Eu venho.'],
      [D, '...Até já, Boaz.'],
      [B + ':riso', 'Até já, Peixe.', '@noa7'],
      [B + ':riso', 'Até já, Dag. Amarre o cachecol.', '!@noa7']
    ],
    'luta': [
      [S, 'Você veio mesmo.'],
      [D, 'As marcas no mural são dos seus dedos. Foi você que me pediu para vir.', '@icabode8'],
      [D, 'Você acendeu cada lâmpada até aqui. Você queria que eu chegasse.', '!@icabode8'],
      [S + ':triste', 'Queria. | Num dia em que eu tive mais coragem do que hoje.'],
      [D, 'Tem alguém lá em cima?', '!@sem8'],
      [S + ':triste', 'Vento. Eu fui o primeiro a subir, há quinhentos anos. Desci e disse a todos que faltava pouco.', '!@sem8'],
      [D, 'Qual era a sua pergunta?'],
      [S + ':triste', 'Eu tinha a sua idade quando a água veio. Meu pai fez um barco. Eu fiquei com as costas na porta.'],
      [S + ':triste', 'Do lado de fora, bateram. Um dia. Dois. | No terceiro, pararam.'],
      [D + ':susto', 'Os riscos na porta do Boaz...', '@fogo3'],
      [S + ':medo', 'É a mesma madeira. Eu conheço cada um.', '@fogo3'],
      [S + ':triste', 'Meu pai disse que quem fechou aquela porta foi Deus. Eu subi para perguntar se era verdade.'],
      [D + ':triste', 'E não tinha ninguém. Então quem fechou...'],
      [S + ':medo', 'Não diga!'],
      [S + ':medo', 'Enquanto alguém esperar, a torre fica de pé. E enquanto ela ficar de pé, ainda pode ter sido Ele!'],
      [S + ':medo', 'Saia da minha porta, criança!']
    ],
    'rende': [
      [S + ':triste', '...'],
      [_, 'De muito longe, lá do pé da torre:'],
      [TOC, 'Toc. || Toc, toc.'],
      [S + ':medo', 'Não. | De novo, não.'],
      [D, 'Sem, escuta. É o Boaz. Essa é a batida dele.'],
      [TOC, 'Toc, toc, toc. Toc, toc. Toc.'],
      [S + ':medo', 'São muitos. São muitos, batendo.'],
      [D, 'É a cidade. Eles não querem entrar. Estão chamando a gente para sair.'],
      [S + ':triste', 'Eu não sei abrir. Só aprendi a segurar.'],
      [S + ':triste', 'Quem encostou naquela porta foi um menino. Eu tenho quinhentos anos. | Por que ainda é a minha mão que treme?'],
      [D, 'Não sei. Mas, se não fosse a sua, não ia adiantar pedir desculpa.', '@fogo8&antes=0'],
      [D, 'Não sei. Eu também queria poder dizer que não fui eu.', '@fogo8&antes=1'],
      [D, 'Não sei.', '!@fogo8'],
      ['?', 'perdao', [
        ['É só soltar.', [[S + ':triste', '...Só isso. | Quinhentos anos, e era só isso.']]],
        ['Eu abro com você.', [[S + ':triste', 'A sua mão é tão pequena. | ...A minha também era.']]]]],
      [S, 'Você me mandou contar para eles. Então eu conto. De pé, em voz alta. Vou tremer muito.', '@sem8&mentira=0'],
      [S, 'Você teve pena de mim, no jardim. Eu mandei guardar. | Obrigado por não ter guardado.', '@sem8&mentira=1'],
      [S, 'Eu vou descer e contar para eles. De pé, em voz alta. Vou tremer muito.', '!@sem8'],
      [S, 'Eu vou descer e contar para eles. De pé, em voz alta.', '@sem8&mentira=1'],
      [S, 'Suba. Veja com os seus olhos e diga a verdade lá de cima, para todo mundo ouvir. | Pode deixar cair.']
    ],
    'cume': [
      [D, 'Oi?'],
      [D, '...'],
      [D, 'É só chão.'],
      [D, 'Barro seco. Uma fogueira que o Sem devia acender para ele mesmo.'],
      [D, 'E um tijolo velho, com uma mão marcada em piche.'],
      [_, 'Dag põe a mão em cima. É do mesmo tamanho.'],
      [D, 'Eu ia perguntar de onde eu vim. E se quem estava lá ainda sou eu.'],
      [D + ':triste', '...'],
      [D, 'Ninguém vai responder, né? | Engraçado. Eu achei que ia doer mais.'],
      [D + ':riso', 'Acho que é porque eu já sei para onde eu vou.'],
      [D, 'Ei! Vocês aí embaixo! Não tem ninguém aqui! | Podem parar de esperar! Eu estou descendo!']
    ]
  };
  // Abrem sem apertar nada. nata5 entrou na versão 5.2: Boaz não pode sumir sem que se entenda por quê.
  const AUTO = ['acordar', 'nata5', 'luta', 'rende', 'cume'];
  // Fogueiras onde Dag e Boaz se sentam para conversar (na sala, a letra N marca a fogueira). Quem não quiser parar, passa direto.
  const FIRES = { '1-6': 'fogo1', '2-6': 'fogo2', '3-6': 'fogo3', '4-8': 'fogo4', '5-1': 'fogo_martelo', '5-6': 'fogo5', '6-8': 'fogo6', '7-6': 'fogo7', '8-6': 'fogo8', '9-6': 'fogo9' };
  // o que Sem grita quando perde cada parte da luta
  const BOSS = ['Não batam! Por favor, não batam!', 'Eu seguro! Eu sempre segurei!'];

  // quem conversa: [a partir de que andar já alcançado, conversa]; vale a última que servir
  const TALK = {
    lia: [[0, 'lia0'], [4, 'lia4'], [8, 'lia8']], boaz0: [[0, 'boaz0']], boaz2: [[0, 'boaz2']], sem4: [[0, 'sem4']], nata: [[0, 'nata5']], boaz5: [[0, 'boaz5']], boaz7: [[0, 'boaz7']],
    noa: [[0, 'noa7'], [8, 'noa8']], icabode: [[0, 'icabode8']], sem8: [[0, 'sem8']], boaz9: [[0, 'boaz9']], boaz10: [[0, 'boaz10']]
  };
  for (const f of Object.values(FIRES)) TALK[f] = [[0, f]];
  const FACE = { 'DAG': 'dag', 'BOAZ': 'boaz', 'NOA': 'noa', 'ICABODE': 'icabode', 'SEM': 'sem', 'LIA': 'lia' };
  // retratos com outra expressão: art/spr/face_<quem>_<humor>.png, feitos por tools/art_rostos.py
  const MOODS = { 'DAG': ['triste', 'riso', 'susto'], 'BOAZ': ['triste', 'riso'], 'SEM': ['triste', 'medo'], 'NOA': ['susto'] };
  // altura da voz de cada um
  const VOICE = { 'DAG': 1.25, 'BOAZ': 0.62, 'NOA': 1.45, 'ICABODE': 0.85, 'SEM': 0.7, 'LIA': 1.7 };

  // diário: [conversa, texto]; vale o último passo já visto
  const PEOPLE = [
    { face: 'dag', name: 'Dag', steps: [['acordar', 'Caí do céu. Não lembro de nada antes.'], ['fogo1', 'Vi o meu rosto pela primeira vez. Eu acho.'], ['noa7', 'Meu nome quer dizer peixe. Boaz riu.'], ['fogo8', 'E se antes de cair eu fiz algo ruim? Fui eu?'], ['icabode8', 'A criança do mural tem a minha lanterna.'], ['cume', 'Não sei de onde vim. Sei para onde vou.']] },
    { face: 'lia', name: 'Lia', steps: [['acordar', 'Guarda tudo o que cai do céu.'], ['lia4', 'Separou uma toalha, caso eu caia de novo.'], ['lia8', 'Perguntaram o nome dela.']] },
    { face: 'boaz', name: 'Boaz', steps: [['boaz0', 'Carrega uma porta. Muda de assunto.'], ['boaz2', 'Subiu por causa do meu cachecol.'], ['fogo2', 'Guarda a porta para o irmão ter onde bater.'], ['fogo4', 'O irmão voltou uma noite. Falta contar o resto.'], ['fogo_martelo', 'Trocou a cabeça do martelo do pai. Natã, o cabo.'], ['nata5', 'Esperou o irmão bater mais uma vez. Ficou com Natã.'], ['boaz7', 'Desta vez ele veio.'], ['fogo8', 'Queria que quem segurou a porta fosse outro.'], ['fogo9', 'Quer fazer uma casa. Com um tanque.']] },
    { face: 'sem', name: 'Sem', steps: [['sem4', 'Acende as lâmpadas. Tem piche nas mãos.'], ['sem8', 'Subiu, achou só vento e disse que faltava pouco.'], ['luta', 'Tinha a minha idade. Estava encostado na porta.'], ['rende', 'Soltou.']] },
    { face: 'noa', name: 'Noa', steps: [['noa7', 'Vende certezas. Estão ao contrário.'], ['noa8', 'Agora faz "talvez", um por um.']] },
    { face: 'icabode', name: 'Icabode', steps: [['icabode8', 'Limpou o mural. Quem pintou estava pedindo.']] }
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
    ['SEFER', 'livro'], ['MAPAH', 'mapa'], ['KOFER', 'piche, e também resgate'], ['MENUCHAH', 'descanso'], ['TODAH', 'obrigado'], ['SLICHAH', 'desculpa'], ['IR', 'cidade'],
    ['CHET', 'culpa'], ['EFER', 'cinza'], ['NAVI', 'profeta'], ['LEVENAH', 'tijolo'], ['CHOMER', 'argila'], ['QIR', 'parede'], ['GAG', 'telhado'],
    ['SHULCHAN', 'mesa'], ['TEVAH', 'arca'], ['MITAH', 'cama'], ['KOS', 'copo'], ['MELACH', 'sal'], ['CHALAV', 'leite'], ['CHITAH', 'trigo'],
    ['TEENAH', 'figo'], ['RIMON', 'romã'], ['ZAYIT', 'azeitona'], ['TAMAR', 'tâmara'], ['KELEV', 'cão'], ['CHATUL', 'gato'], ['CHAMOR', 'jumento'],
    ['EZ', 'cabra'], ['YONAH', 'pomba'], ['NEMALAH', 'formiga'], ['DEVORAH', 'abelha'], ['PARPAR', 'borboleta'], ['MABUL', 'dilúvio'], ['OZEN', 'orelha'],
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
    ['Quatro pontas de uma toalha. Boaz numa delas. Nas outras, gente que morava lado a lado e nunca tinha se falado.'],
    ['Lia tinha acertado o lugar. Ela ainda comenta.', '@lia4'],
    ['Quando a poeira baixou, havia céu onde antes havia torre.'],
    ['Sem contou tudo na praça, de pé, com as mãos pretas para cima. Levou a tarde inteira. Ninguém foi embora.'],
    ['Não veio perdão do alto. Veio um banco. Alguém disse: "Senta."'],
    ['Os de pedra acordaram no meio da poeira, inteiros, cada um com o seu tijolo. Natã foi o último, e riu da porta durante uma semana.'],
    ['Boaz fez a casa. A porta não tem tranca.'],
    ['No meio da obra, o cabo do martelo quebrou, e Natã fez outro. A discussão recomeçou de onde tinha parado. A sopa esfriou.', '@fogo_martelo'],
    ['Nos fundos tem um tanque para peixe. O peixe dorme no quarto ao lado do de Natã.', '@fogo9'],
    ['Dag nunca soube de onde veio, nem quem era antes. Algumas noites, ainda pergunta.'],
    ['Aí alguém bate na parede do quarto. Uma vez. Uma espera comprida. Depois, duas.'],
    ['E Dag bate de volta.']
  ];
  // legendas das cenas (scripts/cenas.gd): [começa, termina, texto], em segundos. As outras cenas não têm texto.
  const CENAS = {
    fall: [
      [6.8, 10.2, 'Primeiro veio a água.'],
      [11.0, 14.0, 'Depois, um silêncio do tamanho do mundo.'],
      [15.0, 18.0, 'Alguém pôs um tijolo no chão.'],
      [18.5, 21.0, 'E, em cima dele, uma pergunta.'],
      [22.0, 25.8, 'Vieram outros, cada um com o seu tijolo.'],
      [26.6, 30.6, 'Quem chegasse ao alto, diziam, teria resposta.'],
      [31.6, 34.8, 'Toda noite, alguém acende as lâmpadas.'],
      [35.4, 38.4, 'Falta pouco, dizem. Sempre faltou pouco.'],
      [39.6, 43.0, 'Até que, no lugar da resposta, caiu uma luz.']
    ],
    boaz: [[0.7, 3.4, 'Três anos sem dar um passo.'], [7.6, 9.6, 'Aí, um.']],
    chama: [[0.7, 2.7, 'Não queima.'], [5.1, 7.6, 'Parece que estava esperando.']]
  };
  const ENDING_ALL = 'Todas as palavras da torre voltaram para a cidade. No começo, a mais usada foi "desculpa". Depois, "entra".';
  const ENDING_SOME = 'Algumas palavras ainda estão entre os tijolos caídos. Dá para voltar e procurar.';
  const CREDITS = [
    ['BABEL: AQUELE QUE TRAZ A LUZ', ''], ['Criação e direção', 'calielmoras'], ['Roteiro, código, arte, música e testes', 'feitos com Claude, da Anthropic'],
    ['Instrumentos gravados', 'Versilian Community Sample Library e VSCO 2 CE (CC0)'], ['Fontes', 'Pixelify Sans e VT323 (SIL Open Font License 1.1)'], ['Motor', 'Godot Engine, licença MIT'],
    ['', '© 2014-presente Godot Engine contributors. © 2007-2014 Juan Linietsky, Ariel Manzur.'], ['', 'Textos completos das licenças na pasta do jogo, em LICENCAS.txt']
  ];

  const api = { HINTS, DIALOGS, AUTO, FIRES, BOSS, TALK, FACE, MOODS, VOICE, PEOPLE, WORDS, ENDING, ENDING_ALL, ENDING_SOME, CENAS, CREDITS };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Story = api;
})(typeof window !== 'undefined' ? window : globalThis);
