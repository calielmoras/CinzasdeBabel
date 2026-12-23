// BABEL — roteiro e textos (versão 5).
// Regras da história: Dag não tem pais e a origem nunca é explicada. Deus não existe: as pessoas é que o procuram.
// A torre está viva, mas não fala. A profecia é só imagem: um mural em oito pedaços, achado aos poucos.
// Pouca gente, uma pessoa de cada vez. Só quatro cenas abrem sozinhas (AUTO); as outras esperam o botão de conversar.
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
    '10-5': 'Quando brilhar dourado, atravesse com o impulso'
  };

  const D = 'DAG', B = 'BOAZ', N = 'NOA', I = 'ICABODE', S = 'SEM', L = 'LIA';
  // ['?', id, [[resposta, [linhas...]], ...]] é uma escolha: fica guardada e pode mudar o final.
  const DIALOGS = {
    // ---------- a cidade
    'acordar': [
      [L, 'Tá respirando.'],
      [L, 'Oi. Você caiu do céu. Quase em cima das minhas coisas.'],
      [D, '...Onde...?'],
      [L, 'Sinar. É feio, mas a gente mora.'],
      [L, 'Tem uma coisa riscada na sua lanterna. D, A, G. É você ou é a lanterna?'],
      [D, '...Sou eu. Acho.'],
      [L, 'Quem não sabe de onde veio vai olhar na torre. É para aquele lado.'],
      [L, 'Depois volta e me conta. Ninguém volta.']
    ],
    'lia0': [[L, 'Eu guardo tudo que cai do céu. Colher, sandália, tijolo. Gente é a primeira vez.']],
    'lia4': [
      [L, 'Você voltou! Agora tem tijolo caindo. Antes só subia.'],
      [D, 'Está com medo?'],
      [L, 'Tirei as coisas do lugar. Se você cair de novo, cabe.']
    ],
    'lia8': [[L, 'As pessoas estão olhando menos para cima. Dá para ver o rosto delas.']],
    'boaz0': [
      [B, 'Cuidado com a porta.'],
      [D, 'Por que você carrega uma porta?'],
      [B, 'É pesada.'],
      [D, 'Não foi isso que eu perguntei.'],
      [B, 'Eu sei. Meu irmão entrou aí. Eu fiquei.']
    ],
    // ---------- a torre
    'boaz2': [
      [B, 'Vi a sua luz passar na janela. Vim atrás.'],
      [B, 'Esta grade só abre com peso em cima da pedra. Se o peso sai, ela fecha.'],
      [D, 'Você é pesado?'],
      [B, 'A porta é. Mostre onde, e eu fico. Chame, e eu vou.']
    ],
    'sem4': [
      [S, 'Você não trouxe tijolo. Todo mundo aqui sobe com um.'],
      [D, 'Eu só tenho esta luz.'],
      [S, 'Eu sei. Estou vendo você subir desde o primeiro andar.'],
      [D, 'É você que acende as lâmpadas.'],
      [S, 'Alguém precisa. No escuro eles param de pedir, e a torre para de crescer.'],
      [B, 'E se parar?'],
      [S, 'Aí vão perguntar para que serviu. Vá para casa, criança.'],
      [D, 'Qual?']
    ],
    'nata5': [
      [B, 'Natã.'],
      [B, 'Eu fechei a porta. Você bateu, e eu fiquei com medo do fogo.'],
      [D, 'Ele está batendo de novo.'],
      [B, '...No meu ombro. Devagar.'],
      [B, 'Vou ficar um pouco com ele. Depois alcanço você.']
    ],
    'boaz7': [
      [D, 'Você voltou.'],
      [B, 'Ele me empurrou a porta. Demorei para entender.'],
      [B, 'Porta é para passar gente. Não é para carregar culpa.']
    ],
    'noa7': [
      [N, 'Certezas! Fresquinhas! Esta aqui é de hoje cedo!'],
      [D, 'O que ela diz?'],
      [N, 'A ordem dos selos lá de dentro. Está no meu cartaz, da esquerda para a direita.'],
      [B, 'Quanto custa?'],
      [N, 'Para vocês, nada.'],
      [B, 'Por quê?'],
      [N, 'Porque está ao contrário. ...Eu não devia ter dito isso. É essa luz. Ela atrapalha os negócios.']
    ],
    'noa8': [[N, 'Sabe quem compra certeza? Quem está com preguiça de ir ver.']],
    'icabode8': [
      [I, 'Cuidado. Eu levei quarenta anos limpando esta parede.'],
      [D, 'É a história que está nos outros andares.'],
      [I, 'Uma criança que ninguém teve cai do céu, sobe com uma luz, e a torre quebra.'],
      ['?', 'profecia', [
        ['Sou eu?', [[I, 'É você que está aqui. Foi só isso que eu consegui provar.']]],
        ['E se eu não quiser?', [[I, 'Então ela não quebra. Parede nenhuma obriga alguém.']]]]],
      [I, 'Eu ensinava que era ordem de Deus. Mas olhe as mãos. Quem pintou isto estava cansado.'],
      [I, 'Não é ordem. É pedido.']
    ],
    'sem8': [
      [S, 'Eu já subi até o fim. Faz muito tempo.'],
      [D, 'E quem estava lá?'],
      [S, 'Vento.'],
      [S, 'Desci e disse que faltava pouco. Eles sorriram. Faz mil anos que falta pouco.'],
      ['?', 'mentira', [
        ['Conta para eles.', [[S, 'E digo o quê? Que falaram com o teto?']]],
        ['Você carregou isso sem ninguém.', [[S, '...Não faça isso. Não tenha pena de mim.']]]]],
      [S, 'A torre fica de pé. Nem que eu precise segurar com as mãos.']
    ],
    'boaz9': [
      [D, 'Boaz. Eu caí ou me mandaram?'],
      [B, 'Faz diferença?'],
      [D, '...Não sei.'],
      [B, 'Então vamos subir mais um pouco e ver se faz.']
    ],
    'boaz10': [
      [B, 'O vão é estreito. A porta não passa, e eu não deixo a porta.'],
      [D, 'Desce. Tira todo mundo de perto da base.'],
      [B, 'E você?'],
      [D, 'Eu já sei cair.'],
      [B, 'Desta vez vai ter alguém embaixo.']
    ],
    'luta': [
      [S, 'Eu pus o primeiro tijolo com esta mão. Eu estava tão certo.'],
      [D, 'Larga, Sem.'],
      [S, 'Se eu largar, tudo o que sofreram foi por nada!'],
      [D, 'Já foi. Mas amanhã não precisa ser.'],
      [S, 'Então venha derrubar. Eu seguro. Eu sempre segurei!']
    ],
    'rende': [
      [S, '...As mãos. Não estão doendo.'],
      ['?', 'perdao', [
        ['Pode sentar.', [[S, 'Mil anos esperando uma resposta. E a resposta é "pode sentar".']]],
        ['Você vai ter que contar a eles.', [[S, 'De pé, na praça, em voz alta. Vou tremer muito.']]]]],
      [S, 'Suba. É só mais um lance. Vá ver, para ninguém precisar acreditar em mim.']
    ],
    'cume': [
      [D, 'Oi?'],
      [D, '...'],
      [D, 'Tem vento. Tem céu. Não tem ninguém.'],
      [D, 'Eu não sei de onde eu vim. Aqui também não diz.'],
      [D, 'Tudo bem.'],
      [D, 'Vocês podem parar de pedir. Eu ouvi.']
    ]
  };
  const AUTO = ['acordar', 'luta', 'rende', 'cume'];

  // quem conversa: [a partir de que andar já alcançado, conversa]; vale a última que servir
  const TALK = {
    lia: [[0, 'lia0'], [4, 'lia4'], [8, 'lia8']], boaz0: [[0, 'boaz0']], boaz2: [[0, 'boaz2']], sem4: [[0, 'sem4']], nata: [[0, 'nata5']], boaz7: [[0, 'boaz7']],
    noa: [[0, 'noa7'], [8, 'noa8']], icabode: [[0, 'icabode8']], sem8: [[0, 'sem8']], boaz9: [[0, 'boaz9']], boaz10: [[0, 'boaz10']]
  };
  const FACE = { 'DAG': 'dag', 'BOAZ': 'boaz', 'NOA': 'noa', 'ICABODE': 'icabode', 'SEM': 'sem', 'LIA': 'lia' };
  // altura da voz de cada um
  const VOICE = { 'DAG': 1.25, 'BOAZ': 0.62, 'NOA': 1.45, 'ICABODE': 0.85, 'SEM': 0.7, 'LIA': 1.7 };

  // diário: [conversa, texto]; vale o último passo já visto
  const PEOPLE = [
    { face: 'dag', name: 'Dag', steps: [['acordar', 'Caiu do céu. Não lembra de nada antes disso.'], ['icabode8', 'A criança do mural tem a mesma lanterna.'], ['cume', 'Foi até o fim. Não estava escrito.']] },
    { face: 'lia', name: 'Lia', steps: [['acordar', 'Guarda tudo o que cai do céu.'], ['lia4', 'Abriu espaço, caso você caia de novo.']] },
    { face: 'boaz', name: 'Boaz', steps: [['boaz0', 'Carrega uma porta. Diz que é pesada.'], ['boaz2', 'Segura o lugar que você mostrar.'], ['nata5', 'Ficou com o irmão que não deixou entrar.'], ['boaz7', 'A porta agora é para passar gente.']] },
    { face: 'sem', name: 'Sem', steps: [['sem4', 'Acende as lâmpadas para ninguém parar de pedir.'], ['sem8', 'Subiu até o fim, não achou ninguém e mentiu.'], ['rende', 'Largou a torre.']] },
    { face: 'noa', name: 'Noa', steps: [['noa7', 'Vende certezas. Estão ao contrário.']] },
    { face: 'icabode', name: 'Icabode', steps: [['icabode8', 'Limpou o mural por quarenta anos. Diz que é um pedido.']] }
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
    ['SEFER', 'livro'], ['MAPAH', 'mapa'], ['CHEVEL', 'corda'], ['MENUCHAH', 'descanso'], ['TODAH', 'obrigado'], ['SLICHAH', 'desculpa'], ['IR', 'cidade'],
    ['CHET', 'culpa'], ['EFER', 'cinza'], ['NAVI', 'profeta'], ['LEVENAH', 'tijolo'], ['CHOMER', 'argila'], ['QIR', 'parede'], ['GAG', 'telhado'],
    ['SHULCHAN', 'mesa'], ['KISE', 'cadeira'], ['MITAH', 'cama'], ['KOS', 'copo'], ['MELACH', 'sal'], ['CHALAV', 'leite'], ['CHITAH', 'trigo'],
    ['TEENAH', 'figo'], ['RIMON', 'romã'], ['ZAYIT', 'azeitona'], ['TAMAR', 'tâmara'], ['KELEV', 'cão'], ['CHATUL', 'gato'], ['CHAMOR', 'jumento'],
    ['EZ', 'cabra'], ['YONAH', 'pomba'], ['NEMALAH', 'formiga'], ['DEVORAH', 'abelha'], ['PARPAR', 'borboleta'], ['SHABLUL', 'caracol'], ['OZEN', 'orelha'],
    ['PEH', 'boca'], ['ETSBA', 'dedo'], ['BEREKH', 'joelho'], ['KATEF', 'ombro'], ['SEAR', 'cabelo'], ['BEGED', 'roupa'], ['NAAL', 'sapato'],
    ['MACHAT', 'agulha'], ['CHUT', 'fio'], ['BUBAH', 'boneca'], ['KADUR', 'bola'], ['MISCHAQ', 'brincadeira'], ['MACHOL', 'dança'], ['MANGINAH', 'melodia'],
    ['BEER', 'poço'], ['ASHAN', 'fumaça'], ['ANAN', 'nuvem'], ['TAL', 'orvalho'], ['SHELEG', 'neve'], ['AVIV', 'primavera'], ['TSEL', 'sombra'],
    ['SOD', 'segredo'], ['PACHAD', 'medo'], ['KOACH', 'força'], ['SIPUR', 'história'], ['SHEELAH', 'pergunta'], ['ZIKARON', 'lembrança'], ['OT', 'letra'],
    ['SABA', 'avô'], ['SAVTA', 'avó'], ['SHAKHEN', 'vizinho'], ['OREACH', 'visita'], ['MAQOM', 'lugar'], ['SHENAH', 'sono'], ['SHEQET', 'silêncio'],
    ['MIGDAL', 'torre'], ['TSAAD', 'passo'], ['NESHIMAH', 'respiração'], ['CHIBUQ', 'abraço'], ['MATANAH', 'presente'], ['SIMCHAH', 'alegria'], ['CHERUT', 'liberdade'],
    ['YACHAD', 'junto'], ['MACHAR', 'amanhã'], ['MISHKAL', 'peso'], ['EDER', 'rebanho'], ['KANAF', 'asa'], ['NESHER', 'águia'], ['SHAON', 'relógio']
  ];
  const ENDING = [
    'Seguraram. Boaz numa ponta da toalha, e nas outras gente que nunca tinha se falado.',
    'Quando a poeira baixou, havia céu no lugar da torre. Fez calor.',
    'Sem contou tudo na praça, de pé, tremendo. Ninguém jogou pedra.',
    'Não veio perdão de cima. Foram pedir de casa em casa, uns aos outros.',
    'Os de pedra desceram devagar, cada um com o seu tijolo, e fizeram casas. A primeira porta foi a de Boaz.',
    'Dag nunca soube de onde veio. Às vezes ainda pergunta. Depois alguém chama para o jantar.'
  ];
  const ENDING_ALL = 'Todas as palavras da torre voltaram para a cidade. A mais usada, no começo, foi "desculpa". Depois foi "senta".';
  const ENDING_SOME = 'Algumas palavras ainda estão entre os tijolos caídos. Dá para voltar e procurar.';
  const CREDITS = [
    ['BABEL: AQUELE QUE TRAZ A LUZ', ''], ['Criação e direção', 'calielmoras'], ['Roteiro, código, arte, música e testes', 'feitos com Claude, da Anthropic'],
    ['Instrumentos gravados', 'Versilian Community Sample Library e VSCO 2 CE (CC0)'], ['Fontes', 'Pixelify Sans e VT323 (SIL Open Font License 1.1)'], ['Motor', 'Godot Engine, licença MIT'],
    ['', '© 2014-presente Godot Engine contributors. © 2007-2014 Juan Linietsky, Ariel Manzur.'], ['', 'Textos completos das licenças na pasta do jogo, em LICENCAS.txt']
  ];

  const api = { HINTS, DIALOGS, AUTO, TALK, FACE, VOICE, PEOPLE, WORDS, ENDING, ENDING_ALL, ENDING_SOME, CREDITS };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Story = api;
})(typeof window !== 'undefined' ? window : globalThis);
