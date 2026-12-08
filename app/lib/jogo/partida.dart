import 'mapa.dart';

enum Estado { emAndamento, vitoria, derrota }

/// Algo que um reino faz na sua vez.
sealed class Acao {
  const Acao();
}

/// Mandar tropas de [de] para [para]: se for seu, é marcha; se não, é ataque.
/// Vão todas menos uma, ou só a [metade].
class Marchar extends Acao {
  const Marchar(this.de, this.para, {this.metade = false});
  final int de;
  final int para;
  final bool metade;

  @override
  bool operator ==(Object other) => other is Marchar && other.de == de && other.para == para && other.metade == metade;
  @override
  int get hashCode => Object.hash(de, para, metade);
  @override
  String toString() => 'Marchar($de → $para${metade ? ' metade' : ''})';
}

/// Gastar ouro para ganhar tropas num território seu.
class Treinar extends Acao {
  const Treinar(this.terra);
  final int terra;

  @override
  bool operator ==(Object other) => other is Treinar && other.terra == terra;
  @override
  int get hashCode => terra.hashCode;
  @override
  String toString() => 'Treinar($terra)';
}

/// Gastar ouro para subir o nível de um território seu.
class Evoluir extends Acao {
  const Evoluir(this.terra);
  final int terra;

  @override
  bool operator ==(Object other) => other is Evoluir && other.terra == terra;
  @override
  int get hashCode => terra.hashCode;
  @override
  String toString() => 'Evoluir($terra)';
}

/// O que vai acontecer se mandar as tropas (aparece antes de confirmar o ataque).
class Previsao {
  const Previsao({required this.enviadas, required this.defesa, required this.ataque});

  final int enviadas;
  final int defesa;

  /// `false` quando é marcha para um território seu.
  final bool ataque;

  bool get conquista => ataque && enviadas > defesa;

  /// Tropas que ficam no território de destino depois.
  int restantes(int tropasDestino) => !ataque
      ? tropasDestino + enviadas
      : conquista
      ? enviadas - defesa
      : (defesa - enviadas).clamp(0, tropasDestino);
}

/// Como terminou uma marcha (para a tela animar e o tutorial reagir).
class Resultado {
  const Resultado({required this.acao, required this.dono, this.conquistou = false, this.eliminou});

  final Acao acao;
  final Dono dono;
  final bool conquistou;

  /// Reino que perdeu o castelo nesta jogada.
  final Dono? eliminou;
}

/// Uma partida: o mapa, o ouro de cada reino, de quem é a vez e as regras.
class Partida {
  Partida({
    required this.mapa,
    required List<Dono> inimigos,
    int ouroInicial = 4,
    int? ouroJogador,
    Map<Dono, int>? ouro,
  }) : vivos = [Dono.jogador, ...inimigos],
       ouro = ouro ?? {Dono.jogador: ouroJogador ?? ouroInicial, for (final i in inimigos) i: ouroInicial};

  final Mapa mapa;

  /// Reinos ainda no jogo, na ordem em que jogam.
  final List<Dono> vivos;
  final Map<Dono, int> ouro;
  int turno = 1;
  Dono vez = Dono.jogador;
  Estado estado = Estado.emAndamento;

  static const custoTreino = 5;
  static const tropasTreino = 3;
  static const tropasMaximo = 99;
  static const tropasReforco = 5;

  /// Ouro para ir do nível [nivel] ao próximo.
  static int custoEvoluir(int nivel) => nivel == 1 ? 8 : 12;

  int ouroDe(Dono d) => ouro[d] ?? 0;

  /// Ouro que [d] ganha no começo de cada vez.
  int renda(Dono d) => mapa.doDono(d).fold(0, (s, t) => s + t.renda);

  bool get emAndamento => estado == Estado.emAndamento;

  Previsao previsao(int de, int para, {bool metade = false}) {
    final a = mapa[de];
    final b = mapa[para];
    final ataque = b.dono != a.dono;
    return Previsao(
      enviadas: a.enviar(metade: metade),
      defesa: ataque ? b.defesa : 0,
      ataque: ataque,
    );
  }

  bool podeMarchar(int de, int para) {
    if (!emAndamento) return false;
    final a = mapa[de];
    return a.dono == vez && !a.cansada && a.podeEnviar > 0 && de != para && mapa.ligados(de, para);
  }

  bool podeTreinar(int id) => emAndamento && mapa[id].dono == vez && ouroDe(vez) >= custoTreino;

  bool podeEvoluir(int id) {
    final t = mapa[id];
    return emAndamento && t.dono == vez && t.nivel < Terra.nivelMaximo && ouroDe(vez) >= custoEvoluir(t.nivel);
  }

  bool pode(Acao a) => switch (a) {
    Marchar(:final de, :final para) => podeMarchar(de, para),
    Treinar(:final terra) => podeTreinar(terra),
    Evoluir(:final terra) => podeEvoluir(terra),
  };

  /// Faz a ação de quem está na vez. Devolve `null` se não pode.
  Resultado? aplicar(Acao acao) {
    if (!pode(acao)) return null;
    switch (acao) {
      case Treinar(:final terra):
        ouro[vez] = ouroDe(vez) - custoTreino;
        _somar(mapa[terra], tropasTreino);
        return Resultado(acao: acao, dono: vez);
      case Evoluir(:final terra):
        final t = mapa[terra];
        ouro[vez] = ouroDe(vez) - custoEvoluir(t.nivel);
        t.nivel++;
        return Resultado(acao: acao, dono: vez);
      case Marchar(:final de, :final para, :final metade):
        return _marchar(acao, mapa[de], mapa[para], mapa[de].enviar(metade: metade));
    }
  }

  Resultado _marchar(Marchar acao, Terra a, Terra b, int n) {
    a.tropas -= n;
    a.cansada = true;
    if (b.dono == a.dono) {
      _somar(b, n);
      b.cansada = true;
      return Resultado(acao: acao, dono: a.dono);
    }
    final defesa = b.defesa;
    if (n <= defesa) {
      b.tropas = (defesa - n).clamp(0, b.tropas);
      return Resultado(acao: acao, dono: a.dono);
    }
    final antigo = b.dono;
    b
      ..dono = a.dono
      ..tropas = n - defesa
      ..cansada = true;
    Dono? eliminou;
    if (b.tipo == Tipo.castelo && antigo != Dono.neutro) {
      eliminou = antigo;
      _eliminar(antigo);
    }
    return Resultado(acao: acao, dono: a.dono, conquistou: true, eliminou: eliminou);
  }

  /// Quem perde o castelo sai do jogo: os territórios que sobraram ficam neutros.
  void _eliminar(Dono d) {
    vivos.remove(d);
    for (final t in mapa.doDono(d).toList()) {
      t.dono = Dono.neutro;
    }
    if (d == Dono.jogador) {
      estado = Estado.derrota;
    } else if (!vivos.any((v) => v.inimigo)) {
      estado = Estado.vitoria;
    }
  }

  void _somar(Terra t, int n) => t.tropas = (t.tropas + n).clamp(0, tropasMaximo);

  /// Passa a vez. Quem começa a vez recebe tropas novas e ouro. Devolve quem joga agora.
  Dono passarVez() {
    if (!emAndamento) return vez;
    for (final t in mapa.terras) {
      t.cansada = false;
    }
    final i = vivos.indexOf(vez);
    final proximo = vivos[(i + 1) % vivos.length];
    if (proximo == Dono.jogador || i < 0) turno++;
    vez = proximo;
    for (final t in mapa.doDono(vez)) {
      _somar(t, t.producao);
    }
    ouro[vez] = ouroDe(vez) + renda(vez);
    return vez;
  }

  // ---- Poderes (o estoque fica no Progresso; aqui só o efeito) ----

  /// Reforço: +5 tropas num território seu.
  bool reforcar(int id) {
    final t = mapa[id];
    if (!emAndamento || vez != Dono.jogador || t.dono != Dono.jogador) return false;
    _somar(t, tropasReforco);
    return true;
  }

  /// Catapulta: um território que não é seu perde metade das tropas.
  bool catapultar(int id) {
    final t = mapa[id];
    if (!emAndamento || vez != Dono.jogador || t.dono == Dono.jogador || t.tropas == 0) return false;
    t.tropas -= (t.tropas + 1) ~/ 2;
    return true;
  }

  /// Cópia completa (a segunda chance volta ao começo do turno).
  Partida copia() {
    final c = Partida(mapa: mapa.copia(), inimigos: const [], ouro: Map.of(ouro));
    c.vivos
      ..clear()
      ..addAll(vivos);
    return c
      ..turno = turno
      ..vez = vez
      ..estado = estado;
  }
}
