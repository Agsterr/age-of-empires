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

enum TipoPredio { centro, casa, fazenda, quartel, torre }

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
};

/// O que cada prédio treina.
const Map<TipoPredio, List<TipoUnidade>> treinaEm = {
  TipoPredio.centro: [TipoUnidade.aldeao],
  TipoPredio.quartel: [TipoUnidade.guerreiro, TipoUnidade.arqueiro, TipoUnidade.cavaleiro, TipoUnidade.catapulta],
};

/// Coleta por segundo de um aldeão.
double taxaDeColeta(Recurso r, {bool fazenda = false}) => fazenda
    ? 0.9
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
