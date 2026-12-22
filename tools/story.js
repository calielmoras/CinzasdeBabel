// BABEL — roteiro, diálogos e textos (versão 4).
// Regras da história: Dag não tem pais e a origem nunca é explicada. Deus não existe: as pessoas é que o procuram.
// A torre está viva, mas não fala. Toda inscrição foi escrita por gente.
(function (root) {
  const EPIGRAPH = {
    0: 'Quem errou veio morar aqui embaixo, perto da torre, para o caso de alguém lá em cima perdoar.',
    1: 'O primeiro andar tem cheiro de casa: panelas, berços, portas sem paredes.',
    2: 'Os fornos nunca esfriaram. Os tijolos saem prontos, e ninguém põe barro.',
    3: 'Um aqueduto que leva água para cima. Lá embaixo o poço secou.',
    4: 'Andaimes brotam como galhos. Ninguém os montou.',
    5: 'Uma cidade inteira de gente que subiu para pedir perdão e esqueceu o quê.',
    6: 'O andar está partido ao meio. Aqui os grupos se separam.',
    7: 'Um mercado onde se vende certeza. Está sempre cheio, e ninguém sai com nada.',
    8: 'Jardins pendurados no vazio. As flores olham para cima porque aprenderam com as pessoas.',
    9: 'Nenhuma oração chegou a acender uma luz aqui.',
    10: 'O último andar. Amanhã não será mais o último.'
  };

  // {k:acao} vira a tecla ou o botão que a pessoa configurou
  const HINTS = {
    '0-1': '{k:left} {k:right}  andar      {k:jump}  pular',
    '0-2': '{k:up}  conversar com quem tem um sinal sobre a cabeça',
    '0-3': 'Dá para subir nos telhados. {k:down} desce por eles',
    '1-1': '{k:jump}  pular. Segure para pular mais alto',
    '1-2': 'Segure {k:grab} para se agarrar à parede   {k:up} {k:down} escalar',
    '1-3': 'Pule contra uma parede para saltar de novo',
    '1-4': 'Lâmpada acesa é ponto de retorno: se cair, você volta para ela',
    '1-6': 'A chave abre a porta mais próxima. Basta encostar',
    '2-1': 'Espinhos só machucam de frente',
    '2-7': 'As brasas giram sempre no mesmo ritmo. Observe antes de pular',
    '2-6': 'A placa abre a grade dourada por pouco tempo. Corra!',
    '2-3': 'O ar quente dos fornos carrega você para cima',
    '3-1': '{k:dash} + direção: impulso de luz. Recarrega no chão',
    '3-3': 'Cristais de luz recarregam o impulso no ar',
    '3-6': 'Atravesse o sino com o impulso: o vermelho some e o azul aparece',
    '3-4': 'As barcaças do aqueduto vão e voltam: espere a sua vez',
    '4-1': 'Andaimes podres desabam logo depois de pisados',
    '5-1': 'Calados matam ao toque... mas o impulso de luz os liberta',
    '5-2': 'Molas de bronze lançam você para o alto',
    '7-1': 'Tecidos: atravesse por baixo, {k:down} para descer. Sussurros perseguem',
    '7-6': 'O mural mostra a ordem dos selos, da esquerda para a direita',
    '7-4': 'Toque em todos os selos para abrir o portão',
    '8-6': 'O vento empurra. O impulso de luz corta o vento',
    '9-1': 'Tochas azuis só iluminam. Lâmpadas douradas guardam seu lugar',
    '10-5': 'Quando brilhar dourado, atravesse com o impulso'
  };

  const D = 'DAG', B = 'BOAZ', N = 'NOA', I = 'ICABODE', S = 'SEM', X = 'INSCRIÇÃO';
  const TI = 'TIRZA', OF = 'OFER', JU = 'JUDITE', AB = 'ABNER', JB = 'JUBAL', L = 'LIA', Z = 'ZIMRI', H = 'HADASSA', NT = 'NATÃ';
  // ['?', id, [[resposta, [linhas...], afeto], ...]] é uma escolha: fica guardada e muda falas e o final.
  // [quem, texto, 'id=n'] só aparece se a escolha id foi a n.
  const DIALOGS = {
    // ================================================= A CIDADE, primeira vez
    'acordar': [
      [L, 'Tá respirando.'],
      [H, 'Caiu do céu! Vocês viram, caiu do céu! Alguém ouviu a gente!'],
      [Z, 'Não foi culpa minha. Eu estava longe. Muito longe.'],
      [L, 'Oi. Você caiu do meu lado. Quase em cima das minhas coisas.'],
      [D, '...Onde...'],
      [L, 'Sinar. É feio, mas a gente mora. Você veio de onde?'],
      ['?', 'origem', [
        ['Não sei.', [[L, 'Tudo bem. Eu também não sei um monte de coisa.']], 1],
        ['Do alto?', [[L, 'Isso eu vi. Antes do alto, eu quis dizer.'], [D, '...Não tem antes.']], 1]]],
      [L, 'Tem uma coisa riscada na sua lanterna. D, A, G. Dag. É você ou é a lanterna?'],
      [D, '...Sou eu. Acho.'],
      [L, 'Eu guardo tudo que cai do céu. Colher, sandália, tijolo. Gente é a primeira vez. Vou ficar olhando você, tá?']
    ],
    'boaz1': [
      [B, 'Cuidado com a porta.'],
      [D, 'Por que você carrega uma porta?'],
      [B, 'É pesada.'],
      [D, 'Não foi isso que perguntei.'],
      [B, 'Eu sei.'],
      [B, 'Você caiu. Ouvi daqui. Quem cai daquela altura não levanta.'],
      [D, 'Eu levantei.'],
      [B, '...É. Vou andar com você um pouco. A rua não é boa para criança.']
    ],
    'noa1': [
      [N, 'Olha a relíquia! Lasca da escada de Deus, unha de anjo, água benta de poço seco! Ei. Ei, você! Você é quem caiu!'],
      [N, 'Não se mexe. Dez moedas para tocar no cabelo, vinte para tocar na lanterna. Metade é sua. Um terço. Um terço é sua.'],
      [B, 'Noa.'],
      [N, 'Boaz! E a porta! Vocês dois se conhecem? Que dupla. Ninguém compra nada de quem carrega uma porta.'],
      ['?', 'reliquia', [
        ['Isso é unha de galinha.', [[N, 'Fala baixo! ...É de pato. Quem é que percebe a diferença? Gostei de você.']], 2],
        ['Funciona?', [[N, 'Funciona enquanto a pessoa segura. Depois que larga, já não é problema meu.'], [N, '...Era para ser engraçado.']], 1]]],
      [N, 'Está indo para a torre, não está? Todo mundo que para de tremer vai para a torre. Eu vou junto. Lá em cima vende mais.']
    ],
    'ica1': [
      [I, 'O templo está fechado.'],
      [D, 'Não tem porta.'],
      [B, 'Não olhe para mim.'],
      [I, 'Está fechado mesmo assim. Sou Icabode. Eu atendia as pessoas aqui. Elas falavam, eu dizia que alguém tinha ouvido.'],
      [D, 'E tinha?'],
      [I, '...Você faz isso sempre? Pergunta e fica olhando?'],
      [N, 'Sacerdote, quem caiu do céu quer saber da torre. Você tem o livro. Lê para nós!'],
      [I, 'O livro está acorrentado porque livro solto se perde. Só por isso.'],
      [I, 'O que é essa lanterna? Quem escreveu esse nome?'],
      [D, 'Não sei.'],
      [I, 'Sem pai. Sem mãe. Com uma luz na mão. ...Eu vou com vocês. Alguém precisa evitar que essa moça venda a escada.']
    ],
    'portao': [
      [N, 'Pronto. A base. De perto ela é mais feia. Alguém quer desistir? Eu devolvo o dinheiro. Não devolvo, mas posso ouvir a reclamação.'],
      [I, 'Prestem atenção. Ninguém constrói esta torre. Nunca vi um pedreiro. As pessoas rezam lá embaixo, e de manhã há uma fileira nova.'],
      [D, 'Por que ela sobe?'],
      [I, 'Porque pedem. Querem chegar até Deus. Ela sobe na direção em que eles olham.'],
      [B, 'Quem entrou por aí não voltou. Meu irmão entrou.'],
      ['?', 'motivo', [
        ['Quero saber quem eu sou.', [[N, 'E acha que está escrito lá em cima?'], [D, 'Eu caí de algum lugar.']], 1],
        ['Vamos achar o seu irmão.', [[B, '...'], [B, 'Vamos.']], 2]]],
      [N, 'Então está combinado: quem perdeu alguma coisa sobe. Quem está fugindo de alguma coisa também sobe. Cabe todo mundo.']
    ],

    // ================================================= A CIDADE, moradores (0: chegada, 1: andar 4 em diante, 2: andar 8 em diante)
    'tirza0': [
      [TI, 'Só mais um pouco. Está quase saindo.'], [D, 'Não tem água no poço.'], [TI, 'Eu sei. Por isso demora.'],
      [TI, 'Era o meu turno de olhar o fogo. Eu fechei os olhos. Só um pouco. Ainda tem fuligem aqui, está vendo?'], [D, 'Suas mãos estão limpas.'], [TI, 'Você é criança. Criança não enxerga fuligem.']
    ],
    'tirza1': [
      [TI, 'Hoje eu contei. Lavei as mãos só quarenta vezes.'], [D, 'E ontem?'], [TI, 'Ontem eu não contei. É a primeira vez que eu conto.'],
      ['?', 'tirza', [
        ['Segurar a mão dela', [[TI, '...Você vai se sujar.'], [D, 'Não me sujei.'], [TI, 'Não. Não se sujou.']], 2],
        ['Eu volto amanhã.', [[TI, 'Então amanhã eu conto de novo. Fica mais fácil se alguém pergunta.']], 1]]]
    ],
    'tirza2': [
      [TI, 'Tem água, Dag! Voltou de noite. Só um palmo.'], [D, 'Lavou as mãos?'], [TI, 'Enchi o balde e dei para o Ofer beber. Só depois eu percebi que nem tinha pensado em lavar.']
    ],
    'ofer0': [
      [OF, 'Quarenta e um. Desculpa se eu não me abaixo. Uma pedra para cada mentira.'], [D, 'Pesa?'], [OF, 'Não. ...Quarenta e duas.']
    ],
    'ofer1': [
      [OF, 'Sabe qual é a maior? Esta. "Eu volto logo." Falei para a minha mulher, no dia em que o fogo veio.'], [D, 'E você voltou?'], [OF, 'Voltei. Logo é que não foi.'],
      ['?', 'ofer', [
        ['Então não é mentira.', [[OF, 'É atraso.'], [OF, 'Atraso... atraso pesa menos. Me ajuda a desamarrar esta aqui?']], 2],
        ['Posso carregar uma?', [[OF, 'Você já tem a lanterna. ...Mas obrigado. Ninguém pediu isso antes.']], 2]]]
    ],
    'ofer2': [
      [OF, 'Sobraram seis. Com as outras eu fiz um banco. Senta aí.'], [D, 'É duro.'], [OF, 'É. Mas é um banco. Isso é verdade, pode anotar.']
    ],
    'judite0': [
      [JU, 'Não sente aí. Esse lugar é do menino mais velho.'], [D, 'Que menino?'], [JU, 'Bateram na minha porta naquele inverno. Sete. Eu tinha pão para três dias e disse que não tinha.'],
      [JU, 'Agora eu ponho a mesa. Todo dia. Sete pratos. Quando eles voltarem, está pronta.']
    ],
    'judite1': [
      [JU, 'A menina Lia sentou no lugar do mais novo. Sentou e comeu. Nem pediu.'], [D, 'Você brigou?'], [JU, 'Eu fiquei olhando. Ela raspou o prato.'],
      ['?', 'judite', [
        ['Tem lugar para mim?', [[JU, '...O terceiro. O da ponta balança, coloque um calço.'], [D, 'Está bom.'], [JU, 'Coma tudo. Coma tudo, por favor.']], 2],
        ['Outras pessoas têm fome.', [[JU, 'Eu sei. Eu ouço daqui. Eu sempre ouvi.'], [JU, 'Amanhã eu ponho a mesa do lado de fora.']], 2]]]
    ],
    'judite2': [
      [JU, 'Onze! Vieram onze hoje. Faltou prato, comeram em telha.'], [D, 'E os sete?'], [JU, 'Os sete não vêm, Dag. Eu sempre soube. Passe o pão para o lado.']
    ],
    'abner0': [
      [AB, 'Fique onde está! De um lado, o que você fez. Do outro, uma pena. Eu peso todo mundo. Alguém precisa pesar.'], [D, 'O que eu fiz?'],
      [AB, 'Não... não mexe. O prato não mexe. Você não tem nada? Todo mundo tem alguma coisa!'], [D, 'Eu acordei hoje.']
    ],
    'abner1': [
      [AB, 'Pesei a rua inteira. Todos culpados. Sabe quem falta?'], [D, 'Você.'], [AB, 'Eu era o juiz. Mandei embora um homem por roubar uma corda. Era a corda do poço. Ele estava consertando.'],
      ['?', 'abner', [
        ['Suba na balança.', [[AB, '...'], [AB, 'Ela aguenta. Eu achei que ia quebrar.']], 2],
        ['Quem consertou o poço depois?', [[AB, 'Ninguém. ...Ninguém. Eu sei dar nó. Eu podia ter ido lá.']], 2]]]
    ],
    'abner2': [
      [AB, 'Uso a balança para farinha agora. A Judite reclamou que eu pesava errado. Imagine. Trinta anos pesando errado.']
    ],
    'jubal0': [
      [JB, 'Fale perto do ouvido. Eu era o sineiro. Se há fogo, toca-se o sino. É só isso que um sineiro faz.'], [D, 'O sino não tem badalo.'], [JB, 'Eu tirei. Assim ele nunca mais vai poder dizer que eu não toquei.']
    ],
    'jubal1': [
      [JB, 'Sonhei com o som. Na noite do fogo eu dormi, sabe? Agora eu não durmo, e mesmo assim sonhei.'],
      ['?', 'jubal', [
        ['Onde está o badalo?', [[JB, 'Debaixo da minha cama. Eu tropeço nele toda noite.'], [D, 'Podia tropeçar nele aqui.'], [JB, 'Hah. Ai. Doeu rir.']], 2],
        ['Durma um pouco. Eu olho.', [[JB, 'Você... ficaria olhando? Só até o sol sair de trás da torre?'], [D, 'Fico.']], 2]]]
    ],
    'jubal2': [
      [JB, 'Ouviu? Toquei ao meio-dia. Todo mundo correu para a rua achando que era fogo.'], [D, 'E era o quê?'], [JB, 'Meio-dia! Era só meio-dia!']
    ],
    'lia0': [
      [L, 'Já vai subir? Leva isto não, é meu. Isto também é meu.'], [D, 'Você não tem medo daqui?'], [L, 'Das pessoas? Elas só estão tristes muito alto.'], [L, 'Quando você descer, me conta de onde as coisas caem.']
    ],
    'lia1': [
      [L, 'Caiu um monte de tijolo esta semana. Nunca caiu tanto. Você está mexendo em alguma coisa lá em cima?'], [D, 'Só estou andando.'], [L, 'Então anda devagar. Ou depressa. Não sei qual é melhor.'],
      [L, 'A Hadassa disse que você é de Deus. O Zimri disse que você é o fim do mundo. Eu disse que você é Dag.']
    ],
    'lia2': [
      [L, 'Eu fiz uma lista do que eu quero que caia. Uma bola. Um cachorro, mas devagar. Você, de novo.'], [D, 'Eu desço pela escada.'], [L, 'Se der. Se não der, cai aqui. Eu tiro as coisas do lugar.']
    ],
    'zimri0': [
      [Z, 'Eu não contei para ninguém. Só para esta parede.'], [D, 'E ela?'], [Z, 'Ela não conta para ninguém também. É uma boa parede.'], [Z, 'Eu vi quem começou o fogo. Vi e não disse. Pronto. Agora você sabe e a parede sabe.']
    ],
    'zimri1': [
      [Z, 'Quem começou o fogo fui eu. A lamparina. Eu disse que "vi alguém" porque... eu estava vendo.'],
      ['?', 'zimri', [
        ['Conte para a Tirza.', [[Z, 'Ela acha que foi ela? ...Ela lava as mãos há doze anos por minha causa?']], 2],
        ['Foi sem querer?', [[Z, 'Foi. Mas ficar quieto não foi.']], 1]]]
    ],
    'zimri2': [
      [Z, 'Contei para a Tirza. Achei que ela ia me bater.'], [D, 'E?'], [Z, 'Ficou quieta. Depois me deu um balde e disse que o poço precisava de gente. Já é o nono balde.']
    ],
    'hadassa0': [
      [H, 'Enviado! Enviada! Perdoe, não sei como se chama quem Deus manda!'], [D, 'Dag.'], [H, 'Diga que ele me ouviu. Pedi todos os dias. Todos os dias!'],
      ['?', 'hadassa', [
        ['Ninguém me enviou.', [[H, 'Claro. Claro. É segredo. Eu não conto a ninguém.']], 1],
        ['O que você pediu?', [[H, 'Que alguém viesse.'], [H, '...Eu nem lembro mais para quê.']], 2]]]
    ],
    'hadassa1': [
      [H, 'Fique longe! Me disseram o que está escrito lá dentro. Uma criança que derruba a torre!'], [D, 'Quem disse?'], [H, 'Todo mundo diz! Sem a torre, como é que ele vai nos achar?']
    ],
    'hadassa2': [
      [H, 'Eu joguei uma pedra em você da outra vez. Você não viu. Errei.'], [D, 'Tudo bem.'], [H, 'Doze anos olhando para cima. Hoje olhei para o lado, e a Judite estava precisando de lenha. Doze anos, Dag. Ela mora em frente.']
    ],

    // ================================================= A TORRE
    '1-1': [
      [N, 'Regra número um: se um deles vier devagar na sua direção, corre. São os Calados.'],
      [I, 'Eram peregrinos. Subiram para pedir uma resposta e ficaram esperando. Quem espera demais aqui vira parte da parede.'],
      [D, 'Dói?'],
      [I, 'Ninguém soube dizer. Por isso o nome.'],
      [B, 'Se vir um alto, com uma cicatriz no queixo, não corra. Me chame.']
    ],
    '1-6': [
      [X, 'VIRÁ UMA CRIANÇA. NÃO TERÁ PAI, NEM MÃE, NEM COMEÇO.'],
      [N, 'Ui. Isso vende. Icabode, tem mais? O que é que diz embaixo?'],
      [I, 'Está gasto. Não se lê.'],
      [D, 'Ali tem uma letra.'],
      [I, 'Uma letra não é uma palavra. Vamos.'],
      [B, '...Ele leu. Vi os olhos dele indo até o fim da linha.']
    ],
    '2-2': [
      [B, 'Está quente. Podem encostar na porta, ela faz sombra.'],
      ['?', 'porta', [
        ['Para onde ela abria?', [[B, 'Para a rua. Meu irmão estava na rua. Natã.'], [B, 'O fogo vinha atrás dele. Eu fechei. Fechei e segurei.'], [D, '...'], [B, 'Ele bateu onze vezes. Depois a porta não queimou. Ficou inteira. Então eu carrego.']], 2],
        ['Quer que eu segure um pouco?', [[B, 'Você não aguenta.'], [D, 'Só um lado.'], [B, '...Só um lado, então.'], [B, 'Meu irmão bateu nela onze vezes. Eu estava do outro lado. Já que está segurando, tem que saber.']], 2]]],
      [N, '...Eu ia vender uma maçaneta para ele. Esquece.']
    ],
    '2-6': [
      [D, 'Os tijolos saem sozinhos.'],
      [I, 'Preste atenção no ritmo. Agora... agora. É hora da reza lá embaixo. Cada pedido, um tijolo.'],
      [N, 'Quer dizer que a cidade inteira reza para sair do buraco, e a reza aumenta a sombra em cima do buraco?'],
      [I, 'Foi mais ou menos isso que eu tentei dizer num sermão. Só que com menos clareza.'],
      [D, 'E se pararem de pedir?'],
      [I, 'Não sei. Nunca pararam.']
    ],
    '2-4': [
      [X, 'TRARÁ UMA LUZ NA MÃO, E OS CALADOS HÃO DE SE VOLTAR PARA ELA.'],
      [N, 'Dag. Levanta a lanterna um instante. ...Tá. Abaixa. Abaixa, abaixa.'],
      [D, 'Sou eu?'],
      [B, 'Muita criança tem lanterna.'],
      [N, 'Muita criança cai do céu, também?'],
      [I, 'Quem escreveu isto não assinou. Eu não levaria a sério.'],
      [D, 'Você está suando.'],
      [I, 'São os fornos.']
    ],
    '3-1': [
      [N, 'A sua lanterna puxa você. Já reparou? Quando você pula com vontade, ela vai na frente.'],
      [D, 'Eu pensei que era eu puxando.'],
      [N, 'Tenta de novo no buraco grande. Se cair, eu grito o seu nome bem bonito.'],
      [I, 'Isto era para levar água à cidade. Aqui a água sobe. A torre bebe primeiro.'],
      [N, 'Eu tive uns fregueses que vinham para cá. Pai, mãe, duas meninas. Vendi uma bênção para a viagem. ...Bênção boa. Cara.']
    ],
    '3-6': [
      [X, 'O QUE A FÉ LEVANTOU, A CRIANÇA...'],
      [N, 'A criança o quê? Ah, não! Quebraram justo aqui!'],
      [I, 'O tempo quebra as coisas.'],
      [B, 'Isto é marca de martelo.'],
      [D, 'Icabode. Você sabe o que vinha depois?'],
      ['?', 'icabode', [
        ['Você está com medo.', [[I, 'Estou. É a coisa mais honesta que vai ouvir de mim hoje.']], 2],
        ['Você está mentindo.', [[I, 'Estou calando. Na minha profissão é diferente.'], [N, 'Na minha é igual.']], 1]]]
    ],
    '4-1': [
      [D, 'Eu sonhei.'],
      [N, 'Com o quê?'],
      [D, 'Caindo. Não tinha nada em cima. Só começava já caindo.'],
      [B, 'Eu sonho com batida na porta.'],
      [N, 'Eu sonho que estou contando dinheiro e as moedas são dentes. Boa noite para todo mundo.'],
      ['?', 'sonho', [
        ['E se eu não for ninguém?', [[B, 'Você segurou metade da porta. Ninguém não segura.', 'porta=1'], [B, 'Você perguntou para onde ela abria. Ninguém não pergunta.', 'porta=0']], 2],
        ['Eu gosto de não ter antes.', [[N, 'Eu pagava para não ter antes. Pagava bem.']], 1]]]
    ],
    '4-8': [
      [S, 'Cuidado com o degrau solto. Eu sempre esqueço de avisar, e as pessoas sempre caem.'],
      [D, 'Você acende as lâmpadas?'],
      [S, 'Todas. Quem sobe no escuro desiste, e desistir é triste de ver. Meu nome é Sem.'],
      [N, 'Sem? Sem, SEM? O da história? O do primeiro tijolo? Isso faz... quantos anos o senhor tem?'],
      [S, 'Parei de contar quando a conta parou de ter graça. Sim. O primeiro tijolo fui eu. Era para ser só uma escada.'],
      [D, 'E quem está lá em cima?'],
      [S, '...Que pergunta boa. Você faz isso sempre? Coma alguma coisa. Está ventando.'],
      [S, 'Essa lanterna. Onde foi que você arranjou essa lanterna?'],
      [D, 'Veio comigo.'],
      [S, 'Veio. É. Eu achei que ainda ia demorar.']
    ],
    '4-4': [
      [N, 'Ele me deu um pão. O primeiro homem do mundo a crer me deu um pão, e estava bom.'],
      [I, 'Ele não respondeu à pergunta.'],
      [N, 'Você também nunca responde.'],
      [I, 'Exatamente. Conheço o jeito.'],
      [B, 'Ele olhou para Dag como eu olho para a porta.']
    ],
    '5-1': [
      [B, 'São muitos.'],
      [N, 'Boaz, você não precisa olhar um por um.'],
      [B, 'Preciso.'],
      [D, 'Quando a luz passa por eles, eles sentam. Parecem cansados.'],
      [I, 'Ficaram em pé esse tempo todo esperando serem perdoados. Se alguém encosta uma luz, talvez achem que foi isso.'],
      [D, 'E foi?'],
      [I, 'Para eles, parece que basta.']
    ],
    '5-6': [
      [B, 'O queixo. Dag. O queixo.'],
      [D, 'É ele?'],
      [NT, '...ba. ...te.'],
      [B, 'Natã. Sou eu. Fui eu que fechei. Eu ouvi você. Eu ouvi todas.'],
      [NT, '...ba. ...te. ...na. ...por. ...ta.'],
      ['?', 'nata', [
        ['Bata você, Boaz.', [[B, '...'], [B, 'Uma. Duas. Três...'], [B, '...Onze.'], [NT, '...en. ...tra.']], 2],
        ['Ponha a porta no chão.', [[B, 'Se eu puser no chão, o que eu carrego?'], [D, 'Ele.'], [B, '...Ele. Está bem.'], [NT, '...ir. ...mão.']], 2]]],
      [B, 'Ele não consegue descer agora. A porta fica. Faz sombra para ele. Na volta eu passo aqui, e ela vai estar aberta.']
    ],
    '6-1': [
      [N, 'Boaz, você está torto.'],
      [B, 'Não tem mais peso. Ando para o lado que tinha.'],
      [N, 'E... como é? Largar.'],
      [B, 'Dói mais no começo. Por quê?'],
      [N, 'Curiosidade. Olha, um precipício! Vamos falar do precipício.']
    ],
    '6-6': [
      [D, 'Tem quatro pares de sandália aqui. Dois são pequenos.'],
      [N, 'Não mexe nisso.'],
      [I, 'E um amuleto. Unha de pato, corda vermelha. Tem a sua marca, Noa.'],
      [N, 'Eu disse que protegia. Eles perguntaram se dava para atravessar a fenda, e eu disse que com aquilo dava. Oito moedas. Eu dei desconto para as meninas!'],
      ['?', 'noa', [
        ['Você sabia que era mentira.', [[N, 'Sabia! Eu sabia, tá bom? Todo mundo sabe! Ninguém compra unha de pato por causa do pato!'], [N, 'Compram porque eu sorrio. Não me segue.']], 1],
        ['Fica com a gente.', [[N, 'Para quê? Para você olhar para mim com essa cara de quem nunca fez nada?'], [N, '...Desculpa. Não me segue, Dag.']], 2]]],
      [B, 'Noa!'],
      [I, 'Deixe. Eu conheço esse passo. Quem anda assim não quer ser alcançado ainda.']
    ],
    '6-4': [
      [B, 'Está quieto.'],
      [I, 'Eu desejei silêncio desde o portão. Não era este.'],
      [D, 'Ela volta?'],
      [B, 'Eu demorei doze anos para dar onze batidas. Ela é mais rápida que eu.']
    ],
    '6-8': [
      [S, 'Um a menos. É aqui que acontece. Não fique triste, o andar é assim: ele divide.'],
      [D, 'Você sempre sabe quando alguém vai embora?'],
      [S, 'Eu sinto. As mãos doem. Quando uma pessoa para de acreditar, um tijolo daqui solta. Eu ponho de volta.'],
      [D, 'Quem é que mandou você fazer isso?'],
      [S, 'Ninguém mandou. Alguém tem que segurar. Se cair, cai em cima deles.'],
      [S, 'Volte, Dag. Você é criança. Não precisa ser mais nada além disso.'],
      ['?', 'sem', [
        ['Do que você tem medo?', [[S, 'De que você chegue lá e me conte o que viu.'], [D, 'Você nunca foi?'], [S, '...Está ficando frio.']], 2],
        ['Eu vou subir.', [[S, 'Eu sei. Eu também não ouvia.']], 1]]]
    ],
    '7-1': [
      [I, 'Aqui se vendia de tudo que não se pode pegar. Certeza, perdão, bênção a peso.'],
      [B, 'Noa ia gostar.'],
      [I, 'Noa ia ficar rica.'],
      [D, 'Tem uma banca vazia com um pano dela. O pano listrado.'],
      [B, 'Deixou para trás?'],
      [D, 'Deixou dobrado.']
    ],
    '7-3': [
      [X, 'O QUE A FÉ LEVANTOU, A CRIANÇA DERRUBARÁ. ELA DESTRUIRÁ A TORRE DE BABEL.'],
      [B, 'Está inteira. Esta ninguém quebrou.'],
      [X, 'COPIADO POR ICABODE, FILHO DE ELI, NO ANO DO FOGO.'],
      [D, 'É o seu nome.'],
      [I, 'É.'],
      [B, 'Você sabia desde a cidade.'],
      [I, 'Desde que vi a lanterna. Vim para ver se era você. E, se fosse, para... não sei. Impedir. Eu trouxe uma faca. Joguei fora no terceiro andar.'],
      ['?', 'faca', [
        ['Por que jogou fora?', [[I, 'Você dividiu a água comigo. Fica difícil depois disso.']], 2],
        ['Eu vou destruir tudo?', [[I, 'Está escrito que sim. Também estava escrito que as colheitas de Eli seriam boas. Eu copiei as duas coisas com a mesma letra.']], 1]]]
    ],
    '7-6': [
      [I, 'Podem me deixar aqui. É um andar adequado.'],
      [B, 'Levanta.'],
      [I, 'Eu escondi uma coisa que pode matar todo mundo lá embaixo.'],
      [B, 'Eu fechei uma porta. Levanta.'],
      [D, 'Icabode. Quem escreveu primeiro? Antes de você copiar.'],
      [I, 'Eu... nunca perguntei. A gente copia. Não pergunta.'],
      [D, 'Então vamos perguntar.']
    ],
    '8-1': [
      [D, 'Se eu for a criança, o que acontece com a cidade?'],
      [B, 'Não sei.'],
      [D, 'E se eu parar aqui?'],
      [B, 'Também não sei. Mas aí você para por causa de uma pedra riscada.'],
      ['?', 'crianca', [
        ['Eu não quero machucar ninguém.', [[B, 'Então vai devagar e olha para baixo. Eu ajudo a olhar.']], 2],
        ['Eu queria que alguém escolhesse.', [[I, 'Eu passei a vida dizendo às pessoas que alguém escolhia por elas. Não fez bem a ninguém.']], 1]]]
    ],
    '8-6': [
      [N, 'Eu não segui vocês. Eu estava na frente. É diferente.'],
      [B, 'Noa.'],
      [N, 'Achei as meninas. As duas. Calados pequenos, no meio das flores. Eu pedi desculpa. Elas não disseram nada, claro. Fiquei três dias.'],
      [D, 'E os amuletos?'],
      [N, 'Joguei tudo do alto. Uma senhora de barro pegou um e ficou segurando. Eu falei: é de pato. Falei bem alto. Ela segurou mesmo assim.'],
      [N, 'Fiquei só com o pano da banca. Pano é honesto, pano só é pano. ...Tem lugar aí?'],
      [D, 'Tem.']
    ],
    '8-4': [
      [X, 'NÃO SABEMOS PARAR DE PEDIR. NÃO SABEMOS PARAR DE SUBIR.'],
      [X, 'SE UM DIA VIER ALGUÉM QUE NÃO PEÇA NADA, QUE FAÇA POR NÓS.'],
      [N, 'Tem... quantas letras diferentes tem aqui? Cada linha é de uma mão.'],
      [I, 'Centenas. São eles. São os peregrinos. A profecia não veio de cima. Veio de gente cansada, sentada neste chão.'],
      [D, 'Não é uma ordem.'],
      [I, 'Não. É um pedido. Eu copiei um pedido de socorro a vida inteira e li como ameaça.'],
      [B, 'E a criança sem pai nem mãe?'],
      [I, 'Quem não tem ninguém para agradar. Acho que era só isso que queriam dizer.']
    ],
    '8-8': [
      [S, 'Você leu.'],
      [D, 'Li. Agora responde. Quem está lá em cima?'],
      [S, 'Eu subi primeiro. Antes de haver andares. Fui com as mãos lavadas e uma lista de perguntas. Esperei uma estação. Depois um ano.'],
      [S, 'Não tem ninguém, Dag. Nunca teve. Deus não existe.'],
      [N, '...O senhor sabia. O senhor sabia e acende as lâmpadas.'],
      [S, 'Quando desci, tinham feito mais dois andares. Estavam cantando. Eu ia dizer o quê?'],
      [S, 'Disse "falta pouco". Foi a única mentira. Só que ela não parou mais de crescer.'],
      ['?', 'mentira', [
        ['Conte para eles.', [[S, 'E o que sobra? Olhe a cidade. Eles só têm isso.'], [B, 'Eu só tinha uma porta.']], 2],
        ['Você está sozinho há muito tempo.', [[S, '...'], [S, 'Não diga essas coisas. Eu tenho que ficar de pé.']], 2]]],
      [S, 'Não suba. Eu gosto de você. Não me faça segurar a torre contra você.']
    ],
    '9-1': [
      [N, 'Alguém acende alguma coisa que não seja a criança?'],
      [I, 'Aqui não chega sol, nem reza. Este andar cresceu numa noite em que todos pediram ao mesmo tempo. A noite do fogo.'],
      [B, 'Doze anos.'],
      [I, 'A cidade queimava e todos olhavam para cima. O poço ficava a trinta passos.'],
      [D, 'Fiquem perto. A luz é pequena, mas dá.']
    ],
    '9-6': [
      [N, 'Acabou o óleo da tocha. Pronto. Vamos morrer com o Icabode reclamando.'],
      [I, 'Segurem a corrente. Puxem. ...Mais forte.'],
      [D, 'O livro?'],
      [I, 'Papel seco, couro bom. Queima bem. Quarenta anos copiando isto, e é a primeira vez que serve para alguém enxergar.'],
      ['?', 'livro', [
        ['Tem certeza?', [[I, 'Nenhuma. É uma sensação ótima.']], 2],
        ['Guarde uma página.', [[I, 'Qual?'], [D, 'A que eles pediram ajuda.'], [I, '...Essa. Sim. Essa eu levo no bolso.']], 2]]],
      [N, 'Sacerdote sem livro, vendedora sem relíquia, porteiro sem porta. Que expedição.']
    ],
    '9-4': [
      [N, 'Se acabar mesmo, a torre. O que vocês vão fazer?'],
      [B, 'Buscar o Natã. Fazer uma casa. Com porta, mas sem tranca.'],
      [I, 'Ensinar a ler. Assim ninguém precisa acreditar no que eu digo que está escrito.'],
      [N, 'Sopa. Vou vender sopa. A pessoa compra sopa, recebe sopa. Quero ver reclamarem.'],
      [N, 'E você, Dag?'],
      [D, 'Eu nunca quis nada. Eu acordei e todo mundo já queria alguma coisa.'],
      ['?', 'querer', [
        ['Quero que parem de esperar.', [[B, 'Então é isso que a gente vai fazer.']], 2],
        ['Quero voltar para a cidade com vocês.', [[N, 'Tá. Tá bom. Entrou uma coisa no meu olho, segue em frente.']], 2]]]
    ],
    '10-1': [
      [S, 'Chega. Daqui para cima é comigo.'],
      [D, 'Você está tremendo.'],
      [S, 'Eu estou segurando mil anos de gente. Está ouvindo? Eles estão pedindo agora. Todos. Se eu solto, eles descobrem que falavam com o teto.'],
      [I, 'Eu fiz isso a vida toda, Sem. Dizer que alguém ouviu. Não ajudei uma única pessoa.'],
      [S, 'Eles dormem à noite!'],
      [B, 'Não dormem. Eu moro lá.'],
      [S, '...Vou esperar no alto. Vá para casa, Dag. Por favor.'],
      [D, 'Eu não tenho casa. Por isso eu posso ir.']
    ],
    '10-7': [
      [N, 'Olha lá embaixo. Dá para ver a rua da Judite. Tem uma mesa do lado de fora.'],
      [B, 'E gente em volta.'],
      [I, 'Não estão olhando para cima.'],
      [D, 'Alguns.'],
      [N, 'Menos que ontem. Dag, você viu? Hoje não subiu nenhum tijolo aqui.']
    ],
    '10-9': [
      [B, 'O vão aí é estreito. Não passo.'],
      [N, 'E eu não consigo dar aquele salto. Já fiz as contas. Eu nunca faço as contas.'],
      [I, 'Então é aqui.'],
      [D, 'Vocês vão descer?'],
      [N, 'Vamos descer correndo e tirar as pessoas de perto da base. Alguém tem que gritar, e eu tenho treino.'],
      ['?', 'adeus', [
        ['E se eu cair de novo?', [[B, 'Da outra vez não tinha ninguém embaixo.'], [N, 'Desta vez tem. Eu tenho um pano enorme.']], 2],
        ['Que bom que vieram comigo.', [[I, 'Eu vim com uma faca, Dag. Quem agradece sou eu.'], [N, 'Não se despede! Dá azar. ...Não dá azar. Só não se despede.']], 2]]],
      [B, 'Dag. Bata antes de entrar.']
    ],
    '10-5': [
      [S, 'Você bateu. Ninguém nunca bateu.'],
      [D, 'Foi o Boaz que pediu.'],
      [S, 'Eu pus o primeiro tijolo com esta mão. Estava tão certo. Você não imagina como é bom ter certeza.'],
      [D, 'Larga, Sem.'],
      [S, 'Se eu largar, tudo o que eles sofreram foi por nada!'],
      [D, 'Já foi. Mas amanhã não precisa ser.'],
      [S, 'Então venha derrubar. Eu seguro. Eu sempre segurei!']
    ],
    '10-5b': [
      [S, '...As mãos. Não estão doendo.'],
      [D, 'Pode sentar.'],
      [S, 'Eu esperei tanto que alguém respondesse. Mil anos. E respondeu uma criança, e disse "pode sentar".'],
      ['?', 'perdao', [
        ['Você só queria ajudar.', [[S, 'Queria. Mas quis ter razão junto. Foi a parte que cresceu.']], 2],
        ['Você vai ter que contar a eles.', [[S, 'Vou. De pé, na praça, em voz alta. Vou tremer muito.'], [D, 'A gente fica do lado.']], 2]]],
      [S, 'Suba. É só um lance de escada. Vá ver, para que ninguém precise acreditar em mim nem em você.']
    ],
    '10-6': [
      [D, 'Oi?'],
      [D, '...'],
      [D, 'Tem vento. Tem céu. Não tem ninguém.'],
      [D, 'Dá para ver a cidade inteira daqui. Tem fumaça na chaminé da Judite. Alguém está tocando o sino.'],
      [D, 'Eu não sei de onde eu vim. Eu olhei, e aqui também não diz.'],
      [D, 'Tudo bem.'],
      [D, 'Vocês pediram para alguém fazer por vocês. Eu faço. Mas depois é com vocês.'],
      [D, 'Podem parar de pedir. Eu ouvi.']
    ]
  };

  // o que há em cada parada da torre: fogueira, tábua com inscrição, Sem, ou alguém
  const LOOK = {
    '1-1': 'fogueira', '1-6': 'tabua', '2-2': 'fogueira', '2-6': 'fogueira', '2-4': 'tabua', '3-1': 'fogueira', '3-6': 'tabua', '4-1': 'fogueira', '4-8': 'sem', '4-4': 'fogueira',
    '5-1': 'fogueira', '5-6': 'nata', '6-1': 'fogueira', '6-6': 'sandalias', '6-4': 'fogueira', '6-8': 'sem', '7-1': 'fogueira', '7-3': 'tabua', '7-6': 'fogueira',
    '8-1': 'fogueira', '8-6': 'noa', '8-4': 'tabua', '8-8': 'sem', '9-1': 'fogueira', '9-6': 'fogueira', '9-4': 'fogueira', '10-1': 'sem', '10-7': 'fogueira', '10-9': 'fogueira', '10-6': 'nada'
  };
  // quem segue Dag: entra depois de 'in'; some entre 'out' e 'back'
  const PARTY = [
    { id: 'boaz', in: 'boaz1', delay: 20 }, { id: 'noa', in: 'noa1', out: '6-6', back: '8-6', delay: 38 }, { id: 'icabode', in: 'ica1', delay: 56 }
  ];
  const FACE = { 'DAG': 'dag', 'BOAZ': 'boaz', 'NOA': 'noa', 'ICABODE': 'icabode', 'SEM': 'sem', 'NATÃ': 'nata', 'INSCRIÇÃO': 'tabua', 'TIRZA': 'tirza', 'OFER': 'ofer', 'JUDITE': 'judite', 'ABNER': 'abner', 'JUBAL': 'jubal', 'LIA': 'lia', 'ZIMRI': 'zimri', 'HADASSA': 'hadassa' };
  // altura da voz de cada um
  const VOICE = { 'DAG': 1.25, 'BOAZ': 0.62, 'NOA': 1.45, 'ICABODE': 0.85, 'SEM': 0.7, 'NATÃ': 0.5, 'INSCRIÇÃO': 0, 'TIRZA': 1.15, 'OFER': 0.8, 'JUDITE': 1.0, 'ABNER': 0.72, 'JUBAL': 0.9, 'LIA': 1.7, 'ZIMRI': 1.05, 'HADASSA': 1.3 };

  // [conversa, texto]: vale o último passo já visto. all: true soma todos
  const PEOPLE = [
    { face: 'dag', name: 'Dag', steps: [['acordar', 'Caiu do céu. Não lembra de nada antes disso.'], ['4-1', 'Sonha que já começa caindo.'], ['7-3', 'Talvez seja a criança da profecia.'], ['9-4', 'Quer alguma coisa pela primeira vez.']] },
    { face: 'boaz', name: 'Boaz', steps: [['boaz1', 'Carrega uma porta. Diz que é pesada.'], ['2-2', 'Fechou a porta com o irmão do lado de fora.'], ['5-6', 'Achou Natã. A porta ficou com ele, aberta.'], ['9-4', 'Quer uma casa sem tranca.']] },
    { face: 'noa', name: 'Noa', steps: [['noa1', 'Vende relíquia falsa. Unha de anjo é unha de pato.'], ['3-1', 'Fala demais quando cita uma certa família.'], ['6-6', 'Foi embora. As sandálias eram dos fregueses dela.'], ['8-6', 'Voltou só com um pano. Pano é honesto.'], ['9-4', 'Vai vender sopa.']] },
    { face: 'icabode', name: 'Icabode', steps: [['ica1', 'Sacerdote que não crê. O livro anda acorrentado.'], ['3-6', 'Sabe o que vinha depois na inscrição.'], ['7-3', 'Copiou a profecia e a escondeu. Trouxe uma faca.'], ['9-6', 'Queimou o livro para dar luz aos outros.']] },
    { face: 'sem', name: 'Sem', steps: [['4-8', 'Pôs o primeiro tijolo. Acende as lâmpadas.'], ['6-8', 'Repõe o tijolo de quem para de crer.'], ['8-8', 'Subiu, não achou ninguém e disse "falta pouco".'], ['10-5b', 'Largou a torre. Vai contar a verdade.']] },
    { face: 'tabua', name: 'A profecia', steps: [['1-6', 'Uma criança sem pai, nem mãe, nem começo...'], ['2-4', '...com uma luz na mão...'], ['3-6', '...o que a fé levantou, ela...'], ['7-3', '...derrubará. Ela destruirá a torre de Babel.'], ['8-4', 'Não é ordem de Deus. É um pedido de gente cansada.']] },
    { face: 'lia', name: 'Lia', steps: [['acordar', 'Guarda o que cai do céu.'], ['lia1', 'Diz que você é Dag, e só.'], ['lia2', 'Vai tirar as coisas do lugar, caso você caia.']] },
    { face: 'tirza', name: 'Tirza', steps: [['tirza0', 'Lava as mãos num poço seco.'], ['tirza1', 'Começou a contar as vezes.'], ['tirza2', 'Encheu o balde para outra pessoa.']] },
    { face: 'ofer', name: 'Ofer', steps: [['ofer0', 'Uma pedra amarrada para cada mentira.'], ['ofer1', 'Disse que voltava logo.'], ['ofer2', 'Fez um banco com as pedras.']] },
    { face: 'judite', name: 'Judite', steps: [['judite0', 'Põe a mesa para sete que não vêm.'], ['judite1', 'Deixou alguém sentar.'], ['judite2', 'Onze à mesa. Faltou prato.']] },
    { face: 'abner', name: 'Abner', steps: [['abner0', 'Pesa a culpa dos outros.'], ['abner1', 'Condenou quem consertava o poço.'], ['abner2', 'Agora pesa farinha.']] },
    { face: 'jubal', name: 'Jubal', steps: [['jubal0', 'Sineiro que dormiu na noite do fogo.'], ['jubal1', 'O badalo está debaixo da cama.'], ['jubal2', 'Tocou o meio-dia.']] },
    { face: 'zimri', name: 'Zimri', steps: [['zimri0', 'Confessa para uma parede.'], ['zimri1', 'Foi a lamparina dele.'], ['zimri2', 'Contou para Tirza. Carrega baldes.']] },
    { face: 'hadassa', name: 'Hadassa', steps: [['hadassa0', 'Acha que você veio de Deus.'], ['hadassa1', 'Tem medo da profecia.'], ['hadassa2', 'Olhou para o lado e viu a vizinha.']] }
  ];
  // frases de quem anda com Dag, lembradas quando se cai na luta final
  const CHEER = [
    ['boaz1', 'Boaz', 'Levanta. Eu fico do lado de fora batendo.'], ['8-6', 'Noa', 'O pano está esticado! Mas tenta não precisar!'], ['ica1', 'Icabode', 'Não está escrito que você perde. Eu saberia.'],
    ['lia0', 'Lia', 'Já tirei as coisas do lugar!'], ['judite1', 'Judite', 'Guardei um prato para você.'], ['jubal1', 'Jubal', 'Eu estou acordado, Dag! Estou vendo!']
  ];

  const WORDS = [
    ['ÔR', 'luz'], ['BAYIT', 'casa'], ['OR', 'pele'], ['SHEM', 'nome'], ['MAYIM', 'água'],
    ['LECHEM', 'pão'], ['ACH', 'irmão'], ['YAD', 'mão'], ['QOL', 'voz'], ['ROSH', 'cabeça'],
    ['DEREKH', 'caminho'], ['ERETS', 'terra'], ['RUACH', 'sopro'], ['LEV', 'coração'], ['SHAMAYIM', 'céu'],
    ['TIKVAH', 'esperança'], ['EMUNAH', 'fé'], ['ADAM', 'gente'], ['AHAVAH', 'amor'], ['SHALOM', 'paz'],
    ['ZAKHAR', 'lembrar'], ['NEFESH', 'alma'], ['DAVAR', 'palavra'], ['OLAM', 'mundo'], ['BERAKHAH', 'bênção'],
    ['ESH', 'fogo'], ['EVEN', 'pedra'], ['ETS', 'árvore'], ['YELED', 'criança'], ['SHIR', 'canção'], ['CHALOM', 'sonho'],
    ['KOKHAV', 'estrela'], ['YAREACH', 'lua'], ['SHEMESH', 'sol'], ['TSIPOR', 'pássaro'], ['DEVASH', 'mel'], ['YAYIN', 'vinho'],
    ['SHAAR', 'portão'], ['GAN', 'jardim'], ['PERACH', 'flor'], ['CHAVER', 'amigo'], ['ACHOT', 'irmã'], ['LAYLAH', 'noite'],
    ['BOQER', 'manhã'], ['TSECHOQ', 'riso'], ['DIMAH', 'lágrima'], ['EMET', 'verdade'], ['CHAYIM', 'vida'], ['REGEL', 'pé'], ['AYIN', 'olho'],
    ['MAFTEACH', 'chave'], ['PAAMON', 'sino'], ['NER', 'vela'], ['SHEMEN', 'azeite'], ['MASA', 'fardo'], ['SHEM TOV', 'bom nome'], ['KATAN', 'pequeno'], ['SULLAM', 'escada'], ['GESHER', 'ponte'],
    ['DELET', 'porta'], ['CHALON', 'janela'], ['KEN', 'ninho'], ['ZERA', 'semente'], ['PRI', 'fruto'], ['GESHEM', 'chuva'], ['KESHET', 'arco-íris'], ['CHOL', 'areia'], ['HAR', 'monte'],
    ['NAHAR', 'rio'], ['YAM', 'mar'], ['SEFER', 'livro'], ['MAPAH', 'mapa'], ['CHEVEL', 'corda'], ['MENUCHAH', 'descanso'], ['TODAH', 'obrigado'], ['SLICHAH', 'desculpa'],
    ['IR', 'cidade'], ['CHET', 'culpa'], ['EFER', 'cinza'], ['NAVI', 'profeta'],
    ['IR', 'cidade'], ['CHET', 'culpa'], ['EFER', 'cinza'], ['NAVI', 'profeta']
  ];


  // ['texto', 'id=n'] só entra se a escolha foi aquela; ['texto', '@conversa'] só se a conversa aconteceu
  const ENDING = [
    ['Pegaram. Boaz numa ponta, Icabode na outra, Noa gritando ordens para os dois.'],
    ['Quando a poeira baixou, havia céu no lugar da torre. A sombra que cobria Sinar há mil anos tinha ido embora. Fez calor.'],
    ['Sem contou tudo na praça, de pé, tremendo. Ninguém jogou pedra. Hadassa perguntou se ele já tinha comido.'],
    ['Não houve perdão vindo de cima. Demorou para se acostumarem. Tiveram que ir de casa em casa e pedir uns aos outros.'],
    ['Tirza e Zimri cavaram o poço juntos, sem falar do fogo. No terceiro mês falaram.', '@zimri1'],
    ['Judite nunca mais pôs sete pratos. Põe quantos couberem.', '@judite1'],
    ['Jubal toca ao meio-dia. Às vezes erra. Ninguém corrige.', '@jubal1'],
    ['Os Calados desceram devagar, cada um com o seu tijolo. Fizeram casas. Natã escolheu a primeira porta. Ela não tem tranca.'],
    ['Icabode ensina a ler. Na primeira aula mostra uma página chamuscada e pergunta: "Isto é uma ordem ou um pedido?"'],
    ['Noa vende sopa. É boa. Ela mesma não acredita.'],
    ['Lia pôs Dag na coleção, entre uma colher e uma sandália. Depois tirou. "Gente não é coisa que cai", disse. "É coisa que fica."'],
    ['Dag nunca soube de onde veio. Às vezes ainda pergunta. Depois alguém chama para o jantar.']
  ];
  const ENDING_ALL = 'Todas as palavras da torre voltaram para a cidade. A mais usada, no começo, foi "desculpa". Depois foi "senta".';
  const ENDING_SOME = 'Algumas palavras ainda estão entre os tijolos caídos. Dá para voltar e procurar.';
  const CREDITS = [
    ['BABEL: AQUELE QUE TRAZ A LUZ', ''], ['Criação e direção', 'autor do projeto'], ['Roteiro, código, arte, música e testes', 'feitos com Claude, da Anthropic'],
    ['Instrumentos gravados', 'Versilian Community Sample Library e VSCO 2 CE (CC0)'], ['Fontes', 'Pixelify Sans e VT323 (SIL Open Font License 1.1)'], ['Motor', 'Godot Engine, licença MIT'],
    ['', '© 2014-presente Godot Engine contributors. © 2007-2014 Juan Linietsky, Ariel Manzur.'], ['', 'Textos completos das licenças na pasta do jogo, em LICENCAS.txt']
  ];

  const api = { EPIGRAPH, HINTS, DIALOGS, LOOK, PARTY, FACE, VOICE, PEOPLE, CHEER, WORDS, ENDING, ENDING_ALL, ENDING_SOME, CREDITS };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Story = api;
})(typeof window !== 'undefined' ? window : globalThis);
