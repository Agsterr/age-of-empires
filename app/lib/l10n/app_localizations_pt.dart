// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class TextosPt extends Textos {
  TextosPt([String locale = 'pt']) : super(locale);

  @override
  String get nomeDoJogo => 'Reinos Max';

  @override
  String get logoReinos => 'REINOS';

  @override
  String get jogar => 'JOGAR';

  @override
  String get fases => 'Fases';

  @override
  String get tesouro => 'Tesouro';

  @override
  String get tesouroSub => 'Poderes, baú e moedas';

  @override
  String get comoJogar => 'Como jogar';

  @override
  String get ajustes => 'Ajustes';

  @override
  String get voltar => 'Voltar';

  @override
  String get fechar => 'Fechar';

  @override
  String get entendi => 'Entendi!';

  @override
  String get anuncio => 'Anúncio';

  @override
  String get anuncioFalhou => 'O anúncio não carregou. Tente de novo daqui a pouco.';

  @override
  String faseN(int n) {
    return 'Fase $n';
  }

  @override
  String get todasVencidas => 'Todas as fases vencidas!';

  @override
  String estrelasDe(int n, int total) {
    return '$n de $total estrelas';
  }

  @override
  String get idioma => 'Idioma';

  @override
  String get idiomaAutomatico => 'Do aparelho';

  @override
  String get vibracao => 'Vibração';

  @override
  String get sons => 'Sons';

  @override
  String get fatoColheita => 'Colheita farta! Chegou comida para o reino.';

  @override
  String get fatoLenhadores => 'Lenhadores amigos deixaram madeira na vila.';

  @override
  String get fatoMercador => 'Um mercador viajante pagou pela passagem em ouro.';

  @override
  String get fatoRefugiados => 'Refugiados chegaram e viraram aldeões seus!';

  @override
  String get musica => 'Música';

  @override
  String get reverTutorial => 'Rever o tutorial';

  @override
  String get tutorialVolta => 'O Leo vai explicar tudo de novo.';

  @override
  String get eraPedra => 'Idade da Pedra';

  @override
  String get eraBronze => 'Idade do Bronze';

  @override
  String get eraMedieval => 'Idade Média';

  @override
  String get eraImperial => 'Era Imperial';

  @override
  String get eraPedraTexto =>
      'Cabanas, lanças e muita coragem. Aqui você aprende o básico: aldeões, casas e guerreiros.';

  @override
  String get eraBronzeTexto => 'Bem-vindo ao deserto! Chegaram os cavaleiros, rápidos e fortes contra arqueiros.';

  @override
  String get eraMedievalTexto => 'Castelos, catapultas e dois reinos inimigos ao mesmo tempo. Cuide bem da sua vila!';

  @override
  String get eraImperialTexto =>
      'A neve chegou e os inimigos estão mais espertos do que nunca. Mostre que você é o maior imperador!';

  @override
  String get pausa => 'Pausa';

  @override
  String get continuar => 'Continuar';

  @override
  String get recomecar => 'Recomeçar a fase';

  @override
  String get sairDaFase => 'Sair para as fases';

  @override
  String get comida => 'Comida';

  @override
  String get madeira => 'Madeira';

  @override
  String get ouro => 'Ouro';

  @override
  String get populacao => 'População';

  @override
  String get aldeoes => 'Aldeões (toque + para mandar mais)';

  @override
  String parados(int n) {
    return '$n parados!';
  }

  @override
  String get aldeao => 'Aldeão';

  @override
  String get guerreiro => 'Guerreiro';

  @override
  String get arqueiro => 'Arqueiro';

  @override
  String get cavaleiro => 'Cavaleiro';

  @override
  String get catapulta => 'Catapulta';

  @override
  String get descAldeao => 'Coleta recursos e constrói.';

  @override
  String get descGuerreiro => 'Luta de perto. Forte contra cavaleiros.';

  @override
  String get descArqueiro => 'Atira de longe. Forte contra guerreiros.';

  @override
  String get descCavaleiro => 'Rápido. Forte contra arqueiros e catapultas.';

  @override
  String get descCatapulta => 'Derruba prédios de longe.';

  @override
  String get centro => 'Centro da Vila';

  @override
  String get casa => 'Casa';

  @override
  String get fazenda => 'Fazenda';

  @override
  String get quartel => 'Quartel';

  @override
  String get torre => 'Torre';

  @override
  String get descCentro => 'Cria aldeões e guarda os recursos. Atira flechas nos inimigos.';

  @override
  String get descCasa => '+5 de população.';

  @override
  String get descFazenda => 'Comida que nunca acaba (1 aldeão trabalha nela).';

  @override
  String get descQuartel => 'Treina soldados.';

  @override
  String get descTorre => 'Atira flechas nos inimigos que chegam perto.';

  @override
  String get doInimigo => 'Do inimigo. Toque em Atacar para mandar seu exército.';

  @override
  String construindo(int p) {
    return 'Construindo… $p%';
  }

  @override
  String get construir => 'Construir';

  @override
  String get atacar => 'Atacar!';

  @override
  String get defender => 'Voltar para casa';

  @override
  String get exercito => 'Exército';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get escolhaPredio => 'Escolha o que construir.';

  @override
  String get colocarOnde => 'Toque no mapa onde quer construir, ou use o lugar que brilha.';

  @override
  String get lugarSugerido => 'Pôr no lugar que brilha';

  @override
  String get aquiNao => 'Aqui não dá: escolha um lugar livre perto da sua vila.';

  @override
  String get faltaRecurso => 'Faltam recursos. Mande mais aldeões coletar!';

  @override
  String get populacaoCheia => 'População cheia: construa uma casa!';

  @override
  String liberaNaFase(int n) {
    return 'Libera na fase $n.';
  }

  @override
  String get semSoldados => 'Você ainda não tem soldados. Construa um quartel e treine!';

  @override
  String get semAldeao => 'Nenhum aldeão livre.';

  @override
  String semFonte(String recurso) {
    return 'Não há $recurso por perto.';
  }

  @override
  String selecionados(int n) {
    return '$n escolhidos';
  }

  @override
  String get dicaAldeaoSelecionado => 'Toque numa árvore, frutas, mina ou obra para mandar.';

  @override
  String get dicaSoldadoSelecionado => 'Toque no mapa para ir ou num inimigo para atacar.';

  @override
  String get velocidade => 'Velocidade';

  @override
  String get fazer => 'Fazer';

  @override
  String get reforco => 'Reforço';

  @override
  String get carroca => 'Carroça';

  @override
  String get objDestruir => 'Derrube o Centro da Vila inimigo';

  @override
  String objSobreviver(int atual, int total, int seg) {
    return 'Ondas $atual/$total · próxima em ${seg}s';
  }

  @override
  String get objUltimaOnda => 'Derrote a última onda!';

  @override
  String objJuntar(String lista) {
    return 'Colete: $lista';
  }

  @override
  String get cDefender => 'Inimigos na sua vila! Toque aqui para defender.';

  @override
  String get cObraParada => 'Uma obra ficou sem ninguém. Mande um aldeão.';

  @override
  String get cAldeoesParados => 'Tem aldeão parado! Mande trabalhar.';

  @override
  String get cCasa => 'População quase cheia: construa uma casa.';

  @override
  String get cAldeao => 'Crie mais aldeões: mais aldeões, mais recursos.';

  @override
  String get cQuartel => 'Construa um quartel para treinar soldados.';

  @override
  String get cFazenda => 'A comida acabou por perto: construa uma fazenda.';

  @override
  String get cOuro => 'Mande aldeões para a mina de ouro.';

  @override
  String get cTreinar => 'Treine soldados no quartel.';

  @override
  String get cAtacar => 'Seu exército está forte: hora de atacar!';

  @override
  String get cJuntar => 'Mande mais aldeões coletar o que falta.';

  @override
  String get cTudoCerto => 'Tudo certo! Continue assim.';

  @override
  String get vitoria => 'VITÓRIA!';

  @override
  String get derrota => 'A vila caiu!';

  @override
  String get derrotaTexto => 'Não desanime: treine soldados antes e proteja o Centro da Vila.';

  @override
  String venceuEm(String tempo, String meta) {
    return 'Venceu em $tempo (3 estrelas até $meta)';
  }

  @override
  String get dobrarMoedas => 'Dobrar moedas';

  @override
  String get proximaFase => 'Próxima fase';

  @override
  String get zerouOJogo => 'Você conquistou todas as eras!';

  @override
  String get segundaChance => 'Segunda chance';

  @override
  String get segundaChanceTexto => 'a vila volta inteira, com 3 soldados';

  @override
  String get tentarDeNovo => 'Tentar de novo';

  @override
  String get mapaDeFases => 'Mapa de fases';

  @override
  String get tutOlaTitulo => 'Olá, Majestade!';

  @override
  String get tutOlaTexto =>
      'Eu sou o Leo, seu conselheiro. Vou te ensinar a montar uma vila, criar um exército e derrubar o castelo inimigo. É fácil!';

  @override
  String get tut1 => 'Este é o seu Centro da Vila. Toque nele!';

  @override
  String get tut2 => 'Toque em Aldeão para criar mais um (custa comida).';

  @override
  String get tut3 => 'Agora toque numa árvore: um aldeão vai cortar madeira.';

  @override
  String get tut4 => 'Toque nas frutinhas vermelhas: um aldeão vai buscar comida.';

  @override
  String get tut5 => 'Casas deixam a vila crescer. Toque em Construir e escolha a Casa.';

  @override
  String get tut6 => 'Agora um Quartel, para treinar soldados: Construir e depois Quartel.';

  @override
  String get tut7 => 'Quando o quartel ficar pronto, toque nele.';

  @override
  String get tut8 => 'Treine 4 guerreiros (toque 4 vezes em Guerreiro).';

  @override
  String get tut9 => 'Exército pronto! Toque em Atacar!';

  @override
  String get tut10 => 'Seus guerreiros vão derrubar o castelo vermelho. Vamos!';

  @override
  String get novFazendaTitulo => 'Fazendas';

  @override
  String get novFazendaTexto => 'As frutinhas acabam. Construa fazendas: elas dão comida para sempre!';

  @override
  String get novJuntarTitulo => 'Missão: coletar';

  @override
  String get novJuntarTexto =>
      'Nesta fase você vence coletando os recursos que aparecem lá em cima. Mande muitos aldeões trabalhar!';

  @override
  String get novTorreTitulo => 'Torres';

  @override
  String get novTorreTexto => 'Torres atiram flechas sozinhas nos inimigos. Construa perto da sua vila.';

  @override
  String get novSobreviverTitulo => 'Missão: aguentar';

  @override
  String get novSobreviverTexto => 'Ondas de inimigos vão chegar por cima do mapa. Treine soldados e aguente todas!';

  @override
  String get novArqueiroTitulo => 'Arqueiros';

  @override
  String get novArqueiroTexto => 'Arqueiros atiram de longe e vencem guerreiros. Precisam de madeira e ouro.';

  @override
  String get novCavaleiroTitulo => 'Cavaleiros';

  @override
  String get novCavaleiroTexto => 'Cavaleiros são rápidos e fortes contra arqueiros. Guerreiros são bons contra eles.';

  @override
  String get novCatapultaTitulo => 'Catapultas';

  @override
  String get novCatapultaTexto => 'Catapultas derrubam prédios de longe. Proteja-as dos cavaleiros!';

  @override
  String get novDoisInimigosTitulo => 'Dois inimigos!';

  @override
  String get novDoisInimigosTexto =>
      'O Reino Laranja também quer a sua vila. O mapa ficou maior: arraste o dedo para andar por ele. Derrube os dois Centros da Vila!';

  @override
  String get novImperadorTitulo => 'O Imperador';

  @override
  String get novImperadorTexto => 'Inteligência máxima: ele ataca cedo e com exércitos misturados. Defenda-se bem!';

  @override
  String get novPoderesTitulo => 'Poderes!';

  @override
  String get novPoderesTexto =>
      'Reforço: 3 soldados aparecem na sua vila. Carroça: +100 de cada recurso. Você ganhou 1 de cada!';

  @override
  String get ajuda1Titulo => 'Aldeões';

  @override
  String get ajuda1Texto =>
      'Aldeões coletam comida (frutas e fazendas), madeira (árvores) e ouro (minas). Toque num recurso e um aldeão vai buscar.';

  @override
  String get ajuda2Titulo => 'Construir';

  @override
  String get ajuda2Texto =>
      'Toque em Construir, escolha o prédio e toque no mapa. Casas aumentam a população; o quartel treina soldados.';

  @override
  String get ajuda3Titulo => 'Exército';

  @override
  String get ajuda3Texto =>
      'Toque no quartel para treinar. Guerreiro vence cavaleiro, cavaleiro vence arqueiro, arqueiro vence guerreiro.';

  @override
  String get ajuda4Titulo => 'Atacar';

  @override
  String get ajuda4Texto =>
      'Toque em Atacar! e todo o exército vai até o inimigo. Ou toque num soldado e depois num inimigo. Segure o dedo e arraste para escolher vários.';

  @override
  String get ajuda5Titulo => 'Vencer';

  @override
  String get ajuda5Texto =>
      'Cumpra a missão lá em cima; rápido vale 3 estrelas. Mapa grande? Arraste o dedo para andar. Na dúvida, toque no Leo!';

  @override
  String get proximo => 'Próximo';

  @override
  String get vamosJogar => 'Vamos lá!';

  @override
  String get bauDoDia => 'Baú do dia';

  @override
  String bauTexto(int n) {
    return 'Grátis uma vez por dia: $n moedas e 1 Reforço.';
  }

  @override
  String get abrir => 'Abrir';

  @override
  String get volteAmanha => 'Volte amanhã';

  @override
  String get bauAberto => 'Baú aberto! Volte amanhã para outro.';

  @override
  String get reforcoTexto => '3 soldados aparecem na sua vila, na hora.';

  @override
  String get carrocaTexto => '+100 de comida, madeira e ouro.';

  @override
  String get moedasGratis => 'Moedas grátis';

  @override
  String moedasGratisTexto(int n) {
    return 'Assista a um anúncio e ganhe $n moedas.';
  }

  @override
  String get assistir => 'Assistir';

  @override
  String get gratis => 'Grátis';

  @override
  String get faltamMoedas => 'Faltam moedas. Vença fases ou abra o baú do dia!';

  @override
  String get comprado => 'Comprado!';

  @override
  String get auto => 'Auto';

  @override
  String get autoLigado => 'Auto ligado';

  @override
  String get autoTitulo => 'Modo automático';

  @override
  String get autoTexto => 'Ligue o que a vila faz sozinha. Atacar continua com você.';

  @override
  String get autoAldeoes => 'Aldeões';

  @override
  String get autoAldeoesTexto => 'Cria aldeões e põe os parados para trabalhar';

  @override
  String get autoConstrucoes => 'Construções';

  @override
  String get autoConstrucoesTexto => 'Casas, fazendas e quartel quando precisar';

  @override
  String get autoSoldados => 'Soldados';

  @override
  String get autoSoldadosTexto => 'Treina soldados no quartel';

  @override
  String get eraOuro => 'Era do Ouro';

  @override
  String get eraLendaria => 'Era Lendária';

  @override
  String get eraOuroTexto =>
      'O outono pintou o reino de dourado. Agora há rios no caminho: os exércitos só passam pelas pontes!';

  @override
  String get eraLendariaTexto =>
      'A terra mágica dos reinos lendários. Dois imperadores contra você e rios por toda parte. Só os maiores chegam ao fim!';

  @override
  String get novRioTitulo => 'Rio com pontes';

  @override
  String get novRioTexto =>
      'Ninguém atravessa a água: todo mundo passa pelas pontes. Uma torre perto da ponte segura muitos inimigos!';

  @override
  String get novTresInimigosTitulo => 'Três reinos!';

  @override
  String get novTresInimigosTexto =>
      'O Reino Roxo entrou na guerra. Arraste o dedo para andar pelo mapa e toque no mapinha do canto para ir longe. Derrube os três Centros da Vila!';

  @override
  String get continuarGrande => 'CONTINUAR';

  @override
  String get partidaRetomada => 'Partida salva: continuando de onde parou!';

  @override
  String get salvaSozinha => 'A partida fica salva sozinha: pode sair e continuar depois.';

  @override
  String get viveiro => 'Viveiro';

  @override
  String get mina => 'Mina de ouro';

  @override
  String get mercado => 'Mercado';

  @override
  String get muro => 'Muro';

  @override
  String get ferraria => 'Forja';

  @override
  String get madeireira => 'Madeireira';

  @override
  String get descViveiro => 'Plantação de árvores: um aldeão tira madeira dela e ela nunca acaba.';

  @override
  String get descMina => 'Construa em cima do ouro: tira ouro sozinha e guarda o ouro dos aldeões.';

  @override
  String get descMercado => 'Troque o que sobra por ouro e compre o que falta.';

  @override
  String get descMuro => 'Barra o inimigo. Seus aldeões e soldados passam pelo portão.';

  @override
  String get descFerraria => 'Pesquise tecnologias: armas, armaduras, torres, muros e ferramentas.';

  @override
  String get descMadeireira => 'Construa perto da floresta: os lenhadores guardam a madeira aqui e andam menos.';

  @override
  String get tecArmas => 'Armas';

  @override
  String get tecArmaduras => 'Armaduras';

  @override
  String get tecTorres => 'Torres fortes';

  @override
  String get tecMuros => 'Muros de pedra';

  @override
  String get tecFerramentas => 'Ferramentas';

  @override
  String get descTecArmas => 'Soldados batem 20% mais forte.';

  @override
  String get descTecArmaduras => 'Soldados aguentam 20% mais.';

  @override
  String get descTecTorres => 'Torres e Centro atiram mais forte, mais longe e aguentam mais.';

  @override
  String get descTecMuros => 'Muros viram pedra: o dobro de vida.';

  @override
  String get descTecFerramentas => 'Aldeões coletam 20% mais rápido.';

  @override
  String get pesquisada => 'Pronta';

  @override
  String get rankRecruta => 'Recruta';

  @override
  String get rankVeterano => 'Veterano';

  @override
  String get rankElite => 'Elite';

  @override
  String get rankHeroi => 'Herói';

  @override
  String get descRank => 'Quanto mais luta, mais forte e esperto fica.';

  @override
  String get vender => 'Vender 100';

  @override
  String get comprar => 'Comprar 100';

  @override
  String get cMadeireira => 'A floresta está longe! Construa uma Madeireira perto das árvores.';

  @override
  String get cViveiro => 'Acabaram as árvores perto! Construa um Viveiro e mande um aldeão.';

  @override
  String get cVender => 'Sobrou muito! Venda no Mercado para ganhar ouro.';

  @override
  String get cFerraria => 'Construa uma Forja para melhorar suas tropas.';

  @override
  String get cPesquisar => 'Exército pronto! Pesquise uma tecnologia na Forja.';

  @override
  String get novMadeireiraTitulo => 'Madeireira';

  @override
  String get novMadeireiraTexto =>
      'Construa a Madeireira perto da floresta: os lenhadores guardam a madeira ali e trabalham muito mais rápido.';

  @override
  String get novMuroTitulo => 'Muros e veteranos';

  @override
  String get novMuroTexto =>
      'Agora há Muros para barrar o inimigo. E suas tropas ganham estrelas lutando: Veterano, Elite e Herói ficam mais fortes e espertos.';

  @override
  String get novMercadoTitulo => 'Mercado';

  @override
  String get novMercadoTexto =>
      'No Mercado você vende o que sobra e compra o que falta. Quanto mais vende, mais barato fica: venda um pouco de cada coisa.';

  @override
  String get novFerrariaTitulo => 'Forja';

  @override
  String get novFerrariaTexto =>
      'Na Forja você pesquisa tecnologias: armas e armaduras para os soldados, torres e muros mais fortes, ferramentas para os aldeões.';

  @override
  String get novMinaTitulo => 'Mina de ouro';

  @override
  String get novMinaTexto =>
      'Construa a Mina em cima de uma pedra de ouro, até longe da vila: ela tira ouro sozinha. Cuidado, o inimigo pode tomar!';

  @override
  String get novViveiroTitulo => 'Viveiro';

  @override
  String get novViveiroTexto =>
      'Árvores acabam! O Viveiro é uma plantação de árvores: mande um aldeão e ele tira madeira dali para sempre, como numa fazenda.';

  @override
  String pesquisando(int p) {
    return 'Pesquisando… $p%';
  }

  @override
  String get centroPesquisa => 'Centro de pesquisa';

  @override
  String get centroBatalha => 'Centro de batalha';

  @override
  String get armadilha => 'Estacas';

  @override
  String get buraco => 'Buraco';

  @override
  String get fogoArmadilha => 'Fogo';

  @override
  String get areia => 'Areia movediça';

  @override
  String get descCentroPesquisa => 'Tecnologias da economia: agricultura, mineração, comércio e engenharia.';

  @override
  String get descCentroBatalha =>
      'Evolua o exército: soldados já nascem veteranos, andam mais rápido e atiram mais longe.';

  @override
  String get descArmadilha => 'Escondidas no chão: machucam quem pisar e quem estiver em volta.';

  @override
  String get descBuraco => 'Coberto de folhas: o inimigo cai e fica preso uns segundos.';

  @override
  String get descFogo => 'Pega fogo quando o inimigo pisa e queima quem estiver perto.';

  @override
  String get descAreia => 'Nunca acaba: o inimigo atravessa bem devagar e vai afundando.';

  @override
  String get tecAgricultura => 'Agricultura';

  @override
  String get tecMineracao => 'Mineração';

  @override
  String get tecComercio => 'Comércio';

  @override
  String get tecEngenharia => 'Engenharia';

  @override
  String get tecTreinamento => 'Treinamento';

  @override
  String get tecDisciplina => 'Disciplina';

  @override
  String get tecMarcha => 'Marcha';

  @override
  String get tecBalistica => 'Balística';

  @override
  String get descTecAgricultura => 'Fazendas e viveiros rendem 25% mais.';

  @override
  String get descTecMineracao => 'Minas tiram 50% mais ouro; aldeões cavam mais rápido.';

  @override
  String get descTecComercio => 'O mercado paga mais na venda e o comércio dá o dobro de ouro.';

  @override
  String get descTecEngenharia => 'Obras ficam prontas 50% mais rápido.';

  @override
  String get descTecTreinamento => 'Soldados já saem do quartel como Veteranos.';

  @override
  String get descTecDisciplina => 'Soldados já saem como Elite.';

  @override
  String get descTecMarcha => 'Soldados andam 15% mais rápido.';

  @override
  String get descTecBalistica => 'Arqueiros e catapultas alcançam mais longe.';

  @override
  String get novCentroPesquisaTitulo => 'Centro de pesquisa';

  @override
  String get novCentroPesquisaTexto =>
      'Aqui seu reino evolui a tecnologia: fazendas que rendem mais, minas mais fundas, comércio melhor e obras mais rápidas.';

  @override
  String get novCentroBatalhaTitulo => 'Centro de batalha';

  @override
  String get novCentroBatalhaTexto =>
      'Evolua o exército: com Treinamento os soldados já nascem Veteranos, com Disciplina nascem Elite. Marcha e Balística deixam a tropa mais rápida e certeira.';

  @override
  String get novArmadilhasTitulo => 'Armadilhas';

  @override
  String get novArmadilhasTexto =>
      'Ponha armadilhas no caminho do inimigo: estacas machucam, o buraco prende e o fogo queima. O inimigo não vê e passa por cima!';

  @override
  String get novAreiaTitulo => 'Areia movediça';

  @override
  String get novAreiaTexto =>
      'A areia movediça nunca acaba: o inimigo atravessa bem devagar e vai afundando. Junte com torres e arqueiros!';

  @override
  String get modoLivre => 'Modo livre';

  @override
  String get modoLivreGrande => 'MODO LIVRE';

  @override
  String get modoLivreSub => 'Viva no seu reino, sem fim';

  @override
  String get objLivreSozinho => 'Cresça o seu reino';

  @override
  String get livreTexto =>
      'Um mapa grande, tudo liberado e sem hora para acabar. Construa onde quiser, cresça, comercie, pesquise e defenda o seu reino.';

  @override
  String get livreVizinhos => 'Reinos vizinhos';

  @override
  String get livreAtitude => 'Os vizinhos ficam';

  @override
  String get livrePaz => 'Em paz';

  @override
  String get livreGuerra => 'Em guerra';

  @override
  String get livrePazTexto => 'Não atacam você (só se chegar perto da vila deles). Entre eles, ninguém é amigo.';

  @override
  String get livreGuerraTexto => 'Atacam de tempos em tempos. Defenda-se!';

  @override
  String get livreEra => 'Era';

  @override
  String get lobo => 'Lobo';

  @override
  String get descLobo =>
      'Anda em bando e ataca quem chega perto. Caçado, dá comida. Toque nele com um aldeão para domesticar.';

  @override
  String get urso => 'Urso';

  @override
  String get descUrso => 'Forte e bravo. Caçado, dá bastante comida.';

  @override
  String get reinoNovo => 'Um reino novo chegou ao mapa! Procure no mapinha.';

  @override
  String get precisaBarco => 'Para atravessar o mar, construa um Porto na margem e faça um barco.';

  @override
  String get barco => 'Barco';

  @override
  String get descBarco => 'Leva até 10 pessoas pelo mar. Mande o exército para o outro lado: ele embarca sozinho.';

  @override
  String get porto => 'Porto';

  @override
  String get descPorto => 'Encostado na água. Faz barcos para atravessar o mar e navios de guerra.';

  @override
  String get livreTamanho => 'Tamanho do mapa';

  @override
  String get tamanhoGrande => 'Grande';

  @override
  String get tamanhoEnorme => 'Enorme';

  @override
  String get tamanhoGigante => 'Gigante';

  @override
  String get livreCenario => 'Cenário';

  @override
  String get cenarioCampo => 'Campo';

  @override
  String get cenarioDeserto => 'Deserto';

  @override
  String get cenarioGelo => 'Gelo';

  @override
  String get descCampo => 'Bosques e frutas';

  @override
  String get descDeserto => 'Muito ouro, pouca madeira';

  @override
  String get descGelo => 'Lagos gelados, pouca comida';

  @override
  String get livreMar => 'Mar entre os reinos';

  @override
  String get semMar => 'Sem mar';

  @override
  String get comMar => 'Com mar';

  @override
  String get descSemMar => 'Tudo por terra';

  @override
  String get descComMar => 'Atravesse de barco';

  @override
  String get livreRiqueza => 'Recursos no começo';

  @override
  String get riquezaPoucos => 'Poucos';

  @override
  String get riquezaNormal => 'Normal';

  @override
  String get riquezaMuitos => 'Muitos';

  @override
  String get livreComecar => 'COMEÇAR';

  @override
  String get livreNovo => 'Novo reino';

  @override
  String get livreApagaAviso => 'Começar um novo reino apaga o que está salvo.';

  @override
  String get livreDicaTitulo => 'Seu reino, suas regras';

  @override
  String get livreDicaTexto =>
      'Aqui não tem vitória nem relógio: construa de tudo, venda no mercado, pesquise e, se quiser, conquiste os vizinhos e saqueie os recursos deles. A partida fica salva sozinha.';

  @override
  String get livreCaiuTexto => 'Seu reino caiu. Comece outro e proteja melhor o Centro da Vila.';

  @override
  String get sair => 'Sair';

  @override
  String precisaDe(String nome) {
    return 'Precisa de $nome';
  }

  @override
  String objLivrePaz(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n vizinhos em paz', one: '1 vizinho em paz');
    return '$_temp0';
  }

  @override
  String objLivreGuerra(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vizinhos em guerra',
      one: '1 vizinho em guerra',
    );
    return '$_temp0';
  }

  @override
  String get conquista => 'Reino conquistado! Agora a vila trabalha e paga impostos para você.';

  @override
  String get quartelGeneral => 'Quartel General';

  @override
  String get descQuartelGeneral =>
      'Guarda o exército escondido: a cidade fica arrumada e o inimigo não vê quantos você tem.';

  @override
  String get qgVazio => 'Soldados novos e parados na cidade entram sozinhos.';

  @override
  String get qgSoltar => 'Soltar';

  @override
  String get qgGuardar => 'Guardar';

  @override
  String get novQgTitulo => 'Quartel General';

  @override
  String get novQgTexto =>
      'Construa o Quartel General: os soldados entram nele e somem do mapa. A vila fica arrumada, o inimigo não sabe a sua força e, se ele chegar perto, todos saem para lutar.';

  @override
  String qgGuardados(int n, int max) {
    return '$n de $max guardados';
  }

  @override
  String get estrategiaTitulo => 'Como atacar?';

  @override
  String get estrategiaFrente => 'Pela frente';

  @override
  String get estrategiaAldeoes => 'Aldeões';

  @override
  String get estrategiaPredios => 'Casas e prédios';

  @override
  String get estrategiaCentro => 'Direto ao Centro';

  @override
  String get recuar => 'Recuar';

  @override
  String get estrategiaCatapulta => 'Catapultas derrubam muros e torres primeiro.';

  @override
  String get balista => 'Balista';

  @override
  String get descBalista => 'Torre de flecha gigante: alcance longo e dano enorme em catapultas e barcos.';

  @override
  String get novBalistaTitulo => 'Balista';

  @override
  String get novBalistaTexto =>
      'A balista atira longe e acaba com catapultas (e machuca cavaleiros). Ponha uma perto dos muros e das torres!';

  @override
  String get novEstrategiasTitulo => 'Estratégias de ataque';

  @override
  String get novEstrategiasTexto =>
      'Ao tocar em Atacar!, escolha: pela frente, caçar os aldeões, derrubar as casas ou ir direto ao Centro. Recuar traz todo mundo de volta.';

  @override
  String estrategiaSub(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n soldados', one: '1 soldado');
    return '$_temp0. Escolha o jeito:';
  }

  @override
  String get estrategiaFogo => 'Atear fogo';

  @override
  String get atearFogo => 'Atear fogo';

  @override
  String get apagarFogo => 'Apagar o fogo';

  @override
  String get semAldeoes => 'Você não tem aldeões livres para apagar.';

  @override
  String get cIncendio => 'Fogo na vila! Mande os aldeões apagarem.';

  @override
  String get poco => 'Poço';

  @override
  String get descPoco => 'Água perto: os aldeões apagam incêndio bem mais rápido em volta dele.';

  @override
  String get novFogoTitulo => 'Fogo!';

  @override
  String get novFogoTexto =>
      'Agora dá para atear fogo nos prédios inimigos (toque num prédio deles ou escolha Atear fogo no Atacar!). O fogo cresce e pula para os vizinhos. Se pegar na sua vila, toque no prédio e mande apagar; um poço perto ajuda muito.';

  @override
  String get formacaoLinha => 'Linha';

  @override
  String get formacaoBloco => 'Bloco';

  @override
  String get formacaoCunha => 'Cunha';

  @override
  String get formacaoEspalhada => 'Espalhada';

  @override
  String get loboDomesticado => 'Lobo domesticado! Agora é o seu cão de guarda.';

  @override
  String semComidaParaDomar(int n) {
    return 'Falta comida: domesticar custa $n.';
  }

  @override
  String caesDemais(int n) {
    return 'Você já tem $n cães.';
  }

  @override
  String get cDomar => 'Lobo perto da vila! Toque em Fazer para domesticar (30 de comida).';

  @override
  String get navio => 'Navio de guerra';

  @override
  String get descNavio => 'Atira de longe em barcos, na margem e nas armas da costa.';

  @override
  String get reinoCavaleiros => 'Chegou o Reino dos Cavaleiros: ataca cedo e a cavalo. Procure no mapinha.';

  @override
  String get reinoArqueiros => 'Chegou o Reino dos Arqueiros: flechas e torres. Procure no mapinha.';

  @override
  String get reinoFortaleza => 'Chegou o Reino Fortaleza: torres e catapultas, demora mas vem forte.';

  @override
  String get reinoMercador => 'Chegou o Reino Mercador: rico em ouro, faz exércitos grandes.';

  @override
  String get reinoHorda => 'Uma Horda Bárbara chegou ao mapa e já vem atacando!';

  @override
  String get vilaTomada => 'Um reino inimigo tomou uma das suas vilas! Retome derrubando o Centro dela.';

  @override
  String get catEconomia => 'Economia';

  @override
  String get catExercito => 'Exército';

  @override
  String get catDefesa => 'Defesa';

  @override
  String get livreSalvoTitulo => 'Reino salvo';

  @override
  String get livreSalvoTexto =>
      'Você tem um reino em andamento. Quer continuar de onde parou ou começar um reino novo?';

  @override
  String get comecarDeNovo => 'Começar de novo';

  @override
  String get eraModerna => 'Era Moderna';

  @override
  String get eraModernaTexto =>
      'A civilização evoluiu: energia do vento e do sol, água potável e tanques. Com energia o quartel treina mais rápido; com água a vila cresce e se cura melhor.';

  @override
  String get tanque => 'Tanque';

  @override
  String get descTanque =>
      'Canhão forte contra soldados e prédios. Lento. Precisa de energia na vila. A balista é a arma antitanque.';

  @override
  String get eolica => 'Torre eólica';

  @override
  String get descEolica => 'Energia do vento (+1). Energia treina e pesquisa mais rápido e libera o tanque.';

  @override
  String get estacaoAgua => 'Estação de água';

  @override
  String get descEstacaoAgua =>
      'Água potável: +10 de população (até 2 estações) e quem está na base se cura 2 vezes mais rápido.';

  @override
  String get usinaSolar => 'Usina solar';

  @override
  String get descUsinaSolar => 'Energia do sol (+2). Mais energia, treino e pesquisa mais rápidos.';

  @override
  String get cEnergia => 'Faça energia: uma torre eólica (ou usina solar) acelera o quartel e libera o tanque.';

  @override
  String get cAgua => 'A vila está cheia. Uma estação de água dá lugar para mais 10 pessoas.';

  @override
  String get cAntitanque => 'Tanque inimigo chegando! Ponha uma balista na frente da vila: ela é a arma antitanque.';

  @override
  String get novEnergiaTitulo => 'Energia!';

  @override
  String get novEnergiaTexto =>
      'Chegou a torre eólica: o vento vira energia. Cada ponto de energia deixa o treino e a pesquisa 10% mais rápidos.';

  @override
  String get novAguaTitulo => 'Água potável';

  @override
  String get novAguaTexto =>
      'A estação de água deixa a vila crescer além das casas (+10 de população) e cura os feridos na base 2 vezes mais rápido.';

  @override
  String get novTanqueTitulo => 'Tanque!';

  @override
  String get novTanqueTexto =>
      'O tanque derruba soldados e prédios com o canhão, mas só sai de uma vila com energia. Cuidado com as balistas: elas são a arma antitanque!';

  @override
  String get novSolarTitulo => 'Usina solar';

  @override
  String get novSolarTexto => 'A usina solar gera o dobro da energia da torre eólica. Até 6 de energia contam.';

  @override
  String exercitoCheio(int n) {
    return 'Exército no limite ($n soldados): o resto da população fica para os aldeões. Construa casas ou conquiste vilas para ter mais.';
  }

  @override
  String get ouroNovo => 'Um veio de ouro novo apareceu no mapa! Procure no mapinha e ponha uma mina.';

  @override
  String get terraNova =>
      'Terras novas! A névoa se abriu e o mapa cresceu. Explore, tem bosques, minas e bichos por lá.';

  @override
  String limiteDeObras(int n) {
    return 'Seu reino já tem prédios demais para o celular aguentar (máximo $n). Derrube algum para construir outro.';
  }

  @override
  String get mundoCheio => 'O mundo está lotado de gente! Espere alguém cair para treinar mais.';
}
