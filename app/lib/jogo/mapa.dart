/// Quem manda num território.
enum Dono {
  jogador,
  vermelho,
  laranja,
  neutro;

  bool get inimigo => this == vermelho || this == laranja;
}

/// Tipos de território. O castelo é a capital: perder o castelo é perder o reino.
enum Tipo {
  aldeia,
  fazenda,
  castelo;

  /// Tropas novas por turno no nível 1.
  int get producaoBase => switch (this) {
    Tipo.aldeia => 1,
    Tipo.fazenda => 0,
    Tipo.castelo => 2,
  };

  /// Ouro por turno no nível 1.
  int get rendaBase => switch (this) {
    Tipo.aldeia => 1,
    Tipo.fazenda => 3,
    Tipo.castelo => 2,
  };

  /// Defesa extra (muralhas): somada às tropas quando alguém ataca.
  int get defesaBase => switch (this) {
    Tipo.aldeia => 0,
    Tipo.fazenda => 0,
    Tipo.castelo => 2,
  };
}

/// Um território do mapa. [x] e [y] vão de 0 a 1 (a tela estica para o tamanho que tiver).
class Terra {
  Terra({
    required this.id,
    required this.x,
    required this.y,
    required this.tipo,
    required this.dono,
    required this.tropas,
    this.nivel = 1,
  });

  final int id;
  final double x;
  final double y;
  final Tipo tipo;
  Dono dono;
  int tropas;

  /// 1 a 3. Evoluir aumenta tropas, ouro e defesa.
  int nivel;

  /// Já agiu neste turno (atacou, moveu ou recebeu tropas que marcharam).
  bool cansada = false;

  static const nivelMaximo = 3;

  int get producao => tipo.producaoBase + (nivel - 1);
  int get renda => tipo.rendaBase + (nivel - 1);
  int get bonusDefesa => tipo.defesaBase + (nivel - 1);

  /// Força para segurar um ataque.
  int get defesa => tropas + bonusDefesa;

  /// Quantas tropas saem num ataque ou marcha (sempre fica 1 tomando conta).
  int get podeEnviar => tropas > 1 ? tropas - 1 : 0;

  /// Tropas que saem: todas menos uma, ou a metade.
  int enviar({bool metade = false}) => metade ? (tropas > 1 ? tropas ~/ 2 : 0) : podeEnviar;

  Terra copia() => Terra(id: id, x: x, y: y, tipo: tipo, dono: dono, tropas: tropas, nivel: nivel)..cansada = cansada;

  @override
  String toString() => 'Terra($id ${tipo.name} ${dono.name} $tropas n$nivel)';
}

/// Territórios ligados por estradas.
class Mapa {
  Mapa(this.terras, List<(int, int)> estradas)
    : estradas = [for (final (a, b) in estradas) a < b ? (a, b) : (b, a)],
      _vizinhos = {for (final t in terras) t.id: <int>{}} {
    for (final (a, b) in this.estradas) {
      _vizinhos[a]!.add(b);
      _vizinhos[b]!.add(a);
    }
  }

  final List<Terra> terras;
  final List<(int, int)> estradas;
  final Map<int, Set<int>> _vizinhos;

  Terra operator [](int id) => terras[id];

  Iterable<Terra> vizinhos(int id) => _vizinhos[id]!.map((v) => terras[v]);

  bool ligados(int a, int b) => _vizinhos[a]!.contains(b);

  Iterable<Terra> doDono(Dono d) => terras.where((t) => t.dono == d);

  Terra? castelo(Dono d) {
    for (final t in terras) {
      if (t.tipo == Tipo.castelo && t.dono == d) return t;
    }
    return null;
  }

  /// Todos os territórios alcançáveis a partir do primeiro (o mapa precisa ser conexo).
  bool get conexo {
    if (terras.isEmpty) return true;
    final vistos = <int>{0};
    final fila = [0];
    while (fila.isNotEmpty) {
      for (final v in _vizinhos[fila.removeLast()]!) {
        if (vistos.add(v)) fila.add(v);
      }
    }
    return vistos.length == terras.length;
  }

  /// Distância em estradas de cada território até o mais próximo que cumpre [alvo].
  Map<int, int> distancias(bool Function(Terra) alvo) {
    final dist = <int, int>{};
    final fila = <int>[];
    for (final t in terras) {
      if (alvo(t)) {
        dist[t.id] = 0;
        fila.add(t.id);
      }
    }
    for (var i = 0; i < fila.length; i++) {
      final atual = fila[i];
      for (final v in _vizinhos[atual]!) {
        if (!dist.containsKey(v)) {
          dist[v] = dist[atual]! + 1;
          fila.add(v);
        }
      }
    }
    return dist;
  }

  Mapa copia() => Mapa([for (final t in terras) t.copia()], estradas);
}
