/// Tipos e números do jogo (custos, vida, ataque). Tempo em segundos de jogo; distâncias em casas do mapa.
library;

enum Lado {
  jogador,
  vermelho,
  laranja,
  roxo;

  bool get inimigo => this != Lado.jogador;
}

enum Recurso { comida, madeira, ouro }

/// O que existe no mapa para coletar.
enum TipoFonte {
  arvore(Recurso.madeira, 70),
  frutas(Recurso.comida, 150),
  mina(Recurso.ouro, 250);

  const TipoFonte(this.recurso, this.quantidade);
  final Recurso recurso;
  final int quantidade;
}

enum TipoUnidade { aldeao, guerreiro, arqueiro, cavaleiro, catapulta }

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
}

/// Melhorias pesquisadas na ferraria (valem para o lado todo, até o fim da partida).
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
  ferramentas(Custo(comida: 80, madeira: 80), 25);

  const Tecnologia(this.custo, this.tempo);
  final Custo custo;
  final double tempo;
}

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
  });

  final int tamanho, populacao;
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
  TipoPredio.madeireira: DadosPredio(tamanho: 2, vida: 200, custo: Custo(madeira: 60), tempo: 10),
};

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
  TipoPredio.quartel: [TipoUnidade.guerreiro, TipoUnidade.arqueiro, TipoUnidade.cavaleiro, TipoUnidade.catapulta],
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

/// Distância em que soldados parados enxergam e atacam sozinhos.
const visao = 6.0;
