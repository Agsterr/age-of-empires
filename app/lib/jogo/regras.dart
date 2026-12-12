/// Tipos e números do jogo (custos, vida, ataque). Tempo em segundos de jogo; distâncias em casas do mapa.
library;

enum Lado {
  jogador,
  vermelho,
  laranja,
  roxo,

  /// Bichos do mato (modo livre): atacam quem chega perto, de qualquer reino.
  natureza;

  bool get inimigo => this != Lado.jogador;
}

enum Recurso { comida, madeira, ouro }

/// Jeito de um reino novo do modo livre (cada um briga de um modo).
enum Jeito {
  /// Cavalaria: ataca cedo e muitas vezes.
  cavaleiros,

  /// Flechas e torres.
  arqueiros,

  /// Muitas torres e catapultas: demora, mas vem forte.
  fortaleza,

  /// Rico em ouro: exército grande e variado.
  mercador,

  /// Chega com um exército e ataca logo (só na guerra).
  horda,
}

/// Cenário do mapa (modo livre): muda o chão, as árvores e onde ficam os recursos.
/// Deserto: pouca madeira, mais ouro e oásis com frutas. Gelo: lagos gelados, pinheiros e pouca comida.
enum Cenario { campo, deserto, gelo }

/// O que existe no mapa para coletar.
enum TipoFonte {
  arvore(Recurso.madeira, 70),
  frutas(Recurso.comida, 150),
  mina(Recurso.ouro, 250);

  const TipoFonte(this.recurso, this.quantidade);
  final Recurso recurso;
  final int quantidade;
}

enum TipoUnidade {
  aldeao,
  guerreiro,
  arqueiro,
  cavaleiro,
  catapulta,

  /// Barco: anda só na água e leva até [lugaresNoBarco] pessoas para o outro lado do mar (não briga).
  barco,

  /// Lobo (anda em bando) e urso: bichos do mato. Atacam quem chega perto; caçados dão comida ([carneDo]).
  lobo,
  urso,

  /// Navio de guerra: anda só na água e atira de longe (feito no porto).
  navio,

  /// Tanque (Era Moderna): canhão forte contra soldados e prédios; precisa de energia na vila para ser feito.
  /// A balista e a catapulta são as armas antitanque.
  tanque,
}

/// Comida que cada bicho caçado dá.
const carneDo = {TipoUnidade.lobo: 40, TipoUnidade.urso: 110};

/// Quantos cabem num barco.
const lugaresNoBarco = 10;

enum TipoPredio {
  centro,
  casa,
  fazenda,
  quartel,
  torre,

  /// Plantação de árvores: madeira sem fim (como a fazenda dá comida).
  viveiro,

  /// Mina de ouro: encostada num veio de ouro, tira ouro sozinha enquanto estiver de pé.
  mina,

  /// Mercado: compra e venda de recursos.
  mercado,

  /// Pedaço de muro (1 casa): bloqueia a passagem.
  muro,

  /// Ferraria (forja): pesquisa as tecnologias.
  ferraria,

  /// Madeireira: perto do bosque; os aldeões deixam a madeira aqui em vez de andar até o Centro.
  madeireira,

  /// Centro de pesquisa: tecnologias da economia (fazendas, minas, comércio, obras).
  centroPesquisa,

  /// Centro de batalha: evolução do exército (soldados já nascem veteranos, marcha, balística).
  centroBatalha,

  /// Armadilha de estacas escondida no chão: machuca o inimigo que pisar e se desfaz (não bloqueia a passagem).
  armadilha,

  /// Buraco coberto de folhas: quem cai fica preso uns segundos e se machuca.
  buraco,

  /// Armadilha de fogo: pega fogo quando o inimigo pisa e queima quem estiver perto por alguns segundos.
  fogo,

  /// Areia movediça (2x2, não se desfaz): o inimigo atravessa bem devagar e vai afundando.
  areia,

  /// Quartel General: guarda os soldados escondidos (o inimigo não vê quantos são); saem para atacar ou defender.
  quartelGeneral,

  /// Balista: torre de flecha gigante, alcance longo, feita para derrubar catapultas (e boa contra cavaleiros).
  balista,

  /// Poço: água para apagar incêndio (aldeões apagam bem mais rápido perto dele).
  poco,

  /// Porto (2x2): encostado na água; faz barcos.
  porto,

  // ---- Era Moderna (valores novos sempre no fim: o salvo guarda o índice) ----
  /// Torre eólica: gera energia (+1). Energia acelera o treino e a pesquisa e libera o tanque.
  eolica,

  /// Estação de água (2x2): água potável. +10 de população (até 2 estações) e a cura na base fica 2 vezes mais forte.
  estacaoAgua,

  /// Usina solar (2x2): gera mais energia (+2).
  usinaSolar,
}

/// Energia que cada prédio gera (pronto e de pé).
const energiaDo = {TipoPredio.eolica: 1, TipoPredio.usinaSolar: 2};

/// Energia que ainda conta (mais que isso não acelera mais nada).
const energiaMaxima = 6;

/// Cada ponto de energia deixa o treino e a pesquisa esta parte mais rápidos (6 de energia = 60% mais rápido).
const bonusPorEnergia = 0.1;

/// Água potável: população a mais por estação, quantas estações contam e quanto a cura na base aumenta.
const populacaoDaAgua = 10, estacoesQueContam = 2, curaComAgua = 2.0;

/// Armadilhas: ficam no chão sem bloquear a passagem e o inimigo não as vê para atacar.
const armadilhas = {TipoPredio.armadilha, TipoPredio.buraco, TipoPredio.fogo, TipoPredio.areia};

/// Melhorias pesquisadas (valem para o lado todo, até o fim da partida). [onde]: prédio que pesquisa;
/// [requer]: tecnologia que precisa vir antes.
enum Tecnologia {
  /// Soldados batem 20% mais forte.
  armas(Custo(comida: 100, ouro: 60), 30),

  /// Soldados têm 20% mais vida.
  armaduras(Custo(comida: 100, ouro: 60), 30),

  /// Torres e o Centro atiram 50% mais forte, mais longe e aguentam mais.
  torres(Custo(madeira: 120, ouro: 80), 35),

  /// Muros de pedra: o dobro da vida.
  muros(Custo(madeira: 100, ouro: 40), 25),

  /// Aldeões coletam 20% mais rápido.
  ferramentas(Custo(comida: 80, madeira: 80), 25),

  // ---- Centro de pesquisa ----
  /// Fazendas e viveiros rendem 25% mais.
  agricultura(Custo(comida: 60, madeira: 100), 25, onde: TipoPredio.centroPesquisa),

  /// Minas de ouro tiram 50% mais; aldeões cavam ouro 15% mais rápido.
  mineracao(Custo(madeira: 120, comida: 80), 30, onde: TipoPredio.centroPesquisa),

  /// Mercado paga 90% na venda e o comércio dá o dobro de ouro.
  comercio(Custo(comida: 100, madeira: 100), 30, onde: TipoPredio.centroPesquisa),

  /// Obras ficam prontas 50% mais rápido.
  engenharia(Custo(madeira: 150, ouro: 50), 35, onde: TipoPredio.centroPesquisa),

  // ---- Centro de batalha ----
  /// Soldados já saem do quartel como Veteranos (1 estrela).
  treinamento(Custo(comida: 150, ouro: 80), 35, onde: TipoPredio.centroBatalha),

  /// Soldados já saem como Elite (2 estrelas). Precisa do treinamento.
  disciplina(Custo(comida: 250, ouro: 150), 45, onde: TipoPredio.centroBatalha, requer: Tecnologia.treinamento),

  /// Soldados andam 15% mais rápido.
  marcha(Custo(comida: 120, madeira: 60), 30, onde: TipoPredio.centroBatalha),

  /// Arqueiros e catapultas alcançam 1 casa mais longe.
  balistica(Custo(madeira: 150, ouro: 100), 40, onde: TipoPredio.centroBatalha);

  const Tecnologia(this.custo, this.tempo, {this.onde = TipoPredio.ferraria, this.requer});
  final Custo custo;
  final double tempo;
  final TipoPredio onde;
  final Tecnologia? requer;
}

/// Prédios que pesquisam tecnologias.
const prediosDePesquisa = {TipoPredio.ferraria, TipoPredio.centroPesquisa, TipoPredio.centroBatalha};

/// Estacas: dano em quem estiver em cima (e em volta, 1 casa).
const danoDaArmadilha = 45.0;

/// Buraco: dano da queda e segundos preso.
const danoDoBuraco = 20.0, presoNoBuraco = 6.0;

/// Fogo: dano por segundo em volta (1,5 casa) durante alguns segundos.
const danoDoFogo = 9.0, duracaoDoFogo = 6.0, raioDoFogo = 1.5;

/// Areia movediça: velocidade de quem atravessa e dano por segundo.
const lentidaoDaAreia = 0.35, danoDaAreia = 2.0;

class Custo {
  const Custo({this.comida = 0, this.madeira = 0, this.ouro = 0});
  final int comida, madeira, ouro;

  int de(Recurso r) => switch (r) {
    Recurso.comida => comida,
    Recurso.madeira => madeira,
    Recurso.ouro => ouro,
  };
}

class DadosUnidade {
  const DadosUnidade({
    required this.vida,
    required this.ataque,
    required this.alcance,
    required this.recarga,
    required this.velocidade,
    required this.custo,
    required this.tempo,
    this.contraPredio = 1,
    this.contra = const {},
  });

  final double vida, ataque, alcance, recarga, velocidade, tempo;
  final Custo custo;

  /// Multiplicador do ataque contra prédios.
  final double contraPredio;

  /// Multiplicador do ataque contra certas unidades (o "pedra, papel e tesoura").
  final Map<TipoUnidade, double> contra;

  bool get distancia => alcance > 1.5;
}

const Map<TipoUnidade, DadosUnidade> dadosDaUnidade = {
  TipoUnidade.aldeao: DadosUnidade(
    vida: 25,
    ataque: 2,
    alcance: 0.8,
    recarga: 1.5,
    velocidade: 2.2,
    custo: Custo(comida: 50),
    tempo: 6,
    contraPredio: 0.5,
  ),
  TipoUnidade.guerreiro: DadosUnidade(
    vida: 60,
    ataque: 6,
    alcance: 0.8,
    recarga: 1.2,
    velocidade: 2,
    custo: Custo(comida: 50, madeira: 20),
    tempo: 7,
    contra: {TipoUnidade.cavaleiro: 1.7},
  ),
  TipoUnidade.arqueiro: DadosUnidade(
    vida: 35,
    ataque: 4.5,
    alcance: 4.5,
    recarga: 1.5,
    velocidade: 2.1,
    custo: Custo(madeira: 40, ouro: 20),
    tempo: 7,
    contraPredio: 0.5,
    contra: {TipoUnidade.guerreiro: 1.5},
  ),
  TipoUnidade.cavaleiro: DadosUnidade(
    vida: 100,
    ataque: 8,
    alcance: 0.8,
    recarga: 1.4,
    velocidade: 3.2,
    custo: Custo(comida: 70, ouro: 50),
    tempo: 9,
    contra: {TipoUnidade.arqueiro: 2, TipoUnidade.catapulta: 2},
  ),
  TipoUnidade.catapulta: DadosUnidade(
    vida: 70,
    ataque: 18,
    alcance: 6,
    recarga: 3.5,
    velocidade: 1.2,
    custo: Custo(madeira: 120, ouro: 80),
    tempo: 12,
    contraPredio: 4,
    contra: {TipoUnidade.barco: 2, TipoUnidade.navio: 2, TipoUnidade.tanque: 2},
  ),
  TipoUnidade.lobo: DadosUnidade(
    vida: 55,
    ataque: 5,
    alcance: 1,
    recarga: 1,
    velocidade: 1.9,
    custo: Custo(),
    tempo: 1,
  ),
  TipoUnidade.urso: DadosUnidade(
    vida: 170,
    ataque: 13,
    alcance: 1,
    recarga: 1.5,
    velocidade: 1.25,
    custo: Custo(),
    tempo: 1,
  ),
  TipoUnidade.barco: DadosUnidade(
    vida: 240,
    ataque: 0,
    alcance: 0,
    recarga: 1,
    velocidade: 2.2,
    custo: Custo(madeira: 140),
    tempo: 14,
  ),
  // Navio de guerra: atira de longe em barcos, em quem está na margem e nas armas da costa.
  TipoUnidade.navio: DadosUnidade(
    vida: 320,
    ataque: 9,
    alcance: 7,
    recarga: 2,
    velocidade: 2,
    custo: Custo(madeira: 160, ouro: 60),
    tempo: 16,
    contraPredio: 2,
    contra: {TipoUnidade.barco: 2, TipoUnidade.navio: 1.5, TipoUnidade.catapulta: 2, TipoUnidade.arqueiro: 1.5},
  ),
  // Tanque: muita vida e canhão de alcance curto; forte contra soldados a pé e prédios, lento.
  TipoUnidade.tanque: DadosUnidade(
    vida: 360,
    ataque: 15,
    alcance: 3.5,
    recarga: 2.6,
    velocidade: 1.6,
    custo: Custo(madeira: 120, ouro: 200),
    tempo: 20,
    contraPredio: 2.5,
    contra: {TipoUnidade.guerreiro: 1.5, TipoUnidade.arqueiro: 1.5, TipoUnidade.cavaleiro: 1.2},
  ),
};

class DadosPredio {
  const DadosPredio({
    required this.tamanho,
    required this.vida,
    required this.custo,
    required this.tempo,
    this.populacao = 0,
    this.ataque = 0,
    this.alcance = 0,
    this.recarga = 1,
    this.contra = const {},
  });

  final int tamanho, populacao;

  /// Dano multiplicado contra estes (balista contra catapulta).
  final Map<TipoUnidade, double> contra;
  final double vida, tempo, ataque, alcance, recarga;
  final Custo custo;
}

const Map<TipoPredio, DadosPredio> dadosDoPredio = {
  TipoPredio.centro: DadosPredio(
    tamanho: 3,
    vida: 700,
    custo: Custo(madeira: 300),
    tempo: 60,
    populacao: 5,
    ataque: 6,
    alcance: 5.5,
    recarga: 1.6,
  ),
  TipoPredio.casa: DadosPredio(tamanho: 2, vida: 150, custo: Custo(madeira: 30), tempo: 9, populacao: 5),
  TipoPredio.fazenda: DadosPredio(tamanho: 2, vida: 120, custo: Custo(madeira: 40), tempo: 7),
  TipoPredio.quartel: DadosPredio(tamanho: 2, vida: 350, custo: Custo(madeira: 100), tempo: 16),
  TipoPredio.torre: DadosPredio(
    tamanho: 1,
    vida: 300,
    custo: Custo(madeira: 60, ouro: 30),
    tempo: 14,
    ataque: 5,
    alcance: 5.5,
    recarga: 1.5,
  ),
  TipoPredio.viveiro: DadosPredio(tamanho: 2, vida: 120, custo: Custo(comida: 40, madeira: 20), tempo: 8),
  TipoPredio.mina: DadosPredio(tamanho: 1, vida: 220, custo: Custo(madeira: 80), tempo: 12),
  TipoPredio.mercado: DadosPredio(tamanho: 2, vida: 350, custo: Custo(madeira: 120), tempo: 18),
  TipoPredio.muro: DadosPredio(tamanho: 1, vida: 260, custo: Custo(madeira: 6), tempo: 3),
  TipoPredio.ferraria: DadosPredio(tamanho: 2, vida: 350, custo: Custo(madeira: 110), tempo: 16),
  TipoPredio.centroPesquisa: DadosPredio(tamanho: 2, vida: 400, custo: Custo(madeira: 150, ouro: 50), tempo: 20),
  TipoPredio.centroBatalha: DadosPredio(tamanho: 2, vida: 450, custo: Custo(madeira: 150, ouro: 80), tempo: 22),
  TipoPredio.armadilha: DadosPredio(tamanho: 1, vida: 30, custo: Custo(madeira: 30), tempo: 3),
  TipoPredio.buraco: DadosPredio(tamanho: 1, vida: 30, custo: Custo(madeira: 15, comida: 20), tempo: 4),
  TipoPredio.fogo: DadosPredio(tamanho: 1, vida: 30, custo: Custo(madeira: 40, ouro: 20), tempo: 3),
  TipoPredio.areia: DadosPredio(tamanho: 2, vida: 30, custo: Custo(madeira: 20, ouro: 40), tempo: 6),
  TipoPredio.madeireira: DadosPredio(tamanho: 2, vida: 200, custo: Custo(madeira: 60), tempo: 10),
  TipoPredio.balista: DadosPredio(
    tamanho: 1,
    vida: 260,
    custo: Custo(madeira: 100, ouro: 60),
    tempo: 14,
    ataque: 12,
    alcance: 7,
    recarga: 2.2,
    contra: {
      TipoUnidade.catapulta: 3.5,
      TipoUnidade.cavaleiro: 1.5,
      TipoUnidade.barco: 2.5,
      TipoUnidade.navio: 2.5,
      TipoUnidade.tanque: 3,
    },
  ),
  TipoPredio.poco: DadosPredio(tamanho: 1, vida: 150, custo: Custo(madeira: 30, ouro: 15), tempo: 6),
  TipoPredio.quartelGeneral: DadosPredio(tamanho: 2, vida: 900, custo: Custo(madeira: 160, ouro: 80), tempo: 22),
  TipoPredio.porto: DadosPredio(tamanho: 2, vida: 500, custo: Custo(madeira: 150), tempo: 18),
  TipoPredio.eolica: DadosPredio(tamanho: 1, vida: 200, custo: Custo(madeira: 90, ouro: 60), tempo: 14),
  TipoPredio.estacaoAgua: DadosPredio(
    tamanho: 2,
    vida: 380,
    custo: Custo(madeira: 140, ouro: 80),
    tempo: 20,
    populacao: populacaoDaAgua,
  ),
  TipoPredio.usinaSolar: DadosPredio(tamanho: 2, vida: 260, custo: Custo(madeira: 100, ouro: 160), tempo: 22),
};

// ---- Fogo ----
/// Fogo novo começa com esta força (0 a 1) e cresce [fogoCresce] por segundo até 1.
const fogoInicial = 0.35, fogoCresce = 0.05;

/// Prédio em chamas perde esta parte da vida máxima por segundo (com o fogo no máximo).
const danoDoIncendio = 0.022;

/// Chance por segundo (com o fogo no máximo) de pular para cada prédio encostado.
const fogoEspalha = 0.12;

/// Quanto de fogo um aldeão apaga por segundo; perto de um poço ([raioDoPoco]) apaga [aguaDoPoco] vezes mais.
const apagaPorAldeao = 0.09, aguaDoPoco = 2.5, raioDoPoco = 7.0;

/// Soldado do jogador parado tanto tempo dentro da cidade (até [raioDaCidade] do Centro) volta ao QG.
const recolherDepoisDe = 5.0, raioDaCidade = 12.0;

/// Soldado inimigo parado na vila dele só aparece quando um dos seus chega a esta distância.
const distanciaParaVer = 7.0;

/// Quantos soldados cabem num Quartel General.
const vagasDoQuartelGeneral = 30;

/// Soldados guardados saem para defender quando um inimigo chega a esta distância do QG ou do Centro.
const alertaDoQuartelGeneral = 8.0;

/// Onde cada recurso pode ser entregue além do Centro da Vila (a mina também recebe o ouro dos aldeões).
const Map<TipoPredio, Recurso> depositoDe = {TipoPredio.madeireira: Recurso.madeira, TipoPredio.mina: Recurso.ouro};

/// Prédios em que um aldeão trabalha sem fim (fazenda dá comida, viveiro dá madeira).
const Map<TipoPredio, Recurso> producaoDoPredio = {
  TipoPredio.fazenda: Recurso.comida,
  TipoPredio.viveiro: Recurso.madeira,
};

/// Ouro por segundo que a mina tira do veio encostado e que o mercado rende com o comércio.
const ouroDaMina = 0.45, ouroDoMercado = 0.12;

/// Mercado: quanto ouro valem 100 de comida ou madeira no começo, e quanto o preço anda a cada venda ou compra.
/// Parte do custo de um prédio inimigo que se leva ao derrubá-lo.
const parteDoSaque = 0.4;

/// Parte do preço paga na venda com a tecnologia comércio.
const parteDaVendaComComercio = 0.9;

const precoInicial = 100.0, passoDoPreco = 6.0, precoMinimo = 25.0, precoMaximo = 300.0;

/// Quem vende recebe esta parte do preço (a diferença é o lucro do mercador).
const parteDaVenda = 0.8;

/// Experiência de soldado para cada nível (0 recruta, 1 veterano, 2 elite, 3 herói).
const experienciaDoNivel = [0.0, 4.0, 10.0, 20.0];

/// Cada nível dá +15% de ataque e de vida.
const bonusPorNivel = 0.15;

/// O que cada prédio treina.
const Map<TipoPredio, List<TipoUnidade>> treinaEm = {
  TipoPredio.centro: [TipoUnidade.aldeao],
  TipoPredio.porto: [TipoUnidade.barco, TipoUnidade.navio],
  TipoPredio.quartel: [
    TipoUnidade.guerreiro,
    TipoUnidade.arqueiro,
    TipoUnidade.cavaleiro,
    TipoUnidade.catapulta,
    TipoUnidade.tanque,
  ],
};

/// Coleta por segundo de um aldeão.
double taxaDeColeta(Recurso r, {bool fazenda = false}) => fazenda
    ? (r == Recurso.madeira ? 0.6 : 0.9)
    : switch (r) {
        Recurso.comida => 0.9,
        Recurso.madeira => 0.75,
        Recurso.ouro => 0.6,
      };

/// Quanto um aldeão carrega antes de voltar ao Centro da Vila.
const cargaMaxima = 10.0;

/// População máxima.
const populacaoMaxima = 50;

/// No modo livre o teto é maior (as casas ainda são necessárias: cada uma dá 5 de população).
const populacaoMaximaDoLivre = 80;

/// Modo livre, para o celular não travar: cada reino tem no máximo estes prédios (muros e armadilhas contam)...
const maximoDePrediosDoLivre = 120;

/// ...e o mundo todo (todos os reinos e os bichos) comporta no máximo esta gente viva; passou disso ninguém treina.
const maximoDeGenteNoMundo = 240;

/// Distância em que soldados parados enxergam e atacam sozinhos.
const visao = 6.0;
