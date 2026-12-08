import 'dart:math';

import 'mapa.dart';
import 'partida.dart';

/// As quatro eras da campanha (10 fases cada).
enum Era { pedra, bronze, medieval, imperial }

/// O que a fase ensina pela primeira vez (o tutorial mostra uma dica).
enum Novidade { conquistar, treinar, fazendas, evoluir, poderes, metade, inimigoEsperto, doisInimigos, imperador }

class Fase {
  const Fase({
    required this.numero,
    required this.era,
    required this.nivelIa,
    required this.inimigos,
    required this.metaTurnos,
    required this.ouroInicial,
    this.novidades = const {},
    required this.criarMapa,
  });

  final int numero;
  final Era era;

  /// Nível da inteligência inimiga (0 a 3, veja [Robo]).
  final int nivelIa;
  final List<Dono> inimigos;

  /// Vencer até este turno vale 3 estrelas.
  final int metaTurnos;
  final int ouroInicial;
  final Set<Novidade> novidades;
  final Mapa Function() criarMapa;

  /// Fase dentro da era (1 a 10).
  int get numeroNaEra => (numero - 1) % fasesPorEra + 1;

  bool get chefe => numeroNaEra == fasesPorEra;

  /// Partida nova (mapa sempre igual para a mesma fase).
  Partida nova() =>
      Partida(mapa: criarMapa(), inimigos: inimigos, ouroInicial: ouroInicial ~/ 2, ouroJogador: ouroInicial);

  /// Estrelas pela rapidez: até a meta 3, até 1,5x a meta 2, depois 1.
  int estrelas(int turnos) {
    if (turnos <= metaTurnos) return 3;
    if (turnos <= metaTurnos + (metaTurnos + 1) ~/ 2) return 2;
    return 1;
  }

  /// Moedas da vitória (sem contar as estrelas).
  int get premio => 20 + era.index * 10 + (chefe ? 30 : 0);
}

const fasesPorEra = 10;

final List<Fase> todasAsFases = List.unmodifiable([
  for (var n = 1; n <= fasesPorEra * Era.values.length; n++) _fase(n),
]);

Fase faseNumero(int n) => todasAsFases[n - 1];

/// Mesma fase com outro mapa (usado só para procurar mapas equilibrados).
Fase faseComAjuste(int n, int ajuste) => _fase(n, ajuste: ajuste);

/// Ajuste da semente de cada fase (achado pela simulação em test/equilibrio_test.dart: o Conselheiro vence o mapa).
const ajusteSemente = [
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  43,
  0,
  0,
  1,
  0,
  0,
  0,
  0,
  0,
  2,
  4,
  1,
  1,
  0,
  0,
  7,
  0,
  2,
  2,
  0,
  3,
  0,
  3,
  4,
  0,
  3,
  1,
  0,
  1,
  0,
  1, //
];

/// Turnos para 3 estrelas: quanto o Conselheiro (robô nível 3) leva para vencer cada fase (mesma simulação).
const metaSimulada = [
  6,
  10,
  4,
  5,
  4,
  6,
  11,
  6,
  6,
  7,
  7,
  7,
  7,
  7,
  8,
  8,
  10,
  13,
  9,
  6,
  10,
  9,
  13,
  11,
  12,
  14,
  11,
  11,
  13,
  12,
  11,
  13,
  5,
  15, //
  14, 7, 16, 19, 13, 13,
];

Fase _fase(int n, {int? ajuste}) {
  final era = Era.values[(n - 1) ~/ fasesPorEra];
  final k = (n - 1) % fasesPorEra; // 0..9 dentro da era
  if (n == 1) return _faseUm();
  if (n == 2) return _faseDois();

  final novidades = <Novidade>{
    if (n == 3) Novidade.fazendas,
    if (n == 4) Novidade.evoluir,
    if (n == 5) Novidade.poderes,
    if (n == 6) Novidade.metade,
    if (n == 11) Novidade.inimigoEsperto,
    if (n == 23) Novidade.doisInimigos,
    if (n == 36) Novidade.imperador,
  };
  final nivelIa = switch (era) {
    Era.pedra => k < 6 ? 0 : 1,
    Era.bronze => k < 5 ? 1 : 2,
    Era.medieval => 2,
    Era.imperial => k < 5 ? 2 : 3,
  };
  final dois = (era == Era.medieval && k >= 2) || (era == Era.imperial && k >= 3);
  final inimigos = [Dono.vermelho, if (dois) Dono.laranja];
  final (cols, rows) = switch (era) {
    Era.pedra => k < 5 ? (3, 4) : (4, 4),
    Era.bronze => k < 5 ? (4, 5) : (4, 5),
    Era.medieval => dois ? (5, 5) : (4, 5),
    Era.imperial => (5, 6),
  };
  final chefe = k == fasesPorEra - 1;
  final cfg = _Config(
    semente: n * 7919 + 13 + (ajuste ?? (n <= ajusteSemente.length ? ajusteSemente[n - 1] : 0)) * 104729,
    cols: cols,
    rows: rows,
    inimigos: inimigos,
    tropasJogador: 9 + era.index * 2,
    tropasInimigo: 3 + era.index + k ~/ 3 + (chefe ? 3 : 0),
    neutroMin: 1 + era.index ~/ 2,
    neutroMax: 3 + era.index + k ~/ 4,
    fazendas: n >= 3,
    aldeiaExtraInimiga: era.index >= 2 || chefe,
  );
  return Fase(
    numero: n,
    era: era,
    nivelIa: nivelIa,
    inimigos: inimigos,
    metaTurnos: metaSimulada[n - 1],
    ouroInicial: 8 + era.index * 2,
    novidades: novidades,
    criarMapa: () => _gerar(cfg),
  );
}

/// Fase 1 (tutorial): castelo, duas aldeias e o castelo vermelho.
Fase _faseUm() => Fase(
  numero: 1,
  era: Era.pedra,
  nivelIa: 0,
  inimigos: const [Dono.vermelho],
  metaTurnos: 3,
  ouroInicial: 0,
  novidades: const {Novidade.conquistar},
  criarMapa: () => Mapa(
    [
      Terra(id: 0, x: 0.5, y: 0.86, tipo: Tipo.castelo, dono: Dono.jogador, tropas: 10),
      Terra(id: 1, x: 0.22, y: 0.52, tipo: Tipo.aldeia, dono: Dono.neutro, tropas: 2),
      Terra(id: 2, x: 0.78, y: 0.56, tipo: Tipo.aldeia, dono: Dono.neutro, tropas: 3),
      Terra(id: 3, x: 0.5, y: 0.16, tipo: Tipo.castelo, dono: Dono.vermelho, tropas: 2),
    ],
    const [(0, 1), (0, 2), (1, 3), (2, 3)],
  ),
);

/// Fase 2: treinar com ouro. Um caminho só, o inimigo mais forte que as suas tropas.
Fase _faseDois() => Fase(
  numero: 2,
  era: Era.pedra,
  nivelIa: 0,
  inimigos: const [Dono.vermelho],
  metaTurnos: 5,
  ouroInicial: 10,
  novidades: const {Novidade.treinar},
  criarMapa: () => Mapa(
    [
      Terra(id: 0, x: 0.5, y: 0.88, tipo: Tipo.castelo, dono: Dono.jogador, tropas: 6),
      Terra(id: 1, x: 0.2, y: 0.66, tipo: Tipo.aldeia, dono: Dono.neutro, tropas: 2),
      Terra(id: 2, x: 0.8, y: 0.66, tipo: Tipo.aldeia, dono: Dono.neutro, tropas: 2),
      Terra(id: 3, x: 0.5, y: 0.45, tipo: Tipo.aldeia, dono: Dono.neutro, tropas: 6),
      Terra(id: 4, x: 0.18, y: 0.22, tipo: Tipo.aldeia, dono: Dono.neutro, tropas: 3),
      Terra(id: 5, x: 0.6, y: 0.13, tipo: Tipo.castelo, dono: Dono.vermelho, tropas: 3),
    ],
    const [(0, 1), (0, 2), (0, 3), (1, 3), (2, 3), (3, 4), (3, 5), (4, 5)],
  ),
);

class _Config {
  const _Config({
    required this.semente,
    required this.cols,
    required this.rows,
    required this.inimigos,
    required this.tropasJogador,
    required this.tropasInimigo,
    required this.neutroMin,
    required this.neutroMax,
    required this.fazendas,
    required this.aldeiaExtraInimiga,
  });

  final int semente;
  final int cols;
  final int rows;
  final List<Dono> inimigos;
  final int tropasJogador;
  final int tropasInimigo;
  final int neutroMin;
  final int neutroMax;
  final bool fazendas;
  final bool aldeiaExtraInimiga;
}

/// Gera o mapa de uma fase: grade com buracos, posições tortas e estradas sem cruzar.
Mapa _gerar(_Config c) {
  final r = Random(c.semente);
  final celJogador = (c.cols ~/ 2, c.rows - 1);
  final celInimigos = c.inimigos.length == 1 ? [(c.cols ~/ 2, 0)] : [(0, 0), (c.cols - 1, 0)];
  final fixas = {celJogador, ...celInimigos};

  for (var tentativa = 0; ; tentativa++) {
    // 1. Células (com ~18% de buracos, nunca onde ficam os castelos).
    final celulas = <(int, int)>[];
    for (var y = 0; y < c.rows; y++) {
      for (var x = 0; x < c.cols; x++) {
        if (fixas.contains((x, y)) || r.nextDouble() > 0.18) celulas.add((x, y));
      }
    }
    final indice = {for (var i = 0; i < celulas.length; i++) celulas[i]: i};

    // 2. Estradas: vizinhos de lado e de cima/baixo; às vezes uma diagonal (só uma por quadrado, não cruza).
    final estradas = <(int, int)>[];
    for (final (x, y) in celulas) {
      final a = indice[(x, y)]!;
      final direita = indice[(x + 1, y)];
      final baixo = indice[(x, y + 1)];
      if (direita != null && r.nextDouble() > 0.12) estradas.add((a, direita));
      if (baixo != null && r.nextDouble() > 0.12) estradas.add((a, baixo));
      if (r.nextDouble() < 0.3) {
        final d1 = indice[(x + 1, y + 1)];
        if (d1 != null) estradas.add((a, d1));
      } else if (r.nextDouble() < 0.3) {
        final eu = indice[(x + 1, y)];
        final d2 = indice[(x, y + 1)];
        if (eu != null && d2 != null) estradas.add((eu, d2));
      }
    }

    // 3. Territórios.
    final terras = <Terra>[];
    for (var i = 0; i < celulas.length; i++) {
      final (x, y) = celulas[i];
      final jx = (r.nextDouble() - 0.5) * 0.26 + (y.isOdd ? 0.1 : -0.1);
      final jy = (r.nextDouble() - 0.5) * 0.22;
      final px = ((x + 0.5 + jx) / c.cols).clamp(0.0, 1.0);
      final py = ((y + 0.5 + jy) / c.rows).clamp(0.0, 1.0);
      final cel = (x, y);
      Dono dono = Dono.neutro;
      var tipo = Tipo.aldeia;
      var tropas = c.neutroMin + r.nextInt(c.neutroMax - c.neutroMin + 1);
      if (cel == celJogador) {
        dono = Dono.jogador;
        tipo = Tipo.castelo;
        tropas = c.tropasJogador;
      } else if (celInimigos.contains(cel)) {
        dono = c.inimigos[celInimigos.indexOf(cel)];
        tipo = Tipo.castelo;
        tropas = c.tropasInimigo;
      } else if (c.fazendas && r.nextDouble() < 0.22) {
        tipo = Tipo.fazenda;
        tropas = max(1, tropas - 1);
      }
      terras.add(Terra(id: i, x: px, y: py, tipo: tipo, dono: dono, tropas: tropas));
    }
    final mapa = Mapa(terras, estradas);
    if (!mapa.conexo) continue;
    // Castelos não podem ser vizinhos (nem do jogador, nem entre inimigos).
    final castelos = terras.where((t) => t.tipo == Tipo.castelo).toList();
    var perto = false;
    for (final a in castelos) {
      for (final b in castelos) {
        if (a.id < b.id && mapa.distancias((t) => t.id == a.id)[b.id]! < 3) perto = true;
      }
    }
    if (perto && tentativa < 200) continue;
    // Cada castelo precisa de pelo menos uma saída.
    if (castelos.any((t) => mapa.vizinhos(t.id).isEmpty)) continue;

    if (c.aldeiaExtraInimiga) {
      for (final d in c.inimigos) {
        final vizinha = mapa.vizinhos(mapa.castelo(d)!.id).where((t) => t.dono == Dono.neutro).firstOrNull;
        vizinha
          ?..dono = d
          ..tropas = max(2, vizinha.tropas);
      }
    }
    return mapa;
  }
}
