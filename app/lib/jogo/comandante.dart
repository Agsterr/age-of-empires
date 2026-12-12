import 'dart:math';

import 'mundo.dart';

/// O que o Leo sugere (e faz, se o jogador tocar em "Conselho").
enum Conselho {
  defender,
  incendio,
  obraParada,
  aldeoesParados,
  casa,
  aldeao,
  quartel,
  fazenda,
  madeireira,
  viveiro,
  vender,
  ferraria,
  pesquisar,
  ouro,
  treinar,
  atacar,
  juntar,
  tudoCerto,
  domar,

  /// Era Moderna: fazer energia (eólica ou usina solar) para o tanque e para treinar mais rápido.
  energia,

  /// Era Moderna: população no teto, fazer uma estação de água (mais gente e cura melhor).
  agua,

  /// Tanque inimigo chegando: balista (a arma antitanque) na frente da vila.
  antitanque,
}

/// Cérebro de um lado. Os reinos inimigos usam a cada segundo; o jogador usa no botão Conselho
/// (e os testes usam como "piloto automático" para provar que toda fase dá para vencer).
class Comandante {
  Comandante(
    this.lado, {
    this.nivel = 1,
    this.primeiroAtaque,
    this.intervalo = 60,
    this.onda = 3,
    this.crescimento = 2,
    this.tipos = const [TipoUnidade.guerreiro],
    this.renda = 0,
    this.aldeoesAlvo,
    this.torres = 0,
    this.economiaCompleta = false,
    this.ondaMaxima = 999,
    this.revida = false,
    this.incendeia = false,
  }) : _proximoAtaque = primeiroAtaque;

  /// Ataca pondo fogo na vila de vez em quando (modo livre).
  final bool incendeia;

  /// Maior grupo que manda de uma vez (no modo livre os ataques não crescem para sempre).
  final int ondaMaxima;

  /// Vizinho em paz que entra em guerra se os seus soldados chegarem perto da vila dele (modo livre).
  final bool revida;

  /// Já está em guerra com o jogador (atacou ou vai atacar).
  bool get emGuerra => _proximoAtaque != null;

  /// Faz madeireira e disputa as minas de ouro (modo livre).
  final bool economiaCompleta;

  final Lado lado;

  /// 0 = quase parado, 3 = imperador.
  final int nivel;

  /// Segundos até o primeiro ataque (null = nunca ataca).
  final double? primeiroAtaque;
  final double intervalo;
  int onda;
  final int crescimento;
  final List<TipoUnidade> tipos;

  /// Recursos extras por segundo (deixa o inimigo dos níveis altos mais rico).
  final double renda;
  final int? aldeoesAlvo;
  final int torres;

  double? _proximoAtaque;

  /// Quem foi no último ataque e quantos eram (para recuar se a briga estiver perdida; não é salvo).
  List<int> _grupo = [];
  int _grupoInicial = 0;
  // Cada reino pensa num momento diferente do segundo (não pesam todos no mesmo quadro).
  late double _pensar = lado.index * 0.29;
  int _tipo = 0;
  int ataques = 0;

  /// O que muda durante a partida (para salvar e continuar).
  /// Reino novo do modo livre: jeito e geração (para refazer o mesmo cérebro ao continuar a partida).
  (Jeito?, int)? origem;

  Map<String, Object?> salvar() => {
    'onda': onda,
    'proximoAtaque': _proximoAtaque,
    'tipo': _tipo,
    'ataques': ataques,
    if (origem case (final j, final g)) ...{'jeito': j?.index, 'geracao': g},
  };

  void restaurar(Map<String, Object?> j) {
    onda = j['onda'] as int;
    _proximoAtaque = (j['proximoAtaque'] as num?)?.toDouble();
    _tipo = j['tipo'] as int;
    ataques = j['ataques'] as int;
  }

  int get _metaDeAldeoes => aldeoesAlvo ?? const [4, 6, 9, 12][nivel.clamp(0, 3)];

  /// Modo livre: o reino não para de crescer (mais aldeões com o tempo, até [maximoDeAldeoesDoLivre]).
  static const maximoDeAldeoesDoLivre = 32;
  int _metaDoReino(Mundo m) =>
      economiaCompleta ? min(maximoDeAldeoesDoLivre, 8 + nivel * 2 + m.tempo ~/ 90) : _metaDeAldeoes;

  /// Exército que fica em casa: no modo livre cresce com o tempo (vizinho deixado em paz vira ameaça de verdade).
  int _exercitoEmCasa(Mundo m) =>
      economiaCompleta ? min(45, max(onda + 1 + nivel + m.tempo ~/ 150, _precisa + 3)) : onda + 1 + nivel;

  /// Quantos soldados o último alvo pedia (o exército em casa cresce até lá).
  int _precisa = 0;

  /// Força que defende o prédio [p]: soldados do dono perto, torres e balistas valem mais.
  static double _defesa(Mundo m, Predio p) {
    var f = 0.0;
    for (final u in m.unidadesDe(p.lado)) {
      if (u.soldado && p.distancia(u.x, u.y) < 10) f += 1;
    }
    for (final o in m.prediosDe(p.lado)) {
      if ((o.tipo == TipoPredio.torre || o.tipo == TipoPredio.balista) && o.distancia(p.cx, p.cy) < 8) f += 2;
    }
    return f;
  }

  /// Modo livre: ninguém é amigo. Ataca a vila mais fácil de tomar, seja do jogador ou de outro reino
  /// (perto, pouco defendida; vila que o jogador conquistou primeiro).
  Predio? _alvoMaisFraco(Mundo m) {
    final casa = m.centroDe(lado);
    Predio? melhor;
    var nota = double.infinity;
    for (final c in m.predios.values) {
      if (c.tipo != TipoPredio.centro || !m.hostis(lado, c.lado) || c.lado == Lado.natureza) continue;
      if (c.lado == Lado.jogador && m.emPaz.contains(lado)) continue;
      // Reino que acabou de chegar (ou eu mesmo recém-chegado): deixa crescer antes de brigar com outro reino.
      if (c.lado != Lado.jogador && (m.crescendo(c.lado) || m.crescendo(lado))) continue;
      final n =
          (casa == null ? 0 : casa.distancia(c.cx, c.cy) / 5) +
          _defesa(m, c) * 1.5 +
          (c.lado == Lado.jogador && c.conquistado ? 0 : 6);
      if (n < nota) {
        nota = n;
        melhor = c;
      }
    }
    return melhor ?? m.prediosDe(Lado.jogador).firstOrNull;
  }

  /// Chamado a cada passo do mundo.
  void passo(Mundo m, double dt) {
    if (renda > 0) {
      for (final r in Recurso.values) {
        m.estoque[lado]![r] = m.recurso(lado, r) + renda * dt * (r == Recurso.ouro ? 0.6 : 1);
      }
    }
    _pensar -= dt;
    if (_pensar > 0) return;
    _pensar = 1;
    pensar(m);
  }

  void pensar(Mundo m) {
    if (m.fim != Fim.emAndamento) return;
    final centro = m.centroDe(lado);
    if (centro == null) {
      m.atacarBase(lado);
      return;
    }
    if (revida && _proximoAtaque == null) {
      if (m.soldadosDe(Lado.jogador).any((u) => centro.distancia(u.x, u.y) < 9)) m.declararGuerra(lado);
      if (!m.emPaz.contains(lado)) _proximoAtaque = m.tempo + 45;
    }
    _defender(m, centro);
    _conferirRecuo(m);
    // Fogo na vila: os aldeões mais perto vão apagar.
    for (final p in m.prediosDe(lado).where((p) => p.queimando).toList()) {
      m.mandarApagar(p, n: 2);
    }
    _tentouObra = false;
    _economia(m, centro);
    _exercito(m);
    _atacar(m);
  }

  void _economia(Mundo m, Predio centro) {
    // Ninguém parado.
    for (final u in m.aldeoesDe(lado).where(m.ocioso).toList()) {
      m.aldeaoPara(lado, _recursoQueFalta(m));
      if (m.ocioso(u)) break;
    }
    final aldeoes = m.aldeoesDe(lado).length + centro.fila.length;
    if (aldeoes < _metaDoReino(m) && centro.fila.isEmpty) m.treinar(centro.id, TipoUnidade.aldeao);
    _obras(m);
    if (economiaCompleta) {
      // Sobra de comida ou madeira vira ouro no mercado (para pesquisar e para os soldados fortes).
      if (m.recurso(lado, Recurso.ouro) < 400) {
        for (final r in [Recurso.madeira, Recurso.comida]) {
          if (m.recurso(lado, r) > 800) m.vender(lado, r);
        }
      }
      _pesquisar(m);
    }
  }

  /// Ordem em que o reino do modo livre evolui: prédio e quantos aldeões precisa ter para fazer.
  static const _planoDoReino = [
    (TipoPredio.ferraria, 8),
    (TipoPredio.mercado, 9),
    (TipoPredio.armadilha, 9),
    (TipoPredio.centroPesquisa, 10),
    (TipoPredio.balista, 11),
    (TipoPredio.quartel, 13),
    (TipoPredio.armadilha, 13),
    (TipoPredio.buraco, 14),
    (TipoPredio.centroBatalha, 15),
    (TipoPredio.balista, 17),
    (TipoPredio.armadilha, 18),
    (TipoPredio.quartel, 20),
    (TipoPredio.buraco, 22),
    (TipoPredio.balista, 24),
  ];

  /// Modo livre: com a economia de pé, faz os prédios que faltam do plano, mais fazendas e mais torres.
  bool _crescer(Mundo m) {
    final aldeoes = m.aldeoesDe(lado).length;
    int quantos(TipoPredio t) => m.prediosDe(lado).where((p) => p.tipo == t).length;
    final feitos = <TipoPredio, int>{};
    for (final (tipo, precisa) in _planoDoReino) {
      feitos[tipo] = (feitos[tipo] ?? 0) + 1;
      if (aldeoes < precisa || quantos(tipo) >= feitos[tipo]!) continue;
      final frente = tipo == TipoPredio.quartel || tipo == TipoPredio.balista || armadilhas.contains(tipo);
      if (_construir(m, tipo, frente: frente)) return true;
    }
    // Fazendas para tanta gente (as frutas acabam).
    if (quantos(TipoPredio.fazenda) < (aldeoes * 0.3).ceil() && _construir(m, TipoPredio.fazenda)) return true;
    // Mais torres com o tempo.
    final torresQuer = min(6, torres + m.tempo ~/ 400);
    if (aldeoes >= 10 && quantos(TipoPredio.torre) < torresQuer && _construir(m, TipoPredio.torre, frente: true)) {
      return true;
    }
    return false;
  }

  /// Modo livre: pesquisa melhorias quando sobra recurso (o reino fica mais forte com o tempo).
  void _pesquisar(Mundo m) {
    for (final t in Tecnologia.values) {
      if (m.tem(lado, t) || m.prediosDe(lado).any((p) => p.pesquisa == t)) continue;
      if (t.requer != null && !m.tem(lado, t.requer!)) continue;
      // Guarda para aldeões e soldados: só pesquisa com folga.
      if (!Recurso.values.every((r) => m.recurso(lado, r) >= t.custo.de(r) + (t.custo.de(r) > 0 ? 100 : 0))) continue;
      final onde = m.prediosDe(lado).where((p) => p.tipo == t.onde && p.pronto && p.pesquisa == null).firstOrNull;
      if (onde != null && m.pesquisar(onde.id, t)) return;
    }
  }

  void _obras(Mundo m) {
    final obras = m.prediosDe(lado).where((p) => !p.pronto).length;
    // No modo livre o reino tem gente para tocar duas obras ao mesmo tempo.
    if (obras >= (economiaCompleta && m.aldeoesDe(lado).length >= 10 ? 2 : 1)) return;
    final pop = m.populacao(lado), limite = m.limitePopulacao(lado);
    final moderno = tipos.contains(TipoUnidade.tanque);
    int quantos(TipoPredio t) => m.prediosDe(lado).where((p) => p.tipo == t).length;
    if (pop >= limite - 2 && limite < m.tetoDe(lado)) {
      // Casas só até o teto de sempre; depois dele, só a água potável dá lugar para mais gente.
      if (limite < m.tetoDasCasas(lado) || !moderno) {
        _construir(m, TipoPredio.casa);
        return;
      }
    }
    if (moderno && pop >= limite - 2 && quantos(TipoPredio.estacaoAgua) < estacoesQueContam) {
      if (_construir(m, TipoPredio.estacaoAgua)) return;
    }
    final quarteis = quantos(TipoPredio.quartel);
    if (quarteis == 0 && m.aldeoesDe(lado).length >= 4) {
      _construir(m, TipoPredio.quartel);
      return;
    }
    // Era Moderna: sem energia não sai tanque. Primeiro a eólica; no modo livre, depois a usina solar.
    if (moderno && quarteis > 0) {
      final energia = quantos(TipoPredio.eolica) + 2 * quantos(TipoPredio.usinaSolar);
      if (energia == 0 && _construir(m, TipoPredio.eolica)) return;
      if (economiaCompleta && energia < 4 && m.aldeoesDe(lado).length >= 14) {
        if (_construir(m, energia.isEven ? TipoPredio.usinaSolar : TipoPredio.eolica)) return;
      }
    }
    // Mar entre o reino e o jogador: porto e barcos para poder atacar.
    if (_precisaBarco(m) && quarteis > 0) {
      final porto = m.prediosDe(lado).where((p) => p.tipo == TipoPredio.porto).firstOrNull;
      if (porto == null) {
        if (_construir(m, TipoPredio.porto)) return;
      } else if (porto.pronto && porto.fila.isEmpty) {
        final barcos = m.unidadesDe(lado).where((u) => u.transporte).length;
        final navios = m.unidadesDe(lado).where((u) => u.tipo == TipoUnidade.navio).length;
        if (barcos < 1 + nivel ~/ 2) {
          m.treinar(porto.id, TipoUnidade.barco);
        } else if (nivel >= 1 && navios < nivel) {
          // Navios de guerra para proteger a travessia.
          m.treinar(porto.id, TipoUnidade.navio);
        }
      }
    }
    // Modo livre com sobra de madeira: evolui (prédios novos, defesas) antes de mais fazendas e torres.
    if (economiaCompleta && m.recurso(lado, Recurso.madeira) >= 200 && _crescer(m)) return;
    if (_semFrutas(m)) {
      final fazendas = m.prediosDe(lado).where((p) => p.tipo == TipoPredio.fazenda).length;
      final querem = (m.aldeoesDe(lado).length * 0.4).ceil();
      if (fazendas < querem) {
        _construir(m, TipoPredio.fazenda);
        return;
      }
    }
    final torresFeitas = m.prediosDe(lado).where((p) => p.tipo == TipoPredio.torre).length;
    if (torresFeitas < torres && m.aldeoesDe(lado).length >= 6) {
      _construir(m, TipoPredio.torre, frente: true);
      return;
    }
    // No modo livre os reinos também fazem madeireira e disputam as minas de ouro.
    bool tem(TipoPredio t) => m.prediosDe(lado).any((p) => p.tipo == t);
    if (economiaCompleta && !tem(TipoPredio.madeireira) && m.aldeoesDe(lado).length >= 7) {
      if (_construir(m, TipoPredio.madeireira)) return;
    }
    if (economiaCompleta && !tem(TipoPredio.mina) && m.aldeoesDe(lado).length >= 8) {
      if (_construir(m, TipoPredio.mina)) return;
    }
    if (economiaCompleta) {
      _crescer(m);
    } else if (nivel >= 2 && quarteis == 1 && m.aldeoesDe(lado).length >= 12) {
      _construir(m, TipoPredio.quartel, frente: true);
    }
  }

  bool _precisaBarco(Mundo m) {
    final c = m.centroDe(lado), alvo = m.centroDe(Lado.jogador);
    return c != null && alvo != null && m.separados(c.cx, c.cy, alvo.cx, alvo.cy);
  }

  bool _semFrutas(Mundo m) {
    final c = m.centroDe(lado);
    if (c == null) return false;
    return !m.fontes.values.any((f) => f.tipo == TipoFonte.frutas && c.distancia(f.cx, f.cy) < 10);
  }

  /// Prédio que não coube (ou faltou recurso): só tenta de novo depois desse tempo.
  final _naoDeu = <TipoPredio, double>{};

  /// Já tentou uma obra neste pensamento (procurar lugar custa caro: uma por segundo).
  bool _tentouObra = false;

  bool _construir(Mundo m, TipoPredio tipo, {bool frente = false}) {
    if (_tentouObra || (_naoDeu[tipo] ?? -1) > m.tempo) return false;
    if (!m.podePagar(lado, dadosDoPredio[tipo]!.custo)) return false;
    _tentouObra = true;
    final p = m.lugarPara(lado, tipo, frente: frente);
    if (p == null) {
      _naoDeu[tipo] = m.tempo + 30;
      return false;
    }
    final quem = m.aldeaoMaisPerto(lado, p.x + 1.0, p.y + 1.0, menos: Recurso.comida);
    if (quem == null) return false;
    return m.construir(lado, tipo, p.x, p.y, construtores: [quem.id]) != null;
  }

  Recurso _recursoQueFalta(Mundo m) {
    final ouro = tipos.any((t) => dadosDaUnidade[t]!.custo.ouro > 0);
    m.pesos[lado] = {Recurso.comida: 0.45, Recurso.madeira: 0.35, Recurso.ouro: ouro ? 0.25 : 0.0};
    return m.recursoQueFalta(lado);
  }

  void _exercito(Mundo m) {
    if (tipos.isEmpty) return;
    for (final q in m.prediosDe(lado).where((p) => p.tipo == TipoPredio.quartel && p.pronto)) {
      if (q.fila.length >= 2) continue;
      // Guarda comida para aldeões enquanto a economia cresce.
      final aldeoes = m.aldeoesDe(lado).length;
      if (aldeoes < _metaDoReino(m) && m.recurso(lado, Recurso.comida) < 100) continue;
      // Exército em casa só até o tamanho do próximo ataque (mais um pouco para defender).
      final emCasa = m.soldadosDe(lado).where((s) => s.tarefa != Tarefa.atacarMovendo).length;
      if (emCasa >= _exercitoEmCasa(m)) continue;
      for (var i = 0; i < tipos.length; i++) {
        final t = tipos[(_tipo + i) % tipos.length];
        if (m.treinar(q.id, t)) {
          _tipo = (_tipo + i + 1) % tipos.length;
          break;
        }
      }
    }
  }

  void _defender(Mundo m, Predio centro) {
    final invasor = m.unidades.values
        .where(
          (u) =>
              m.hostis(u.lado, lado) &&
              (u.lado == Lado.jogador || u.bicho || !(m.crescendo(u.lado) || m.crescendo(lado))) &&
              m.prediosDe(lado).any((p) => p.distancia(u.x, u.y) < 6),
        )
        .firstOrNull;
    if (invasor == null) return;
    final perto = m.soldadosDe(lado).where((s) => s.tarefa == Tarefa.parado || s.tarefa == Tarefa.mover);
    m.moverPara(perto.map((s) => s.id).toList(), invasor.x, invasor.y, atacando: true);
  }

  /// Jeito de atacar, que muda a cada investida para o jogador não decorar (só no modo livre, contra o jogador):
  /// fogo (quem incendeia), depois saque dos aldeões, depois golpe nos prédios, depois ataque de frente.
  Estrategia? _taticaDoAtaque(Mundo m, Predio alvo) {
    if (incendeia && ataques.isOdd) return Estrategia.incendiar;
    if (!economiaCompleta || alvo.lado != Lado.jogador) return null;
    return switch (ataques % 3) {
      1 when m.aldeoesDe(Lado.jogador).length >= 4 => Estrategia.aldeoes,
      2 => Estrategia.predios,
      _ => null,
    };
  }

  /// Quem está perdendo a briga volta para casa em vez de morrer à toa (só no modo livre): se sobrou menos de 40%
  /// do grupo do ataque, os que restam recuam e o reino junta gente para a próxima.
  void _conferirRecuo(Mundo m) {
    if (_grupo.isEmpty) return;
    final vivos = _grupo.where((id) => m.unidades[id]?.soldado ?? false).toList();
    if (vivos.isEmpty || vivos.length >= _grupoInicial * 0.4 || _grupoInicial < 5) {
      if (vivos.isEmpty) _grupo = [];
      return;
    }
    m.recuar(lado, ids: vivos);
    _grupo = [];
    _proximoAtaque = m.tempo + intervalo;
  }

  void _atacar(Mundo m) {
    final quando = _proximoAtaque;
    if (quando == null || m.tempo < quando) return;
    final emCasa = m
        .soldadosDe(lado)
        .where((s) => s.tarefa != Tarefa.atacarMovendo && s.tarefa != Tarefa.atacar && s.tarefa != Tarefa.embarcar);
    final prontos = emCasa.length;
    final alvo = economiaCompleta
        ? _alvoMaisFraco(m)
        : (m.centroDe(Lado.jogador) ?? m.prediosDe(Lado.jogador).firstOrNull);
    if (alvo == null) return;
    // Modo livre: junta gente para vencer quem defende o alvo (não manda grupinho para morrer).
    final precisa = economiaCompleta ? max(onda, (_defesa(m, alvo) * 1.3).ceil()) : onda;
    if (prontos < precisa && m.tempo < quando + intervalo) return;
    if (prontos == 0) return;
    var grupo = emCasa.take(max(onda, precisa)).map((s) => s.id).toList();
    if (economiaCompleta && prontos < precisa * 0.7 && m.tempo - quando <= intervalo * 3) {
      // Sozinho é fraco demais: espera o exército crescer (cresce até [_precisa]); cansou de esperar, vai assim mesmo.
      _precisa = precisa;
      return;
    }
    final tatica = _taticaDoAtaque(m, alvo);
    if (tatica != null) {
      m.atacarCom(lado, tatica, ids: grupo);
    } else {
      m.moverPara(grupo, alvo.cx, alvo.cy, atacando: true);
    }
    if (economiaCompleta) {
      _grupo = grupo;
      _grupoInicial = grupo.length;
    }
    _precisa = 0;
    ataques++;
    onda = min(ondaMaxima, onda + crescimento);
    _proximoAtaque = m.tempo + intervalo;
  }
}

/// O Leo olha a partida do jogador e diz a coisa mais importante a fazer agora.
class Conselheiro {
  Conselheiro({this.aldeoesAlvo = 16});
  final int aldeoesAlvo;

  /// Ataca quando tem mais soldados que o inimigo (com folga).
  int exercitoParaAtacar(Mundo m) {
    final deles = m.unidades.values.where((u) => m.hostis(u.lado, lado) && u.soldado).length;
    final torres = m.predios.values.where((p) => m.hostis(p.lado, lado) && p.tipo == TipoPredio.torre).length;
    return max(4, (deles * 1.3).ceil() + 3 + torres * 2);
  }

  static const lado = Lado.jogador;

  /// Lobo selvagem perto da vila que dá para domesticar agora (comida, vaga de cão e ninguém já indo).
  Unidade? lobaPerto(Mundo m) {
    if (m.caesDe(lado) >= Mundo.maximoDeCaes || m.recurso(lado, Recurso.comida) < Mundo.comidaParaDomar) return null;
    if (m.aldeoesDe(lado).any((u) => u.tarefa == Tarefa.domesticar)) return null;
    return m.unidades.values
        .where((u) => u.bicho && u.tipo == TipoUnidade.lobo && m.prediosDe(lado).any((p) => p.distancia(u.x, u.y) < 14))
        .firstOrNull;
  }

  /// Quantos aldeões o Leo (e o Auto) quer: no modo livre cresce com o reino (cada Centro a mais, mais 8).
  int metaDeAldeoes(Mundo m) {
    if (!m.populacaoLivre) return aldeoesAlvo;
    final centros = m.prediosDe(lado).where((p) => p.tipo == TipoPredio.centro).length;
    return min(60, 24 + 8 * max(0, centros - 1));
  }

  /// O conselho mais importante agora.
  Conselho olhar(Mundo m) => todos(m).firstOrNull ?? Conselho.tudoCerto;

  /// Todos os conselhos que valem agora, do mais importante para o menos (o modo automático usa os que estão ligados).
  Iterable<Conselho> todos(Mundo m) sync* {
    ajustarPesos(m);
    final centro = m.centroDe(lado);
    if (centro == null) return;
    final invasores = m.unidades.values.where(
      (u) => m.hostis(u.lado, lado) && m.prediosDe(lado).any((p) => p.distancia(u.x, u.y) < 6),
    );
    final soldados = m.exercitoDe(lado).toList();
    // Só lobos chegando: o Leo sugere domesticar antes de mandar matar.
    final lobo = lobaPerto(m);
    if (lobo != null && invasores.every((u) => u.bicho && u.tipo == TipoUnidade.lobo)) yield Conselho.domar;
    if (invasores.isNotEmpty && soldados.any((s) => s.tarefa == Tarefa.parado || s.tarefa == Tarefa.mover)) {
      yield Conselho.defender;
    }
    if (m.prediosDe(lado).any((p) => p.queimando && !_apagando(m, p))) yield Conselho.incendio;
    final obras = m.prediosDe(lado).where((p) => !p.pronto).toList();
    if (tanqueChegando(m) && obras.every((o) => o.tipo != TipoPredio.balista)) yield Conselho.antitanque;
    if (obras.any((o) => !m.unidades.values.any((u) => u.tarefa == Tarefa.construir && u.alvo == o.id))) {
      yield Conselho.obraParada;
    }
    bool paga(TipoPredio t) => m.podePagar(lado, dadosDoPredio[t]!.custo) && m.prediosLiberados.contains(t);
    // Acabou a comida do mapa: fazenda (uma para cada aldeão que deveria estar na comida).
    final semComida = m.fonteMaisPerto(lado, Recurso.comida) == null;
    final fazendas = m.prediosDe(lado).where((p) => p.tipo == TipoPredio.fazenda).length;
    final querFazendas = (m.aldeoesDe(lado).length * (m.pesos[lado]![Recurso.comida]! + 0.05)).ceil();
    if (semComida && fazendas < querFazendas && paga(TipoPredio.fazenda) && obras.isEmpty) yield Conselho.fazenda;
    if (m.aldeoesDe(lado).any(m.ocioso) && Recurso.values.any((r) => m.fonteMaisPerto(lado, r) != null)) {
      yield Conselho.aldeoesParados;
    }
    if (lobo != null) yield Conselho.domar;
    final pop = m.populacao(lado), limite = m.limitePopulacao(lado);
    final casaEmObra = obras.any((p) => p.tipo == TipoPredio.casa);
    if (pop >= limite - 1 && limite < m.tetoDasCasas(lado) && !casaEmObra && paga(TipoPredio.casa)) {
      yield Conselho.casa;
    }
    // Era Moderna: casas já no teto, a estação de água dá lugar para mais gente.
    final estacoes = m.prediosDe(lado).where((p) => p.tipo == TipoPredio.estacaoAgua).length;
    if (pop >= limite - 1 &&
        limite >= m.tetoDasCasas(lado) &&
        estacoes < estacoesQueContam &&
        paga(TipoPredio.estacaoAgua) &&
        obras.isEmpty) {
      yield Conselho.agua;
    }
    final aldeoes = m.aldeoesDe(lado).length + centro.fila.length;
    if (aldeoes < metaDeAldeoes(m) && centro.fila.isEmpty && pop < limite && m.recurso(lado, Recurso.comida) >= 50) {
      yield Conselho.aldeao;
    }
    // Modo livre: falta gente no ouro (pouco ouro guardado puxa mais aldeões para as minas).
    if (m.populacaoLivre && m.pesos[lado]![Recurso.ouro]! > 0 && m.fonteMaisPerto(lado, Recurso.ouro) != null) {
      final ofi = m.oficios(lado);
      final total = Recurso.values.fold(0, (n, r) => n + ofi[r]!);
      if (total >= 4 && ofi[Recurso.ouro]! < (total * m.pesos[lado]![Recurso.ouro]!).round()) yield Conselho.ouro;
    }
    final lenhadores = m.aldeoesDe(lado).where((u) => u.oficio == Recurso.madeira && u.tarefa == Tarefa.coletar);
    final arvore = m.fonteMaisPerto(lado, Recurso.madeira);
    final pertoDaArvore = arvore == null ? null : m.fontes[arvore];
    bool tem(TipoPredio t) => m.prediosDe(lado).any((p) => p.tipo == t);
    // Bosque longe do Centro: madeireira perto dele (os aldeões andam menos).
    if (!tem(TipoPredio.madeireira) &&
        lenhadores.length >= 3 &&
        pertoDaArvore != null &&
        centro.distancia(pertoDaArvore.cx, pertoDaArvore.cy) > 6 &&
        paga(TipoPredio.madeireira) &&
        obras.isEmpty) {
      yield Conselho.madeireira;
    }
    // Acabaram as árvores: plantar (viveiro).
    final viveiros = m.prediosDe(lado).where((p) => p.tipo == TipoPredio.viveiro).length;
    if (arvore == null && viveiros < 3 && paga(TipoPredio.viveiro) && obras.isEmpty) yield Conselho.viveiro;
    // Sobrando muito de um recurso e faltando ouro: vender no mercado.
    if (m.temPronto(lado, TipoPredio.mercado) &&
        m.recurso(lado, Recurso.ouro) < 150 &&
        [Recurso.comida, Recurso.madeira].any((r) => m.recurso(lado, r) >= 500)) {
      yield Conselho.vender;
    }
    final quartel = m.prediosDe(lado).any((p) => p.tipo == TipoPredio.quartel);
    final precisaExercito = m.objetivo != Objetivo.juntar || m.lados.length > 1;
    if (!quartel && precisaExercito && paga(TipoPredio.quartel) && obras.isEmpty) {
      yield Conselho.quartel;
    }
    // Era Moderna: sem energia o quartel não faz tanque (a eólica é barata, vem antes do exército).
    if (quartel &&
        precisaExercito &&
        m.unidadesLiberadas.contains(TipoUnidade.tanque) &&
        predioDeEnergia(m, nenhuma: true) != null &&
        obras.isEmpty) {
      yield Conselho.energia;
    }
    final q = m.prediosDe(lado).where((p) => p.tipo == TipoPredio.quartel && p.pronto).firstOrNull;
    final podeTreinar =
        q != null &&
        q.fila.length < 2 &&
        melhorSoldado(m, q) != null &&
        m.populacao(lado) < m.limitePopulacao(lado) &&
        m.cabeSoldado(lado);
    if (precisaExercito && podeTreinar && soldados.length < 4 + m.lados.length) yield Conselho.treinar;
    // Forja: ferraria pronta e parada, com dinheiro sobrando e o exército formado: pesquisar uma melhoria.
    // (O Leo não manda construir a ferraria: isso fica a gosto do jogador.)
    if (soldados.length >= 8 && invasores.isEmpty && tecnologiaParaPesquisar(m) != null) yield Conselho.pesquisar;
    // Exército formado e dinheiro sobrando: mais energia (treino e pesquisa mais rápidos).
    if (soldados.length >= 8 && invasores.isEmpty && obras.isEmpty && predioDeEnergia(m) != null) {
      yield Conselho.energia;
    }
    if (m.objetivo == Objetivo.juntar) {
      for (final e in m.meta.entries) {
        if (m.coletado[lado]![e.key]! < e.value && m.oficios(lado)[e.key]! < 3) {
          yield e.key == Recurso.ouro ? Conselho.ouro : Conselho.juntar;
          break;
        }
      }
    }
    final paraAtacar = exercitoParaAtacar(m);
    if (m.objetivo == Objetivo.destruir && soldados.length >= paraAtacar) {
      final emCasa = soldados.where((s) => s.tarefa != Tarefa.atacarMovendo && s.tarefa != Tarefa.atacar);
      if (emCasa.length >= paraAtacar ~/ 2) yield Conselho.atacar;
    }
    if (podeTreinar) yield Conselho.treinar;
    if (m.objetivo == Objetivo.juntar) yield Conselho.juntar;
  }

  bool _apagando(Mundo m, Predio p) => m.unidades.values.any((u) => u.tarefa == Tarefa.apagar && u.alvo == p.id);

  /// Prédio parado que pesquisa [t] (forja, centro de pesquisa ou de batalha).
  Predio? ondePesquisar(Mundo m, Tecnologia t) =>
      m.prediosDe(lado).where((p) => p.tipo == t.onde && p.pronto && p.pesquisa == null).firstOrNull;

  /// Melhoria que vale a pena pesquisar agora (prédio parado e dinheiro para ela).
  Tecnologia? tecnologiaParaPesquisar(Mundo m) {
    final tem = m.prediosDe(lado).map((p) => p.tipo).toSet();
    final ordem = [
      Tecnologia.armas,
      Tecnologia.armaduras,
      Tecnologia.ferramentas,
      Tecnologia.agricultura,
      Tecnologia.treinamento,
      if (tem.contains(TipoPredio.mina)) Tecnologia.mineracao,
      if (tem.contains(TipoPredio.mercado)) Tecnologia.comercio,
      Tecnologia.marcha,
      if (m.exercitoDe(lado).any((u) => u.dados.distancia)) Tecnologia.balistica,
      Tecnologia.disciplina,
      Tecnologia.engenharia,
      if (tem.contains(TipoPredio.torre)) Tecnologia.torres,
      if (tem.contains(TipoPredio.muro)) Tecnologia.muros,
    ];
    for (final t in ordem) {
      if (ondePesquisar(m, t) == null) continue;
      if (t.requer != null && !m.tem(lado, t.requer!)) continue;
      if (m.tem(lado, t) || m.prediosDe(lado).any((p) => p.pesquisa == t)) continue;
      // Guarda um pouco para os soldados: só pesquisa com folga.
      if (Recurso.values.every((r) => m.recurso(lado, r) >= t.custo.de(r) + (r == Recurso.comida ? 50 : 0))) return t;
    }
    return null;
  }

  /// Tanque inimigo a até 16 casas da vila, menos de 2 balistas e dinheiro para uma.
  bool tanqueChegando(Mundo m) {
    if (!m.prediosLiberados.contains(TipoPredio.balista)) return false;
    if (!m.podePagar(lado, dadosDoPredio[TipoPredio.balista]!.custo)) return false;
    if (m.prediosDe(lado).where((p) => p.tipo == TipoPredio.balista).length >= 2) return false;
    return m.unidades.values.any(
      (u) =>
          u.tipo == TipoUnidade.tanque &&
          m.hostis(u.lado, lado) &&
          m.prediosDe(lado).any((p) => p.distancia(u.x, u.y) < 16),
    );
  }

  /// Prédio de energia que vale fazer agora (usina solar quando já há energia e ela está liberada; senão eólica).
  /// Com [nenhuma], só quando a vila ainda não tem energia nem obra de energia. Até 4 de energia.
  TipoPredio? predioDeEnergia(Mundo m, {bool nenhuma = false}) {
    final feitos = m.prediosDe(lado).where((p) => energiaDo.containsKey(p.tipo));
    final energia = feitos.fold(0, (n, p) => n + energiaDo[p.tipo]!);
    if (nenhuma ? energia > 0 : energia >= 4) return null;
    for (final t in [if (energia > 0) TipoPredio.usinaSolar, TipoPredio.eolica]) {
      if (m.prediosLiberados.contains(t) && m.podePagar(lado, dadosDoPredio[t]!.custo)) return t;
    }
    return null;
  }

  /// Soldado que dá para pagar agora (o mais forte liberado).
  TipoUnidade? melhorSoldado(Mundo m, Predio quartel) {
    const ordem = [TipoUnidade.tanque, TipoUnidade.cavaleiro, TipoUnidade.arqueiro, TipoUnidade.guerreiro];
    final tipos = ordem.where((t) => m.unidadesLiberadas.contains(t)).toList();
    // Tanque: só com energia na vila, e no máximo um em cada três soldados.
    final tanques = m.exercitoDe(lado).where((s) => s.tipo == TipoUnidade.tanque).length;
    if (m.energia(lado) == 0 || tanques >= 1 + m.exercitoDe(lado).length ~/ 3) tipos.remove(TipoUnidade.tanque);
    // Mistura arqueiros com quem luta de perto.
    final arqueiros = m.exercitoDe(lado).where((s) => s.tipo == TipoUnidade.arqueiro).length;
    final perto = m.exercitoDe(lado).length - arqueiros;
    if (arqueiros > perto) tipos.remove(TipoUnidade.arqueiro);
    if (m.objetivo == Objetivo.destruir &&
        m.unidadesLiberadas.contains(TipoUnidade.catapulta) &&
        m.exercitoDe(lado).where((s) => s.tipo == TipoUnidade.catapulta).length < 2 &&
        m.exercitoDe(lado).length >= 6) {
      tipos.insert(0, TipoUnidade.catapulta);
    }
    for (final t in tipos) {
      if (m.podePagar(lado, dadosDaUnidade[t]!.custo)) return t;
    }
    return null;
  }

  /// Faz o que aconselhou. Devolve onde aconteceu (para a tela mostrar), se der.
  Point<double>? fazer(Mundo m, Conselho c) {
    final centro = m.centroDe(lado);
    if (centro == null) return null;
    switch (c) {
      case Conselho.incendio:
        final fogo = m.prediosDe(lado).where((p) => p.queimando).toList();
        for (final p in fogo) {
          m.mandarApagar(p);
        }
        return fogo.isEmpty ? null : Point(fogo.first.cx, fogo.first.cy);
      case Conselho.defender:
        final invasor = m.unidades.values
            .where(
              (u) =>
                  m.hostis(u.lado, lado) &&
                  (u.lado == Lado.jogador || u.bicho || !(m.crescendo(u.lado) || m.crescendo(lado))) &&
                  m.prediosDe(lado).any((p) => p.distancia(u.x, u.y) < 6),
            )
            .firstOrNull;
        if (invasor == null) return null;
        m.soltarTodos(lado);
        m.moverPara(m.soldadosDe(lado).map((s) => s.id).toList(), invasor.x, invasor.y, atacando: true);
        return Point(invasor.x, invasor.y);
      case Conselho.obraParada:
        for (final o in m.prediosDe(lado).where((p) => !p.pronto)) {
          if (m.unidades.values.any((u) => u.tarefa == Tarefa.construir && u.alvo == o.id)) continue;
          final quem = m.aldeaoMaisPerto(lado, o.cx, o.cy, menos: Recurso.comida);
          if (quem != null) m.mandar([quem.id], o.id);
          return Point(o.cx, o.cy);
        }
        return null;
      case Conselho.aldeoesParados:
        final parados = m.aldeoesDe(lado).where(m.ocioso).toList();
        for (final _ in parados) {
          final r = recursoQueFalta(m);
          if (!m.aldeaoPara(lado, r)) {
            for (final outro in Recurso.values) {
              if (outro != r && m.pesos[lado]![outro]! > 0 && m.aldeaoPara(lado, outro)) break;
            }
          }
        }
        return parados.isEmpty ? null : Point(parados.first.x, parados.first.y);
      case Conselho.pesquisar:
        final t = tecnologiaParaPesquisar(m);
        final onde = t == null ? null : ondePesquisar(m, t);
        if (t == null || onde == null) return null;
        m.pesquisar(onde.id, t);
        return Point(onde.cx, onde.cy);
      case Conselho.vender:
        final r = m.recurso(lado, Recurso.comida) >= m.recurso(lado, Recurso.madeira)
            ? Recurso.comida
            : Recurso.madeira;
        m.vender(lado, r);
        return m.prediosDe(lado).where((p) => p.tipo == TipoPredio.mercado).map((p) => Point(p.cx, p.cy)).firstOrNull;
      case Conselho.casa ||
          Conselho.quartel ||
          Conselho.fazenda ||
          Conselho.madeireira ||
          Conselho.viveiro ||
          Conselho.ferraria ||
          Conselho.agua ||
          Conselho.energia ||
          Conselho.antitanque:
        final energia = c == Conselho.energia ? predioDeEnergia(m) : null;
        if (c == Conselho.energia && energia == null) return null;
        final tipo = switch (c) {
          Conselho.energia => energia!,
          Conselho.antitanque => TipoPredio.balista,
          Conselho.agua => TipoPredio.estacaoAgua,
          Conselho.ferraria => TipoPredio.ferraria,
          Conselho.casa => TipoPredio.casa,
          Conselho.quartel => TipoPredio.quartel,
          Conselho.madeireira => TipoPredio.madeireira,
          Conselho.viveiro => TipoPredio.viveiro,
          _ => TipoPredio.fazenda,
        };
        final p = m.lugarPara(lado, tipo, frente: c == Conselho.antitanque);
        if (p == null) return null;
        final quem = m.aldeaoMaisPerto(lado, p.x + 1.0, p.y + 1.0, menos: Recurso.comida);
        final feito = m.construir(lado, tipo, p.x, p.y, construtores: [?quem?.id]);
        return feito == null ? null : Point(feito.cx, feito.cy);
      case Conselho.aldeao:
        m.treinar(centro.id, TipoUnidade.aldeao);
        return Point(centro.cx, centro.cy);
      case Conselho.ouro:
        m.aldeaoPara(lado, Recurso.ouro);
        return null;
      case Conselho.domar:
        final lobo = lobaPerto(m);
        if (lobo == null) return null;
        final quem = m.aldeaoMaisPerto(lado, lobo.x, lobo.y);
        if (quem != null) m.mandar([quem.id], lobo.id);
        return Point(lobo.x, lobo.y);
      case Conselho.juntar:
        final falta = m.meta.entries.where((e) => m.coletado[lado]![e.key]! < e.value).firstOrNull;
        m.aldeaoPara(lado, falta?.key ?? recursoQueFalta(m));
        return null;
      case Conselho.treinar:
        final q = m.prediosDe(lado).where((p) => p.tipo == TipoPredio.quartel && p.pronto).firstOrNull;
        if (q == null) return null;
        final t = melhorSoldado(m, q);
        if (t != null) m.treinar(q.id, t);
        return Point(q.cx, q.cy);
      case Conselho.atacar:
        m.atacarBase(lado);
        return null;
      case Conselho.tudoCerto:
        return null;
    }
  }

  /// Atualiza os pesos do jogador (ouro só quando serve para algo) e diz o que falta.
  Recurso recursoQueFalta(Mundo m) {
    ajustarPesos(m);
    return m.recursoQueFalta(lado);
  }

  static void ajustarPesos(Mundo m) {
    final ouro = m.unidadesLiberadas.any(
      (t) => t != TipoUnidade.aldeao && t != TipoUnidade.guerreiro && dadosDaUnidade[t]!.custo.ouro > 0,
    );
    final peso = {Recurso.comida: 0.45, Recurso.madeira: 0.38, Recurso.ouro: ouro ? 0.22 : 0.0};
    // Modo livre: com pouco ouro guardado e comida ou madeira sobrando, mais gente vai para as minas.
    if (ouro &&
        m.populacaoLivre &&
        m.recurso(lado, Recurso.ouro) < 200 &&
        (m.recurso(lado, Recurso.comida) >= 300 || m.recurso(lado, Recurso.madeira) >= 300)) {
      peso[Recurso.ouro] = 0.35;
    }
    if (m.objetivo == Objetivo.juntar) {
      for (final e in m.meta.entries) {
        if (m.coletado[lado]![e.key]! < e.value) peso[e.key] = peso[e.key]! + 0.3;
      }
    }
    m.pesos[lado] = peso;
  }
}

/// Ajudante que o jogador liga no botão "Auto": faz sozinho as partes que ele escolheu.
/// Usa os conselhos do Leo; atacar e defender continuam com o jogador.
class Automatico {
  bool aldeoes = false, construcoes = false, soldados = false;
  final _leo = Conselheiro();
  double _espera = 0;

  bool get ligado => aldeoes || construcoes || soldados;

  bool _pode(Conselho c) => switch (c) {
    Conselho.aldeao || Conselho.aldeoesParados || Conselho.ouro || Conselho.juntar || Conselho.vender => aldeoes,
    Conselho.casa ||
    Conselho.fazenda ||
    Conselho.quartel ||
    Conselho.obraParada ||
    Conselho.madeireira ||
    Conselho.viveiro ||
    Conselho.ferraria ||
    Conselho.agua ||
    Conselho.energia ||
    Conselho.antitanque => construcoes,
    Conselho.incendio => aldeoes || construcoes,
    Conselho.pesquisar => soldados,
    Conselho.treinar => soldados,
    Conselho.defender || Conselho.atacar || Conselho.tudoCerto || Conselho.domar => false,
  };

  /// Chamado a cada passo do jogo; age uma vez por segundo, até 3 coisas de cada vez.
  void passo(Mundo m, double dt) {
    if (!ligado || m.fim != Fim.emAndamento) return;
    _espera -= dt;
    if (_espera > 0) return;
    _espera = 1;
    for (var i = 0; i < 3; i++) {
      final c = _leo.todos(m).where(_pode).firstOrNull;
      if (c == null) return;
      _leo.fazer(m, c);
    }
  }
}
