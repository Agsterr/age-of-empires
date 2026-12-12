import 'dart:math';

import 'comandante.dart';
import 'mundo.dart';

/// As eras da campanha (10 fases cada). A Moderna traz energia, água potável e o tanque.
enum Era { pedra, bronze, medieval, imperial, ouro, lendaria, moderna }

/// Primeira fase da Era Moderna e as que liberam cada coisa nova dela.
const faseDaEnergia = 61, faseDaAgua = 62, faseDoTanque = 63, faseDoSolar = 66;

/// A partir desta fase dá para pôr fogo e apagar (e construir o poço).
const faseDoFogo = 14;

/// O que a fase traz de novo (o Leo explica no começo).
enum Novidade {
  tutorial,
  fazenda,
  torre,
  sobreviver,
  juntar,
  arqueiro,
  cavaleiro,
  catapulta,
  doisInimigos,
  imperador,
  rio,
  tresInimigos,
  madeireira,
  muroEVeteranos,
  mercado,
  ferraria,
  mina,
  viveiro,
  centroPesquisa,
  centroBatalha,
  armadilhas,
  areia,
  quartelGeneral,
  balista,
  estrategias,
  fogo,
  energia,
  agua,
  tanque,
  solar,
}

/// Partida pronta para jogar: o mundo e os cérebros dos inimigos.
/// Coisas boas que acontecem de vez em quando no modo livre.
enum Acontecimento { colheita, lenhadores, mercador, refugiados }

class Jogo {
  Jogo(this.mundo, this.inimigos, {this.livre});
  final Mundo mundo;
  final List<Comandante> inimigos;

  /// Modo livre: quando todos os vizinhos caem, depois de [esperaPorReinoNovo] chegam reinos novos (nunca acaba).
  final ModoLivre? livre;
  static const esperaPorReinoNovo = 90.0;

  /// Partida em andamento, para guardar no aparelho e continuar depois.
  Map<String, Object?> salvar() => {
    'mundo': mundo.salvar(),
    'inimigos': {for (final c in inimigos) c.lado.name: c.salvar()},
  };

  /// Continua uma partida salva da [fase] (o terreno é refeito pela fase; o resto vem do que foi salvo).
  /// Devolve `null` se o que foi salvo não servir (versão antiga, outra fase).
  static Jogo? continuar(Fase fase, Map<String, Object?> salvo) {
    try {
      final j = fase.nova();
      j.mundo.restaurar(salvo['mundo']! as Map<String, Object?>);
      final inimigos = (salvo['inimigos']! as Map).cast<String, Object?>();
      final l = fase.livre;
      if (l != null) {
        // Reinos novos têm cada um o seu jeito; vizinhos que chegaram depois também voltam.
        for (final e in inimigos.entries) {
          final s = (e.value! as Map).cast<String, Object?>();
          final lado = Lado.values.byName(e.key);
          final jeito = s['jeito'] == null ? null : Jeito.values[s['jeito']! as int];
          var i = j.inimigos.indexWhere((c) => c.lado == lado);
          if (i < 0) {
            i = j.inimigos.length;
            j.inimigos.add(comandanteDoLivre(l, lado, i));
          }
          if (jeito != null || s['geracao'] != null) {
            j.inimigos[i] = comandanteDoLivre(l, lado, i, jeito: jeito, geracao: (s['geracao'] as int?) ?? 0);
          }
        }
      }
      for (final c in j.inimigos) {
        final s = inimigos[c.lado.name];
        if (s != null) c.restaurar((s as Map).cast<String, Object?>());
      }
      return j;
    } catch (_) {
      return null;
    }
  }

  void passo(double dt) {
    for (final c in inimigos) {
      c.passo(mundo, dt);
    }
    mundo.passo(dt);
    _reinosNovos();
    _bichos(dt);
    _ouro(dt);
    _acontecimentos(dt);
  }

  /// Modo livre: a cada [voltaDosAcontecimentos] s acontece algo bom no reino do jogador (sempre diferente do último),
  /// para a partida não ficar igual. Cresce com as gerações de reinos conquistados.
  static const voltaDosAcontecimentos = 140.0;

  void _acontecimentos(double dt) {
    final m = mundo;
    if (livre == null ||
        (m.tempo / voltaDosAcontecimentos).floor() == ((m.tempo - dt) / voltaDosAcontecimentos).floor()) {
      return;
    }
    final centro = m.centroDe(Lado.jogador);
    if (centro == null) return;
    final tipos = [
      for (final a in Acontecimento.values)
        if (a.index != m.acontecimento) a,
    ];
    final a = tipos[m.sorte.nextInt(tipos.length)];
    final bonus = 100.0 + 25 * min(m.geracao, 8);
    void dar(Recurso r) => m.estoque[Lado.jogador]![r] = m.recurso(Lado.jogador, r) + bonus;
    switch (a) {
      case Acontecimento.colheita:
        dar(Recurso.comida);
      case Acontecimento.lenhadores:
        dar(Recurso.madeira);
      case Acontecimento.mercador:
        dar(Recurso.ouro);
      case Acontecimento.refugiados:
        if (m.mundoCheio) return;
        var chegaram = 0;
        for (var i = 0; i < 12 && chegaram < 2; i++) {
          final x = centro.cx + (m.sorte.nextDouble() * 2 - 1) * (centro.tamanho / 2 + 3);
          final y = centro.cy + (m.sorte.nextDouble() * 2 - 1) * (centro.tamanho / 2 + 3);
          if (!m.livre(x.floor(), y.floor())) continue;
          m.porUnidade(Lado.jogador, TipoUnidade.aldeao, x, y);
          chegaram++;
        }
        if (chegaram == 0) return;
    }
    m
      ..acontecimento = a.index
      ..acontecimentoEm = m.tempo;
  }

  /// Modo livre: a cada [voltaDoOuro] s, se sobraram poucos veios de ouro no mapa, aparece um novo.
  static const voltaDoOuro = 180.0;

  void _ouro(double dt) {
    final m = mundo;
    if (livre == null || (m.tempo / voltaDoOuro).floor() == ((m.tempo - dt) / voltaDoOuro).floor()) return;
    final veios = m.fontes.values.where((f) => f.recurso == Recurso.ouro && !f.acabou).length;
    final reinos = m.lados.where((l) => l != Lado.natureza && m.centroDe(l) != null).length;
    if (veios < 6 * max(1, reinos)) m.veioNovo();
  }

  /// Modo livre em mapa novo: a cada [voltaDosBichos] s, se sobrou pouco bicho, chega outro bando.
  static const voltaDosBichos = 150.0;

  void _bichos(double dt) {
    final l = livre, m = mundo;
    if (l == null || (l.tamanho == 0 && l.cenario == Cenario.campo && !l.mar)) return;
    if ((m.tempo / voltaDosBichos).floor() == ((m.tempo - dt) / voltaDosBichos).floor()) return;
    final bichos = m.unidadesDe(Lado.natureza).length;
    if (bichos < m.areaAberta ~/ 250) m.soltarBando();
  }

  /// Cada reino que cai dá lugar, [esperaPorReinoNovo] s depois, a um reino novo de outro jeito ([Jeito]) e mais forte
  /// que o anterior. A cada dois reinos novos chega também um vizinho a mais (até três).
  void _reinosNovos() {
    final l = livre, m = mundo;
    if (l == null || l.vizinhos == 0 || inimigos.isEmpty) return;
    for (var i = 0; i < inimigos.length; i++) {
      final lado = inimigos[i].lado;
      if (m.centroDe(lado) != null) {
        m.reinoNovoEm.remove(lado);
        continue;
      }
      final quando = m.reinoNovoEm[lado] ??= m.tempo + esperaPorReinoNovo;
      if (m.tempo < quando) continue;
      final geracao = m.geracao + 1;
      final jeito = _sortearJeito(l, m);
      final era = eraDoReinoNovo(l, geracao).index;
      final (exercito, guardas) = exercitoDoJeito(jeito, era, geracao);
      final g = min(geracao, 8);
      if (!m.novoReino(
        lado,
        era: era,
        emGuerra: l.guerra,
        guardas: guardas,
        exercito: exercito,
        vila: vilaDoJeito(jeito, era),
        aldeoes: jeito == Jeito.horda ? 4 + era : 6 + era + min(g, 6),
        recursos: 400.0 + era * 100 + g * 50,
      )) {
        m.reinoNovoEm[lado] = m.tempo + 30; // sem lugar agora: tenta de novo daqui a pouco
        continue;
      }
      m.reinoNovoEm.remove(lado);
      if (jeito == Jeito.mercador) m.estoque[lado]![Recurso.ouro] = m.recurso(lado, Recurso.ouro) + 300;
      m
        ..geracao = geracao
        ..jeitoQueChegou = jeito;
      inimigos[i] = comandanteDoLivre(l, lado, i, jeito: jeito, geracao: geracao, agora: m.tempo);
      // Um vizinho a mais a cada dois reinos novos (o mapa fica mais cheio).
      final livres = [Lado.vermelho, Lado.laranja, Lado.roxo].where((x) => inimigos.every((c) => c.lado != x)).toList();
      if (geracao.isEven && livres.isNotEmpty) {
        final novo = livres.first;
        inimigos.add(comandanteDoLivre(l, novo, inimigos.length, geracao: geracao, agora: m.tempo));
        if (!l.guerra) m.emPaz.add(novo);
      }
    }
  }

  /// Jeito sorteado para o reino novo, diferente do último (a horda só vem na guerra).
  static Jeito _sortearJeito(ModoLivre l, Mundo m) {
    final jeitos = [
      for (final j in Jeito.values)
        if (j != m.jeitoQueChegou && (l.guerra || j != Jeito.horda)) j,
    ];
    return jeitos[m.sorte.nextInt(jeitos.length)];
  }
}

class Fase {
  Fase({
    required this.numero,
    required this.era,
    required this.objetivo,
    required this.nivelIa,
    required this.metaSegundos,
    this.inimigos = 1,
    this.ondas = const [],
    this.meta = const {},
    this.novidades = const {},
    required this.unidades,
    required this.predios,
    this.rio = false,
    this.largura = larguraDoMapa,
    this.altura = alturaDoMapa,
    this.livre,
  });

  /// Configuração do modo livre (null nas fases da campanha).
  final ModoLivre? livre;
  bool get modoLivre => livre != null;

  final int numero;
  final Era era;
  final Objetivo objetivo;
  final int nivelIa;
  final int inimigos;
  final List<Onda> ondas;
  final Map<Recurso, int> meta;
  final Set<Novidade> novidades;
  final Set<TipoUnidade> unidades;
  final Set<TipoPredio> predios;

  /// Rio no meio do mapa, com pontes (eras do Ouro, Lendária e Moderna).
  final bool rio;

  /// Tamanho do mapa em casas. Com 2 ou 3 reinos o mapa é grande e se anda nele arrastando o dedo.
  final int largura, altura;
  bool get mapaGrande => largura > larguraDoMapa;

  /// Vencer até este tempo vale 3 estrelas.
  final int metaSegundos;

  int get numeroNaEra => (numero - 1) % fasesPorEra + 1;
  bool get chefe => numero > 0 && numeroNaEra == fasesPorEra;
  bool get tutorial => numero == 1;

  int estrelas(double segundos) {
    if (segundos <= metaSegundos) return 3;
    if (segundos <= metaSegundos * 1.5) return 2;
    return 1;
  }

  int get premio => 20 + era.index * 10 + (chefe ? 30 : 0);

  /// Monta o mapa e os inimigos (sempre igual para a mesma fase).
  Jogo nova({int ajuste = 0}) => _montar(this, ajuste);
}

/// Modo livre: um reino para viver sem fim, num mapa grande com tudo liberado. Vizinhos de 0 a 3, em paz
/// (só brigam se você chegar perto) ou em guerra (atacam de tempos em tempos).
class ModoLivre {
  const ModoLivre({
    this.vizinhos = 2,
    this.guerra = false,
    this.era = Era.pedra,
    this.semente = 1,
    this.riqueza = 1,
    this.tamanho = 0,
    this.cenario = Cenario.campo,
    this.mar = false,
    this.terras = false,
  });
  final int vizinhos;

  /// Terras novas: o mundo é maior ([tamanho]) mas começa coberto de névoa, só o miolo está aberto; conquistar vilas
  /// e explorar com soldados abre mais terra (bosques, minas, bichos e reinos novos). Reinos antigos ficam sem isso.
  final bool terras;

  /// Casas de névoa em volta do miolo aberto (30x40) quando [terras]: enorme 20, gigante 30.
  int get anel => tamanho >= 2 ? 30 : 20;
  final bool guerra;
  final Era era;

  /// Recursos do começo: 0 poucos, 1 normal, 2 muitos.
  final int riqueza;

  /// Tamanho do mapa: 0 grande, 1 enorme, 2 gigante ([tamanhosDoLivre]).
  final int tamanho;

  /// Campo, deserto ou gelo.
  final Cenario cenario;

  /// Mar entre você e os vizinhos: só se atravessa de barco.
  final bool mar;

  /// Sorteia o mapa (fica guardada para continuar a mesma partida).
  final int semente;

  /// O mesmo jeito de reino, num mapa novo.
  ModoLivre outroMapa(int novaSemente) => ModoLivre(
    vizinhos: vizinhos,
    guerra: guerra,
    era: era,
    semente: novaSemente,
    riqueza: riqueza,
    tamanho: tamanho,
    cenario: cenario,
    mar: mar,
    terras: terras,
  );

  Map<String, Object?> salvar() => {
    'terras': terras,
    'vizinhos': vizinhos,
    'guerra': guerra,
    'era': era.name,
    'semente': semente,
    'riqueza': riqueza,
    'tamanho': tamanho,
    'cenario': cenario.name,
    'mar': mar,
  };

  static ModoLivre? restaurar(Object? j) {
    try {
      final m = j! as Map;
      // Reinos salvos antes de existir tamanho, cenário e mar continuam com o mapa de sempre.
      return ModoLivre(
        vizinhos: (m['vizinhos']! as int).clamp(0, 3),
        guerra: m['guerra']! as bool,
        era: Era.values.byName(m['era']! as String),
        semente: m['semente']! as int,
        riqueza: ((m['riqueza'] as int?) ?? 1).clamp(0, 2),
        tamanho: ((m['tamanho'] as int?) ?? 0).clamp(0, tamanhosDoLivre.length - 1),
        cenario: Cenario.values.byName((m['cenario'] as String?) ?? Cenario.campo.name),
        mar: (m['mar'] as bool?) ?? false,
        terras: (m['terras'] as bool?) ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  Fase get fase => Fase(
    numero: 0,
    era: era,
    objetivo: Objetivo.livre,
    nivelIa: min(3, 1 + era.index ~/ 2),
    metaSegundos: 0,
    inimigos: vizinhos,
    unidades: TipoUnidade.values.toSet(),
    predios: TipoPredio.values.toSet(),
    rio: !mar && vizinhos > 0 && era.index >= Era.ouro.index,
    largura: terras ? larguraGrande + 2 * anel : tamanhosDoLivre[tamanho].$1,
    altura: terras ? alturaGrande + 2 * anel : tamanhosDoLivre[tamanho].$2,
    livre: this,
  );
}

/// Tamanhos do mapa no modo livre (largura, altura): grande, enorme e gigante.
const tamanhosDoLivre = [(larguraGrande, alturaGrande), (46, 64), (64, 90)];

const fasesPorEra = 10;
const larguraDoMapa = 20, alturaDoMapa = 28;

/// Mapa grande (batalhas com 2 ou 3 reinos).
const larguraGrande = 30, alturaGrande = 40;

final List<Fase> todasAsFases = List.unmodifiable([
  for (var n = 1; n <= fasesPorEra * Era.values.length; n++) _fase(n),
]);

Fase faseNumero(int n) => todasAsFases[n - 1];

/// Tempo (s) que o piloto automático dos testes levou em cada fase, para as 3 estrelas.
/// Achado por `flutter test test/equilibrio_test.dart --dart-define=PROCURAR=true`.
const metaSimulada = <int>[
  280,
  140,
  330,
  330,
  160,
  360,
  330,
  380,
  330,
  510,
  310,
  180,
  390,
  310,
  180,
  560,
  400,
  440,
  390,
  780,
  440,
  210,
  380,
  310,
  230,
  430,
  390,
  340,
  380,
  400,
  280,
  210,
  490,
  300,
  240,
  340,
  440,
  320,
  680,
  460,
  270,
  230,
  440,
  300,
  230,
  300,
  490,
  310,
  460,
  780,
  290,
  240,
  440,
  330,
  240,
  330,
  510,
  370,
  470,
  370,
  // Era Moderna (61–70).
  270,
  260,
  520,
  320,
  250,
  350,
  570,
  320,
  490,
  390,
];

/// Objetivo de cada fase dentro da era.
const _roteiro = [
  Objetivo.destruir,
  Objetivo.juntar,
  Objetivo.sobreviver,
  Objetivo.destruir,
  Objetivo.juntar,
  Objetivo.destruir,
  Objetivo.sobreviver,
  Objetivo.destruir,
  Objetivo.sobreviver,
  Objetivo.destruir,
];

Fase _fase(int n) {
  final era = Era.values[(n - 1) ~/ fasesPorEra];
  final k = (n - 1) % fasesPorEra;
  final e = era.index;
  final objetivo = _roteiro[k];

  final unidades = {TipoUnidade.aldeao, TipoUnidade.guerreiro};
  if (n >= 6) unidades.add(TipoUnidade.arqueiro);
  if (n >= 11) unidades.add(TipoUnidade.cavaleiro);
  if (n >= 21) unidades.add(TipoUnidade.catapulta);
  if (n >= faseDoTanque) unidades.add(TipoUnidade.tanque);
  final predios = {TipoPredio.centro, TipoPredio.casa, TipoPredio.quartel};
  if (n >= 2) predios.add(TipoPredio.fazenda);
  if (n >= 3) predios.add(TipoPredio.torre);
  if (n >= 4) predios.add(TipoPredio.madeireira);
  if (n >= 7) predios.addAll([TipoPredio.muro, TipoPredio.quartelGeneral]);
  if (n >= 8) predios.add(TipoPredio.mercado);
  if (n >= 9) predios.add(TipoPredio.ferraria);
  if (n >= 12) predios.add(TipoPredio.mina);
  if (n >= 13) predios.add(TipoPredio.viveiro);
  if (n >= 15) predios.add(TipoPredio.centroPesquisa);
  if (n >= 16) predios.add(TipoPredio.centroBatalha);
  if (n >= 17) predios.addAll([TipoPredio.armadilha, TipoPredio.buraco, TipoPredio.fogo]);
  if (n >= 19) predios.add(TipoPredio.areia);
  if (n >= 22) predios.add(TipoPredio.balista);
  if (n >= faseDoFogo) predios.add(TipoPredio.poco);
  if (n >= faseDaEnergia) predios.add(TipoPredio.eolica);
  if (n >= faseDaAgua) predios.add(TipoPredio.estacaoAgua);
  if (n >= faseDoSolar) predios.add(TipoPredio.usinaSolar);

  final novidades = <Novidade>{
    if (n == 1) Novidade.tutorial,
    if (n == 2) ...{Novidade.juntar, Novidade.fazenda},
    if (n == 3) ...{Novidade.sobreviver, Novidade.torre},
    if (n == 4) Novidade.madeireira,
    if (n == 6) Novidade.arqueiro,
    if (n == 7) ...{Novidade.muroEVeteranos, Novidade.quartelGeneral},
    if (n == 8) Novidade.mercado,
    if (n == 9) Novidade.ferraria,
    if (n == 12) Novidade.mina,
    if (n == 13) Novidade.viveiro,
    if (n == 15) Novidade.centroPesquisa,
    if (n == 16) Novidade.centroBatalha,
    if (n == 17) Novidade.armadilhas,
    if (n == 19) Novidade.areia,
    if (n == 22) Novidade.balista,
    if (n == faseDoFogo) Novidade.fogo,
    if (n == 6) Novidade.estrategias,
    if (n == 11) Novidade.cavaleiro,
    if (n == 21) Novidade.catapulta,
    if (n == 26) Novidade.doisInimigos,
    if (n == 36) Novidade.imperador,
    if (n == 41) Novidade.rio,
    if (n == 48) Novidade.tresInimigos,
    if (n == faseDaEnergia) Novidade.energia,
    if (n == faseDaAgua) Novidade.agua,
    if (n == faseDoTanque) Novidade.tanque,
    if (n == faseDoSolar) Novidade.solar,
  };

  final nivel = switch (era) {
    Era.pedra => n == 1 ? 0 : (k < 4 ? 0 : 1),
    Era.bronze => k < 5 ? 1 : 2,
    Era.medieval => 2,
    Era.imperial => k < 5 ? 2 : 3,
    Era.ouro => k < 3 ? 2 : 3,
    Era.lendaria => 3,
    // Começo da Era Moderna mais leve (o jogador aprende energia e água); depois, imperador.
    Era.moderna => k < 2 ? 2 : 3,
  };
  final inimigos = switch (era) {
    Era.medieval => k >= 5 ? 2 : 1,
    Era.imperial => k >= 3 && k != 9 ? 2 : 1,
    Era.ouro => k == 7 ? 3 : (k >= 3 && k != 9 ? 2 : 1),
    Era.lendaria => k >= 5 ? 3 : (k >= 2 ? 2 : 1),
    // Moderna: começa com um reino (para aprender energia, água e tanque) e termina com três.
    Era.moderna => k >= 7 ? 3 : (k >= 3 ? 2 : 1),
    _ => 1,
  };
  // Rio: na Era do Ouro em fases alternadas (e no chefe); na Lendária e na Moderna em todas menos as de juntar.
  final rio = switch (era) {
    Era.ouro => (k.isEven && k != 6) || k == 9,
    Era.lendaria || Era.moderna => objetivo != Objetivo.juntar,
    _ => false,
  };

  final ondas = <Onda>[];
  if (objetivo == Objetivo.sobreviver) {
    final quantas = n == 3 ? 3 : min(5, 3 + (e + 1) ~/ 2);
    // Depois da era imperial as ondas crescem devagar (o rio já atrasa a defesa).
    final eForca = e <= 3 ? e : 4;
    for (var i = 0; i < quantas; i++) {
      final forca = 1 + i + eForca + k ~/ 5;
      // Era Moderna: a última onda traz um tanque no lugar de um cavaleiro.
      final tanque = n >= faseDoTanque && i == quantas - 1 ? 1 : 0;
      ondas.add(
        Onda(150.0 + i * (60 - min(e, 3) * 3), {
          TipoUnidade.guerreiro: (forca * (n >= 6 ? 0.6 : 1)).ceil(),
          if (n >= 6) TipoUnidade.arqueiro: forca ~/ 3,
          if (n >= 11 && i >= 1) TipoUnidade.cavaleiro: (forca ~/ 3) - tanque,
          if (n >= 21 && i >= 2) TipoUnidade.catapulta: 1,
          if (tanque > 0) TipoUnidade.tanque: tanque,
        }),
      );
    }
  }

  final meta = objetivo != Objetivo.juntar
      ? const <Recurso, int>{}
      : n == 2
      ? {Recurso.comida: 300, Recurso.madeira: 200}
      : k == 1
      ? {Recurso.comida: 400 + e * 100, Recurso.madeira: 300 + e * 80}
      : {Recurso.ouro: 200 + e * 80, Recurso.madeira: 200 + e * 80};

  final metaSegundos = metaSimulada[n - 1];

  final quantos = objetivo == Objetivo.sobreviver ? 0 : (n == 2 ? 0 : inimigos);
  return Fase(
    numero: n,
    era: era,
    objetivo: objetivo,
    nivelIa: nivel,
    inimigos: quantos,
    ondas: ondas,
    meta: meta,
    novidades: novidades,
    unidades: unidades,
    predios: predios,
    metaSegundos: metaSegundos,
    rio: rio,
    largura: quantos >= 2 ? larguraGrande : larguraDoMapa,
    altura: quantos >= 2 ? alturaGrande : alturaDoMapa,
  );
}

Comandante _comandante(Fase f, Lado lado, int indice) {
  final e = f.era.index;
  final nivel = f.nivelIa;
  final livre = f.livre;
  if (livre != null) return comandanteDoLivre(livre, lado, indice);
  final tipos = <TipoUnidade>[
    TipoUnidade.guerreiro,
    if (f.unidades.contains(TipoUnidade.arqueiro)) TipoUnidade.arqueiro,
    if (f.unidades.contains(TipoUnidade.cavaleiro) && nivel >= 2) TipoUnidade.cavaleiro,
    if (f.unidades.contains(TipoUnidade.catapulta) && nivel >= 2 && f.chefe) TipoUnidade.catapulta,
    // Era Moderna: os reinos fazem tanques nas batalhas maiores (e precisam de energia: o Comandante faz a eólica).
    if (f.unidades.contains(TipoUnidade.tanque) && (f.chefe || f.inimigos >= 2)) TipoUnidade.tanque,
  ];
  // Fase de juntar: o inimigo só incomoda um pouco.
  final juntar = f.objetivo == Objetivo.juntar;
  return Comandante(
    lado,
    nivel: juntar ? min(nivel, 1) : nivel,
    primeiroAtaque: f.tutorial ? null : (juntar ? 150.0 : const [260.0, 200.0, 170.0, 140.0][nivel]) + indice * 40,
    intervalo: juntar ? 100 : const [90.0, 75.0, 65.0, 55.0][nivel],
    onda: juntar ? 2 : 2 + e + (f.chefe ? 2 : 0),
    crescimento: juntar ? 1 : 1 + e ~/ 2,
    tipos: f.tutorial ? const [] : tipos,
    renda: juntar
        ? 0
        : nivel >= 3
        ? 0.4
        : (f.chefe ? 0.2 : 0),
    aldeoesAlvo: f.tutorial ? 2 : null,
    torres: f.chefe ? 1 + e ~/ 2 : (nivel >= 2 ? 1 : 0),
  );
}

/// Era do reino novo da geração [g] no modo livre: sobe uma a cada dois reinos novos.
Era eraDoReinoNovo(ModoLivre l, int g) => Era.values[min(Era.values.length - 1, l.era.index + g ~/ 2)];

/// Guardas que chegam com o reino novo: tipos (revezando) e quantos. Cresce a cada geração.
(List<TipoUnidade>, int) exercitoDoJeito(Jeito j, int era, int geracao) {
  final g = min(geracao, 8);
  return switch (j) {
    Jeito.cavaleiros => (const [TipoUnidade.cavaleiro, TipoUnidade.guerreiro], 4 + era + g),
    Jeito.arqueiros => (const [TipoUnidade.arqueiro, TipoUnidade.arqueiro, TipoUnidade.guerreiro], 4 + era + g),
    Jeito.fortaleza => (const [TipoUnidade.guerreiro, TipoUnidade.arqueiro], 4 + era + g),
    Jeito.mercador => (const [TipoUnidade.guerreiro, TipoUnidade.arqueiro, TipoUnidade.cavaleiro], 4 + era + g),
    Jeito.horda => (
      const [TipoUnidade.guerreiro, TipoUnidade.cavaleiro, TipoUnidade.arqueiro],
      min(18, 5 + era + 2 * g),
    ),
  };
}

/// Prédios que o reino novo já traz prontos: uma vila de verdade (casas, quartel, fazendas, madeireira) e o que é do
/// jeito dele (torres, mercado...). A horda é nômade: só acampamento.
List<TipoPredio> vilaDoJeito(Jeito j, int era) => [
  TipoPredio.casa,
  TipoPredio.casa,
  TipoPredio.quartel,
  if (j != Jeito.horda) ...[
    TipoPredio.casa,
    TipoPredio.fazenda,
    TipoPredio.fazenda,
    TipoPredio.madeireira,
    if (era >= 1) TipoPredio.fazenda,
    if (era >= 2) TipoPredio.ferraria,
    TipoPredio.torre,
  ],
  ...switch (j) {
    Jeito.arqueiros => const [TipoPredio.torre, TipoPredio.torre],
    Jeito.fortaleza => const [TipoPredio.torre, TipoPredio.torre, TipoPredio.torre, TipoPredio.quartel],
    Jeito.mercador => const [TipoPredio.mercado, TipoPredio.fazenda, TipoPredio.casa],
    Jeito.cavaleiros => const [TipoPredio.quartel],
    Jeito.horda => const <TipoPredio>[],
  },
];

/// Cérebro de um vizinho do modo livre: vive a vida dele (economia completa); na guerra ataca sem crescer demais.
/// Reinos novos ([jeito]) brigam cada um do seu modo e ficam mais fortes a cada [geracao]; [agora] é quando chegaram.
Comandante comandanteDoLivre(
  ModoLivre livre,
  Lado lado,
  int indice, {
  Jeito? jeito,
  int geracao = 0,
  double agora = 0,
}) {
  final e = eraDoReinoNovo(livre, geracao).index;
  final g = min(geracao, 8);
  final nivel = min(3, 1 + e ~/ 2 + (g >= 4 ? 1 : 0));
  final guerra = livre.guerra;
  double? ataque(double depois) => guerra ? agora + depois : null;
  final catapulta = e >= Era.moderna.index
      ? TipoUnidade.tanque
      : (e >= 3 ? TipoUnidade.catapulta : TipoUnidade.guerreiro);
  return switch (jeito) {
    null => Comandante(
      lado,
      nivel: nivel,
      primeiroAtaque: ataque(360.0 + indice * 60),
      intervalo: 110,
      onda: 2 + e ~/ 2 + g ~/ 2,
      crescimento: 1,
      ondaMaxima: 6 + e + g,
      tipos: [
        TipoUnidade.guerreiro,
        TipoUnidade.arqueiro,
        if (e >= 1) TipoUnidade.cavaleiro,
        if (e >= 3) TipoUnidade.catapulta,
        if (e >= Era.moderna.index) TipoUnidade.tanque,
      ],
      torres: nivel >= 2 ? 1 : 0,
      economiaCompleta: true,
      revida: !guerra,
      incendeia: e >= 1,
    ),
    Jeito.cavaleiros => Comandante(
      lado,
      nivel: nivel,
      primeiroAtaque: ataque(150),
      intervalo: 80,
      onda: 3 + e ~/ 2 + g ~/ 2,
      crescimento: 1,
      ondaMaxima: 8 + e + g,
      tipos: const [TipoUnidade.cavaleiro, TipoUnidade.cavaleiro, TipoUnidade.guerreiro],
      economiaCompleta: true,
      revida: !guerra,
      incendeia: true,
    ),
    Jeito.arqueiros => Comandante(
      lado,
      nivel: nivel,
      primeiroAtaque: ataque(240),
      intervalo: 100,
      onda: 3 + e ~/ 2 + g ~/ 2,
      crescimento: 1,
      ondaMaxima: 8 + e + g,
      tipos: [TipoUnidade.arqueiro, TipoUnidade.arqueiro, TipoUnidade.guerreiro, catapulta],
      torres: 2 + g ~/ 3,
      economiaCompleta: true,
      revida: !guerra,
      incendeia: e >= 1,
    ),
    Jeito.fortaleza => Comandante(
      lado,
      nivel: nivel,
      primeiroAtaque: ataque(360),
      intervalo: 160,
      onda: 5 + e ~/ 2 + g,
      crescimento: 2,
      ondaMaxima: 12 + e + g,
      tipos: [TipoUnidade.guerreiro, catapulta, TipoUnidade.arqueiro, TipoUnidade.cavaleiro],
      torres: 3 + g ~/ 2,
      renda: 0.2,
      economiaCompleta: true,
      revida: !guerra,
      incendeia: e >= 1,
    ),
    Jeito.mercador => Comandante(
      lado,
      nivel: nivel,
      primeiroAtaque: ataque(300),
      intervalo: 120,
      onda: 4 + e ~/ 2 + g,
      crescimento: 2,
      ondaMaxima: 10 + e + g,
      tipos: [TipoUnidade.guerreiro, TipoUnidade.arqueiro, TipoUnidade.cavaleiro, catapulta],
      torres: 1,
      renda: 0.5,
      economiaCompleta: true,
      revida: !guerra,
      incendeia: e >= 1,
    ),
    Jeito.horda => Comandante(
      lado,
      nivel: nivel,
      primeiroAtaque: ataque(90),
      intervalo: 90,
      onda: 4 + e ~/ 2 + g,
      crescimento: 1,
      ondaMaxima: 10 + e + g,
      tipos: const [TipoUnidade.guerreiro, TipoUnidade.cavaleiro, TipoUnidade.arqueiro],
      renda: 0.2,
      economiaCompleta: true,
      revida: !guerra,
      incendeia: true,
    ),
  }..origem = (jeito, geracao);
}

/// Modo livre: recursos espalhados pelo mapa todo (bosques, minas, frutas) e o que é de cada cenário:
/// oásis no deserto (laguinho com frutas em volta) e lagos gelados no gelo.
void _espalhar(
  Mundo m,
  Random sorte,
  ModoLivre livre,
  int x0,
  int y0,
  int w,
  int h,
  List<Point<int>> bases,
  Set<Point<int>> reservado,
  void Function(TipoFonte, int, int) fonte, {
  bool fino = false,
}) {
  final area = w * h;
  // [fino]: pedaço pequeno de terra nova (10x10); a quantidade é sorteada com a parte quebrada da conta.
  int quantos(int divisor) {
    if (!fino) return area ~/ divisor;
    final v = area / divisor;
    return v.floor() + (sorte.nextDouble() < v - v.floor() ? 1 : 0);
  }

  bool longe(int x, int y) => bases.every((b) => (b.x + 1 - x).abs() + (b.y + 1 - y).abs() > 9);
  Point<int> ponto() => Point(x0 + 1 + sorte.nextInt(w - 2), y0 + 1 + sorte.nextInt(h - 2));
  void monte(TipoFonte t, int n, {double raio = 1}) {
    final c = ponto();
    if (!longe(c.x, c.y)) return;
    for (var i = 0; i < n; i++) {
      final x = c.x + ((sorte.nextDouble() * 2 - 1) * raio).round(),
          y = c.y + ((sorte.nextDouble() * 2 - 1) * raio).round();
      if (!reservado.contains(Point(x, y))) fonte(t, x, y);
    }
  }

  final deserto = livre.cenario == Cenario.deserto, gelo = livre.cenario == Cenario.gelo;
  if (deserto || gelo) {
    // Oásis e lagos: água pequena, longe das bases e do corredor do meio.
    final lagos = fino ? 0 : area ~/ (deserto ? 260 : 220);
    for (var i = 0; i < lagos; i++) {
      final c = ponto();
      if (!longe(c.x, c.y) || c.x - x0 < 2 || c.x - x0 > w - 4 || c.y - y0 < 2 || c.y - y0 > h - 4) continue;
      final lago = [
        for (var dx = 0; dx < 2; dx++)
          for (var dy = 0; dy < 2; dy++) Point(c.x + dx, c.y + dy),
      ];
      if (gelo && sorte.nextBool()) lago.add(Point(c.x + 2, c.y + sorte.nextInt(2)));
      if (lago.any((p) => reservado.contains(p) || !m.livre(p.x, p.y))) continue;
      for (final p in lago) {
        m.porAgua(p.x, p.y);
      }
      if (deserto) {
        for (final p in [Point(c.x - 1, c.y), Point(c.x + 2, c.y + 1), Point(c.x, c.y + 2), Point(c.x + 1, c.y - 1)]) {
          fonte(TipoFonte.frutas, p.x, p.y);
        }
        fonte(TipoFonte.arvore, c.x - 1, c.y - 1);
        fonte(TipoFonte.arvore, c.x + 2, c.y + 2);
      }
    }
  }
  // Florestas grandes e muitos bosques pequenos (no deserto bem menos).
  final florestas = quantos(deserto ? 600 : 170),
      bosques = quantos(deserto ? 80 : 30),
      minas = quantos(deserto ? 220 : 380),
      frutas = quantos(gelo ? 600 : 320);
  for (var i = 0; i < florestas; i++) {
    monte(TipoFonte.arvore, 26 + sorte.nextInt(14), raio: 3.4);
  }
  for (var i = 0; i < bosques; i++) {
    monte(TipoFonte.arvore, 5 + sorte.nextInt(6), raio: 1.8);
  }
  for (var i = 0; i < minas; i++) {
    monte(TipoFonte.mina, 3);
  }
  for (var i = 0; i < frutas; i++) {
    monte(TipoFonte.frutas, 4);
  }
  // Bichos: bandos de lobos e alguns ursos (mais no gelo; no deserto só lobos), longe das vilas.
  final bandos = quantos(380);
  for (var i = 0; i < bandos; i++) {
    final c = ponto();
    if (!bases.every((b) => (b.x + 1 - c.x).abs() + (b.y + 1 - c.y).abs() > 15) || !m.livre(c.x, c.y)) continue;
    if (!deserto && sorte.nextDouble() < (gelo ? 0.5 : 0.25)) {
      m.porBando(TipoUnidade.urso, 1, c.x + 0.5, c.y + 0.5);
    } else {
      m.porBando(TipoUnidade.lobo, 2 + sorte.nextInt(2), c.x + 0.5, c.y + 0.5);
    }
  }
}

Jogo _montar(Fase f, int ajuste) {
  final semente = (f.livre?.semente ?? f.numero * 7919) + ajuste;
  final sorte = Random(semente);
  final m =
      Mundo(largura: f.largura, altura: f.altura, objetivo: f.objetivo, ondas: f.ondas, meta: f.meta, semente: semente)
        ..unidadesLiberadas = f.unidades
        ..prediosLiberados = f.predios
        ..cenario = f.livre?.cenario ?? Cenario.campo;
  final livre = f.livre;
  // Mapas novos do modo livre (maiores, com cenário ou mar). Os de antes saem iguais (mesmos sorteios).
  final mapaNovo = livre != null && (livre.tamanho > 0 || livre.cenario != Cenario.campo || livre.mar);

  // Terras novas: o miolo (30x40, como o mapa grande) fica no meio do mundo, que é maior e começa na névoa.
  final terras = livre != null && livre.terras;
  final w = terras ? larguraGrande : f.largura, h = terras ? alturaGrande : f.altura;
  final ox = (f.largura - w) ~/ 2, oy = (f.altura - h) ~/ 2;
  // Bases: jogador embaixo no meio; inimigos em cima (com 3, o do meio fica no alto e os outros dois nos lados).
  final bases = <Lado, Point<int>>{Lado.jogador: Point(w ~/ 2 - 1, h - 5)};
  final inimigos = [Lado.vermelho, Lado.laranja, Lado.roxo].take(f.inimigos).toList();
  if (inimigos.length == 1) bases[Lado.vermelho] = Point(w ~/ 2 - 1, 2);
  if (inimigos.length == 2) {
    bases[Lado.vermelho] = const Point(3, 3);
    bases[Lado.laranja] = Point(w - 6, 3);
  }
  if (inimigos.length == 3) {
    final y = mapaNovo ? h * 3 ~/ 10 : 8;
    bases[Lado.vermelho] = Point(3, y);
    bases[Lado.laranja] = Point(w - 6, y);
    bases[Lado.roxo] = Point(w ~/ 2 - 1, 2);
  }

  final reservado = <Point<int>>{};
  void reservar(int x0, int y0, int x1, int y1) {
    for (var x = x0; x <= x1; x++) {
      for (var y = y0; y <= y1; y++) {
        reservado.add(Point(x, y));
      }
    }
  }

  // Área das bases livre (o Centro tem 3x3; em volta fica espaço para construir).
  bases.forEach((lado, b) => reservar(b.x - 3, b.y - 3, b.x + 5, b.y + 5));
  // Corredor do meio para os exércitos passarem.
  reservar(w ~/ 2 - 2, 0, w ~/ 2 + 1, h - 1);

  // Rio no meio: duas faixas de água, uma ponte no meio e outra de um dos lados.
  final yRio = h ~/ 2 - 1;
  if (f.rio) {
    // No mapa grande há ponte dos dois lados.
    final ladoPonte = f.mapaGrande ? 3 : (sorte.nextBool() ? 2 : w - 4);
    bool ponte(int x) =>
        (x >= w ~/ 2 - 1 && x <= w ~/ 2) ||
        x == ladoPonte ||
        x == ladoPonte + 1 ||
        (f.mapaGrande && (x == w - 5 || x == w - 4));
    for (var x = 0; x < w; x++) {
      for (final y in [yRio, yRio + 1]) {
        if (ponte(x)) {
          m.pontes.add(Point(x + ox, y + oy));
        } else {
          m.porAgua(x + ox, y + oy);
        }
      }
    }
  }

  // Mar no meio do mapa, de ponta a ponta e sem ponte: só se atravessa de barco. A margem é torta.
  final yMar = h ~/ 2 - 3;
  if (livre != null && livre.mar) {
    var cima = 0, baixo = 0;
    for (var x = 0; x < w; x++) {
      cima = (cima + sorte.nextInt(3) - 1).clamp(-2, 1);
      baixo = (baixo + sorte.nextInt(3) - 1).clamp(-1, 2);
      for (var y = yMar + cima; y <= yMar + 5 + baixo; y++) {
        m.porAgua(x + ox, y + oy);
      }
    }
  }

  // Posições absolutas no mundo (o miolo fica deslocado por ox, oy nas terras novas).
  void fonteAbs(TipoFonte t, int x, int y) {
    if (!m.dentro(x, y) || !m.livre(x, y)) return;
    // Deserto: metade das árvores; gelo: metade das frutas.
    if (livre?.cenario == Cenario.deserto && t == TipoFonte.arvore && sorte.nextBool()) return;
    if (livre?.cenario == Cenario.gelo && t == TipoFonte.frutas && sorte.nextBool()) return;
    // Nada em cima das pontes nem logo na saída delas.
    if (m.pontes.contains(Point(x, y)) || m.pontes.contains(Point(x, y - 1)) || m.pontes.contains(Point(x, y + 1))) {
      return;
    }
    m.porFonte(t, x, y);
  }

  void fonte(TipoFonte t, int x, int y) {
    if (x < 0 || y < 0 || x >= w || y >= h) return;
    fonteAbs(t, x + ox, y + oy);
  }

  // Recursos de cada base: frutas de um lado, mina do outro, bosque atrás.
  bases.forEach((lado, b) {
    final emCima = b.y < h / 2;
    final dy = emCima ? 1 : -1;
    final ladoFrutas = sorte.nextBool() ? -1 : 1;
    final fx = ladoFrutas < 0 ? b.x - 3 : b.x + 5, fy = b.y + 1;
    final frutas = f.numero == 2 ? 3 : (f.tutorial ? 8 : 6);
    for (var i = 0; i < frutas; i++) {
      fonte(TipoFonte.frutas, fx + (i % 2) * ladoFrutas, fy + i ~/ 2 * 1 - 1 + (i.isOdd ? 0 : 0));
    }
    final mx = ladoFrutas < 0 ? b.x + 5 : b.x - 3, my = b.y + 1 - dy;
    fonte(TipoFonte.mina, mx, my);
    fonte(TipoFonte.mina, mx, my + dy);
    fonte(TipoFonte.mina, mx + (ladoFrutas < 0 ? 1 : -1), my);
    // Bosque: atrás da base e dos lados.
    final atras = emCima ? 0 : h - 1;
    for (var x = b.x - 6; x <= b.x + 8; x++) {
      for (var y = atras - 1; y <= atras + 1; y++) {
        if (sorte.nextDouble() < 0.75) fonte(TipoFonte.arvore, x, y);
      }
    }
    for (final ladoX in [b.x - 5, b.x + 7]) {
      for (var y = b.y - 2; y <= b.y + 4; y++) {
        if (sorte.nextDouble() < 0.7) fonte(TipoFonte.arvore, ladoX, y);
        if (sorte.nextDouble() < 0.45) fonte(TipoFonte.arvore, ladoX + (ladoX < b.x ? -1 : 1), y);
      }
    }
  });

  // Árvores perto da base do jogador (sempre dá para cortar madeira logo).
  final bj = bases[Lado.jogador]!;
  for (final p in [Point(bj.x - 4, bj.y - 1), Point(bj.x + 6, bj.y - 1), Point(bj.x - 4, bj.y + 4)]) {
    fonte(TipoFonte.arvore, p.x, p.y);
  }

  // Meio do mapa: bosques e uma mina no caminho.
  final faixa = f.mapaGrande ? 8 : 5;
  for (var i = 0; i < (f.mapaGrande ? 18 : 9); i++) {
    final cx = sorte.nextBool() ? sorte.nextInt(faixa) + 1 : w - 2 - sorte.nextInt(faixa);
    final cy = 9 + sorte.nextInt(h - 18);
    for (var j = 0; j < 4; j++) {
      final p = Point(cx + sorte.nextInt(3) - 1, cy + sorte.nextInt(3) - 1);
      if (!reservado.contains(p)) fonte(TipoFonte.arvore, p.x, p.y);
    }
  }
  final minaX = sorte.nextBool() ? 3 : w - 4;
  final minaY = f.rio ? yRio + 4 : h ~/ 2;
  for (final p in [Point(minaX, minaY), Point(minaX + 1, minaY), Point(minaX, minaY - 1)]) {
    fonte(TipoFonte.mina, p.x, p.y);
  }
  if (f.mapaGrande) {
    // Mapa grande: outra mina do outro lado e frutas no caminho.
    final outraX = minaX == 3 ? w - 4 : 3;
    for (final p in [Point(outraX, minaY), Point(outraX + 1, minaY), Point(outraX, minaY - 1)]) {
      fonte(TipoFonte.mina, p.x, p.y);
    }
    for (var i = 0; i < 4; i++) {
      fonte(TipoFonte.frutas, w ~/ 2 - 5 + i % 2, h - 14 + i ~/ 2);
    }
  }
  if (mapaNovo) {
    final basesAbs = [for (final b in bases.values) Point(b.x + ox, b.y + oy)];
    final reservadoAbs = {for (final p in reservado) Point(p.x + ox, p.y + oy)};
    _espalhar(m, sorte, livre, ox, oy, w, h, basesAbs, reservadoAbs, fonteAbs);
  }
  if (f.objetivo == Objetivo.sobreviver || f.objetivo == Objetivo.juntar) {
    // Mais frutas e ouro perto de casa.
    fonte(TipoFonte.frutas, bj.x - 2, bj.y - 3);
    fonte(TipoFonte.frutas, bj.x - 1, bj.y - 3);
  }

  // Jogador.
  var inicio = switch (f.numero) {
    1 => const Custo(comida: 250, madeira: 220),
    2 => const Custo(comida: 100, madeira: 120),
    _ => Custo(comida: 200 + f.era.index * 50, madeira: 150 + f.era.index * 50, ouro: 60 + f.era.index * 40),
  };
  // Modo livre: o jogador escolhe começar com pouco ou com muito; e constrói onde quiser.
  final riqueza = switch (f.livre?.riqueza) {
    0 => 0.5,
    2 => 5.0,
    _ => 1.0,
  };
  inicio = Custo(
    comida: (inicio.comida * riqueza).round(),
    madeira: (inicio.madeira * riqueza).round(),
    ouro: (inicio.ouro * riqueza).round(),
  );
  m.obraLivre = f.modoLivre;
  m.populacaoLivre = f.modoLivre;
  final centro = m.porPredio(Lado.jogador, TipoPredio.centro, bj.x + ox, bj.y + oy);
  m.pagar(Lado.jogador, inicio, sinal: 1);
  final aldeoes = f.numero == 1 ? 2 : 3 + f.era.index;
  for (var i = 0; i < aldeoes; i++) {
    m.porUnidade(Lado.jogador, TipoUnidade.aldeao, centro.cx - 1 + i * 0.8, centro.y - 0.6);
  }

  // Inimigos.
  final comandantes = <Comandante>[];
  for (final (i, lado) in inimigos.indexed) {
    final b = bases[lado]!;
    final c = m.porPredio(lado, TipoPredio.centro, b.x + ox, b.y + oy);
    if (f.tutorial) c.vida = 260;
    m.pagar(
      lado,
      Custo(comida: 150 + f.era.index * 50, madeira: 150 + f.era.index * 50, ouro: 50 + f.era.index * 50),
      sinal: 1,
    );
    final n = f.tutorial ? 2 : 3 + f.era.index;
    for (var j = 0; j < n; j++) {
      m.porUnidade(lado, TipoUnidade.aldeao, c.cx - 1 + j * 0.8, c.y + c.tamanho + 0.6);
    }
    if (f.chefe || f.nivelIa >= 2) {
      final q = m.lugarPara(lado, TipoPredio.quartel);
      if (q != null) m.porPredio(lado, TipoPredio.quartel, q.x, q.y);
      final guardas = f.chefe ? 2 + f.era.index : 1 + f.era.index;
      for (var j = 0; j < guardas; j++) {
        final u = m.porUnidade(
          lado,
          j.isEven
              ? TipoUnidade.guerreiro
              : (f.unidades.contains(TipoUnidade.arqueiro) ? TipoUnidade.arqueiro : TipoUnidade.guerreiro),
          c.cx - 1.5 + j * 0.7,
          c.y + c.tamanho + 2,
        );
        u
          ..guardaX = u.x
          ..guardaY = u.y;
      }
    }
    if (f.chefe) {
      final t = m.lugarPara(lado, TipoPredio.torre, frente: true);
      if (t != null) m.porPredio(lado, TipoPredio.torre, t.x, t.y);
    }
    comandantes.add(_comandante(f, lado, i));
    if (f.livre != null && !f.livre!.guerra) m.emPaz.add(lado);
  }

  if (terras) {
    m.fecharTerras(ox, oy, w, h);
    final semente = f.livre!.semente;
    // Terra que se abre ganha bosques, minas, frutas e bichos (sempre os mesmos para a mesma semente).
    m.aoAbrirTerra = (x, y, bw, bh) {
      final bases = [
        for (final p in m.predios.values)
          if (p.tipo == TipoPredio.centro) Point(p.x, p.y),
      ];
      _espalhar(m, Random(semente * 977 + x * 131 + y), f.livre!, x, y, bw, bh, bases, {}, fonteAbs, fino: true);
    };
  }
  // Quem chega pelas ondas não tem base: o vermelho existe só como "lado".
  return Jogo(m, comandantes, livre: f.livre);
}

/// Piloto automático: o Conselheiro joga pelo jogador (testes e demonstração).
class PilotoAutomatico {
  PilotoAutomatico({this.cada = 1.5});
  final double cada;
  final conselheiro = Conselheiro();
  double _espera = 0;

  void passo(Mundo m, double dt) {
    _espera -= dt;
    if (_espera > 0) return;
    _espera = cada;
    for (var i = 0; i < 3; i++) {
      final c = conselheiro.olhar(m);
      if (c == Conselho.tudoCerto) break;
      conselheiro.fazer(m, c);
    }
  }
}
