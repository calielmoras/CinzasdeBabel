// BABEL — roteiro e textos (versão 7.0). A história inteira, com as pistas e onde cada uma se paga, está em docs/roteiro.md.
// A torre está viva e procura Deus; Dag procura quem o desceu numa corda. Cada pergunta feita à parede custa uma palavra, e os monstros são quem gastou todas.
// Cada andar tem um guardião, e cada guardião é pai do que mora embaixo. O andar novo nasce embaixo: subir é voltar no tempo. No alto, o tempo é mais lento.
// Dag leva o recado de um para o outro, até Sem, que pôs o primeiro tijolo. O jogo não diz se há um Deus.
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

  const D = 'DAG', I = 'ISCÁ', A = 'ADINA', B = 'ABRÃO', T = 'TERÁ', N = 'NAOR', G = 'SERUGUE', O = 'OFIR', R = 'REÚ', P = 'PELEGUE', H = 'HÉBER', Z = 'SALÁ', F = 'ARFAXADE', S = 'SEM', X = 'TORRE', _ = '';
  // Cada fala: [quem, texto, condição]. "QUEM:humor" troca o retrato (humores em MOODS). '' é narração, '*' é uma batida na madeira.
  // No texto, | é uma pausa. {quedas} vira "uma vez", "12 vezes".
  // Condição: 'resposta=1' (escolha feita), '@conversa' (já ouvida), '!@conversa' (não ouvida), '#0' (nunca caiu), '#1' (já caiu). '&' junta duas.
  // ['?', id, [[resposta, [linhas...]], ...]] é uma escolha: fica guardada.
  const DIALOGS = {
    // ---------- a cidade
    'acordar': [
      [_, 'Treze anos depois. O sino toca, Sinar inteira encosta a mão na parede e pergunta. A torre sobe um palmo.'],
      [I, 'Dormindo no buraco outra vez.'],
      [D, 'Não estava dormindo. Estava olhando de onde eu vim.'],
      [I, 'Você veio numa corda. Devagar. | Eu vi.'],
      [D, 'E ninguém desceu atrás.'],
      [I, 'Ninguém. | Toma. Pão.'],
      [_, 'É um pão inteiro. Iscá só traz pão inteiro quando vende alguma coisa.'],
      [D, 'O que você vendeu hoje?'],
      [I, 'Uma palavra. Nada que eu use.'],
      [D, 'Iscá. O que eu sou seu?'],
      [I + ':triste', 'Você é o... || Você é o que mora comigo.'],
      [D + ':triste', 'Era essa a palavra?'],
      [I, 'Come. Esfria.']
    ],
    'voz': [
      [_, 'Madrugada. Iscá dorme sentada, ao lado da lâmpada acesa.'],
      [_, '"Dag."'],
      [D + ':susto', '...Iscá? Foi você?'],
      [_, '"Dag." | A voz vem do lado da torre.'],
      [D, 'Toda palavra vendida vai parar lá dentro. A dela também.'],
      [D, 'Eu acho a palavra, descubro quem me desceu, e volto antes de amanhecer.'],
      [_, 'Dag pensa em acordar Iscá. | Não acorda.']
    ],
    'isca0': [
      [_, 'Iscá dorme com a mão perto da lâmpada, para saber se ela apagou.'],
      [I, '...não apaga...'],
      [D, 'Não apago.'],
      [_, 'Ela dizia "chuva". Agora diz "água que cai". Dizia "obrigada". Agora só faz que sim com a cabeça. | Foi assim que os dois jantaram por treze anos.']
    ],
    'isca4': [
      [_, 'A lâmpada está acesa. A cadeira, vazia.'],
      [_, 'Na mesa tem um pão guardado, coberto com um pano. Está duro como pedra.'],
      [D, 'Eu só saí ontem...'],
      [D + ':triste', 'Ela deve ter ido me procurar. Vou lá acabar logo com isso.']
    ],
    'isca8': [
      [_, 'A lâmpada está acesa. O braço da cadeira está gasto, no lugar da mão.'],
      [_, 'Na parede tem riscos, um para cada noite. Dag começa a contar, e para.'],
      [_, 'Lá dentro, alguém tosse. É uma tosse de gente velha.'],
      [D + ':triste', '...'],
      [D + ':triste', 'Se ela abrir a porta, eu não subo mais. E aí ela esperou por nada.']
    ],
    'adina0': [
      [A, 'Vai entrar? Então espera aí. Falta o enterro.'],
      [D, 'Eu não morri.'],
      [A, 'É o costume. Quem entra na torre, a gente chora logo na porta. Depois não dá tempo.'],
      [D, 'E quem volta?'],
      [A, 'Quem volta não acha ninguém para contar.'],
      [A, 'O meu Ofir entrou faz cinquenta anos. Foi buscar ouro para o casamento.'],
      [D, 'E a senhora ainda espera?'],
      [A, 'A sopa está no fogo.'],
      [A, 'Se você vir o Ofir, diga isso. Só isso. Ele vai entender.'],
      [_, 'Ela chora um pouco por Dag, bem depressa, e volta a olhar para a porta.']
    ],
    'adina6': [
      [_, 'Agora são duas cadeiras na porta da torre.'],
      [A, 'Ele chegou. Com cara de menino e sem ouro nenhum.'],
      [D, 'O que ele disse?'],
      [A, 'Que eu estava bonita. | Eu tenho mais de setenta anos, e ele falou sério.'],
      [A, 'Tomou a sopa toda. Depois chorou. Depois pediu mais.'],
      [D, 'A senhora ficou com raiva?'],
      [A, 'Fiquei. Ainda estou. | Ele está lavando a panela.']
    ],
    // ---------- a torre
    'fogo1': [
      [_, 'Dag abre a lanterna para limpar. Por dentro da tampa, alguém riscou três letras.'],
      [D, 'D, A, G. "Aquele que traz a luz." | Foi Iscá que leu para mim.'],
      [D, 'Quem me desceu sabia escrever. E sabia o meu nome.'],
      [D + ':triste', 'Quem sabe o nome de uma pessoa não joga ela fora. | Joga?'],
      [_, 'O fogo estala. Na parede, ainda tem panela pendurada. Alguém morou aqui.'],
      [D, 'Eu devia ter acordado Iscá.'],
      [D, 'Volto antes de ela notar.']
    ],
    'abrao1': [
      [B, 'Eu já estava de saída.'],
      [D, 'Há quanto tempo?'],
      [B, 'Sessenta anos. É uma tenda complicada.'],
      [D, 'Ela está enrolada nas suas costas.'],
      [B, 'Está vendo? Complicada.'],
      [D, 'Você mora aqui? Isto é uma ruína.'],
      [B, 'Era uma cidade igual à sua. Um dia a torre subiu, e a gente estava dentro.'],
      [B, 'Cada pergunta feita à parede custa uma palavra. Quem gastou todas está por aí. De barro.'],
      [D + ':susto', 'Os monstros são gente?'],
      [B + ':triste', 'São os meus vizinhos.'],
      [B, 'Eu nunca perguntei nada. Tinha medo de alguém responder.'],
      [B, 'Aos quinze anos ouvi uma voz: "Sai da tua terra." Arrumei a tenda e vim até aqui.'],
      [D, 'A mim ela chamou pelo nome.'],
      [_, 'O velho para de sorrir.'],
      [B, '...Vou com você até a escada. | Só até a escada.']
    ],
    'abrao2': [
      [D + ':riso', 'Você disse que era só até a escada.', '@abrao1'],
      [B, 'A escada acabou. Ninguém me avisou que ela acabava.', '@abrao1'],
      [D, 'De onde você saiu?', '!@abrao1'],
      [B, 'Do andar de baixo. Fiquei sessenta anos na porta. Aí passou uma luz, e a minha perna veio atrás. Eu não mandei.', '!@abrao1'],
      [B, 'Olhe ali. A grade só abre com peso em cima da pedra. Saiu o peso, ela fecha.'],
      [D, 'E você é pesado?'],
      [B, 'Eu, não. A tenda.'],
      [B, 'Mostre onde, e eu fico. Chame, e eu vou. | Ficar parado eu treinei muito.'],
      [D, 'Eu sou Dag.'],
      [B, 'Abrão. | ...Amarre esse cachecol, Dag. É escada para todo lado.']
    ],
    'fogo2': [
      [B, 'Duas estacas, depois a lona. Não. Isso é a lona.'],
      [D, 'Para que montar? A gente já vai desmontar.'],
      [B, 'Para saber que dá.'],
      [_, 'No escuro, os fornos brilham. Em volta de cada um, uma prateleira de deuses.'],
      [D, 'Quem faz tanto deus?'],
      [B, 'O meu pai, Terá. Eu tomava conta da loja quando era do seu tamanho.'],
      [B + ':triste', 'Um dia entrou uma mulher com um prato de farinha, para um deus de barro comer. Esperei ela sair, peguei o martelo e quebrei todos.'],
      [D + ':susto', 'TODOS?'],
      [B, 'Menos o maior. Pus o martelo na mão dele e disse ao meu pai que tinha sido ele.'],
      [D + ':riso', 'E ele acreditou?'],
      [B, 'Disse que barro não se mexe. | Aí ouviu o que tinha dito, e ficou quieto.'],
      [B + ':triste', 'Nunca contei que fui eu.'],
      ['?', 'recado', [
        ['Conta agora.', [[B, 'Eu vou atrás de você. | Bem atrás.']]],
        ['Eu conto para ele.', [[B, 'Você faria isso? | Eu fico na porta. Do lado de fora.']]]]]
    ],
    'tera': [
      [T, 'Bem-vindo! Tenho um que cura, um que perdoa e um que escuta. O que escuta é mais caro.'],
      [_, 'O rosto dele muda enquanto fala. Por um instante, é o de Iscá.'],
      [D, 'Eles funcionam?'],
      [T, 'As pessoas dormem melhor. | Eu, não.'],
      [D, 'Se não funcionam, por que você faz?'],
      [T, 'Porque me perguntam qual deles funciona. Eu também pergunto. Aí faço mais um.'],
      [D, 'O Abrão mandou dizer que foi ele que quebrou os seus deuses.', '@fogo2'],
      [D, 'Tem um velho escondido atrás de mim. Acho que é seu.', '!@fogo2'],
      [T, '... | Eu sei. Eu deixei o martelo perto.'],
      [B + ':triste', 'Você sabia?'],
      [T, 'Eu queria quebrar fazia anos. Faltava coragem. Você teve, e eu fiquei com inveja.'],
      [_, 'O barro para de mudar. Pela primeira vez, o rosto é o dele. É parecido com o de Abrão.'],
      [T, 'O meu pai mora no andar de cima. Diga que ele olhou para tudo nesta vida, menos para mim.'],
      [B + ':triste', '...A gente podia ficar um pouco.'],
      [T, 'Ficar você já ficou. | Vai.']
    ],
    'fogo3': [
      [B, 'Nunca mais faça aquilo.'],
      [D + ':riso', 'O impulso? Abrão, eu VOEI!'],
      [B, 'Eu vi. Foi horrível.'],
      [B, 'Você não tem medo de cair?'],
      ['?', 'medo', [
        ['Tenho. Por isso eu não olho.', [[B, 'Então deixa que eu olho por você.']]],
        ['Eu já desci uma vez. Deu certo.', [[B, 'Da outra vez tinha corda.']]]]],
      [_, 'O teto é cheio de furos. A luz passa por eles, e parece um céu.'],
      [B, 'Foi o meu avô que furou. A torre engoliu a cidade, e ele ficou sem estrela para ler.'],
      [D, 'Todo mundo aqui é seu parente?'],
      [B, 'Cada andar é o pai do que está embaixo. Faz séculos que eles gritam uns para os outros.'],
      [D, 'E respondem?'],
      [B + ':triste', 'O tempo é diferente em cada andar. Quando a voz chega, já é outra pessoa.'],
      [D, 'Eu levo os recados. Já estou subindo mesmo.'],
      [B + ':riso', 'Por dez andares?'],
      [D, 'Todo mundo diz que eu falo demais. Vai servir para alguma coisa.']
    ],
    'naor': [
      [N, 'Três gotas, um pássaro, uma criança com luz. Isso quer dizer alguma coisa.'],
      [D, 'Quer dizer que eu estou com sede.'],
      [N, '... | Eu não tinha pensado nisso.'],
      [_, 'Ele tem olhos pelo corpo inteiro. Nenhum fica parado.'],
      [N, 'Se alguém fez o mundo, deixou recado. Ninguém faz uma coisa desse tamanho e não assina.'],
      [D, 'O Terá disse que você olhou para tudo, menos para ele.', '@tera'],
      [D, 'Tem alguém que você esqueceu de olhar?', '!@tera'],
      [N, '...Terá. | Ele nasceu doente. Toda noite eu subia no telhado, para ver se a estrela dele ainda estava lá.'],
      [N, 'Enquanto eu olhava para ela, ele crescia atrás de mim.'],
      [B + ':triste', 'Eu conto para ele. Na descida.'],
      [N, 'O meu pai me ensinou a calcular o dia em que eu ia morrer. Fiquei acordado, esperando. | Não morri. E não dormi mais.'],
      [N, 'Diga a ele que a conta estava errada. É na terceira linha. Eu conferi.']
    ],
    'fogo4': [
      [D, 'Por que as cordas se mexem?'],
      [B, 'É o meu bisavô. Ele amarra o que tem medo de perder.'],
      [D, 'Amarrou o meu pé três vezes.'],
      [B, 'Então gostou de você.'],
      [_, 'Abrão pega a ponta de uma corda. Passa o dedo no nó. Depois olha para o cachecol de Dag.'],
      [D, 'O que foi?'],
      [B, 'Nada. | Nó bonito.'],
      [D, 'Você vê uma coisa e diz outra. A Iscá também faz isso. "Come, esfria."'],
      [B, 'Quem é Iscá?'],
      [D, 'É a minha... | Ela vendeu a palavra. Então eu também não digo. Espero a dela voltar.'],
      [B + ':triste', 'Ela deve estar preocupada.'],
      [D + ':riso', 'Nem amanheceu ainda!'],
      [_, 'Abrão abre a boca. Depois fecha, e põe mais lenha no fogo.']
    ],
    'serugue': [
      [G, 'Cuidado. Cuidado. Cuidado. Segurei.'],
      [D, 'Eu nem ia cair!'],
      [G, 'Não ia porque eu segurei.'],
      [D, 'Dá para soltar o meu braço?'],
      [G, 'Aqui ninguém cai.'],
      [D, 'Aqui ninguém sai.'],
      [G, 'É a mesma coisa, dita por quem nunca caiu.'],
      [D, 'O Naor mandou dizer que a sua conta estava errada. Na terceira linha.', '@naor'],
      [G, 'Eu sei. Errei de propósito. Assim ele tinha que voltar para perguntar.', '@naor'],
      [G, 'O meu filho também foi embora. Ensinei uma conta errada para ele, de propósito. Assim ele tinha que voltar para perguntar.', '!@naor'],
      [D, 'E ele voltou?'],
      [G, 'Ele conferiu. Sozinho. | Ficou muito bom nisso.'],
      [_, 'Uma corda solta o braço de Dag. Depois, outra.'],
      [G, 'Pergunte ao meu pai por que ele soltou a minha mão. Eu era pequeno. A dele era enorme.'],
      [G, 'Vá. Não vou olhar. | Se eu olhar, seguro.']
    ],
    'fogo_fe': [
      [D, 'Você acredita que tem alguém lá em cima?'],
      [B, 'Dia sim, dia não.'],
      [D, 'E no dia não?'],
      [B + ':triste', 'No dia não, eu tenho medo de que todo mundo tenha falado sozinho.'],
      [D, 'E se falou? Foi à toa?'],
      [B, 'A minha mãe conversava comigo quando eu ainda não entendia palavra nenhuma. Contava o dia inteiro dela. | Foi à toa?'],
      [D, 'Não. Você estava lá. Só não entendia.'],
      [B, 'Pois é. Vai ver tem alguém que não entende a gente. Vai ver tem alguém respondendo, e quem não entende somos nós.'],
      [D, 'Ou não tem ninguém.'],
      [B, 'Ou não tem ninguém. | O que você acha?'],
      ['?', 'fe', [
        ['Eu acho que tem.', [[B, 'Então, quando chegar lá, não grite. Pode estar dormindo.']]],
        ['Eu acho que não tem.', [[B, 'Então cuide bem de quem tem. | Dá o mesmo trabalho.']]]]],
      [D, 'E hoje, é dia sim ou dia não?'],
      [B + ':riso', 'Hoje eu saí da porta. | Deve ser sim.']
    ],
    'fogo5': [
      [D, 'Por que ninguém fala neste andar?'],
      [B, 'O Reú pediu silêncio, para trabalharem melhor. Faz tanto tempo que esqueceram de parar.'],
      [D, 'Eles andam atrás de mim.'],
      [B, 'É a lanterna. Devem lembrar que era bom enxergar.'],
      [B, 'Aqui contavam tijolo. Quando caía um, choravam. Levava um ano para subir outro.'],
      [D, 'E quando caía uma pessoa?'],
      [B + ':triste', 'Ninguém parava. | Pessoa nasce, eles diziam.'],
      [D, 'Se eu parasse, você ia me esperar?'],
      [B, 'Eu sou muito bom em esperar.'],
      [D, 'E se você parasse?'],
      [B, 'Aí você me empurra.'],
      [D, 'Com força?'],
      [B + ':riso', 'É uma tenda pesada, Dag. Com bastante força.']
    ],
    'ofir5': [
      [O, 'Gente! Gente que fala! Me ajuda com este saco? É ouro.'],
      [D, 'Você é o Ofir! A Adina mandou dizer que a sopa está no fogo.', '@adina0'],
      [O, 'A Adina! Deve estar furiosa. Faz um mês que eu saí de casa.', '@adina0'],
      [D, 'Quem é você?', '!@adina0'],
      [O, 'Ofir! Vim buscar ouro para casar com a Adina. Um mês aqui dentro, já dá uma bela festa.', '!@adina0'],
      [D, '...A Adina que fica na porta da torre tem setenta anos.'],
      [O + ':susto', '... | Ela tem vinte.'],
      [_, 'O saco cai. O ouro se espalha pelo chão, e Ofir já está correndo escada abaixo.'],
      [D + ':susto', 'Um mês aqui são cinquenta anos lá.'],
      [D, 'Abrão. | Você sabia.'],
      [B + ':triste', 'Sabia.'],
      [D + ':triste', 'Eu disse que voltava antes de amanhecer.'],
      [B + ':triste', 'Se eu contasse, você não ia. | E eu não ia sozinho.'],
      [D, 'Quantos anos ela já tem?'],
      [B + ':triste', 'Dag...'],
      [D + ':triste', 'Não vem atrás de mim.']
    ],
    'abrao5': [[B + ':triste', 'Eu espero aqui. | É o que eu sei fazer.']],
    'reu': [
      [R, 'Sete mil e doze. Sete mil e treze.'],
      [D, 'O que você está contando?'],
      [R, 'Os tijolos. Comecei quando parei de contar as pessoas.'],
      [D, 'O Serugue quer saber por que você soltou a mão dele.', '@serugue'],
      [D, 'Você já soltou a mão de alguém?', '!@serugue'],
      [R, '... | Na outra eu tinha um tijolo.'],
      [R, 'Escorregaram os dois. Eu fiz a conta. Fiz muito rápido. | Rápido demais para um pai.'],
      [D, 'Ele sobreviveu. Virou um monte de corda, mas sobreviveu.'],
      [R, 'Desde então eu carrego todos. Assim fico com as duas mãos ocupadas.'],
      ['?', 'tijolo', [
        ['Valeu a pena?', [[R, 'É o que eu pergunto todo dia. | Nunca ninguém tinha perguntado para mim.']]],
        ['Larga um.', [[_, 'Ele larga. O tijolo quase não faz barulho.'], [R, '...Sete mil e doze.']]]]],
      [R, 'Antes de as palavras acabarem, o meu pai me disse uma última coisa. Eu não entendi. Fingi que sim.'],
      [R, 'Se ele ainda lembrar o que era, mande me dizer.'],
      [D + ':triste', 'Eu acabei de deixar uma pessoa para trás.'],
      [R, 'Eu vi. | Você também fez a conta muito rápido.']
    ],
    'fogo6': [
      [D, 'Abrão, segura a...'],
      [D + ':triste', '...'],
      [D, 'Se eu descer agora, desço sem a palavra. Ela perdeu os anos e fica sem a palavra também.'],
      [D + ':triste', 'E se eu não descer, ela perde mais anos.'],
      [D + ':triste', 'Eu fui embora enquanto ela dormia. Fiz igual a quem me largou.'],
      [_, 'Dag encosta a mão na parede. É fácil. Todo mundo pergunta.'],
      [_, 'Tira a mão. | O lugar fica morno, como se alguém estivesse ouvindo.'],
      [D, 'Eu não vou perguntar nada. | Só queria dizer que estou com frio.']
    ],
    'pelegue': [
      [P, 'Ele me abandonou.'],
      [P + ':outro', 'O que foi que ele disse?'],
      [D, 'Vocês são um só?'],
      [P, 'Éramos. No dia em que as línguas se partiram, eu estava no meio de uma frase.'],
      [P + ':outro', 'O que foi que ele disse?'],
      ['?', 'traduz', [
        ['Que sente a sua falta.', [[P + ':outro', '... | Eu também.']]],
        ['Que você foi embora.', [[P + ':outro', 'Eu nunca saí daqui. | Foi ele que parou de me ouvir.']]]]],
      [D, 'Dizem que foi Deus que confundiu as línguas.'],
      [P, 'Eu estava lá. Não veio ninguém. | Cada um tinha gastado tanta palavra com a parede que não sobrou nenhuma igual.'],
      [D, 'O Reú não entendeu a última coisa que você disse. Fingiu que sim.', '@reu'],
      [D, 'E qual era a frase?', '!@reu'],
      [P, 'Era só uma palavra. "Para."'],
      [P + ':outro', 'Para.'],
      [_, 'Pela primeira vez, os dois lados dizem a mesma coisa.'],
      [P, 'O meu pai entendia todas as línguas. Pergunte por que ele ficou calado.'],
      [D, 'O seu pai está para cima? | Então o andar de cima é mais velho?'],
      [P, 'A torre cresce por baixo, criança. Você não está subindo. | Está voltando.']
    ],
    'abrao7': [
      [D + ':susto', 'Abrão?!'],
      [_, 'Ele está sem fôlego, com a tenda toda torta nas costas.'],
      [B, 'Vamos voltar para... aquele lugar. Com teto. | Onde se janta.'],
      [D, 'Casa?'],
      [B, 'Deve ser. | Eu não sabia em que andar você estava. Aí perguntei à parede. Custou isso.'],
      [D + ':triste', 'Você nunca tinha perguntado nada.'],
      [B, 'Guardei por sessenta anos, e gastei com "cadê o menino".'],
      [B, 'A parede repetiu a sua voz. Dizia que estava com frio.', '@fogo6'],
      [B + ':triste', 'Eu devia ter contado do tempo.'],
      ['?', 'raiva', [
        ['Estou com raiva de você.', [[B, 'Pode ficar. Eu aguento. Só não sobe sem mim.']]],
        ['Você demorou.', [[B + ':triste', 'Um andar.'], [D, 'Foi comprido.']]]]],
      [D, 'Quantos anos ela tem agora?'],
      [B + ':triste', 'Uns trinta. | Se quiser descer, eu desço junto.'],
      [D, 'Ela vendeu uma palavra por mim. Não vou chegar lá de mão vazia.'],
      [B, 'Então a gente corre.']
    ],
    'heber': [
      [_, 'Ele tem cem bocas, e todas estão fechadas. Escreve com o dedo na poeira.'],
      [H, '"Leia da direita para a esquerda. O cartaz dos selos, na sala lá dentro, também."'],
      [D, 'Você não fala?'],
      [H, '"Falo todas as línguas deste mercado. Por isso mesmo."'],
      [D, 'O Pelegue quer saber por que você ficou calado.', '@pelegue'],
      [D, 'Se você entendia todo mundo, por que não ajudou?', '!@pelegue'],
      [H, '"Iam me perguntar de que lado eu estava."'],
      [H, '"Guardei todas as palavras. Não gastei nenhuma. Veja como estão limpas."'],
      [D, 'Palavra limpa não serve para nada.'],
      [_, 'Uma das cem bocas quase ri.'],
      [H, '"Esse pano no seu pescoço passou pela minha janela anteontem. Na ponta de uma corda."'],
      [D + ':susto', 'ANTEONTEM?'],
      [H, '"O meu pai nunca fez uma corda para mim. Pergunte a ele por quê."'],
      [_, 'Ele aponta para o cachecol. Depois, para o próprio peito. E abre uma boca só:'],
      [H, 'Irmão.'],
      [D + ':triste', '... | Era essa. A palavra que ela vendeu.']
    ],
    'fogo7': [
      [D, 'Eu tenho um irmão com cem bocas.', '@heber'],
      [B, 'E você fala mais do que ele.', '@heber'],
      [D + ':triste', 'E se quem me desceu não me queria?'],
      [B, 'Esse nó no seu cachecol. O mais velho, o de dentro. São sete voltas.'],
      [B, 'Ninguém dá sete voltas no que quer jogar fora.'],
      [D, '...'],
      [D, 'Faz tempo que você viu isso?'],
      [B + ':triste', 'Desde o andar das cordas. Tive medo de você sair correndo.'],
      [B, 'Agora eu corro junto.'],
      [B, 'Como se chama mesmo aquele lugar com teto?'],
      [D, 'Casa.'],
      [B, 'Casa. | ...Já foi. Fala de novo.'],
      [D + ':riso', 'Casa!'],
      [B + ':riso', 'Bonita. Eu devia ter usado mais.']
    ],
    'fogo8': [
      [D, 'Tem alguém aí?'],
      [_, '"...aí?", repete a parede, bem baixinho.'],
      [D, 'Ela está me imitando.'],
      [B, 'Foi assim que ela aprendeu. São quatro mil anos de gente perguntando, e ela ouvindo.'],
      [D, 'Então ela nem sabe o que procura?'],
      [B, 'Sabe o que ouviu: que Deus fica em cima. Aí ela cresce.'],
      [D, 'Quem ensina alguém a perguntar devia ensinar a parar também.'],
      ['?', 'torre', [
        ['Tenho pena dela.', [[B, 'Eu também. É grande demais para alguém pegar no colo.']]],
        ['Ela ficou com a palavra da Iscá.', [[B, 'Ficou. | E não sabe nem o que é uma irmã.']]]]],
      [D, 'Abrão. Será que ela ainda deixa a luz acesa?'],
      [B, 'Ela é teimosa como você?'],
      [D, 'Pior.'],
      [B + ':riso', 'Então está acesa.']
    ],
    'sala8': [
      [_, 'Um homem de joelhos, na beira do jardim. Os braços são compridos demais. Nas mãos, uma corda frouxa.'],
      [Z, 'Fala baixo. Eu estou descendo uma criança.'],
      [D, '...Faz tempo?'],
      [Z, 'Agora há pouco. Ficou leve de repente. Ou chegou, ou a corda partiu. | Se eu puxar, fico sabendo. Então não puxo.'],
      ['?', 'corda', [
        ['Ele chegou.', [[D, 'Uma menina achou. Ela deixou a luz acesa.'], [Z, 'Ele fala alto? Pedi para ele falar alto, para eu ouvir daqui.'], [D + ':triste', 'Fala. Todo mundo reclama.']]],
        ['Sou eu.', [[Z, 'Não brinca. O meu cabe numa mão só.'], [D + ':triste', 'Cabia.']]]]],
      [_, 'Ele se vira. Vê o cachecol. Conhece o nó.'],
      [Z + ':triste', 'Eu só pisquei. | E perdi você crescendo.'],
      [D + ':triste', 'Por que você me soltou?'],
      [Z + ':triste', 'Eu não soltei. Segurei até a corda acabar.'],
      [Z, 'A sua mãe perguntava à parede o que ia ser de você. Toda noite. Cada vez, uma palavra a menos.'],
      [Z, 'O mural é isso. A torre desenhou a pergunta dela em todos os andares.'],
      [D, 'Então não é profecia?'],
      [Z, 'É uma mãe com medo. | Quando acabaram as palavras, eu fiz a corda. A torre não ia ficar com você também.'],
      [D, 'O Héber disse que para ele você não fez corda.', '@heber'],
      [Z, 'Ele eu tive tempo de ensinar a andar.', '@heber'],
      [Z + ':triste', 'Ela está na saída do jardim. O meu pai tirou a dor dela, e tirou junto até o nome do filho.'],
      [Z, 'Vai. Eu fico com a minha ponta. | Se precisar descer de novo, eu estou aqui.']
    ],
    'mae8': [
      [_, 'É uma mulher de barro. Não diz nada. Mexe os dedos no ar, como quem dá um nó.'],
      [D + ':triste', '...Oi.'],
      [D, 'Eu sou o Dag. "Aquele que traz a luz." | Foi você que escolheu?'],
      [_, 'Ela não conhece a palavra. Não conhece mais nenhuma.'],
      [_, 'Mas os dedos acham o cachecol. Desfazem o nó torto de Dag e fazem outro, devagar. São sete voltas.'],
      [B + ':triste', 'Os dedos ela não gastou.'],
      [_, 'No fim, ela dá dois puxões, para ver se está firme.'],
      [D + ':triste', '... | Está firme, mãe.']
    ],
    'fogo9': [
      [_, 'No escuro, uma fila de monstros de joelhos. Ninguém ataca.'],
      [D, 'Por que eles estão fazendo isso?'],
      [B, 'Acho que a torre estava procurando uma luz. | E você chegou com uma.'],
      [D + ':susto', 'Ela acha que eu sou DEUS?'],
      [_, '"DEUS", repete a parede. "DEUS. DEUS."'],
      [B, 'Fala baixo.'],
      [D, 'Eu tenho treze anos! Eu perco sandália!'],
      [B + ':riso', 'Explique isso para ela.'],
      [D, 'Se eu disser que não sou, eles vão ficar tristes.'],
      [B, 'Vão.'],
      [D, 'E se eu disser que sou?'],
      [B, 'Vão ficar felizes. | E você nunca mais vai poder ser outra coisa.'],
      [_, 'Dag cobre a lanterna com a mão. No escuro, ninguém se levanta.']
    ],
    'arfaxade': [
      [F, 'Entre, entre. Onde é que dói?'],
      [D, 'Não dói.'],
      [F, 'Ah. | Então é aí mesmo.'],
      [_, 'Há potes até o teto. Em cada um brilha uma palavra.'],
      [F, 'Eles perguntavam, e ninguém respondia. Isso dói. Então eu tirava a palavra que doía. Quem não tem a palavra não sente a falta.'],
      [D, 'Foi você que fez os monstros.'],
      [F, 'Eu fiz eles pararem de chorar.'],
      [D + ':triste', 'Você tirou da minha mãe até o meu nome.'],
      [F, 'Ela pediu. | Eu sempre faço o que me pedem.'],
      [_, 'Num pote pequeno, ainda quente: "irmão". É a palavra de Iscá.'],
      [F, 'Pode levar. Mas tem uma doendo muito em você: "saudade". Posso tirar.'],
      ['?', 'saudade', [
        ['Tira.', [[_, 'Ele estende a mão. Dag segura o pote com mais força.'], [D + ':triste', '...Não. Se você tirar, eu esqueço por que estou com pressa.']]],
        ['Essa é minha.', [[F, 'Vai continuar doendo.'], [D, 'Eu sei. É por ela que eu acho o caminho.']]]]],
      [F, 'Ninguém nunca quis ficar com a dor.'],
      [F, 'Quando vir o meu pai... | pergunte se eu posso parar.']
    ],
    'abrao9': [
      [_, 'Dag põe o pote perto do fogo. A palavra "irmão" esquenta as mãos dos dois.', '@arfaxade'],
      [D, 'Quantos anos ela tem agora?'],
      [B + ':triste', 'Mais de cinquenta.'],
      [D + ':triste', '...'],
      [D, 'No último andar é pior, né?'],
      [B, 'Dizem que lá passou um dia só. Desde o primeiro tijolo.'],
      [D + ':triste', 'Então eu não chego a tempo. | Nem correndo.'],
      [B + ':triste', 'Não.'],
      [B, 'E a torre já está empurrando a rua de Sinar. A próxima cidade que ela engole é a sua.'],
      ['?', 'subir', [
        ['Eu quero descer.', [[B, 'Eu desço com você agora mesmo.'], [D + ':triste', '... | Eu disse que quero. Não disse que vou.']]],
        ['Eu vou até o fim.', [[B, 'Com medo?'], [D, 'Muito.'], [B + ':riso', 'Que bom. Eu ia me sentir sozinho.']]]]],
      [B, 'Dorme um pouco. Eu fico de olho na luz.']
    ],
    'abrao10': [
      [B, 'Daqui eu não passo.'],
      [D, 'É por causa da tenda?'],
      [B, 'É por causa da Iscá. Alguém tem que contar a ela. Se eu correr, ainda chego. | Você, não.'],
      [D + ':triste', '...'],
      [D, 'Você vai sair da torre.'],
      [B + ':riso', 'Vou. Com sessenta anos de atraso.'],
      [D, 'Diz que eu achei a palavra.'],
      [B, 'Qual é?'],
      [D, 'Essa eu mesmo digo.'],
      [D + ':triste', 'E diz que eu devia ter acordado ela.'],
      [B, 'Não precisa olhar para baixo. Eu olho por você.', '@fogo3&medo=0'],
      [B, 'Quando for descer, procure uma corda. Da outra vez deu certo.', '@fogo3&medo=1'],
      [B + ':triste', 'Uma voz me mandou sair, e eu fiquei uma vida inteira pensando de quem era. Aí passou você, e não mandou nada. Só foi.'],
      [D, 'Vai para casa, Abrão.'],
      [B + ':riso', 'Para onde? | ...É brincadeira. Essa eu decorei.']
    ],
    // ---------- o fim
    'luta': [
      [_, 'Um velho ferve água ao lado de um tijolo gasto. Há duas xícaras.'],
      [S, 'Chegou na hora. Pus água para dois.'],
      [S, '... | Desculpe. Achei que seria outra pessoa.'],
      [D, 'Quem?'],
      [S, 'Você sabe quem. Perguntei hoje de manhã se tinha alguém aí. Ainda não respondeu. Deve estar ocupado.'],
      [D, 'Faz quatro mil anos.'],
      [S + ':medo', '...'],
      [_, 'Dag conta tudo, andar por andar. Sem escuta com a xícara na mão, até a água esfriar.'],
      [D, 'O Arfaxade perguntou se pode parar.', '@arfaxade'],
      [S + ':triste', 'Já? Ele saiu daqui agora há pouco. | Era um menino.', '@arfaxade'],
      [S + ':triste', 'Todos eles ficaram assim?'],
      [D, 'Todos.'],
      [S + ':triste', 'Então precisa ter alguém. | Você entende? Agora precisa.'],
      ['?', 'rei', [
        ['E se não tiver?', [[S + ':medo', 'Não diga isso alto. | Ela está ouvindo.']]],
        ['Eu sinto muito.', [[S + ':triste', 'Você é uma criança educada. | Assim é mais difícil.']]]]],
      [S, 'A torre pensa que é você. Diga que é. Ela para, eles descansam, e você fica aqui comigo. Tem chá.'],
      [D + ':triste', 'Tem uma pessoa me esperando.'],
      [S + ':triste', 'Tem milhares me esperando. | Feche os olhos, por favor. Eu também vou fechar os meus.']
    ],
    'rende': [
      [_, 'Sem se senta no primeiro tijolo. As mãos dele tremem.'],
      [S + ':triste', 'Se você disser que não sabe, foi tudo por nada.'],
      [D, 'Não foi por nada. Eles se deram as mãos para chegar aqui. | Só olharam para o lado errado.'],
      ['?', 'perdao', [
        ['A culpa não é só sua.', [[S + ':triste', 'Eu pus o primeiro. | Alguém sempre põe o primeiro.']]],
        ['Você podia ter descido.', [[S + ':triste', 'Podia. | Tive medo de ele chegar bem na hora em que eu saísse.']]]]],
      [D, 'Conheço uma pessoa assim. Ela deixa uma luz acesa.'],
      [S, 'E quem ela espera? Vem?'],
      [D + ':triste', '...Vem. | Atrasado.'],
      [S, 'Então suba e fale com a torre. A mim ela não ouve mais. Já sabe tudo o que eu digo.'],
      [S, 'Cuidado com o degrau. Fui eu que fiz. | Eu ainda não era muito bom.']
    ],
    'cume': [
      [D, 'Oi?'],
      [_, 'As paredes respondem com a voz de todo mundo ao mesmo tempo.'],
      [X, 'É VOCÊ?'],
      ['?', 'resposta', [
        ['Não.', [[X, 'ENTÃO QUEM?'], [D + ':triste', 'Eu não sei. Eu também procurei.']]],
        ['Não sei.', [[X, '... | NUNCA NINGUÉM TINHA ME DITO ISSO.']]]]],
      [X, 'TEM ALGUÉM AÍ?'],
      [D, 'Tem. | Eu. E tem gente lá embaixo.'],
      [X, 'O QUE É EMBAIXO?'],
      [_, 'A torre se inclina para olhar. Vê telhados, um poço, uma janela acesa. Fica olhando por muito tempo.'],
      [X, 'SÃO TÃO PEQUENOS.'],
      [D, 'São. | E você está em cima deles.'],
      [D, 'Foi você que me chamou, naquela noite?'],
      [X, 'NÃO. EU NÃO SABIA O SEU NOME.'],
      [_, 'Embaixo, Sem diz a palavra mais antiga que tem: o próprio nome. É um presente. Ela nunca teve um.'],
      [_, 'O sol se põe pela primeira vez em quatro mil anos. Sem assiste até o fim.'],
      [X, 'EU POSSO PARAR?'],
      [D + ':triste', 'Pode.'],
      [_, 'A pergunta se apaga. | Era ela que segurava os tijolos.']
    ]
  };
  // Abrem sem apertar nada
  const AUTO = ['acordar', 'voz', 'ofir5', 'sala8', 'luta', 'rende', 'cume'];
  // Quem puxa conversa quando Dag chega perto (o resto espera o botão): [quem está na sala] = conversa
  const PERTO = { ofir: 'ofir5', sala: 'sala8' };
  // Fogueiras onde Dag e Abrão se sentam para conversar (na sala, a letra N marca a fogueira). Quem não quiser parar, passa direto.
  const FIRES = { '1-6': 'fogo1', '2-6': 'fogo2', '3-6': 'fogo3', '4-8': 'fogo4', '5-1': 'fogo_fe', '5-6': 'fogo5', '6-8': 'fogo6', '7-6': 'fogo7', '8-6': 'fogo8', '9-6': 'fogo9' };

  // quem conversa: [a partir de que andar já alcançado, conversa]; vale a última que servir
  const TALK = {
    isca: [[0, 'isca0'], [4, 'isca4'], [8, 'isca8']], adina: [[0, 'adina0'], [6, 'adina6']], ofir: [[0, 'ofir5']], sala: [[0, 'sala8']], mae: [[0, 'mae8']]
  };
  for (const f of [...Object.values(FIRES), 'abrao1', 'abrao2', 'abrao5', 'abrao7', 'abrao9', 'abrao10', 'tera', 'naor', 'serugue', 'reu', 'pelegue', 'heber', 'arfaxade']) TALK[f] = [[0, f]];
  const FACE = { 'DAG': 'dag', 'ISCÁ': 'isca', 'ADINA': 'adina', 'ABRÃO': 'abrao', 'TERÁ': 'tera', 'NAOR': 'naor', 'SERUGUE': 'serugue', 'OFIR': 'ofir', 'REÚ': 'reu', 'PELEGUE': 'pelegue', 'HÉBER': 'heber', 'SALÁ': 'sala', 'ARFAXADE': 'arfaxade', 'SEM': 'sem', 'TORRE': 'torre' };
  // retratos com outra expressão: art/spr/face_<quem>_<humor>.png, feitos por tools/art_rostos.py e tools/art_guardioes.py
  const MOODS = { 'DAG': ['triste', 'riso', 'susto'], 'ISCÁ': ['triste'], 'ABRÃO': ['triste', 'riso'], 'OFIR': ['susto'], 'PELEGUE': ['outro'], 'SALÁ': ['triste'], 'SEM': ['triste', 'medo'] };
  // altura da voz de cada um
  const VOICE = { 'DAG': 1.25, 'ISCÁ': 1.15, 'ADINA': 1.05, 'ABRÃO': 0.8, 'TERÁ': 0.72, 'NAOR': 1.4, 'SERUGUE': 0.9, 'OFIR': 1.0, 'REÚ': 0.5, 'PELEGUE': 0.85, 'HÉBER': 0.95, 'SALÁ': 0.75, 'ARFAXADE': 1.1, 'SEM': 0.7, 'TORRE': 0.4 };

  // diário: [conversa, texto]; vale o último passo já visto
  const PEOPLE = [
    { face: 'dag', name: 'Dag', steps: [['acordar', 'Vim numa corda. Não sei quem segurava.'], ['voz', 'Volto antes de amanhecer.'], ['ofir5', 'Um mês aqui são cinquenta anos em Sinar.'], ['sala8', 'Não me largaram. Seguraram até a corda acabar.'], ['cume', 'Não sou quem ela procurava.']] },
    { face: 'isca', name: 'Iscá', steps: [['acordar', 'Vendeu uma palavra. Não consegue dizer o que eu sou dela.'], ['abrao7', 'Já deve ter uns trinta anos.'], ['arfaxade', 'Achei a palavra dela.'], ['abrao10', 'Abrão foi contar a ela.']] },
    { face: 'adina', name: 'Adina', steps: [['adina0', 'Espera o Ofir há cinquenta anos. A sopa está no fogo.'], ['adina6', 'O Ofir voltou. Está lavando a panela.']] },
    { face: 'abrao', name: 'Abrão', steps: [['abrao1', 'Há sessenta anos está de saída.'], ['abrao2', 'A escada acabou, e ele continuou.'], ['fogo2', 'Quebrou os deuses do pai.'], ['ofir5', 'Sabia do tempo e não contou.'], ['abrao7', 'Fez uma pergunta só. Custou "casa".'], ['abrao10', 'Saiu da torre.']] },
    { face: 'tera', name: 'Terá', steps: [['tera', 'Faz deuses. Deixou o martelo perto.']] },
    { face: 'naor', name: 'Naor', steps: [['naor', 'Lê sinal em tudo. Não viu o filho crescer.']] },
    { face: 'serugue', name: 'Serugue', steps: [['serugue', 'Amarra quem ama. Está aprendendo a soltar.']] },
    { face: 'reu', name: 'Reú', steps: [['reu', 'Tinha um filho numa mão e um tijolo na outra.']] },
    { face: 'pelegue', name: 'Pelegue', steps: [['pelegue', 'São dois. A última palavra foi "para".']] },
    { face: 'heber', name: 'Héber', steps: [['heber', 'Guardou todas as palavras. É meu irmão.']] },
    { face: 'sala', name: 'Salá', steps: [['sala8', 'É o meu pai. Ainda segura a corda.'], ['mae8', 'A minha mãe ainda sabe dar o nó.']] },
    { face: 'arfaxade', name: 'Arfaxade', steps: [['arfaxade', 'Tira a dor tirando a palavra. Quer parar.']] },
    { face: 'sem', name: 'Sem', steps: [['luta', 'Pôs o primeiro tijolo. Para ele, foi hoje de manhã.'], ['rende', 'Continua esperando. Fez chá.']] }
  ];

  const WORDS = [
    ['ÔR', 'luz'], ['BAYIT', 'casa'], ['OR', 'pele'], ['SHEM', 'nome'], ['MAYIM', 'água'], ['LECHEM', 'pão'], ['DOD', 'tio'],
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
    ['DAGAH', 'peixe'], ['CHUT', 'fio'], ['BUBAH', 'boneca'], ['KADUR', 'bola'], ['MISCHAQ', 'brincadeira'], ['MACHOL', 'dança'], ['MANGINAH', 'melodia'],
    ['BEER', 'poço'], ['ASHAN', 'fumaça'], ['ANAN', 'nuvem'], ['TAL', 'orvalho'], ['SHELEG', 'neve'], ['AVIV', 'primavera'], ['TSEL', 'sombra'],
    ['SOD', 'segredo'], ['PACHAD', 'medo'], ['KOACH', 'força'], ['SIPUR', 'história'], ['SHEELAH', 'pergunta'], ['ZIKARON', 'lembrança'], ['OT', 'letra'],
    ['SABA', 'avô'], ['SAVTA', 'avó'], ['SHAKHEN', 'vizinho'], ['OREACH', 'visita'], ['MAQOM', 'lugar'], ['SHENAH', 'sono'], ['SHEQET', 'silêncio'],
    ['MIGDAL', 'torre'], ['TSAAD', 'passo'], ['NESHIMAH', 'respiração'], ['CHIBUQ', 'abraço'], ['MATANAH', 'presente'], ['SIMCHAH', 'alegria'], ['CHERUT', 'liberdade'],
    ['YACHAD', 'junto'], ['MACHAR', 'amanhã'], ['MISHKAL', 'peso'], ['EDER', 'rebanho'], ['KANAF', 'asa'], ['NESHER', 'águia'], ['SHAON', 'relógio']
  ];
  // O epílogo, em cima da cena desenhada em cine.gd: [texto, condição], com as mesmas condições das falas. "Nome: fala" põe o nome em destaque.
  const ENDING = [
    ['Cem anos depois.'],
    ['Da torre, só restam ruínas. Na porta do que ela foi há duas cadeiras velhas, lado a lado.'],
    ['Em Sinar, uma janela está acesa. Uma menina enche a lâmpada de óleo.'],
    ['Menina: Você é o dag de quem?'],
    ['Dag: Como assim, o dag de quem?'],
    ['Menina: Dag é quem a gente espera com a luz acesa. Todo mundo sabe.'],
    ['Iscá nunca recuperou a palavra que vendeu. Pôs outra no lugar, e a cidade inteira aprendeu a usar.'],
    ['Menina: A primeira Iscá acendeu por sessenta e um anos. Eu também me chamo Iscá. Quem cuida da luz se chama assim.'],
    ['Dag: Veio um velho aqui? Com uma tenda?'],
    ['Menina: A minha avó contava. Ele ficou um ano conversando com ela. Depois saiu andando. Para o lado. Disse que para cima já tinha ido gente demais.'],
    ['Dag abre o pote na janela. Diz a palavra sozinho, para a luz.', '@arfaxade'],
    ['Dag encosta a mão na janela. Diz a palavra sozinho, para a luz.', '!@arfaxade'],
    ['Dag: Irmã.'],
    ['Menina: Então agora eu posso apagar?'],
    ['Nas ruínas, uma pedra se mexe. Cem anos depois, ainda tem gente saindo.'],
    ['Dag: Deixa acesa.']
  ];
  // legendas das cenas (scripts/cenas.gd): [começa, termina, texto], em segundos. As outras cenas não têm texto.
  const CENAS = {
    fall: [
      [0.8, 4.6, 'Há quatro mil anos, perguntaram se havia alguém no céu.'],
      [7.0, 10.6, 'Ninguém respondeu.'],
      [11.0, 13.8, 'Acharam que era a distância.'],
      [15.0, 18.4, 'Então puseram um tijolo, para chegar mais perto.'],
      [21.6, 25.4, 'Cada pergunta custava uma palavra.'],
      [26.0, 30.4, 'Quem gastou todas deixou de ser gente.'],
      [31.4, 34.6, 'A torre aprendeu a pergunta.'],
      [35.0, 38.2, 'E continuou subindo sozinha.'],
      [39.6, 43.2, 'Uma noite, desceu alguém.']
    ],
    abrao: [[0.7, 3.4, 'Sessenta anos sem dar um passo.'], [7.6, 9.6, 'Aí, um.']],
    chama: [[0.7, 2.7, 'Não queima.'], [5.1, 7.6, 'Parece que estava esperando.']]
  };
  const ENDING_ALL = 'Todas as palavras voltaram para quem as tinha gastado. No começo, a mais usada foi "desculpa". Depois, "entra".';
  const ENDING_SOME = 'Ainda há palavras entre os tijolos caídos. Dá para voltar e procurar.';
  const CREDITS = [
    ['BABEL: AQUELE QUE TRAZ A LUZ', ''], ['Criação e direção', 'calielmoras'], ['Roteiro, código, arte, música e testes', 'feitos com Claude, da Anthropic'],
    ['Instrumentos gravados', 'Versilian Community Sample Library e VSCO 2 CE (CC0)'], ['Fontes', 'Pixelify Sans e VT323 (SIL Open Font License 1.1)'], ['Motor', 'Godot Engine, licença MIT'],
    ['', '© 2014-presente Godot Engine contributors. © 2007-2014 Juan Linietsky, Ariel Manzur.'], ['', 'Textos completos das licenças na pasta do jogo, em LICENCAS.txt']
  ];

  const api = { HINTS, DIALOGS, AUTO, PERTO, FIRES, TALK, FACE, MOODS, VOICE, PEOPLE, WORDS, ENDING, ENDING_ALL, ENDING_SOME, CENAS, CREDITS };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Story = api;
})(typeof window !== 'undefined' ? window : globalThis);
