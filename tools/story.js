// BABEL — roteiro, diálogos e textos.
(function (root) {
  const PROLOGUE = [
    'No princípio, toda a terra tinha uma só língua e um só modo de falar.',
    'Na planície de Sinar, os homens disseram: "Vinde, edifiquemos uma torre cujo cume toque os céus."',
    'Então as línguas foram confundidas. Os construtores esqueceram as palavras... e as palavras os esqueceram.',
    'Eles se tornaram os Calados: sombras de barro que ainda carregam tijolos no escuro. E a torre não parou. Começou a crescer sozinha.',
    'Milhares de anos depois, a cidade de Sinar vive à sombra da torre. Expedições sobem em busca de tesouros, conhecimento e respostas. Quanto mais alto, mais estranho o mundo se torna.',
    'Hoje a torre tem dez andares. Cada um leva o nome de um patriarca: de Abrão, na base, até Sem, no topo. Subir a torre é caminhar para trás no tempo.',
    'Dizem que ela cresce com a fé das pessoas, e que alguém lá em cima recolhe essa fé. Dizem que no topo está Deus. Meu pai, Ezer, subiu há um ano para descobrir. Ele não voltou.',
    'Meu nome é Dag. Tenho treze anos. Meu nome quer dizer "aquele que traz a luz". Hoje eu levo a lanterna do meu pai.'
  ];

  const EPIGRAPH = {
    1: 'Aqui ainda há cheiro de casa. Panelas, berços, portas sem paredes.',
    2: 'Os fornos nunca esfriaram. Alguém ainda assa tijolos para a torre.',
    3: 'Um aqueduto leva água para cima. Nada aqui obedece.',
    4: 'Andaimes brotam como galhos. A madeira está viva, e podre.',
    5: 'A primeira cidade. Ruas inteiras erguidas por mãos que não lembram por quê.',
    6: '"Nos seus dias a terra foi dividida." O andar inteiro está partido ao meio.',
    7: 'Um mercado onde se vende de tudo, menos palavras. Ninguém tem mais nenhuma.',
    8: 'Jardins pendurados no vazio. As flores se voltam para cima, procurando o céu.',
    9: 'Antes do sol havia escuridão. Aqui ela nunca foi embora.',
    10: 'O cume. Tijolos se assentam sozinhos, um após o outro, em direção ao céu.'
  };

  // {k:acao} vira o nome da tecla ou botão que a pessoa configurou; {nome} é o nome que ela deu ao pequeno Calado
  const HINTS = {
    '1-1': '{k:left} {k:right}  andar      {k:jump}  pular',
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

  const T = 'TOBIAS', M = 'MIRA', D = 'DAG', E = 'EZER', I = 'IRAD', P = '{nome}', Z = 'ZILÁ', O = 'O AZEITEIRO', S = 'SEM', C = 'PADEIRO';
  // Uma linha ['?', id, [[resposta, [linhas...], afeto], ...]] é uma escolha: fica guardada e muda falas e o final.
  // Uma linha [quem, texto, 'id=n'] só aparece se a escolha id foi a n.
  const DIALOGS = {
    // ---------------- andar 1
    '1-1': [
      [T, 'Essa lanterna. Eu amarrei esse barbante na alça dela, faz um ano. Você tem a cara de quem eu estou pensando.'],
      [D, 'Sou Dag. Ezer é meu pai. Vou buscá-lo.'],
      [T, 'Carreguei mantimento para vinte expedições. Conto os degraus, sabe? Assim a cabeça não conta outras coisas.'],
      ['?', 'tobias', [
        ['Que outras coisas?', [[T, 'Quantos subiram. Quantos desceram.'], [T, '...Ninguém nunca me perguntou isso. Obrigado, Dag.']], 2],
        ['Você viu meu pai?', [[T, 'Vi. Dividiu o pão comigo e ficou com a metade menor. Fingiu que era a maior.'], [D, 'Ele faz isso em casa.']], 1]]],
      [T, 'Se encontrar um Calado, não tenha medo. Tenha pena. Um deles era meu irmão.']
    ],
    '1-6': [
      [T, 'Cheguei antes de você! Tem uma escada de serviço. Trinta e dois degraus.'],
      [T, 'Daqui para cima eu não vou. Meu joelho prometeu à minha esposa. Tome, é pão. Está duro, mas é de casa.'],
      ['?', 'pao', [
        ['Dividir com ele', [[D, 'Metade. E a sua é a maior.'], [T, 'Hah! Igualzinho ao Ezer. Vou ficar sentado aqui na porta até vocês dois voltarem.']], 2],
        ['Guardar para o pai', [[D, 'Vou guardar para o meu pai. Ele deve estar com fome.'], [T, 'Então embrulhe bem. Vou ficar aqui na porta até vocês dois voltarem.']], 1]]]
    ],
    // ---------------- andar 2
    '2-2': [
      ['???', '...tijo... ...lo...'],
      [D, 'Você é pequeno. Está carregando isso sozinho?'],
      ['???', '...pesa... ...não... ...pesa... ...é... meu...'],
      [D, '(Ele não larga o tijolo. Mas também não foge.)'],
      [D, 'Eu sou Dag. E você? ...Não lembra. Posso te dar um nome emprestado, até o seu voltar?'],
      ['?', 'nome', [
        ['Lume', [['Lume', '...Lu... me. ...Lume!']], 1], ['Caco', [['Caco', '...Ca... co. ...Caco!']], 1], ['Zuri', [['Zuri', '...Zu... ri. ...Zuri!']], 1]]],
      [P, '...Dag. ...{nome}. ...Dag. ...{nome}.'],
      [D, '(Ele repete os dois nomes, um depois do outro, como quem guarda um tesouro.)']
    ],
    '2-6': [
      [O, 'Cuidado com a borda, criança. O chão aqui é quente e a pressa é fria.'],
      [D, 'Você acende as lâmpadas?'],
      [O, 'Alguém precisa. Cada vez que uma expedição cai, ela acorda perto da minha luz e tenta de novo. É o meu ofício: não deixar ninguém desistir.'],
      ['?', 'azeite', [
        ['Obrigado por cuidar da gente', [[O, 'Cuidar... Que palavra gentil. Fazia tempo que não me davam uma.']], 2],
        ['E se alguém quiser desistir?', [[O, 'Ninguém quer. As pessoas só esquecem que querem subir.'], [D, '(Ele sorri. A mão que segura a jarra treme.)']], 1]]],
      [O, 'Suba, suba. Quanto mais você acredita, mais alto isto chega.']
    ],
    '2-4': [
      [C, '...quente... ...aqui era... ...padaria...'],
      [D, 'Você era padeiro?'],
      [C, '...pão... ...minha filha... ...gostava do... ...do miolo...'],
      [D, 'Eu tenho um pão. Está duro, mas é de casa.', 'pao=1'],
      [C, '...cheiro... ...de casa... ...você... parte... ao meio...', 'pao=1'],
      [C, '...a mãe dela... vende pano... ...lá em cima... ...diz que eu... ...diz que o forno... ...ainda está aceso...'],
      [D, 'Eu digo. Prometo.']
    ],
    // ---------------- andar 3
    '3-1': [
      [M, 'Parado aí! Não pise no... ah. Pisou. Era o sétimo andar. Tudo bem, eu desenho de novo.'],
      [M, 'Espera. Essa lanterna é do Ezer. E esse nariz também. Você é Dag! Ele falava de você até dormindo.'],
      [M, 'Sou Mira, cartógrafa. Seu pai nos guiou até a torre nos separar. Ele me ensinou o truque da lanterna: {k:dash} com uma direção.'],
      ['?', 'mira', [
        ['O que ele falava de mim?', [[M, 'Que você tem medo do escuro e entra nele mesmo assim. Que isso é o contrário de ser covarde.'], [D, '...Ele sabia do medo?'], [M, 'Pais sabem. Fingem que não, por educação.']], 2],
        ['Posso ver o mapa?', [[M, 'Pode! Olha, aqui no canto eu desenho quem encontro. Fica parado... pronto. Agora você está no mapa.'], [D, '(Um rabisco com um cachecol enorme. Sou eu.)']], 2]]],
      [M, 'Vou por fora, medindo. A gente se encontra mais acima. É uma ordem, viu?']
    ],
    '3-6': [
      [I, 'Opa. Uma criança. A expedição infantil já chegou?'],
      [D, 'Tenho treze. E você?'],
      [I, 'Quinze. Irad. Decore esse nome: vai ser o do primeiro a pisar no topo.'],
      ['?', 'irad', [
        ['Por que você quer isso?', [[I, 'Porque lá embaixo me chamam de "o terceiro filho do oleiro". Nem meu pai acerta de primeira.'], [I, '...Por que eu contei isso para você?']], 2],
        ['Aposto que chego antes', [[I, 'Hah! Tá apostado. Quem perder carrega a corda do outro na descida.'], [D, 'Fechado.']], 2]]],
      [I, 'Uma dica de graça: o sino se atravessa de impulso. O vermelho some, o azul aparece. Tenta me acompanhar.']
    ],
    // ---------------- andar 4
    '4-1': [
      ['NA MADEIRA', '(Riscado com a letra do seu pai:)'],
      ['NA MADEIRA', '"Dia 40. Conheci o velho que acende as lâmpadas. É gentil. Pergunta sempre no que a gente acredita, e anota."'],
      ['NA MADEIRA', '"Reparei numa coisa: depois que ele pergunta, a torre range. E de manhã há um degrau a mais."']
    ],
    '4-4': [
      [P, '...Dag! ...{nome} subiu. ...Dag subiu. ...junto.'],
      [D, 'Você veio atrás de mim? Com o tijolo e tudo?'],
      [P, '...{nome} aprendeu. ...palavra nova. ...escuta. ...'],
      [P, '...compa... ...companhia.'],
      ['?', 'peq', [
        ['Companhia. Isso mesmo', [[P, '...companhia! ...Dag companhia! ...(ele bate o tijolo no chão, que é o jeito dele de rir)']], 2],
        ['Quer que eu leve o tijolo?', [[P, '...não. ...se larga... ...a torre fica brava. ...mas... ...obri... gado.']], 2]]]
    ],
    '4-8': [
      [O, 'Você de novo! Que alegria. Tão pouca gente chega ao fim dos andaimes.'],
      [D, 'Meu pai escreveu que a torre cresce quando você faz perguntas.'],
      [O, 'Seu pai é um homem observador. E você, Dag? No que acredita?'],
      ['?', 'fe', [
        ['Que vou achar meu pai', [[O, 'Que fé bonita. Tão... firme.'], [D, '(A madeira range. Lá em cima, alguma coisa se encaixa.)']], 0],
        ['Ainda não sei', [[O, '...Não sabe?'], [D, '(Pela primeira vez o sorriso dele falha. Nada range.)'], [O, 'Vai saber. Todos acabam sabendo.']], 0]]]
    ],
    // ---------------- andar 5
    '5-1': [
      [M, 'Dag, abaixa! ...Pode levantar. Eles não olham para cima, só para o tijolo.'],
      [M, 'Reú, a primeira cidade dos Calados. Vi seu pai se lançar contra um, com a luz... e ouvi o Calado dizer "obrigado".'],
      [D, 'Então ainda são pessoas.'],
      [M, 'São. Por isso eu paro e desenho cada um. Se eu esquecer, o papel lembra. ...Como se chama mesmo aquilo que a gente usa para... escrever?'],
      [D, 'Lápis?'],
      [M, 'Lápis! Claro. Que bobagem a minha.']
    ],
    '5-6': [
      [P, '...{nome} morava... aqui. ...acho. ...essa porta... é baixinha.'],
      [D, 'É do seu tamanho.'],
      [P, '...tinha... alguém... que abaixava... pra entrar. ...e dizia... ...dizia o meu nome. ...o de verdade.'],
      ['?', 'casa', [
        ['A gente vai achar ele', [[P, '...a gente. ...(ele segura a ponta do seu cachecol e não solta por um bom tempo)']], 2],
        ['{nome} também é de verdade', [[P, '...é? ...é. ...{nome}. ...meu. ...Dag que deu.']], 2]]]
    ],
    // ---------------- andar 6
    '6-1': [
      ['NA PEDRA', '(Gravado com a ponta de uma faca:)'],
      ['NA PEDRA', '"Pelegue. A torre se partiu porque metade queria descer. O velho das lâmpadas chorou ao ver a fenda. Depois mandou tapar."'],
      ['NA PEDRA', '"Perguntei o nome dele. Ele disse: ainda não. Mira, se ler isto, desça."'],
      [D, 'Ele esteve aqui. Ele está vivo.']
    ],
    '6-6': [
      [I, 'Não ri. ...Minha corda arrebentou. Estou aqui há dois dias.'],
      [D, 'Dois dias? Sem ninguém?'],
      [I, 'Eu podia ter gritado. Mas aí iam saber que o Irad precisou de ajuda.'],
      ['?', 'corda', [
        ['Dar o seu cinto de corda', [[I, '...Você vai precisar dele.'], [D, 'Eu tenho a lanterna. Você tem quinze anos e nenhum juízo.'], [I, 'Heh. ...Valeu, Dag. De verdade.']], 3],
        ['Sentar um pouco com ele', [[D, '(Ficamos ali, com os pés no vazio. Ele falou do barro, dos irmãos, do cheiro da oficina.)'], [I, 'Nunca contei isso pra ninguém. Se espalhar, eu nego.']], 3]]]
    ],
    '6-4': [
      [M, 'Dag! Achei outro caminho pela... pela... aquela abertura na pedra.'],
      [D, 'Fenda.'],
      [M, 'Fenda. Isso. ...Está acontecendo mais vezes. As palavras saem e não voltam.'],
      [M, 'Combinado novo: quando eu perder uma, você me empresta a sua. Pode ser?'],
      ['?', 'palavra', [
        ['Quantas você precisar', [[M, 'Olha só. A cartógrafa sendo guiada. Seu pai ia morrer de rir.']], 2],
        ['Desce, Mira. Por favor', [[M, 'Eu já perdi uma pessoa nesta torre por ter descido na hora errada. Não vou perder duas.']], 2]]]
    ],
    '6-8': [
      [O, 'Olhe para esta fenda, Dag. Foi o pior dia da minha vida.'],
      [O, 'Eles pararam de acreditar. Todos de uma vez. Sabe o que é segurar uma torre inteira sozinho?'],
      [D, 'Você estava aqui? Mas isso faz mil anos.'],
      [O, '...Faz? Eu parei de contar. Só faço uma coisa: acendo, pergunto e junto. Acendo, pergunto e junto.'],
      [D, '(Nas costas das mãos dele, a pele brilha por dentro, como barro no forno.)']
    ],
    // ---------------- andar 7
    '7-1': [
      [Z, 'Freguês! Entre, entre! Pano... ...pano... ...a coisa macia, colorida! Barato!'],
      [D, 'Você fala bem para uma... para quem mora aqui.'],
      [Z, 'Eu compro palavras! Um retalho por palavra. Já tive um baú cheio. Perdi quase todas pagando por uma só.'],
      [D, 'Qual?'],
      [Z, 'O nome da minha filha. Ainda não achei quem vendesse.'],
      [D, 'Um padeiro lá embaixo pediu para dizer... que o forno ainda está aceso.'],
      [Z, '...'],
      [Z, '...Aquele teimoso. ...Aquele teimoso ainda está me esperando.']
    ],
    '7-6': [
      [Z, 'Vê o mural? Era assim que se fechava a loja: um selo por vez, na ordem certa. Fora de ordem, tudo apaga.'],
      [Z, 'Olhe o desenho antes de pular. A pressa é a mãe do retalho.'],
      ['?', 'zila', [
        ['Dar a ela uma palavra: MÃE', [[Z, '...Mãe. ...Mãe! Isso eu era! Isso eu SOU!'], [Z, 'Leve. É o melhor pano que tenho. Quando a minha menina sentir frio, enrole nela.']], 3],
        ['Dar a ela uma palavra: VOLTAR', [[Z, 'Voltar. ...Que palavra comprida. Tem um caminho inteiro dentro.'], [Z, 'Se vir uma menina com uma flor, diga que a loja fecha cedo hoje.']], 3]]]
    ],
    '7-3': [
      [M, 'Daqui eu não passo, Dag. Olha os meus pés.'],
      [D, 'Mira... é barro.'],
      [M, 'É. Sobe devagar. Dá tempo de terminar o mapa até aqui. Faltam só os... os...'],
      [D, 'Degraus.'],
      [M, 'Viu? Você ainda me empresta. Leve isto. É a folha com os desenhos de todo mundo. Você está no canto, com o cachecol enorme.'],
      ['?', 'adeus', [
        ['Eu volto para te buscar', [[M, 'Eu sei. Pais sabem, cartógrafas também.']], 3],
        ['Abraçar', [[D, '(Ela cheira a tinta e a terra molhada. Eu aperto forte, para o barro lembrar da forma.)'], [M, '...Vai. Antes que eu esqueça de te deixar ir.']], 3]]]
    ],
    // ---------------- andar 8
    '8-1': [
      ['UMA VOZ', '...mãe...?'],
      [D, 'Não. Sou Dag. Mas eu conheço a sua mãe. Ela vende panos.'],
      ['UMA VOZ', '...ela... briga... quando eu... subo alto...'],
      [D, 'Ela me deu este aqui. Disse que era para quando você sentisse frio.', 'zila=0'],
      ['UMA VOZ', '...cheiro... ...cheiro dela...', 'zila=0'],
      [D, 'Ela disse que a loja fecha cedo hoje.', 'zila=1'],
      ['UMA VOZ', '...fecha cedo... quando... tem pão novo... ...o pai... fez pão...?', 'zila=1'],
      [D, 'O forno ainda está aceso. Você pode descer. Os dois estão esperando.']
    ],
    '8-6': [
      [I, 'Dag. Não vem por esse lado, o vento... Ah, já veio.'],
      [D, 'Irad, o seu braço.'],
      [I, 'Pois é. Engraçado: passei a vida querendo fugir do barro.'],
      [I, 'Encontrei o velho das lâmpadas. Ele me perguntou no que eu acredito. Eu disse: "que vou ser o maior". Aí começou.'],
      ['?', 'barro', [
        ['Você já é alguém pra mim', [[I, '...Cala a boca. ...Fala de novo.'], [D, 'Você já é alguém. Irad. Acertei de primeira.']], 3],
        ['Então acredite em outra coisa', [[I, 'Tipo o quê?'], [D, 'Que alguém vai carregar a sua corda na descida.'], [I, 'Heh. ...Isso dá pra acreditar.']], 3]]]
    ],
    '8-4': [
      [P, '...Dag. ...{nome} lembrou. ...quem abaixava pra entrar.'],
      [D, 'Quem era?'],
      [P, '...o velho. ...das lâmpadas. ...ele me punha... no ombro. ...dizia: "olha, vamos ver Deus daqui".'],
      [P, '...eu disse... "tô com medo, desce". ...ele não desceu.'],
      [D, '(O tijolo que ele carrega tem uma marca de mão. Uma mão grande, por cima de uma pequena.)']
    ],
    '8-8': [
      [D, 'Você conhece o pequeno. O que carrega o tijolo.'],
      [O, '...'],
      [O, 'Eu o levava no ombro. Era meu neto. Ele foi o primeiro a esquecer.'],
      ['?', 'neto', [
        ['Ele ainda fala de você', [[O, 'Fala? ...Não. Não me conte. Se eu souber que ele fala, eu paro. E se eu parar, tudo isto terá sido por nada.']], 1],
        ['Por que você não desceu?', [[O, 'Porque faltava só mais um andar. Sempre falta só mais um andar.']], 1]]],
      [O, 'Não suba mais, Dag. É a primeira vez em mil anos que peço isso a alguém.']
    ],
    // ---------------- andar 9
    '9-1': [
      ['???', '...lan... terna... ...o barbante...'],
      [D, 'Pai?!'],
      [E, 'Dag... deixa eu te ver. Você cresceu. Eu perdi um ano inteiro de você.'],
      [D, 'Eu trouxe pão. É do Tobias. Está muito duro.', 'pao=1'],
      [E, 'Hah... fica com a metade maior.', 'pao=1'],
      [E, 'Subi para perguntar a Deus por que Ele nos calou. Mas não foi Ele, Dag. Foi a fé de um homem só, que cresceu até não caber mais ninguém.'],
      ['?', 'pai', [
        ['Eu fiquei com raiva de você', [[E, 'Devia. Eu também ficaria. Eu fui procurar luz e deixei a minha em casa, no escuro.'], [D, '...Eu vim mesmo assim.'], [E, 'Você veio mesmo assim.']], 3],
        ['Eu senti sua falta', [[E, 'Eu falava com você toda noite. Mira achava graça. Eu dizia boa-noite para a parede do lado de baixo.']], 3]]],
      [E, 'O barro me prende aqui. Vá você. Eu fico olhando a sua luz subir.']
    ],
    '9-6': [
      [P, '...escuro. ...{nome} não gosta. ...Dag também não.'],
      [D, 'Como você sabe?'],
      [P, '...a mão... aperta. ...a lanterna... treme. ...mas Dag... vai.'],
      [P, '...os desenhos na parede... {nome} conhece. ...brincava. ...olha primeiro. ...depois pula.']
    ],
    '9-4': [
      [E, 'Dag, escute. O homem das lâmpadas. O nome dele é Sem.'],
      [E, 'Ele pôs o primeiro tijolo. E quando os outros desanimaram, foi ele quem disse: "me deem a sua fé, eu guardo". E deu tudo à torre.'],
      [D, 'Foi ele que fez os Calados?'],
      [E, 'Não por maldade. Ele acha que está salvando todo mundo. É o tipo mais difícil de parar.'],
      [E, 'Quando ele se cansar, a fé vai vazar pelas rachaduras. Dourada. É ali que a sua luz entra.']
    ],
    // ---------------- andar 10
    '10-1': [
      [O, 'Eu pedi que você não subisse.'],
      [D, 'Você é Sem.'],
      [S, 'Fui eu que assentei o primeiro tijolo. Fui o primeiro a crer. Quando todos se cansaram, eu carreguei a fé de cada um até aqui.'],
      [S, 'A torre não quer nada, Dag. É pedra. Quem quer sou eu.'],
      [D, 'E o que você quer?'],
      [S, 'Que Ele responda. Uma vez só. Que me diga que valeu a pena.', 'fe=0'],
      [S, 'Você acreditou tanto em achar o seu pai... Este andar inteiro foi feito da sua fé. Obrigado.', 'fe=0'],
      [S, 'Que Ele responda. Uma vez só. E você... "ainda não sei". Mil anos, e ninguém tinha me dito isso.', 'fe=1'],
      [S, 'Falta só mais um andar. Não me faça parar agora.']
    ],
    '10-7': [
      [I, 'Ei. Devagar. Olha quem subiu com um braço só.'],
      [D, 'Irad! Você podia ter chegado primeiro. O topo é logo ali.'],
      [I, 'Eu sei. Fiquei sentado aqui olhando para ele. E pensei: chegar pra contar pra quem?'],
      ['?', 'topo', [
        ['Vamos juntos', [[I, 'Vai na frente. Eu seguro o vento. E, Dag... quando descer, a corda é sua.']], 3],
        ['Pode ir. Eu espero', [[I, 'Hah. Nem pensar. O primeiro a pisar no topo vai ser quem foi lá por outra pessoa.']], 3]]]
    ],
    '10-9': [
      [P, '...Dag. ...{nome} vai... largar o tijolo.'],
      [D, 'Você não disse que a torre fica brava?'],
      [P, '...não é a torre. ...é o vovô. ...ele não fica bravo. ...fica triste. ...eu esqueci... a diferença.'],
      [P, '...diz pra ele... que eu ainda... sei a música. ...diz pra ele... descer.'],
      [D, 'Eu digo. Fica aqui, onde tem luz.'],
      [P, '...Dag... companhia. ...vai.']
    ],
    '10-5': [
      [S, 'MIL ANOS. CADA PRECE QUE ELES NÃO QUISERAM MAIS, EU GUARDEI EM MIM.'],
      [D, 'Você está enorme. E está doendo, não está?'],
      [S, 'DÓI. É ASSIM QUE EU SEI QUE É VERDADE.'],
      [D, 'O pequeno ainda sabe a música. Ele pediu para você descer.'],
      [S, '...'],
      [S, 'SE EU DESCER, QUEM FUI EU ESTE TEMPO TODO? NÃO! SÓ MAIS UM ANDAR!']
    ],
    '10-5b': [
      [S, '...está... saindo... ...a fé deles... está indo embora...'],
      [D, 'Está voltando. Para cada um. Olha.'],
      [S, 'E o que sobra de mim?'],
      ['?', 'perdao', [
        ['Um avô', [[S, '...Um avô.'], [S, 'Ele era tão leve no meu ombro. Eu nem reparei quando ficou pesado.']], 1],
        ['Alguém que pode parar', [[S, 'Parar. ...Eu nem sei como se faz.'], [D, 'Senta. Eu sento com você.']], 1]]],
      [S, 'Suba, Dag. É um sopro só, o último que eu tenho. Vá ver o que há no topo. Eu... eu não tenho mais coragem.']
    ],
    '10-6': [
      [D, 'Sem... você veio.'],
      [S, 'Subi os últimos degraus andando. Fazia mil anos que não subia andando.'],
      [S, 'Então é isto. O topo. Céu. Só céu.'],
      [D, 'Você está triste?'],
      [S, 'Eu gritei para cá durante mil anos. E Ele não respondeu nada. Ou respondeu baixinho, e eu estava gritando.'],
      [D, 'Meu nome quer dizer "aquele que traz a luz". Mas eu não achei luz nenhuma aqui. Eu trouxe lá de baixo.'],
      [D, 'Do Tobias. Da Mira. Do Irad. Do meu pai. Do {nome}.'],
      [P, '...vovô.'],
      [S, '...'],
      [S, 'Você... você ainda carrega a marca da minha mão.'],
      [P, '...larga. ...a gente desce. ...eu te levo... no ombro.'],
      [S, 'Vamos para casa.']
    ]
  };

  const NPC_LOOK = {
    '1-1': 'old', '1-6': 'old', '2-2': 'pequeno', '2-6': 'azeite', '2-4': 'calado', '3-1': 'mira', '3-6': 'irad', '4-1': 'mark', '4-4': 'pequeno', '4-8': 'azeite',
    '5-1': 'mira', '5-6': 'pequeno', '6-1': 'mark', '6-6': 'irad', '6-4': 'mira', '6-8': 'azeite', '7-1': 'merchant', '7-6': 'merchant', '7-3': 'mira',
    '8-1': 'child', '8-6': 'irad', '8-4': 'pequeno', '8-8': 'azeite', '9-1': 'father', '9-6': 'pequeno', '9-4': 'father', '10-1': 'azeite', '10-7': 'irad', '10-9': 'pequeno', '10-6': 'sem'
  };

  // diário: quem anda com você. A linha mostrada é a do último encontro.
  const PEOPLE = [
    { face: 'old', name: 'Tobias', steps: [['1-1', 'Carregador. Conta degraus para não contar outras coisas.'], ['1-6', 'Está sentado na porta da torre, esperando vocês dois voltarem.']] },
    { face: 'pequeno', name: '{nome}', steps: [['2-2', 'Um Calado pequeno. Não larga o tijolo. Você emprestou um nome a ele.'], ['4-4', 'Aprendeu uma palavra nova: companhia.'], ['5-6', 'Morava em Reú, numa casa de porta baixinha.'], ['8-4', 'Lembrou do avô que o levava no ombro.'], ['9-6', 'Também tem medo do escuro. Vai mesmo assim.'], ['10-9', 'Largou o tijolo. Quer que o avô desça.']] },
    { face: 'calado', name: 'O padeiro', steps: [['2-4', 'Mantém o forno aceso para a mulher e a filha.'], ['7-1', 'Zilá recebeu o recado dele.'], ['8-1', 'A filha sabe que tem pão novo.']] },
    { face: 'mira', name: 'Mira', steps: [['3-1', 'Cartógrafa. Desenha no canto do mapa todo mundo que encontra.'], ['5-1', 'Esqueceu a palavra "lápis".'], ['6-4', 'Quando perde uma palavra, você empresta a sua.'], ['7-3', 'Os pés viraram barro. Você leva a folha com os desenhos dela.']] },
    { face: 'irad', name: 'Irad', steps: [['3-6', 'Quinze anos. Quer ser o primeiro a pisar no topo.'], ['6-6', 'Ficou dois dias preso sem pedir ajuda.'], ['8-6', 'O barro chegou ao braço. Ele faz piada.'], ['10-7', 'Parou a um passo do topo e deixou você ir na frente.']] },
    { face: 'azeite', name: 'O azeiteiro', steps: [['2-6', 'Acende as lâmpadas para que ninguém desista.'], ['4-8', 'Pergunta sempre no que as pessoas acreditam.'], ['6-8', 'As mãos dele brilham por dentro.'], ['8-8', 'É o avô do pequeno. Pediu que você não subisse.'], ['10-1', 'É Sem, o primeiro a crer. É ele quem alimenta a torre.']] },
    { face: 'merchant', name: 'Zilá', steps: [['7-1', 'Troca panos por palavras. Procura o nome da filha.'], ['7-6', 'Ganhou de você uma palavra.'], ['8-1', 'A filha dela já sabe o caminho de casa.']] },
    { face: 'father', name: 'Ezer', steps: [['9-1', 'Seu pai. O barro o prende no escuro, mas ele vê a sua luz.'], ['9-4', 'Contou quem é o homem das lâmpadas.']] }
  ];
  // vozes que alcançam Dag durante a luta final (só de quem você encontrou)
  const CHEER = [
    ['1-6', 'Tobias', 'Eu estou contando, Dag. E você ainda não caiu a última vez!'], ['3-1', 'Mira', 'Eu desenhei você no topo. Não me faça apagar!'], ['6-6', 'Irad', 'Levanta! Quem vai carregar a minha corda?'],
    ['7-6', 'Zilá', 'Freguês meu não desiste no meio da compra!'], ['9-1', 'Ezer', 'Estou vendo a sua luz daqui. Ela não apagou.'], ['10-9', '{nome}', '...companhia. ...de novo. ...vai.']
  ];

  // palavras da língua de antes (uma por sala que tem palavra)
  const WORDS = [
    ['ÔR', 'luz'], ['BAYIT', 'casa'], ['AV', 'pai'], ['SHEM', 'nome'], ['MAYIM', 'água'],
    ['LECHEM', 'pão'], ['ACH', 'irmão'], ['YAD', 'mão'], ['QOL', 'voz'], ['EM', 'mãe'],
    ['DEREKH', 'caminho'], ['ERETS', 'terra'], ['RUACH', 'sopro'], ['LEV', 'coração'], ['SHAMAYIM', 'céu'],
    ['TIKVAH', 'esperança'], ['EMUNAH', 'fé'], ['ADAM', 'gente'], ['AHAVAH', 'amor'], ['SHALOM', 'paz'],
    ['ZAKHAR', 'lembrar'], ['NEFESH', 'alma'], ['DAVAR', 'palavra'], ['OLAM', 'mundo'], ['BERAKHAH', 'bênção'],
    ['ESH', 'fogo'], ['EVEN', 'pedra'], ['ETS', 'árvore'], ['YELED', 'criança'], ['SHIR', 'canção'], ['CHALOM', 'sonho'],
    ['KOKHAV', 'estrela'], ['YAREACH', 'lua'], ['SHEMESH', 'sol'], ['TSIPOR', 'pássaro'], ['DEVASH', 'mel'], ['YAYIN', 'vinho'],
    ['SHAAR', 'portão'], ['GAN', 'jardim'], ['PERACH', 'flor'], ['CHAVER', 'amigo'], ['ACHOT', 'irmã'], ['LAYLAH', 'noite'],
    ['BOQER', 'manhã'], ['TSECHOQ', 'riso'], ['DIMAH', 'lágrima'], ['EMET', 'verdade'], ['CHAYIM', 'vida'], ['REGEL', 'pé'], ['AYIN', 'olho'],
    ['MAFTEACH', 'chave'], ['PAAMON', 'sino'], ['NER', 'vela'], ['SHEMEN', 'azeite'], ['SABA', 'avô'], ['NEKHED', 'neto'], ['KATAN', 'pequeno'], ['SULLAM', 'escada'], ['GESHER', 'ponte'],
    ['DELET', 'porta'], ['CHALON', 'janela'], ['KEN', 'ninho'], ['ZERA', 'semente'], ['PRI', 'fruto'], ['GESHEM', 'chuva'], ['KESHET', 'arco-íris'], ['CHOL', 'areia'], ['HAR', 'monte'],
    ['NAHAR', 'rio'], ['YAM', 'mar'], ['SEFER', 'livro'], ['MAPAH', 'mapa'], ['CHEVEL', 'corda'], ['MENUCHAH', 'descanso'], ['TODAH', 'obrigado'], ['SLICHAH', 'desculpa']
  ];

  // ['texto', 'id=n'] só entra se a escolha foi aquela; ['texto', '@sala'] só se a conversa aconteceu
  const ENDING = [
    ['Dag ergueu a lanterna. A luz desceu pela torre, andar por andar: Sem, Arfaxade, Salá, Héber, Pelegue, Reú, Serugue, Naor, Terá, Abrão.'],
    ['Em cada andar, um Calado largou o tijolo que carregava. E disse uma palavra. Só uma. A sua.'],
    ['Pela primeira vez em mil anos, a torre parou de crescer. Não era silêncio. Era descanso.'],
    ['No nono andar, Ezer sentiu as pernas. Dag chegou correndo. Nenhum dos dois disse nada, e foi a melhor conversa que tiveram.', '@9-1'],
    ['Zilá fechou a loja cedo. O padeiro abriu a porta antes de ela bater. A menina com a flor entrou primeiro, reclamando de fome.', '@7-6'],
    ['Mira perdeu quarenta e uma palavras na torre. Dag emprestou todas de volta, uma por uma, na descida.', '@7-3'],
    ['Irad foi o segundo a chegar ao topo. Contou para todo mundo na cidade. "Quem chegou antes foi Dag", dizia. "É D, A, G. Decorem."', '@10-7'],
    ['Tobias contou os degraus da volta. Desta vez desceram todos. Ele contou duas vezes, para ter certeza.', '@1-6'],
    ['E Sem desceu a torre inteira com {nome} no ombro, assobiando. O nome de verdade voltou na altura do quinto andar. O pequeno pensou um pouco e resolveu ficar com os dois.', '@2-2']
  ];
  const ENDING_ALL = 'Todas as palavras voltaram para casa. Na planície de Sinar, as pessoas olharam para cima... e depois umas para as outras.';
  const ENDING_SOME = 'Algumas palavras ainda esperam entre os tijolos, por quem tiver coragem de subir outra vez.';

  const api = { PROLOGUE, EPIGRAPH, HINTS, DIALOGS, NPC_LOOK, PEOPLE, CHEER, WORDS, ENDING, ENDING_ALL, ENDING_SOME };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Story = api;
})(typeof window !== 'undefined' ? window : globalThis);
