import 'dart:math';
import 'dart:typed_data';

import 'regras.dart';

export 'regras.dart';

/// Árvore, arbusto de frutas ou pedaço de mina, ocupando uma casa do mapa.
class Fonte {
  Fonte(this.id, this.tipo, this.x, this.y) : quantidade = tipo.quantidade.toDouble();
  final int id;
  final TipoFonte tipo;
  final int x, y;
  double quantidade;

  Recurso get recurso => tipo.recurso;
  bool get acabou => quantidade <= 0;
  double get cx => x + 0.5;
  double get cy => y + 0.5;
}

class Predio {
  Predio(this.id, this.lado, this.tipo, this.x, this.y, {bool pronto = false})
    : obra = pronto ? 1 : 0,
      vida = pronto ? dadosDoPredio[tipo]!.vida : dadosDoPredio[tipo]!.vida * 0.1;

  final int id;

  /// Muda quando o reino é conquistado.
  Lado lado;
  final TipoPredio tipo;
  final int x, y;
  double vida;

  /// Andamento da construção (0 a 1).
  double obra;

  /// Unidades na fila de treino (já pagas).
  final List<TipoUnidade> fila = [];
  double progressoFila = 0;
  double recarga = 0;

  /// Tecnologia sendo pesquisada (ferraria) e o andamento (0 a 1).
  Tecnologia? pesquisa;
  double progressoPesquisa = 0;

  /// Vida extra das tecnologias (torres fortes, muros de pedra): 1 = o dobro.
  double bonusVida = 0;

  /// Incêndio: 0 = apagado, até 1 = no máximo. [fogoDe]: quem pôs o fogo (conta como dano desse lado).
  double fogo = 0;
  Lado? fogoDe;

  /// Centro tomado de outro reino: a vila trabalha sozinha para o dono (treina aldeões e paga impostos).
  bool conquistado = false;
  bool get queimando => fogo > 0;

  DadosPredio get dados => dadosDoPredio[tipo]!;
  double get vidaMaxima => dados.vida * (1 + bonusVida);
  int get tamanho => dados.tamanho;
  bool get pronto => obra >= 1;
  double get cx => x + tamanho / 2;
  double get cy => y + tamanho / 2;

  /// Distância de um ponto até a borda do prédio.
  double distancia(double px, double py) {
    final dx = max(0.0, max(x - px, px - (x + tamanho)));
    final dy = max(0.0, max(y - py, py - (y + tamanho)));
    return sqrt(dx * dx + dy * dy);
  }

  bool ocupa(int cx, int cy) => cx >= x && cx < x + tamanho && cy >= y && cy < y + tamanho;
}

/// [embarcar]: indo até o barco para atravessar o mar; [buscar]/[levar]: o barco indo pegar gente / levando.
enum Tarefa { parado, mover, atacarMovendo, atacar, coletar, construir, apagar, embarcar, buscar, levar, domesticar }

/// Como o exército ataca: [frente] briga com o que tiver no caminho até o Centro; [aldeoes] caça os trabalhadores;
/// [predios] derruba a vila (casas primeiro); [centro] vai direto no Centro da Vila; [incendiar] põe fogo nos prédios.
/// Em qualquer uma, as catapultas miram primeiro muros e torres.
enum Estrategia { frente, aldeoes, predios, centro, incendiar }

/// Formação do exército do jogador ao andar e atacar: luta de perto na frente, arqueiros no meio, catapultas atrás.
enum Formacao { linha, bloco, cunha, espalhada }

class Unidade {
  Unidade(this.id, this.lado, this.tipo, this.x, this.y) : vida = dadosDaUnidade[tipo]!.vida, guardaX = x, guardaY = y;

  final int id;

  /// Muda quando o reino é conquistado.
  Lado lado;
  final TipoUnidade tipo;
  double x, y;
  double vida;

  Tarefa tarefa = Tarefa.parado;

  /// Fonte, prédio ou unidade da tarefa.
  int? alvo;

  /// Destino de mover / atacarMovendo.
  double destinoX = 0, destinoY = 0;

  /// Onde o soldado parado fica de guarda (volta para cá depois de uma briga).
  double guardaX, guardaY;

  /// Recurso que o aldeão estava coletando (volta a ele depois de construir).
  Recurso? oficio;
  Recurso? carga;
  double cargaQtd = 0;
  bool voltando = false;

  /// Alvo que o soldado atacava antes de parar para derrubar um muro no caminho.
  int? retomar;

  /// Caiu num buraco: não anda nem ataca até este tempo.
  double presoAte = 0;

  /// Quartel General para onde o soldado está indo se guardar.
  int? entrar;

  /// Tempo parado na cidade (soldado do jogador volta sozinho ao QG).
  double ocioso = 0;

  /// Marcha em formação: não anda mais rápido que isto (o passo do mais lento do grupo). 0 = livre.
  double ritmo = 0;

  /// Barco em que está (enquanto atravessa o mar fica fora do mapa, em [Mundo.abordo]).
  int? barcoId;

  /// Aldeão de uma vila conquistada (id do Centro dela): conta para a vila treinar mais gente.
  int? vila;

  /// Quando levou o último golpe (quem apanhou há pouco não se cura na base).
  double apanhouEm = -100;

  /// Bicho manso até esse tempo: o bando de um lobo que está sendo domesticado fica quieto e ninguém ataca sozinho.
  double mansoAte = -100;

  /// O que fazer depois de atravessar o mar (ou, no barco, onde deixar o pessoal).
  Tarefa? depois;
  int? alvoDepois;
  double depoisX = 0, depoisY = 0;

  /// Barco esperando gente na margem.
  double esperou = 0;

  /// Estratégia de ataque que o soldado segue (escolhe o próximo alvo sozinho depois de cada briga).
  Estrategia? foco;

  /// Aldeão fugindo do perigo: até quando corre para casa e o que fazia antes (volta quando o perigo passa).
  double fugindoAte = -100;
  Tarefa? tarefaAntes;
  int? alvoAntes;
  double _olharPerigo = 0;

  /// Quando recebeu a última ordem do jogador (obedece um pouco antes de fugir de novo).
  double ordemEm = -100;

  double recarga = 0;
  List<Point<int>> caminho = [];
  double _refazerCaminho = 0;
  int? _alvoDoCaminho;
  double _procurar = 0;

  /// Direção do último passo (para desenhar virado) e se está trabalhando (animação).
  double direcao = 1;
  bool trabalhando = false;

  /// Experiência de combate (soldados): sobe de nível e fica mais forte e esperto.
  double xp = 0;

  /// Vida extra (níveis e armaduras): 0,2 = 20% a mais.
  double bonusVida = 0;

  /// 0 recruta, 1 veterano, 2 elite, 3 herói.
  int get nivel => experienciaDoNivel.lastIndexWhere((x) => xp >= x);

  DadosUnidade get dados => dadosDaUnidade[tipo]!;
  double get vidaMaxima => dados.vida * (1 + bonusVida);
  bool get aldeao => tipo == TipoUnidade.aldeao;

  /// Anda na água (barco de transporte ou navio de guerra).
  bool get barco => tipo == TipoUnidade.barco || tipo == TipoUnidade.navio;

  /// Barco que leva gente.
  bool get transporte => tipo == TipoUnidade.barco;
  bool get bicho => lado == Lado.natureza;
  bool get soldado => !aldeao && !barco;
}

/// Flecha ou pedra voando (só para desenhar).
/// Armadilha de fogo acesa: queima quem não é do [lado] em volta até [ate].
class Fogo {
  Fogo(this.x, this.y, this.lado, this.ate);
  final double x, y;
  final Lado lado;
  final double ate;
}

/// Armadilha que disparou (para o desenho: estacas saindo do chão, poeira do buraco).
class Disparo {
  Disparo(this.x, this.y, this.tipo, this.tempo);
  final double x, y;
  final TipoPredio tipo;
  final double tempo;
}

/// Recursos tomados do inimigo (aparecem subindo no mapa por um instante).
class Saque {
  Saque(this.x, this.y, this.ganho, this.tempo, {this.aldeoes = 0, this.conquista});
  final double x, y;
  final Map<Recurso, int> ganho;
  final double tempo;

  /// Aldeões do reino derrotado que passaram a trabalhar para você.
  final int aldeoes;

  /// Reino conquistado (a vila inteira passou para o jogador).
  final Lado? conquista;
}

class Projetil {
  Projetil(this.x0, this.y0, this.x1, this.y1, this.duracao, {this.pedra = false});
  final double x0, y0, x1, y1, duracao;
  final bool pedra;
  double t = 0;
}

/// Ataque que chega pela borda de cima (fases de sobreviver).
class Onda {
  const Onda(this.tempo, this.unidades);
  final double tempo;
  final Map<TipoUnidade, int> unidades;
}

/// [livre]: modo livre, sem vitória (só acaba se o Centro do jogador cair).
enum Objetivo { destruir, sobreviver, juntar, livre }

enum Fim { emAndamento, vitoria, derrota }

/// Estado de uma partida em tempo real. Dart puro: as telas chamam [passo] a cada quadro.
class Mundo {
  Mundo({
    required this.largura,
    required this.altura,
    required this.objetivo,
    this.ondas = const [],
    this.meta = const {},
    int semente = 1,
  }) : sorte = Random(semente);

  final int largura, altura;
  final Objetivo objetivo;
  final List<Onda> ondas;

  /// Recursos a juntar (objetivo juntar).
  final Map<Recurso, int> meta;
  final Random sorte;

  final Map<int, Fonte> fontes = {};
  final Map<int, Predio> predios = {};
  final Map<int, Unidade> unidades = {};

  /// Soldados guardados nos Quartéis Generais (fora do mapa: ninguém os vê nem os ataca). [Unidade.entrar] diz em qual.
  final Map<int, Unidade> guarnicao = {};

  /// Quem está dentro de um barco atravessando o mar (fora do mapa, como a guarnição do QG).
  final Map<int, Unidade> abordo = {};
  final List<Projetil> projeteis = [];
  final Map<Lado, Map<Recurso, double>> estoque = {
    for (final l in Lado.values) l: {for (final r in Recurso.values) r: 0.0},
  };

  /// Unidades e prédios que o lado pode fazer (o resto aparece com cadeado).
  Set<TipoUnidade> unidadesLiberadas = TipoUnidade.values.toSet();
  Set<TipoPredio> prediosLiberados = TipoPredio.values.toSet();

  /// Tudo que cada lado já coletou (objetivo juntar conta isto, não o que sobrou no estoque).
  final Map<Lado, Map<Recurso, double>> coletado = {
    for (final l in Lado.values) l: {for (final r in Recurso.values) r: 0.0},
  };

  /// Quanto de cada recurso os aldeões novos devem buscar (cada lado ajusta o seu).
  final Map<Lado, Map<Recurso, double>> pesos = {
    for (final l in Lado.values) l: {Recurso.comida: 0.45, Recurso.madeira: 0.35, Recurso.ouro: 0.2},
  };

  /// Lados com base no mapa (os inimigos das fases de sobreviver não têm).
  final Set<Lado> lados = {Lado.jogador};

  /// Onde estava o Centro da Vila de cada lado no começo (a segunda chance o põe de volta aqui).
  final Map<Lado, Point<int>> lugarDoCentro = {};

  double tempo = 0;
  int ondasEnviadas = 0;
  Fim fim = Fim.emAndamento;
  int _proximoId = 1;

  /// Quantos de cada tipo o jogador perdeu / derrubou (para o resultado).
  int baixasJogador = 0, baixasInimigo = 0;

  /// Formação escolhida pelo jogador (null = cada um do seu jeito, espalhados em volta do ponto).
  Formacao? formacao;

  /// Vizinhos em paz com o jogador (modo livre): ninguém ataca sozinho até a paz acabar.
  final emPaz = <Lado>{};

  /// Cenário (só muda o desenho; os recursos já vêm postos pela fase).
  Cenario cenario = Cenario.campo;

  /// Modo livre: o jogador constrói em qualquer canto do mapa (só não colado num Centro inimigo).
  bool obraLivre = false;

  /// Os reinos inimigos são aliados entre si? (Hoje ninguém é amigo: nem nas fases nem no modo livre.)
  bool vizinhosAliados = false;

  // ---------- fogo ----------

  /// Pega fogo? Armadilhas, poço, mina e muro de pedra não.
  bool queimavel(Predio p) => switch (p.tipo) {
    TipoPredio.poco || TipoPredio.mina => false,
    TipoPredio.muro => !tem(p.lado, Tecnologia.muros),
    _ => !armadilhas.contains(p.tipo),
  };

  /// [de] põe fogo no prédio (se já estava queimando, aviva). Acaba a paz como um ataque.
  bool atearFogo(Predio p, Lado de) {
    if (!queimavel(p)) return false;
    if (de != p.lado) _quebrarPaz(p.lado, de);
    p
      ..fogo = max(p.fogo, fogoInicial)
      ..fogoDe = de;
    return true;
  }

  void _passoFogo(Predio p, double dt) {
    p.fogo = min(1, p.fogo + fogoCresce * dt);
    // Espalha para os prédios encostados.
    for (final o in predios.values) {
      if (o.id == p.id || o.queimando || !queimavel(o)) continue;
      if (o.distancia(p.cx, p.cy) > p.tamanho / 2 + 0.6) continue;
      if (sorte.nextDouble() < fogoEspalha * p.fogo * dt) atearFogo(o, p.fogoDe ?? p.lado);
    }
    final dano = p.vidaMaxima * danoDoIncendio * p.fogo * dt;
    if (p.vida - dano > 0) {
      p.vida -= dano;
    } else {
      _ferirPredio(p, dano, p.fogoDe ?? p.lado);
    }
  }

  /// Manda até [n] aldeões do dono (os mais perto) apagarem o fogo. Devolve quantos foram.
  int mandarApagar(Predio p, {int n = 3}) {
    if (!p.queimando) return 0;
    final ja = unidades.values.where((u) => u.tarefa == Tarefa.apagar && u.alvo == p.id).length;
    final livres = aldeoesDe(p.lado).where((u) => u.tarefa != Tarefa.apagar).toList()
      ..sort((a, b) => p.distancia(a.x, a.y).compareTo(p.distancia(b.x, b.y)));
    final vao = livres.take(max(0, n - ja)).toList();
    for (final u in vao) {
      u
        ..tarefa = Tarefa.apagar
        ..alvo = p.id
        ..trabalhando = false
        ..caminho = [];
      _rotaAte(u, p.id);
    }
    return vao.length;
  }

  bool pertoDePoco(Predio p) =>
      prediosDe(p.lado).any((o) => o.tipo == TipoPredio.poco && o.pronto && o.distancia(p.cx, p.cy) <= raioDoPoco);

  void _passoApagar(Unidade u, double dt) {
    final p = predios[u.alvo ?? -1];
    if (p == null || !p.queimando) {
      _depoisDaBriga(u);
      return;
    }
    if (p.distancia(u.x, u.y) > 0.9) {
      u.trabalhando = false;
      if (u.caminho.isEmpty) _rotaAte(u, p.id);
      if (u.caminho.isEmpty) {
        _passo(u, p.cx, p.cy, dt);
      } else {
        _seguir(u, dt);
      }
      return;
    }
    u.trabalhando = true;
    u.direcao = p.cx > u.x ? 1 : -1;
    p.fogo -= apagaPorAldeao * (pertoDePoco(p) ? aguaDoPoco : 1) * dt;
    if (p.fogo <= 0) {
      p
        ..fogo = 0
        ..fogoDe = null;
      _depoisDaBriga(u);
    }
  }

  /// Soldados vão pôr fogo neste prédio (e depois nos outros, um atrás do outro).
  void atearFogoCom(Iterable<int> ids, Predio p) {
    for (final id in ids) {
      final u = unidades[id];
      if (u == null || !u.soldado) continue;
      _atacar(u, p.id);
      u
        ..foco = Estrategia.incendiar
        ..destinoX = p.cx
        ..destinoY = p.cy
        ..voltando = true;
    }
  }

  // ---------- Quartel General ----------

  Iterable<Unidade> guardadosEm(Predio qg) => guarnicao.values.where((u) => u.entrar == qg.id);

  /// QG pronto do lado com vaga (o mais perto de x, y).
  bool guardaEm(Predio p) => p.tipo == TipoPredio.quartelGeneral;

  /// Soldado inimigo parado em casa fica "dentro" da vila dele: o jogador não o vê até chegar perto
  /// (ou até ele sair para brigar). É só o desenho; a briga é a mesma.
  bool escondido(Unidade u) {
    if (u.lado == Lado.jogador || !u.soldado || u.tarefa != Tarefa.parado) return false;
    final c = centroDe(u.lado);
    if (c == null || c.distancia(u.x, u.y) > raioDaCidade) return false;
    for (final o in unidades.values) {
      if (o.lado == Lado.jogador && _dist(o.x, o.y, u.x, u.y) < distanciaParaVer) return false;
    }
    return true;
  }

  Predio? quartelGeneralCom(Lado l, {double? x, double? y}) {
    Predio? melhor;
    var dist = double.infinity;
    for (final p in prediosDe(l)) {
      if (!guardaEm(p) || !p.pronto) continue;
      final ocupado = guardadosEm(p).length + unidades.values.where((u) => u.entrar == p.id).length;
      if (ocupado >= vagasDoQuartelGeneral) continue;
      final d = x == null ? 0.0 : p.distancia(x, y!);
      if (d < dist) {
        dist = d;
        melhor = p;
      }
    }
    return melhor;
  }

  /// Manda os soldados (ids) se guardarem no QG mais perto. Devolve quantos foram.
  int guardarNoQuartelGeneral(List<int> ids) {
    var n = 0;
    for (final id in ids) {
      final u = unidades[id];
      if (u == null || !u.soldado) continue;
      final qg = quartelGeneralCom(u.lado, x: u.x, y: u.y);
      if (qg == null) break;
      _irPara(u, qg);
      n++;
    }
    return n;
  }

  void _irPara(Unidade u, Predio qg) {
    final c = Point(qg.cx, qg.cy);
    u.ocioso = 0;
    u
      ..entrar = qg.id
      ..alvo = null
      ..retomar = null
      ..tarefa = Tarefa.mover
      ..destinoX = c.x
      ..destinoY = c.y;
    _rota(u, c.x, c.y);
  }

  /// Chegou perto do QG: some do mapa.
  bool _entrouNoQuartel(Unidade u) {
    final qg = predios[u.entrar ?? -1];
    if (qg == null || !qg.pronto || qg.lado != u.lado) {
      u.entrar = null;
      return false;
    }
    if (qg.distancia(u.x, u.y) > 1.3) return false;
    unidades.remove(u.id);
    u
      ..tarefa = Tarefa.parado
      ..caminho = [];
    guarnicao[u.id] = u;
    return true;
  }

  /// Todos os guardados do QG saem e ficam de guarda na porta. Devolve os ids.
  List<int> soltar(Predio qg) {
    final saem = guardadosEm(qg).toList();
    for (final u in saem) {
      guarnicao.remove(u.id);
      final c = _casaPerto(qg);
      u
        ..x = c.x + 0.5
        ..y = c.y + 0.5
        ..entrar = null
        ..tarefa = Tarefa.parado
        ..guardaX = c.x + 0.5
        ..guardaY = c.y + 0.5;
      unidades[u.id] = u;
    }
    return [for (final u in saem) u.id];
  }

  /// Solta todos os QGs do lado (botão Atacar!).
  List<int> soltarTodos(Lado l) => [for (final qg in prediosDe(l).where(guardaEm).toList()) ...soltar(qg)];

  /// Soldado do jogador parado na cidade, sem inimigo perto, volta sozinho ao QG (a cidade fica arrumada).
  void _voltarAoQuartel(Unidade u, double dt) {
    if (u.lado != Lado.jogador || u.tarefa != Tarefa.parado) return;
    u.ocioso += dt;
    if (u.ocioso < recolherDepoisDe) return;
    u.ocioso = 0;
    final centro = centroDe(u.lado);
    if (centro == null || centro.distancia(u.x, u.y) > raioDaCidade) return;
    if (_inimigoPerto(u.lado, u.x, u.y, alertaDoQuartelGeneral, soUnidades: true) != null) return;
    final qg = quartelGeneralCom(u.lado, x: u.x, y: u.y);
    if (qg != null) _irPara(u, qg);
  }

  /// Inimigo perto do QG ou do Centro: os guardados saem para brigar.
  void _alertaDoQuartel(Predio qg) {
    if (!guarnicao.values.any((u) => u.entrar == qg.id)) return;
    final centro = centroDe(qg.lado);
    Unidade? invasor;
    for (final u in unidades.values) {
      if (!hostis(u.lado, qg.lado)) continue;
      if (qg.distancia(u.x, u.y) < alertaDoQuartelGeneral ||
          (centro != null && centro.distancia(u.x, u.y) < alertaDoQuartelGeneral - 2)) {
        invasor = u;
        break;
      }
    }
    if (invasor == null) return;
    moverPara(soltar(qg), invasor.x, invasor.y, atacando: true);
  }

  /// Quem briga com quem: com o jogador, só se não estiverem em paz; os reinos entre si, sempre.
  bool hostis(Lado a, Lado b) {
    if (a == b) return false;
    if (a == Lado.natureza || b == Lado.natureza) return true;
    if (a != Lado.jogador && b != Lado.jogador) return !vizinhosAliados;
    return !emPaz.contains(a == Lado.jogador ? b : a);
  }

  /// A paz com [l] acaba (o jogador atacou ou chegou com o exército perto).
  void declararGuerra(Lado l) => emPaz.remove(l);

  /// Armadilhas no chão (casa -> prédio): não bloqueiam a passagem.
  final _armadilhaEm = <int, int>{};
  final fogos = <Fogo>[];
  final disparos = <Disparo>[];

  /// Saques recentes do jogador (para o desenho) e o total saqueado na partida.
  final saques = <Saque>[];
  final saqueado = {for (final r in Recurso.values) r: 0};

  late final List<bool> _bloqueado = List.filled(largura * altura, false);

  /// Tecnologias já pesquisadas por cada lado.
  final Map<Lado, Set<Tecnologia>> tecnologias = {for (final l in Lado.values) l: <Tecnologia>{}};

  /// Preço no mercado (ouro por 100) da comida e da madeira. Vender barateia; comprar encarece.
  final Map<Recurso, double> precos = {Recurso.comida: precoInicial, Recurso.madeira: precoInicial};

  /// Casa do mapa → id do muro que está nela (soldados inimigos derrubam o muro que fecha o caminho).
  final Map<int, int> _muroEm = {};

  bool tem(Lado l, Tecnologia t) => tecnologias[l]!.contains(t);

  // ---------- montar o mapa ----------

  /// Água do rio (casas por onde ninguém passa) e as pontes (só enfeite: são casas livres no meio do rio).
  final Set<Point<int>> agua = {}, pontes = {};

  void porAgua(int x, int y) {
    if (!dentro(x, y)) return;
    agua.add(Point(x, y));
    _bloqueado[y * largura + x] = true;
    _ehAgua[y * largura + x] = true;
    _ilhas = null;
  }

  late final List<bool> _ehAgua = List.filled(largura * altura, false);
  bool ehAgua(int x, int y) => dentro(x, y) && _ehAgua[y * largura + x];

  /// Pedaço de terra (ou de água) de cada casa: terras separadas pelo mar têm números diferentes;
  /// a água tem números negativos (cada mar ou lago o seu).
  List<int>? _ilhas;
  List<int> get _mapaDeIlhas => _ilhas ??= _contarIlhas();

  List<int> _contarIlhas() {
    final n = largura * altura;
    final marca = List<int>.filled(n, 0);
    var terra = 0, mar = 0;
    for (var i = 0; i < n; i++) {
      if (marca[i] != 0) continue;
      final agua = _ehAgua[i];
      final num = agua ? -(++mar) : ++terra;
      final pilha = [i];
      marca[i] = num;
      while (pilha.isNotEmpty) {
        final c = pilha.removeLast();
        final cx = c % largura, cy = c ~/ largura;
        for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
          final nx = cx + dx, ny = cy + dy;
          if (!dentro(nx, ny)) continue;
          final j = ny * largura + nx;
          if (marca[j] == 0 && _ehAgua[j] == agua) {
            marca[j] = num;
            pilha.add(j);
          }
        }
      }
    }
    return marca;
  }

  /// Número da terra (positivo) ou da água (negativo) da casa (x, y).
  int ilhaEm(double x, double y) {
    final cx = x.floor().clamp(0, largura - 1), cy = y.floor().clamp(0, altura - 1);
    return _mapaDeIlhas[cy * largura + cx];
  }

  /// Os dois pontos estão em terras separadas pela água?
  bool separados(double ax, double ay, double bx, double by) {
    if (agua.isEmpty) return false;
    final a = ilhaEm(ax, ay), b = ilhaEm(bx, by);
    return a > 0 && b > 0 && a != b;
  }

  /// Casa de água do mar [mar] encostada na terra [ilha], a mais perto de (x, y).
  ///
  /// Com [chao], só vale margem cujo chão está nesse conjunto (casas aonde quem embarca consegue andar).
  Point<int>? costa(int ilha, int mar, double x, double y, {Set<int>? chao}) {
    Point<int>? melhor;
    var d = double.infinity;
    final mapa = _mapaDeIlhas;
    for (final a in agua) {
      if (mapa[a.y * largura + a.x] != mar) continue;
      var encosta = false;
      for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final nx = a.x + dx, ny = a.y + dy;
        // A margem precisa de chão livre (sem árvore nem prédio) para a gente chegar até o barco.
        if (dentro(nx, ny) &&
            mapa[ny * largura + nx] == ilha &&
            livre(nx, ny) &&
            (chao == null || chao.contains(ny * largura + nx))) {
          encosta = true;
        }
      }
      if (!encosta) continue;
      final dd = _dist(a.x + 0.5, a.y + 0.5, x, y);
      if (dd < d) {
        d = dd;
        melhor = a;
      }
    }
    return melhor;
  }

  /// Água encostada no porto (onde o barco novo aparece).
  Point<int>? aguaPerto(Predio p) {
    for (var r = 1; r <= 2; r++) {
      for (var x = p.x - r; x < p.x + p.tamanho + r; x++) {
        for (var y = p.y - r; y < p.y + p.tamanho + r; y++) {
          if (ehAgua(x, y)) return Point(x, y);
        }
      }
    }
    return null;
  }

  /// A água encostada em (x, y) leva até a terra de algum Centro inimigo?
  bool _portoServe(Lado l, int x, int y, int t) {
    final mares = <int>{};
    for (var i = x - 1; i <= x + t; i++) {
      for (var j = y - 1; j <= y + t; j++) {
        if (ehAgua(i, j)) mares.add(_mapaDeIlhas[j * largura + i]);
      }
    }
    for (final p in predios.values) {
      if (p.tipo != TipoPredio.centro || p.lado == l) continue;
      for (final mar in mares) {
        if (costa(ilhaEm(p.cx, p.cy), mar, p.cx, p.cy) != null) return true;
      }
    }
    return false;
  }

  bool _encostaNaAgua(int x, int y, int t) {
    for (var i = x - 1; i <= x + t; i++) {
      for (var j = y - 1; j <= y + t; j++) {
        if (ehAgua(i, j)) return true;
      }
    }
    return false;
  }

  Fonte porFonte(TipoFonte tipo, int x, int y) {
    final f = Fonte(_proximoId++, tipo, x, y);
    fontes[f.id] = f;
    _bloqueado[y * largura + x] = true;
    return f;
  }

  Predio porPredio(Lado lado, TipoPredio tipo, int x, int y, {bool pronto = true}) {
    final p = Predio(_proximoId++, lado, tipo, x, y, pronto: pronto);
    predios[p.id] = p;
    if (armadilhas.contains(tipo)) {
      _marcarArmadilha(p, p.id);
    } else {
      for (var i = x; i < x + p.tamanho; i++) {
        for (var j = y; j < y + p.tamanho; j++) {
          _bloqueado[j * largura + i] = true;
        }
      }
    }
    lados.add(lado);
    if (tipo == TipoPredio.centro) lugarDoCentro.putIfAbsent(lado, () => Point(x, y));
    if (tipo == TipoPredio.muro) _muroEm[y * largura + x] = p.id;
    _bonusDoPredio(p);
    return p;
  }

  void _bonusDoPredio(Predio p) {
    final antes = p.vidaMaxima;
    p.bonusVida = switch (p.tipo) {
      TipoPredio.muro when tem(p.lado, Tecnologia.muros) => 1,
      TipoPredio.torre || TipoPredio.centro || TipoPredio.balista when tem(p.lado, Tecnologia.torres) => 0.5,
      _ => 0,
    };
    if (p.pronto) p.vida = min(p.vidaMaxima, p.vida + (p.vidaMaxima - antes).clamp(0, double.infinity));
  }

  void _bonusDaUnidade(Unidade u) {
    final antes = u.vidaMaxima;
    u.bonusVida = u.aldeao ? 0 : u.nivel * bonusPorNivel + (tem(u.lado, Tecnologia.armaduras) ? 0.2 : 0);
    u.vida = min(u.vidaMaxima, u.vida + (u.vidaMaxima - antes).clamp(0, double.infinity));
  }

  Unidade porUnidade(Lado lado, TipoUnidade tipo, double x, double y) {
    final u = Unidade(_proximoId++, lado, tipo, x, y);
    unidades[u.id] = u;
    if (u.soldado && tem(lado, Tecnologia.armaduras)) _bonusDaUnidade(u);
    return u;
  }

  // ---------- salvar e continuar ----------

  /// Fotografia do que muda durante a partida (o terreno, rio e pontes vêm da fase).
  Map<String, Object?> salvar() {
    Map<String, double> recursos(Map<Recurso, double> m) => {for (final e in m.entries) e.key.name: e.value};
    Map<String, Object?> lados(Map<Lado, Map<Recurso, double>> m) => {
      for (final e in m.entries) e.key.name: recursos(e.value),
    };
    return {
      'tempo': tempo,
      'ondasEnviadas': ondasEnviadas,
      'proximoId': _proximoId,
      'baixas': [baixasJogador, baixasInimigo],
      'saqueado': {for (final e in saqueado.entries) e.key.name: e.value},
      'emPaz': [for (final l in emPaz) l.name],
      'formacao': ?formacao?.name,
      'reinosNovos': {for (final e in reinoNovoEm.entries) e.key.name: e.value},
      'nasceram': {for (final e in nasceuEm.entries) e.key.name: e.value},
      'geracao': geracao,
      if (_fechado != null)
        'terras': [
          for (var i = 0; i < _fechado!.length; i++)
            if (!_fechado![i]) i,
        ],
      'fogos': [
        for (final f in fogos) [f.x, f.y, f.lado.index, f.ate],
      ],
      'estoque': lados(estoque),
      'coletado': lados(coletado),
      'pesos': lados(pesos),
      'lados': [for (final l in this.lados) l.name],
      'tecnologias': {
        for (final e in tecnologias.entries)
          if (e.value.isNotEmpty) e.key.name: [for (final t in e.value) t.name],
      },
      'precos': recursos(precos),
      'fontes': [
        for (final f in fontes.values) [f.id, f.tipo.index, f.x, f.y, f.quantidade],
      ],
      'predios': [
        for (final p in predios.values)
          {
            'id': p.id,
            'lado': p.lado.index,
            'tipo': p.tipo.index,
            'x': p.x,
            'y': p.y,
            'vida': p.vida,
            'obra': p.obra,
            'fila': [for (final t in p.fila) t.index],
            'progressoFila': p.progressoFila,
            'recarga': p.recarga,
            'pesquisa': p.pesquisa?.name,
            'progressoPesquisa': p.progressoPesquisa,
            if (p.queimando) 'fogo': [p.fogo, (p.fogoDe ?? p.lado).index],
            if (p.conquistado) 'conquistado': true,
          },
      ],
      'unidades': [
        for (final u in [...unidades.values, ...guarnicao.values, ...abordo.values])
          {
            if (guarnicao.containsKey(u.id)) 'dentro': true,
            'barco': ?u.barcoId,
            'vila': ?u.vila,
            if (u.depois != null) 'depois': [u.depois!.index, u.alvoDepois, u.depoisX, u.depoisY],
            if (u.barco) 'cais': [u.esperou, u.depoisX, u.depoisY],
            'entrar': ?u.entrar,
            if (u.foco != null) 'foco': u.foco!.index,
            'id': u.id,
            'lado': u.lado.index,
            'tipo': u.tipo.index,
            'x': u.x,
            'y': u.y,
            'vida': u.vida,
            'tarefa': u.tarefa.index,
            'alvo': u.alvo,
            'destino': [u.destinoX, u.destinoY],
            'guarda': [u.guardaX, u.guardaY],
            'oficio': u.oficio?.index,
            'carga': u.carga?.index,
            'cargaQtd': u.cargaQtd,
            'voltando': u.voltando,
            'retomar': ?u.retomar,
            'recarga': u.recarga,
            'caminho': [
              for (final c in u.caminho) ...[c.x, c.y],
            ],
            'alvoDoCaminho': u._alvoDoCaminho,
            'direcao': u.direcao,
            'xp': u.xp,
            if (u.presoAte > 0) 'preso': u.presoAte,
          },
      ],
    };
  }

  /// Põe de volta o que [salvar] guardou. O mundo deve vir da mesma fase (mesmo terreno, rio e pontes).
  void restaurar(Map<String, Object?> j) {
    double d(Object? v) => (v as num).toDouble();
    void recursos(Map<Lado, Map<Recurso, double>> destino, Object? origem) {
      for (final e in (origem as Map).entries) {
        final lado = Lado.values.byName(e.key as String);
        for (final r in (e.value as Map).entries) {
          destino[lado]![Recurso.values.byName(r.key as String)] = d(r.value);
        }
      }
    }

    tempo = d(j['tempo']);
    ondasEnviadas = j['ondasEnviadas'] as int;
    _proximoId = j['proximoId'] as int;
    final baixas = j['baixas'] as List;
    baixasJogador = baixas[0] as int;
    baixasInimigo = baixas[1] as int;
    final f = j['formacao'] as String?;
    formacao = f == null ? null : Formacao.values.byName(f);
    reinoNovoEm
      ..clear()
      ..addAll({
        for (final e in ((j['reinosNovos'] as Map?) ?? const {}).entries)
          Lado.values.byName(e.key as String): (e.value as num).toDouble(),
      });
    nasceuEm
      ..clear()
      ..addAll({
        for (final e in ((j['nasceram'] as Map?) ?? const {}).entries)
          Lado.values.byName(e.key as String): (e.value as num).toDouble(),
      });
    geracao = (j['geracao'] as int?) ?? 0;
    final abertas = j['terras'] as List?;
    if (abertas != null && _fechado != null) {
      _fechado!.fillRange(0, _fechado!.length, true);
      for (final i in abertas) {
        if ((i as int) < _fechado!.length) _fechado![i] = false;
      }
    }
    emPaz
      ..clear()
      ..addAll([for (final l in (j['emPaz'] as List?) ?? const []) Lado.values.byName(l as String)]);
    for (final f in (j['fogos'] as List?) ?? const []) {
      final l = f as List;
      fogos.add(Fogo(d(l[0]), d(l[1]), Lado.values[l[2] as int], d(l[3])));
    }
    final sq = (j['saqueado'] as Map?) ?? const {};
    for (final r in Recurso.values) {
      saqueado[r] = (sq[r.name] as num?)?.toInt() ?? 0;
    }
    recursos(estoque, j['estoque']);
    recursos(coletado, j['coletado']);
    recursos(pesos, j['pesos']);
    lados
      ..clear()
      ..addAll([for (final l in j['lados'] as List) Lado.values.byName(l as String)]);
    for (final e in ((j['tecnologias'] as Map?) ?? const {}).entries) {
      tecnologias[Lado.values.byName(e.key as String)]!.addAll([
        for (final t in e.value as List) Tecnologia.values.byName(t as String),
      ]);
    }
    for (final e in ((j['precos'] as Map?) ?? const {}).entries) {
      precos[Recurso.values.byName(e.key as String)] = d(e.value);
    }
    _muroEm.clear();

    fontes.clear();
    predios.clear();
    unidades.clear();
    guarnicao.clear();
    projeteis.clear();
    _bloqueado.fillRange(0, _bloqueado.length, false);
    for (final a in agua) {
      _bloqueado[a.y * largura + a.x] = true;
    }
    for (final f in j['fontes'] as List) {
      final l = f as List;
      final fonte = Fonte(l[0] as int, TipoFonte.values[l[1] as int], l[2] as int, l[3] as int)..quantidade = d(l[4]);
      fontes[fonte.id] = fonte;
      _bloqueado[fonte.y * largura + fonte.x] = true;
    }
    for (final o in j['predios'] as List) {
      final m = o as Map;
      final p =
          Predio(
              m['id'] as int,
              Lado.values[m['lado'] as int],
              TipoPredio.values[m['tipo'] as int],
              m['x'] as int,
              m['y'] as int,
            )
            ..vida = d(m['vida'])
            ..obra = d(m['obra'])
            ..progressoFila = d(m['progressoFila'])
            ..recarga = d(m['recarga']);
      p.fila.addAll([for (final t in m['fila'] as List) TipoUnidade.values[t as int]]);
      if (m['pesquisa'] != null) {
        p
          ..pesquisa = Tecnologia.values.byName(m['pesquisa'] as String)
          ..progressoPesquisa = d(m['progressoPesquisa']);
      }
      p.conquistado = m['conquistado'] == true;
      final fogo = m['fogo'] as List?;
      if (fogo != null) {
        p
          ..fogo = d(fogo[0])
          ..fogoDe = Lado.values[fogo[1] as int];
      }
      predios[p.id] = p;
      if (p.tipo == TipoPredio.muro) _muroEm[p.y * largura + p.x] = p.id;
      final vida = p.vida;
      _bonusDoPredio(p);
      p.vida = vida;
      if (armadilhas.contains(p.tipo)) {
        _marcarArmadilha(p, p.id);
        continue;
      }
      for (var i = p.x; i < p.x + p.tamanho; i++) {
        for (var k = p.y; k < p.y + p.tamanho; k++) {
          _bloqueado[k * largura + i] = true;
        }
      }
    }
    for (final o in j['unidades'] as List) {
      final m = o as Map;
      final destino = m['destino'] as List, guarda = m['guarda'] as List, caminho = m['caminho'] as List;
      final u =
          Unidade(
              m['id'] as int,
              Lado.values[m['lado'] as int],
              TipoUnidade.values[m['tipo'] as int],
              d(m['x']),
              d(m['y']),
            )
            ..vida = d(m['vida'])
            ..tarefa = Tarefa.values[m['tarefa'] as int]
            ..alvo = m['alvo'] as int?
            ..destinoX = d(destino[0])
            ..destinoY = d(destino[1])
            ..guardaX = d(guarda[0])
            ..guardaY = d(guarda[1])
            ..oficio = m['oficio'] == null ? null : Recurso.values[m['oficio'] as int]
            ..carga = m['carga'] == null ? null : Recurso.values[m['carga'] as int]
            ..cargaQtd = d(m['cargaQtd'])
            ..voltando = m['voltando'] as bool
            ..retomar = (m['retomar'] as num?)?.toInt()
            ..recarga = d(m['recarga'])
            ..direcao = d(m['direcao'])
            .._alvoDoCaminho = m['alvoDoCaminho'] as int?;
      u.caminho = [for (var i = 0; i + 1 < caminho.length; i += 2) Point(caminho[i] as int, caminho[i + 1] as int)];
      u.xp = d(m['xp'] ?? 0);
      u.presoAte = d(m['preso'] ?? 0);
      u.entrar = (m['entrar'] as num?)?.toInt();
      if (m['foco'] != null) u.foco = Estrategia.values[m['foco'] as int];
      final vida = u.vida;
      _bonusDaUnidade(u);
      u.vida = vida;
      u.barcoId = (m['barco'] as num?)?.toInt();
      u.vila = (m['vila'] as num?)?.toInt();
      if (m['depois'] case [final int t, final Object? a, final num x, final num y]) {
        u
          ..depois = Tarefa.values[t]
          ..alvoDepois = (a as num?)?.toInt()
          ..depoisX = x.toDouble()
          ..depoisY = y.toDouble();
      }
      if (m['cais'] case [final num e, final num x, final num y]) {
        u
          ..esperou = e.toDouble()
          ..depoisX = x.toDouble()
          ..depoisY = y.toDouble();
      }
      if (m['dentro'] == true) {
        guarnicao[u.id] = u;
      } else if (u.barcoId != null) {
        abordo[u.id] = u;
      } else {
        unidades[u.id] = u;
      }
    }
  }

  // ---------- consultas ----------

  bool dentro(int x, int y) => x >= 0 && y >= 0 && x < largura && y < altura;
  bool livre(int x, int y) => dentro(x, y) && !_bloqueado[y * largura + x] && !fechado(x, y);

  // ---------- terras novas (modo livre) ----------

  /// Lado de cada bloco de terra (casas). O mundo é feito de blocos que começam fechados (névoa) e se abrem.
  static const blocoDeTerra = 10;

  /// Raio (casas) que se abre em volta de uma vila conquistada.
  static const raioDaConquista = 24.0;

  /// Raio (casas) que se abre em volta de um soldado que chega à borda da névoa.
  static const raioDoExplorador = 3.0;

  /// `true` = bloco fechado. Fica `null` fora do modo "terras novas" (mapa inteiro aberto).
  List<bool>? _fechado;

  /// Quando as terras se abriram pela última vez (para o aviso na tela) e quantos blocos já estão abertos.
  double? abriuTerraEm;

  /// Chamado ao abrir um bloco (x, y, largura, altura em casas): quem monta o mapa põe bosques, minas e bichos nele.
  void Function(int x, int y, int w, int h)? aoAbrirTerra;

  bool get temTerras => _fechado != null;
  int get _colunasDeBloco => (largura + blocoDeTerra - 1) ~/ blocoDeTerra;
  int get _linhasDeBloco => (altura + blocoDeTerra - 1) ~/ blocoDeTerra;
  int _blocoDe(int x, int y) => (y ~/ blocoDeTerra) * _colunasDeBloco + x ~/ blocoDeTerra;

  /// Casa ainda sob a névoa (terra desconhecida): ninguém anda nem constrói ali.
  bool fechado(int x, int y) => _fechado != null && dentro(x, y) && _fechado![_blocoDe(x, y)];

  /// Casas abertas (para dosar bichos no mapa que cresce).
  int get areaAberta =>
      _fechado == null ? largura * altura : _fechado!.where((f) => !f).length * blocoDeTerra * blocoDeTerra;

  /// Liga o modo terras novas: tudo fechado, menos os blocos que cobrem o retângulo (x, y, w, h) (múltiplos do bloco).
  void fecharTerras(int x, int y, int w, int h) {
    _fechado = List.filled(_colunasDeBloco * _linhasDeBloco, true);
    for (var i = x ~/ blocoDeTerra; i < (x + w) ~/ blocoDeTerra; i++) {
      for (var j = y ~/ blocoDeTerra; j < (y + h) ~/ blocoDeTerra; j++) {
        _fechado![j * _colunasDeBloco + i] = false;
      }
    }
  }

  /// Abre os blocos cujo centro está a até [raio] casas de (cx, cy). Devolve quantos abriu.
  int abrirTerras(double cx, double cy, double raio) {
    final f = _fechado;
    if (f == null) return 0;
    var n = 0;
    for (var j = 0; j < _linhasDeBloco; j++) {
      for (var i = 0; i < _colunasDeBloco; i++) {
        if (!f[j * _colunasDeBloco + i]) continue;
        final bx = (i + 0.5) * blocoDeTerra, by = (j + 0.5) * blocoDeTerra;
        if ((bx - cx) * (bx - cx) + (by - cy) * (by - cy) > raio * raio) continue;
        f[j * _colunasDeBloco + i] = false;
        n++;
        final x0 = i * blocoDeTerra, y0 = j * blocoDeTerra;
        aoAbrirTerra?.call(x0, y0, min(blocoDeTerra, largura - x0), min(blocoDeTerra, altura - y0));
      }
    }
    if (n > 0) abriuTerraEm = tempo;
    return n;
  }

  double _esperaDeTerras = 0;

  /// Vila conquistada abre terra em volta; soldado do jogador na borda da névoa abre o bloco vizinho.
  void _passoDeTerras(double dt) {
    if (_fechado == null) return;
    _esperaDeTerras -= dt;
    if (_esperaDeTerras > 0) return;
    _esperaDeTerras = 1;
    for (final p in prediosDe(Lado.jogador).toList()) {
      if (p.tipo == TipoPredio.centro && p.conquistado && p.pronto) abrirTerras(p.cx, p.cy, raioDaConquista);
    }
    for (final u in unidadesDe(Lado.jogador).toList()) {
      if (!u.soldado) continue;
      final r = raioDoExplorador.ceil();
      for (var i = -r; i <= r; i += r) {
        for (var j = -r; j <= r; j += r) {
          final x = u.x.floor() + i, y = u.y.floor() + j;
          if (fechado(x, y)) {
            abrirTerras((x ~/ blocoDeTerra + 0.5) * blocoDeTerra, (y ~/ blocoDeTerra + 0.5) * blocoDeTerra, 1);
          }
        }
      }
    }
  }

  Iterable<Unidade> unidadesDe(Lado l) => unidades.values.where((u) => u.lado == l);
  Iterable<Predio> prediosDe(Lado l) => predios.values.where((p) => p.lado == l);
  Iterable<Unidade> aldeoesDe(Lado l) => unidadesDe(l).where((u) => u.aldeao);
  Iterable<Unidade> soldadosDe(Lado l) => unidadesDe(l).where((u) => u.soldado);

  /// Todo o exército do lado: no mapa e guardado nos Quartéis Generais.
  Iterable<Unidade> exercitoDe(Lado l) => [
    ...soldadosDe(l),
    ...guarnicao.values.where((u) => u.lado == l),
    ...abordo.values.where((u) => u.lado == l && u.soldado),
  ];

  Predio? centroDe(Lado l) {
    for (final p in prediosDe(l)) {
      if (p.tipo == TipoPredio.centro) return p;
    }
    return null;
  }

  /// Centro da Vila do lado mais perto de (x, y).
  Predio? centroPerto(Lado l, double x, double y) {
    Predio? melhor;
    for (final p in prediosDe(l)) {
      if (p.tipo == TipoPredio.centro && (melhor == null || p.distancia(x, y) < melhor.distancia(x, y))) melhor = p;
    }
    return melhor;
  }

  double recurso(Lado l, Recurso r) => estoque[l]![r]!;

  /// Cães (lobos domesticados) não ocupam vaga na população.
  int populacao(Lado l) =>
      unidadesDe(l).where((u) => u.tipo != TipoUnidade.lobo).length +
      guarnicao.values.where((u) => u.lado == l).length +
      abordo.values.where((u) => u.lado == l).length +
      prediosDe(l).fold(0, (n, p) => n + p.fila.length);

  /// Quando o jogador tentou treinar com o exército no limite (para o aviso).
  double? exercitoCheio;

  /// Último acontecimento do modo livre (um [Acontecimento]) e quando foi, para o aviso.
  int acontecimento = -1;
  double? acontecimentoEm;

  /// Quando apareceu o último veio de ouro novo (modo livre, para o aviso).
  double? ouroNovoEm;

  /// Modo livre: o ouro do mapa acaba; se sobrou pouco, um veio novo aparece num lugar livre longe dos Centros.
  /// Devolve false se não achou lugar.
  bool veioNovo() {
    for (var tentativa = 0; tentativa < 80; tentativa++) {
      final x = 2 + sorte.nextInt(largura - 5), y = 2 + sorte.nextInt(altura - 5);
      final casas = [
        for (var i = 0; i < 2; i++)
          for (var j = 0; j < 2; j++) Point(x + i, y + j),
      ];
      // Espaço em volta para a mina e para os aldeões chegarem.
      var livreEmVolta = true;
      for (var i = x - 1; i <= x + 2 && livreEmVolta; i++) {
        for (var j = y - 1; j <= y + 2; j++) {
          if (!dentro(i, j) || !livre(i, j)) {
            livreEmVolta = false;
            break;
          }
        }
      }
      if (!livreEmVolta) continue;
      if (predios.values.any((p) => p.tipo == TipoPredio.centro && p.distancia(x + 1.0, y + 1.0) < 8)) continue;
      for (final c in casas.take(3 + sorte.nextInt(2))) {
        porFonte(TipoFonte.mina, c.x, c.y);
      }
      ouroNovoEm = tempo;
      return true;
    }
    return false;
  }

  /// Modo livre: o jogador não tem limite de população (casas viram só enfeite e abrigo).
  bool populacaoLivre = false;

  /// Limite "sem limite" (grande o bastante para nunca chegar).

  /// Maior população possível: 50 nas fases, 80 no modo livre (para todos os reinos).
  int get tetoDePopulacao => populacaoLivre ? populacaoMaximaDoLivre : populacaoMaxima;

  /// Teto que as casas alcançam: nas fases o [tetoDePopulacao]; no modo livre ele vale por reino (cada Centro da
  /// Vila conquistado soma mais [populacaoPorReino]), até [reinosQueContam] reinos: 80, 120, 160, 200.
  /// (Mais que isso pesa demais no celular.)
  int tetoDasCasas(Lado l) => populacaoLivre
      ? tetoDePopulacao + populacaoPorReino * (_prontos(l, TipoPredio.centro).clamp(1, reinosQueContam) - 1)
      : tetoDePopulacao;

  static const reinosQueContam = 4, populacaoPorReino = 40;

  /// Modo livre: o exército ocupa no máximo esta parte da população (o resto fica para os aldeões).
  static const parteDoExercito = 0.6;

  /// Quantos soldados o lado pode ter (modo livre: [parteDoExercito] do limite; nas fases, sem conta à parte).
  int limiteDoExercito(Lado l) => populacaoLivre ? (limitePopulacao(l) * parteDoExercito).floor() : 1 << 30;

  /// Soldados do lado (em campo, guardados, a bordo e na fila); cães e barcos não contam.
  int exercito(Lado l) {
    bool conta(Unidade u) => u.lado == l && u.soldado && u.tipo != TipoUnidade.lobo;
    return unidades.values.where(conta).length +
        guarnicao.values.where(conta).length +
        abordo.values.where(conta).length +
        prediosDe(l).fold(0, (n, p) => n + p.fila.where(_eSoldado).length);
  }

  static bool _eSoldado(TipoUnidade t) =>
      t != TipoUnidade.aldeao && t != TipoUnidade.barco && t != TipoUnidade.navio && t != TipoUnidade.lobo;

  /// Ainda cabe soldado novo?
  bool cabeSoldado(Lado l) => exercito(l) < limiteDoExercito(l);

  /// Teto do lado: o [tetoDasCasas] mais a água potável ([populacaoDaAgua] por estação, até [estacoesQueContam]).
  int tetoDe(Lado l) => tetoDasCasas(l) + populacaoDaAgua * min(estacoesQueContam, _prontos(l, TipoPredio.estacaoAgua));

  /// Casas (e Centros, estações de água) dão lugar para gente, até o [tetoDe] do lado.
  int limitePopulacao(Lado l) =>
      min(tetoDe(l), prediosDe(l).where((p) => p.pronto).fold(0, (n, p) => n + p.dados.populacao));

  int _prontos(Lado l, TipoPredio t) => prediosDe(l).where((p) => p.tipo == t && p.pronto).length;

  /// Energia do lado (torres eólicas e usinas solares prontas), até [energiaMaxima].
  int energia(Lado l) =>
      min(energiaMaxima, prediosDe(l).where((p) => p.pronto).fold(0, (n, p) => n + (energiaDo[p.tipo] ?? 0)));

  /// Treino e pesquisa andam mais rápido com energia.
  double ritmoDaEnergia(Lado l) => 1 + energia(l) * bonusPorEnergia;

  /// Tem água potável (estação de água pronta): a cura na base fica mais forte.
  bool temAgua(Lado l) => _prontos(l, TipoPredio.estacaoAgua) > 0;

  bool podePagar(Lado l, Custo c) => Recurso.values.every((r) => recurso(l, r) >= c.de(r));

  void pagar(Lado l, Custo c, {int sinal = -1}) {
    for (final r in Recurso.values) {
      estoque[l]![r] = recurso(l, r) + sinal * c.de(r);
    }
  }

  /// Aldeões do lado fazendo cada coisa (para o painel).
  Map<Recurso?, int> oficios(Lado l) {
    final m = <Recurso?, int>{null: 0, for (final r in Recurso.values) r: 0};
    for (final u in aldeoesDe(l)) {
      final r = switch (u.tarefa) {
        Tarefa.coletar || Tarefa.construir => u.oficio,
        _ => null,
      };
      m[r] = m[r]! + 1;
    }
    return m;
  }

  bool ocioso(Unidade u) => u.aldeao && u.tarefa == Tarefa.parado;

  Object? coisa(int id) => unidades[id] ?? predios[id] ?? fontes[id];

  // ---------- comandos (jogador e robôs usam os mesmos) ----------

  /// Põe uma unidade na fila do prédio. Paga na hora.
  bool treinar(int predioId, TipoUnidade tipo) {
    final p = predios[predioId];
    if (p == null || !p.pronto || fim != Fim.emAndamento) return false;
    if (!(treinaEm[p.tipo]?.contains(tipo) ?? false)) return false;
    if (p.lado == Lado.jogador && !unidadesLiberadas.contains(tipo)) return false;
    // O tanque só sai de uma vila com energia (torre eólica ou usina solar).
    if (tipo == TipoUnidade.tanque && energia(p.lado) == 0) return false;
    if (p.fila.length >= 5) return false;
    final custo = dadosDaUnidade[tipo]!.custo;
    if (!podePagar(p.lado, custo)) return false;
    if (populacao(p.lado) >= limitePopulacao(p.lado)) return false;
    if (_eSoldado(tipo) && !cabeSoldado(p.lado)) {
      if (p.lado == Lado.jogador) exercitoCheio = tempo;
      return false;
    }
    if (mundoCheio) return false;
    pagar(p.lado, custo);
    p.fila.add(tipo);
    return true;
  }

  /// Tira o último da fila e devolve o pagamento.
  bool cancelar(int predioId) {
    final p = predios[predioId];
    if (p == null || p.fila.isEmpty) return false;
    final t = p.fila.removeLast();
    if (p.fila.isEmpty) p.progressoFila = 0;
    pagar(p.lado, dadosDaUnidade[t]!.custo, sinal: 1);
    return true;
  }

  /// Se dá para pôr o prédio com o canto de cima à esquerda em (x, y).
  bool lugarLivre(TipoPredio tipo, int x, int y) {
    final t = dadosDoPredio[tipo]!.tamanho;
    for (var i = x; i < x + t; i++) {
      for (var j = y; j < y + t; j++) {
        // Ponte não se bloqueia: é o único caminho para o outro lado do rio.
        if (!livre(i, j) || pontes.contains(Point(i, j)) || _armadilhaEm.containsKey(j * largura + i)) return false;
      }
    }
    return true;
  }

  /// Distância máxima do Centro da Vila para construir.
  static const alcanceDeObra = 9.0;

  /// Modo livre: não se constrói a menos disto de um Centro da Vila inimigo.
  static const distanciaDoInimigo = 7.0;

  /// Modo livre: o mundo já tem gente demais (todos os reinos e bichos): ninguém treina até alguém cair.
  bool get mundoCheio => populacaoLivre && unidades.length + guarnicao.length >= maximoDeGenteNoMundo;

  /// Modo livre: o reino já tem [maximoDePrediosDoLivre] prédios.
  bool obrasNoLimite(Lado l) => populacaoLivre && prediosDe(l).length >= maximoDePrediosDoLivre;

  bool podeConstruirEm(Lado l, TipoPredio tipo, int x, int y) {
    if (obrasNoLimite(l)) return false;
    if (!lugarLivre(tipo, x, y)) return false;
    final t = dadosDoPredio[tipo]!.tamanho;
    // Com reinos conquistados há mais de um Centro: vale o mais perto.
    final c = centroPerto(l, x + t / 2, y + t / 2);
    if (c == null) return false;
    // Mina: em qualquer lugar do mapa, encostada num veio de ouro e longe de outra mina (de qualquer reino).
    if (tipo == TipoPredio.mina) return veioDeOuro(x, y) != null && !_minaPerto(x, y);
    // Porto: encostado na água (mar, rio ou lago), em qualquer ponto da terra de um Centro do lado.
    if (tipo == TipoPredio.porto) {
      if (!_encostaNaAgua(x, y, t)) return false;
      final ilha = ilhaEm(x + t / 2, y + t / 2);
      if (!prediosDe(l).any((p) => p.tipo == TipoPredio.centro && ilhaEm(p.cx, p.cy) == ilha)) return false;
      if (!(obraLivre && l == Lado.jogador)) return true;
    }
    if (obraLivre && l == Lado.jogador) {
      final perto = predios.values.any(
        (p) => p.lado != l && p.tipo == TipoPredio.centro && p.distancia(x + t / 2, y + t / 2) < distanciaDoInimigo,
      );
      if (perto) return false;
      return tipo != TipoPredio.madeireira || _arvoresPerto(x + t / 2, y + t / 2) >= 2;
    }
    if (tipo == TipoPredio.madeireira) {
      return c.distancia(x + t / 2, y + t / 2) <= alcanceDeObra + 6 && _arvoresPerto(x + t / 2, y + t / 2) >= 2;
    }
    if (armadilhas.contains(tipo)) return c.distancia(x + t / 2, y + t / 2) <= alcanceDeObra + 7;
    return c.distancia(x + t / 2, y + t / 2) <= (tipo == TipoPredio.muro ? alcanceDeObra + 4 : alcanceDeObra);
  }

  int _arvoresPerto(double x, double y) => _somaPerto(_grades().arvore, x, y, 3.5);

  /// Olha a grade antes de procurar a fonte: quase todo lugar do mapa não tem ouro perto.
  bool _temOuroPerto(int x, int y) {
    final g = _grades().ouro;
    for (var i = x - 1; i <= x + 1; i++) {
      for (var j = y - 1; j <= y + 1; j++) {
        if (dentro(i, j) && g[j * largura + i] != 0) return true;
      }
    }
    return false;
  }

  /// Pedaço de mina de ouro encostado na casa (x, y), se houver.
  Fonte? veioDeOuro(int x, int y) => !_temOuroPerto(x, y)
      ? null
      : fontes.values
            .where((f) => f.recurso == Recurso.ouro && !f.acabou && (f.x - x).abs() <= 1 && (f.y - y).abs() <= 1)
            .firstOrNull;

  bool _minaPerto(int x, int y) =>
      predios.values.any((p) => p.tipo == TipoPredio.mina && (p.x - x).abs() <= 3 && (p.y - y).abs() <= 3);

  /// Um bom lugar para o prédio: perto do Centro da Vila, sem colar em outro prédio
  /// (para os aldeões passarem). [frente] põe do lado do inimigo (torres); senão, do lado de trás.
  Point<int>? lugarPara(Lado l, TipoPredio tipo, {bool frente = false}) {
    final c = centroDe(l);
    if (c == null) return null;
    final t = dadosDoPredio[tipo]!.tamanho;
    final paraCima = c.cy > altura / 2;
    Point<int>? melhor;
    var nota = double.infinity;
    // Só procura perto dos Centros do lado (é onde dá para construir), menos mina e porto, que podem ser longe,
    // e o jogador no modo livre, que constrói onde quiser.
    var x0 = 0, y0 = 0, x1 = largura - t, y1 = altura - t;
    if (tipo != TipoPredio.mina && tipo != TipoPredio.porto && !(obraLivre && l == Lado.jogador)) {
      const r = alcanceDeObra + 8;
      final centros = prediosDe(l).where((p) => p.tipo == TipoPredio.centro);
      x0 = max(0, centros.map((p) => p.cx - r).reduce(min).floor());
      y0 = max(0, centros.map((p) => p.cy - r).reduce(min).floor());
      x1 = min(largura - t, centros.map((p) => p.cx + r).reduce(max).ceil());
      y1 = min(altura - t, centros.map((p) => p.cy + r).reduce(max).ceil());
    }
    for (var x = x0; x <= x1; x++) {
      for (var y = y0; y <= y1; y++) {
        if (!podeConstruirEm(l, tipo, x, y)) continue;
        if (tipo != TipoPredio.mina &&
            tipo != TipoPredio.muro &&
            tipo != TipoPredio.madeireira &&
            !armadilhas.contains(tipo) &&
            !_folga(x, y, t)) {
          continue;
        }
        final mx = x + t / 2, my = y + t / 2;
        final d = c.distancia(mx, my);
        if (d < 1.5) continue;
        final adiante = paraCima ? c.cy - my : my - c.cy;
        var n = d + (frente ? -adiante * 0.8 : adiante * 0.6) + _pertoDeFonte(mx, my) * 1.5;
        if (producaoDoPredio.containsKey(tipo)) n = d * 1.5;
        // Mina: a mais perto de casa e longe de prédios inimigos.
        if (tipo == TipoPredio.mina) n = d + (perigoso(l, mx, my) ? 40 : 0);
        // Porto: o mais perto, numa água que chega até a terra de um inimigo (não num laguinho).
        if (tipo == TipoPredio.porto) {
          if (!_portoServe(l, x, y, t)) continue;
          n = d;
        }
        // Madeireira: no meio do bosque maior, sem ficar longe demais.
        if (tipo == TipoPredio.madeireira) n = d * 0.4 - _arvoresPerto(mx, my) * 1.2 + (perigoso(l, mx, my) ? 40 : 0);
        // Muro: uma fila na frente da vila, a umas 6 casas do Centro.
        if (tipo == TipoPredio.muro) n = (d - 6).abs() * 2 - adiante;
        // Armadilha: no caminho de quem vem atacar (na frente da vila, perto do meio), sem colar em outra.
        if (armadilhas.contains(tipo)) {
          n = (d - 8).abs() * 1.5 - adiante + (mx - c.cx).abs() * 0.5 + (_armadilhaPerto(x, y) ? 30 : 0);
        }
        if (n < nota) {
          nota = n;
          melhor = Point(x, y);
        }
      }
    }
    return melhor;
  }

  bool _armadilhaPerto(int x, int y) {
    for (var i = x - 1; i <= x + 1; i++) {
      for (var j = y - 1; j <= y + 1; j++) {
        if (dentro(i, j) && _armadilhaEm.containsKey(j * largura + i)) return true;
      }
    }
    return false;
  }

  /// Nenhum prédio encostado (deixa corredor).
  bool _folga(int x, int y, int t) {
    final ocupado = _grades().predio;
    for (var i = x - 1; i <= x + t; i++) {
      for (var j = y - 1; j <= y + t; j++) {
        if (dentro(i, j) && ocupado[j * largura + i] != 0) return false;
      }
    }
    return true;
  }

  /// Grades da vizinhança (refeitas no máximo uma vez por passo): casas com prédio, fontes e árvores por casa.
  /// Deixam a procura de lugar para construir rápida mesmo com milhares de árvores no mapa.
  ({Uint8List predio, Uint8List fonte, Uint8List arvore, Uint8List ouro}) _grades() {
    final chave = (tempo, predios.length, fontes.length);
    final g = _gradesFeitas;
    if (g != null && _chaveDasGrades == chave) return g;
    final n = largura * altura;
    final predio = Uint8List(n), fonte = Uint8List(n), arvore = Uint8List(n), ouro = Uint8List(n);
    for (final p in predios.values) {
      for (var i = p.x; i < p.x + p.tamanho; i++) {
        for (var j = p.y; j < p.y + p.tamanho; j++) {
          if (dentro(i, j)) predio[j * largura + i] = 1;
        }
      }
    }
    for (final f in fontes.values) {
      if (!dentro(f.x, f.y)) continue;
      final k = f.y * largura + f.x;
      if (fonte[k] < 255) fonte[k]++;
      if (f.recurso == Recurso.madeira && arvore[k] < 255) arvore[k]++;
      if (f.recurso == Recurso.ouro && !f.acabou) ouro[k] = 1;
    }
    _chaveDasGrades = chave;
    return _gradesFeitas = (predio: predio, fonte: fonte, arvore: arvore, ouro: ouro);
  }

  ({Uint8List predio, Uint8List fonte, Uint8List arvore, Uint8List ouro})? _gradesFeitas;
  Object? _chaveDasGrades;

  /// Soma da grade [g] nas casas cujo centro fica a menos de [r] de (x, y) em cada eixo.
  int _somaPerto(Uint8List g, double x, double y, double r) {
    var n = 0;
    for (var i = (x - r - 0.5).ceil(); i <= (x + r - 0.5).floor(); i++) {
      for (var j = (y - r - 0.5).ceil(); j <= (y + r - 0.5).floor(); j++) {
        if (!dentro(i, j)) continue;
        // Mesma regra de antes: |centro da casa - ponto| < r (estrito).
        if ((i + 0.5 - x).abs() < r && (j + 0.5 - y).abs() < r) n += g[j * largura + i];
      }
    }
    return n;
  }

  /// Quantas fontes ficam encostadas (evita tampar árvores e minas).
  int _pertoDeFonte(double x, double y) => _somaPerto(_grades().fonte, x, y, 2.2);

  /// Começa uma obra e manda [construtores] (ou o aldeão mais perto) trabalhar nela.
  Predio? construir(Lado l, TipoPredio tipo, int x, int y, {List<int>? construtores}) {
    if (fim != Fim.emAndamento) return null;
    if (l == Lado.jogador && !prediosLiberados.contains(tipo)) return null;
    final custo = dadosDoPredio[tipo]!.custo;
    if (!podePagar(l, custo) || !podeConstruirEm(l, tipo, x, y)) return null;
    final quem = construtores ?? [?aldeaoMaisPerto(l, x + 1.0, y + 1.0)?.id];
    if (quem.isEmpty) return null;
    pagar(l, custo);
    final p = porPredio(l, tipo, x, y, pronto: false);
    for (final id in quem) {
      final u = unidades[id];
      if (u != null && u.aldeao) _construir(u, p);
    }
    _refazerTodosOsCaminhos();
    return p;
  }

  /// Aldeão para mandar a uma obra: o parado mais perto; se não houver, o que coleta mais perto.
  Unidade? aldeaoMaisPerto(Lado l, double x, double y, {Recurso? menos}) {
    Unidade? melhor;
    var nota = double.infinity;
    for (final u in aldeoesDe(l)) {
      if (u.tarefa == Tarefa.construir) continue;
      var d = _dist(u.x, u.y, x, y);
      if (!ocioso(u)) d += 30;
      if (menos != null && u.oficio == menos) d += 100;
      if (d < nota) {
        nota = d;
        melhor = u;
      }
    }
    return melhor;
  }

  /// Comando "inteligente" de toque: aldeão + recurso = coletar, + obra = construir,
  /// qualquer um + inimigo = atacar.
  void mandar(Iterable<int> ids, int alvoId) {
    final alvo = coisa(alvoId);
    for (final id in ids) {
      final u = unidades[id];
      if (u == null) continue;
      u.foco = null;
      _pararDeFugir(u);
      switch (alvo) {
        case Fonte f when u.aldeao:
          _coletar(u, f.id, f.recurso);
        case Predio p when p.lado == u.lado && u.aldeao && !p.pronto:
          _construir(u, p);
        case Predio p when p.lado == u.lado && u.aldeao && producaoDoPredio.containsKey(p.tipo):
          _coletar(u, p.id, producaoDoPredio[p.tipo]!);
        // Mina ou madeireira: vai trabalhar no veio de ouro (ou na árvore) mais perto dela.
        case Predio p when p.lado == u.lado && u.aldeao && depositoDe.containsKey(p.tipo):
          final r = depositoDe[p.tipo]!;
          final f = fonteMaisPerto(u.lado, r, x: p.cx, y: p.cy);
          if (f != null) _coletar(u, f, r);
        case Predio p when p.lado != u.lado:
          _atacar(u, p.id);
        case Unidade a when a.bicho && a.tipo == TipoUnidade.lobo && u.aldeao && u.lado == Lado.jogador:
          _domesticar(u, a);
        case Unidade a when a.lado != u.lado:
          a.mansoAte = -100; // mandou atacar um bicho manso: ele volta a ser alvo
          _atacar(u, a.id);
          // Mandou ir brigar lá: a guarda passa a ser lá (não desiste no caminho nem volta deixando os outros).
          if (u.soldado) {
            u
              ..guardaX = a.x
              ..guardaY = a.y;
          }
        case Predio p:
          moverPara([u.id], p.cx, p.cy + p.tamanho / 2 + 1);
        case _:
          break;
      }
    }
  }

  void moverPara(Iterable<int> ids, double x, double y, {bool atacando = false}) {
    final lista = ids.toList();
    final soldados = [for (final id in lista) ?unidades[id]].where((u) => u.soldado && u.lado == Lado.jogador).toList();
    if (formacao != null && soldados.length >= 2 && soldados.length == lista.length) {
      _emFormacao(soldados, x, y, atacando);
      return;
    }
    var i = 0;
    for (final id in lista) {
      final u = unidades[id];
      if (u == null) continue;
      // Espalha um pouco para não ficarem todos no mesmo ponto.
      _pararDeFugir(u);
      final a = i * 2.4, r = lista.length == 1 ? 0.0 : 0.6 + i * 0.12;
      final dx = (x + cos(a) * r).clamp(0.5, largura - 0.5), dy = (y + sin(a) * r).clamp(0.5, altura - 0.5);
      u
        ..tarefa = atacando ? Tarefa.atacarMovendo : Tarefa.mover
        ..foco = null
        ..ritmo = 0
        ..alvo = null
        ..destinoX = dx
        ..destinoY = dy
        ..guardaX = dx
        ..guardaY = dy
        ..trabalhando = false;
      _rota(u, dx, dy);
      i++;
    }
  }

  /// Posições da formação: a primeira fileira no ponto pedido, de frente para onde o grupo vai.
  static List<Point<double>> vagasDaFormacao(Formacao f, int n) {
    final vagas = <Point<double>>[];
    switch (f) {
      case Formacao.linha || Formacao.bloco || Formacao.espalhada:
        final largura = switch (f) {
          Formacao.linha => min(n, 8),
          _ => max(1, sqrt(n).ceil()),
        };
        final passo = f == Formacao.espalhada ? 1.8 : 0.9;
        for (var k = 0; k < n; k++) {
          final fileira = k ~/ largura, coluna = k % largura;
          final nessa = min(largura, n - fileira * largura);
          vagas.add(Point((coluna - (nessa - 1) / 2) * passo, -fileira * passo));
        }
      case Formacao.cunha:
        // Ponta na frente; cada fileira para trás abre um de cada lado.
        var fileira = 0;
        while (vagas.length < n) {
          for (var c = -fileira; c <= fileira && vagas.length < n; c++) {
            vagas.add(Point(c * 0.85, -fileira * 0.85));
          }
          fileira++;
        }
    }
    return vagas;
  }

  void _emFormacao(List<Unidade> grupo, double x, double y, bool atacando) {
    // De onde o grupo está para onde vai: "frente" e "lado".
    final cx = grupo.fold(0.0, (s, u) => s + u.x) / grupo.length;
    final cy = grupo.fold(0.0, (s, u) => s + u.y) / grupo.length;
    var fx = x - cx, fy = y - cy;
    final d = sqrt(fx * fx + fy * fy);
    if (d < 0.5) {
      fx = 0;
      fy = -1;
    } else {
      fx /= d;
      fy /= d;
    }
    final lx = -fy, ly = fx;
    int ordem(Unidade u) => switch (u.tipo) {
      TipoUnidade.catapulta => 3,
      TipoUnidade.arqueiro => 2,
      _ => u.dados.velocidade > 1.2 ? 0 : 1,
    };
    grupo.sort((a, b) => ordem(a).compareTo(ordem(b)));
    final vagas = vagasDaFormacao(formacao!, grupo.length);
    final ritmo = grupo.map((u) => u.dados.velocidade).reduce(min);
    for (final (k, u) in grupo.indexed) {
      final v = vagas[k];
      final dx = (x + lx * v.x + fx * v.y).clamp(0.5, largura - 0.5);
      final dy = (y + ly * v.x + fy * v.y).clamp(0.5, altura - 0.5);
      u
        ..tarefa = atacando ? Tarefa.atacarMovendo : Tarefa.mover
        ..foco = null
        ..alvo = null
        ..destinoX = dx
        ..destinoY = dy
        ..guardaX = dx
        ..guardaY = dy
        ..ritmo = ritmo
        ..trabalhando = false;
      _rota(u, dx, dy);
    }
  }

  /// Exército inteiro ataca: vai até a base inimiga mais perto lutando com quem encontrar.
  void atacarBase(Lado l) {
    soltarTodos(l);
    final soldados = soldadosDe(l).map((u) => u.id).toList();
    if (soldados.isEmpty) return;
    final alvo = _alvoDeAtaque(l);
    if (alvo == null) return;
    moverPara(soldados, alvo.x, alvo.y, atacando: true);
  }

  /// Exército volta para perto do Centro da Vila.
  void defender(Lado l) {
    final c = centroDe(l);
    if (c == null) return;
    soltarTodos(l);
    final ids = soldadosDe(l).map((u) => u.id).toList();
    final paraCima = c.cy > altura / 2 ? -1 : 1;
    moverPara(ids, c.cx, c.cy + paraCima * (c.tamanho / 2 + 2.2), atacando: true);
  }

  /// Ataque com estratégia: cada soldado escolhe o alvo do jeito pedido e, ao derrubar, procura o próximo.
  /// [ids]: só esses (senão, o exército todo, com quem está no QG).
  void atacarCom(Lado l, Estrategia e, {Iterable<int>? ids}) {
    if (ids == null) soltarTodos(l);
    final lista = (ids ?? soldadosDe(l).map((u) => u.id)).where((id) => unidades[id]?.soldado ?? false).toList();
    if (lista.isEmpty) return;
    final base = _alvoDeAtaque(l);
    if (e == Estrategia.frente && base != null) {
      moverPara(lista, base.x, base.y, atacando: true);
    }
    for (final id in lista) {
      final u = unidades[id]!;
      u.foco = e;
      if (e == Estrategia.frente && u.tipo != TipoUnidade.catapulta) continue;
      if (!_seguirFoco(u) && base != null) moverPara([id], base.x, base.y, atacando: true);
    }
  }

  /// Exército volta para casa sem parar para brigar (e entra no QG, se tiver vaga).
  void recuar(Lado l, {Iterable<int>? ids}) {
    final lista = (ids ?? soldadosDe(l).map((u) => u.id)).where((id) => unidades[id]?.soldado ?? false).toList();
    for (final id in lista) {
      unidades[id]!
        ..foco = null
        ..retomar = null
        ..voltando = false;
    }
    final c = centroDe(l);
    if (c == null) return;
    final fora = [
      for (final id in lista)
        if (quartelGeneralCom(l) == null || guardarNoQuartelGeneral([id]) == 0) id,
    ];
    final paraCima = c.cy > altura / 2 ? -1 : 1;
    moverPara(fora, c.cx, c.cy + paraCima * (c.tamanho / 2 + 2.2));
  }

  /// Próximo alvo da estratégia do soldado. Devolve false se não sobrou nada desse tipo.
  bool _seguirFoco(Unidade u) {
    final e = u.foco;
    if (e == null) return false;
    Object? alvo;
    double melhor = double.infinity;
    void ver(Object o, double nota) {
      if (nota < melhor) {
        melhor = nota;
        alvo = o;
      }
    }

    // Catapulta: muros e torres primeiro (de qualquer estratégia), depois o resto da vila.
    if (u.tipo == TipoUnidade.catapulta) {
      for (final p in predios.values) {
        if (!_alvoDe(u.lado, p.lado) || armadilhas.contains(p.tipo)) continue;
        final defesa = p.tipo == TipoPredio.muro || p.tipo == TipoPredio.torre || p.tipo == TipoPredio.balista;
        ver(p, p.distancia(u.x, u.y) - (defesa ? 12 : 0));
      }
    } else {
      switch (e) {
        case Estrategia.frente:
          return false;
        case Estrategia.aldeoes:
          for (final a in unidades.values) {
            if (a.aldeao && _alvoDe(u.lado, a.lado)) ver(a, _dist(u.x, u.y, a.x, a.y));
          }
        case Estrategia.predios:
          for (final p in predios.values) {
            if (!_alvoDe(u.lado, p.lado) || armadilhas.contains(p.tipo) || p.tipo == TipoPredio.muro) continue;
            ver(p, p.distancia(u.x, u.y) - (p.tipo == TipoPredio.casa ? 6 : 0) + (p.tipo == TipoPredio.centro ? 8 : 0));
          }
        case Estrategia.centro:
          for (final p in predios.values) {
            if (p.tipo == TipoPredio.centro && _alvoDe(u.lado, p.lado)) ver(p, p.distancia(u.x, u.y));
          }
        case Estrategia.incendiar:
          for (final p in predios.values) {
            if (!_alvoDe(u.lado, p.lado) || !queimavel(p) || p.fogo >= fogoInicial) continue;
            ver(p, p.distancia(u.x, u.y) - (p.tipo == TipoPredio.casa ? 3 : 0));
          }
      }
    }
    final a = alvo;
    if (a == null) return false;
    final id = a is Unidade ? a.id : (a as Predio).id;
    final (x, y) = a is Unidade ? (a.x, a.y) : ((a as Predio).cx, a.cy);
    _atacar(u, id);
    u
      ..destinoX = x
      ..destinoY = y
      ..voltando = true;
    return true;
  }

  /// O jogador manda atacar quem quiser (até um vizinho em paz, e aí começa a guerra); os reinos só atacam inimigos.
  bool _alvoDe(Lado l, Lado outro) => l == Lado.jogador ? outro != l : hostis(outro, l);

  Point<double>? _alvoDeAtaque(Lado l) {
    final c = centroDe(l);
    final ox = c?.cx ?? largura / 2, oy = c?.cy ?? altura / 2;
    Predio? melhor;
    var d = double.infinity;
    for (final p in predios.values) {
      if (p.tipo != TipoPredio.centro || !_alvoDe(l, p.lado)) continue;
      final dd = _dist(ox, oy, p.cx, p.cy);
      if (dd < d) {
        d = dd;
        melhor = p;
      }
    }
    melhor ??= predios.values.where((p) => _alvoDe(l, p.lado) && !armadilhas.contains(p.tipo)).firstOrNull;
    if (melhor != null) return Point(melhor.cx, melhor.cy);
    final inimigo = unidades.values.where((u) => _alvoDe(l, u.lado)).firstOrNull;
    return inimigo == null ? null : Point(inimigo.x, inimigo.y);
  }

  /// Manda um aldeão (o parado, ou o que coleta o recurso mais farto) para a fonte mais perto do recurso.
  bool aldeaoPara(Lado l, Recurso r) {
    final destino = fonteMaisPerto(l, r);
    if (destino == null) return false;
    final ponto = _pontoDe(destino);
    Unidade? u = aldeoesDe(l).where(ocioso).fold<Unidade?>(null, (m, a) {
      if (m == null) return a;
      return _dist(a.x, a.y, ponto.x, ponto.y) < _dist(m.x, m.y, ponto.x, ponto.y) ? a : m;
    });
    if (u == null) {
      final ofi = oficios(l);
      final mais = Recurso.values
          .where((o) => o != r && ofi[o]! > 0)
          .fold<Recurso?>(null, (m, o) => m == null || ofi[o]! > ofi[m]! ? o : m);
      if (mais == null) return false;
      u = aldeoesDe(l).where((a) => a.tarefa == Tarefa.coletar && a.oficio == mais).firstOrNull;
    }
    if (u == null) return false;
    mandar([u.id], destino);
    return true;
  }

  /// Tira um aldeão do recurso (fica parado perto do Centro).
  bool tirarAldeao(Lado l, Recurso r) {
    final u = aldeoesDe(l).where((a) => a.tarefa == Tarefa.coletar && a.oficio == r).lastOrNull;
    if (u == null) return false;
    final c = centroDe(l);
    u
      ..tarefa = Tarefa.parado
      ..trabalhando = false
      ..caminho = [];
    if (c != null) moverPara([u.id], c.cx, c.cy + c.tamanho / 2 + 1);
    return true;
  }

  /// Id da fonte (ou fazenda livre) mais perto do Centro da Vila do lado.
  int? fonteMaisPerto(Lado l, Recurso r, {double? x, double? y}) {
    final c = centroDe(l);
    final ox = x ?? c?.cx ?? largura / 2, oy = y ?? c?.cy ?? altura / 2;
    int? melhor;
    var d = double.infinity;
    // Soldados e bichos bravos inimigos: o aldeão esperto não vai trabalhar do lado deles.
    final cuidar = l == Lado.jogador || populacaoLivre;
    final perigos = [
      if (cuidar)
        for (final o in unidades.values)
          if (hostis(o.lado, l) &&
              !o.aldeao &&
              o.tipo != TipoUnidade.barco &&
              o.dados.ataque > 0 &&
              o.mansoAte <= tempo)
            o,
    ];
    for (final f in fontes.values) {
      if (f.recurso != r || f.acabou || perigoso(l, f.cx, f.cy)) continue;
      if (perigos.any((o) => _dist(o.x, o.y, f.cx, f.cy) < distanciaDoPerigo + 1)) continue;
      final dd = _dist(ox, oy, f.cx, f.cy);
      if (dd < d) {
        d = dd;
        melhor = f.id;
      }
    }
    {
      for (final p in prediosDe(l)) {
        if (producaoDoPredio[p.tipo] != r || !p.pronto || _trabalhadores(p.id) > 0) continue;
        final dd = _dist(ox, oy, p.cx, p.cy) - 2; // fazenda livre vale mais que frutas longe
        if (dd < d) {
          d = dd;
          melhor = p.id;
        }
      }
    }
    return melhor;
  }

  /// Perto de prédio inimigo (o Centro e as torres atiram): aldeão não vai lá sozinho.
  bool perigoso(Lado l, double x, double y) => predios.values.any((p) => hostis(p.lado, l) && p.distancia(x, y) < 7);

  int _trabalhadores(int alvo) => unidades.values.where((u) => u.alvo == alvo && u.tarefa == Tarefa.coletar).length;

  Point<double> _pontoDe(int id) => switch (coisa(id)) {
    Fonte f => Point(f.cx, f.cy),
    Predio p => Point(p.cx, p.cy),
    Unidade u => Point(u.x, u.y),
    _ => const Point(0, 0),
  };

  void _coletar(Unidade u, int alvo, Recurso r) {
    if (u.carga != null && u.carga != r) {
      u
        ..carga = null
        ..cargaQtd = 0;
    }
    u
      ..tarefa = Tarefa.coletar
      ..alvo = alvo
      ..oficio = r
      ..voltando = false
      ..trabalhando = false;
    _rotaAte(u, alvo);
  }

  void _construir(Unidade u, Predio p) {
    u
      ..tarefa = Tarefa.construir
      ..alvo = p.id
      ..trabalhando = false;
    _rotaAte(u, p.id);
  }

  void _atacar(Unidade u, int alvo) {
    u
      ..ritmo = 0
      ..tarefa = Tarefa.atacar
      ..alvo = alvo
      ..trabalhando = false;
    if (u.soldado) {
      u
        ..destinoX = u.x
        ..destinoY = u.y;
    }
    _rotaAte(u, alvo);
  }

  // ---------- poderes ----------

  /// Três soldados (o melhor tipo liberado) aparecem perto do Centro da Vila.
  bool reforco(Lado l, {int quantos = 3}) {
    final c = centroDe(l);
    if (c == null) return false;
    final tipo = [
      TipoUnidade.cavaleiro,
      TipoUnidade.guerreiro,
    ].firstWhere((t) => unidadesLiberadas.contains(t), orElse: () => TipoUnidade.guerreiro);
    for (var i = 0; i < quantos; i++) {
      final p = _casaPerto(c);
      final u = porUnidade(l, tipo, p.x + 0.5, p.y + 0.5);
      _guardar(u, c);
    }
    return true;
  }

  /// Carroça com 100 de cada recurso.
  void carroca(Lado l, {int quanto = 100}) {
    for (final r in Recurso.values) {
      estoque[l]![r] = recurso(l, r) + quanto;
    }
  }

  /// Segunda chance: o Centro da Vila volta inteiro e os inimigos em volta fogem.
  void segundaChance(Lado l) {
    final lugar = lugarDoCentro[l];
    if (lugar == null) return;
    fim = Fim.emAndamento;
    final c = centroDe(l) ?? porPredio(l, TipoPredio.centro, lugar.x, lugar.y);
    for (final u in unidades.values.toList()) {
      if (u.lado != l && c.distancia(u.x, u.y) < 9) unidades.remove(u.id);
    }
    reforco(l);
    _refazerTodosOsCaminhos();
  }

  // ---------- economia e tecnologia ----------

  bool temPronto(Lado l, TipoPredio t) => prediosDe(l).any((p) => p.tipo == t && p.pronto);

  /// Ouro que se recebe vendendo 100 de [r] agora.
  int precoDeVenda(Recurso r, [Lado l = Lado.jogador]) =>
      (precos[r]! * (tem(l, Tecnologia.comercio) ? parteDaVendaComComercio : parteDaVenda)).round();

  /// Ouro que custa comprar 100 de [r] agora.
  int precoDeCompra(Recurso r) => precos[r]!.round();

  /// Vende 100 de comida ou madeira no mercado. Devolve se vendeu.
  bool vender(Lado l, Recurso r) {
    if (r == Recurso.ouro || !temPronto(l, TipoPredio.mercado) || recurso(l, r) < 100) return false;
    estoque[l]![r] = recurso(l, r) - 100;
    estoque[l]![Recurso.ouro] = recurso(l, Recurso.ouro) + precoDeVenda(r, l);
    precos[r] = max(precoMinimo, precos[r]! - passoDoPreco);
    return true;
  }

  /// Compra 100 de comida ou madeira com ouro. Devolve se comprou.
  bool comprar(Lado l, Recurso r) {
    if (r == Recurso.ouro || !temPronto(l, TipoPredio.mercado)) return false;
    final custo = precoDeCompra(r);
    if (recurso(l, Recurso.ouro) < custo) return false;
    estoque[l]![Recurso.ouro] = recurso(l, Recurso.ouro) - custo;
    estoque[l]![r] = recurso(l, r) + 100;
    precos[r] = min(precoMaximo, precos[r]! + passoDoPreco);
    return true;
  }

  /// Começa a pesquisar [t] na ferraria [predioId]. Devolve se começou.
  bool pesquisar(int predioId, Tecnologia t) {
    final p = predios[predioId];
    if (p == null || p.tipo != t.onde || !p.pronto || p.pesquisa != null) return false;
    if (t.requer != null && !tem(p.lado, t.requer!)) return false;
    if (tem(p.lado, t) || _pesquisando(p.lado, t) || !podePagar(p.lado, t.custo)) return false;
    pagar(p.lado, t.custo);
    p
      ..pesquisa = t
      ..progressoPesquisa = 0;
    return true;
  }

  /// Alcance do ataque (balística: arqueiros e catapultas mais longe; o canhão do tanque não muda).
  double alcanceDe(Unidade u) =>
      u.dados.alcance +
      (u.dados.distancia && u.tipo != TipoUnidade.tanque && tem(u.lado, Tecnologia.balistica) ? 1 : 0);

  bool _pesquisando(Lado l, Tecnologia t) => prediosDe(l).any((p) => p.pesquisa == t);

  void _terminarPesquisa(Lado l, Tecnologia t) {
    tecnologias[l]!.add(t);
    for (final p in prediosDe(l).toList()) {
      _bonusDoPredio(p);
    }
    for (final u in unidadesDe(l).toList()) {
      _bonusDaUnidade(u);
    }
  }

  /// Soldado do jogador ganha experiência; ao subir de nível fica mais forte (e cura a diferença).
  void _ganharXp(Unidade u, double quanto) {
    // Só as tropas do jogador viram veteranas (os reinos inimigos já ficam mais espertos a cada era).
    if (u.aldeao || u.lado != Lado.jogador) return;
    final antes = u.nivel;
    u.xp += quanto;
    if (u.nivel != antes) _bonusDaUnidade(u);
  }

  /// Ataque de soldado com nível e armas.
  double _forca(Unidade u) =>
      u.dados.ataque * (1 + u.nivel * bonusPorNivel) * (tem(u.lado, Tecnologia.armas) ? 1.2 : 1);

  // ---------- simulação ----------

  /// Avança o jogo [dt] segundos (use passos pequenos, até 0,1 s).
  void passo(double dt) {
    if (fim != Fim.emAndamento) return;
    tempo += dt;
    saques.removeWhere((s) => tempo - s.tempo > 2.5);
    disparos.removeWhere((x) => tempo - x.tempo > 1.2);
    for (final p in predios.values.toList()) {
      if (predios.containsKey(p.id)) _passoPredio(p, dt);
    }
    for (final u in unidades.values.toList()) {
      if (unidades.containsKey(u.id)) _passoUnidade(u, dt);
    }
    // Guardados no Quartel General descansam e se curam.
    for (final u in guarnicao.values) {
      if (u.vida < u.vidaMaxima) u.vida = min(u.vidaMaxima, u.vida + curaNaBase * dt);
    }
    _afastar(dt);
    _passoArmadilhas(dt);
    for (final pr in projeteis) {
      pr.t += dt;
    }
    projeteis.removeWhere((p) => p.t >= p.duracao);
    _ondas();
    _passoDeTerras(dt);
    _conferirFim();
  }

  void _passoPredio(Predio p, double dt) {
    if (p.queimando) {
      _passoFogo(p, dt);
      if (!predios.containsKey(p.id)) return;
    }
    if (!p.pronto) return;
    if (guardaEm(p)) _alertaDoQuartel(p);
    final t = p.pesquisa;
    if (t != null) {
      p.progressoPesquisa += dt / t.tempo * ritmoDaEnergia(p.lado);
      if (p.progressoPesquisa >= 1) {
        p
          ..pesquisa = null
          ..progressoPesquisa = 0;
        _terminarPesquisa(p.lado, t);
      }
    }
    if (p.tipo == TipoPredio.mina) {
      final veio = veioDeOuro(p.x, p.y);
      if (veio != null) {
        final q = min(ouroDaMina * (tem(p.lado, Tecnologia.mineracao) ? 1.5 : 1) * dt, veio.quantidade);
        veio.quantidade -= q;
        _render(p.lado, Recurso.ouro, q);
        if (veio.acabou) {
          fontes.remove(veio.id);
          _bloqueado[veio.y * largura + veio.x] = false;
        }
      }
    }
    if (p.conquistado && p.tipo == TipoPredio.centro) _passoVilaConquistada(p, dt);
    if (p.tipo == TipoPredio.mercado) {
      _render(p.lado, Recurso.ouro, ouroDoMercado * (tem(p.lado, Tecnologia.comercio) ? 2 : 1) * dt);
    }
    if (p.fila.isNotEmpty) {
      p.progressoFila += dt / dadosDaUnidade[p.fila.first]!.tempo * ritmoDaEnergia(p.lado);
      if (p.progressoFila >= 1) {
        final tipo = p.fila.removeAt(0);
        p.progressoFila = 0;
        final naAgua = tipo == TipoUnidade.barco || tipo == TipoUnidade.navio;
        final c = naAgua ? (aguaPerto(p) ?? _casaPerto(p)) : _casaPerto(p);
        final u = porUnidade(p.lado, tipo, c.x + 0.5, c.y + 0.5);
        // Centro de batalha: soldados já saem veteranos (ou elite).
        if (u.soldado) {
          u.xp = tem(p.lado, Tecnologia.disciplina)
              ? experienciaDoNivel[2]
              : (tem(p.lado, Tecnologia.treinamento) ? experienciaDoNivel[1] : 0);
          if (u.xp > 0) _bonusDaUnidade(u);
        }
        final qg = u.soldado ? quartelGeneralCom(p.lado, x: u.x, y: u.y) : null;
        if (u.barco) {
          // O barco espera no porto; o navio vigia dali.
          u
            ..guardaX = u.x
            ..guardaY = u.y;
        } else if (u.aldeao) {
          if (p.conquistado) u.vila = p.id;
          _trabalhoNovo(u);
        } else if (qg != null) {
          _irPara(u, qg);
        } else {
          _guardar(u, p);
        }
      }
    }
    if (p.dados.ataque > 0) {
      p.recarga -= dt;
      if (p.recarga <= 0) {
        final forte = tem(p.lado, Tecnologia.torres);
        final alcance = p.dados.alcance + (forte ? 1 : 0) + p.tamanho / 2;
        final alvo = _inimigoPerto(p.lado, p.cx, p.cy, alcance, soUnidades: true, prefere: p.dados.contra.keys);
        if (alvo is Unidade) {
          p.recarga = p.dados.recarga;
          _ferir(alvo, p.dados.ataque * (forte ? 1.5 : 1) * (p.dados.contra[alvo.tipo] ?? 1), p.lado);
          projeteis.add(Projetil(p.cx, p.cy - p.tamanho * 0.4, alvo.x, alvo.y, 0.35));
          _sairDoAlcance(alvo, p, alcance);
        }
      }
    }
  }

  /// Recurso que entra sem aldeão (mina, comércio): conta no estoque e no que foi juntado.
  void _render(Lado l, Recurso r, double q) {
    estoque[l]![r] = recurso(l, r) + q;
    coletado[l]![r] = coletado[l]![r]! + q;
  }

  /// Soldado novo fica de guarda na frente do prédio (do lado do meio do mapa).
  void _guardar(Unidade u, Predio p) {
    final c = centroDe(u.lado) ?? p;
    final paraCima = c.cy > altura / 2 ? -1 : 1;
    final n = soldadosDe(u.lado).length;
    final gx = (c.cx + ((n % 5) - 2) * 0.9).clamp(0.5, largura - 0.5);
    final gy = (c.cy + paraCima * (c.tamanho / 2 + 1.5 + (n ~/ 5 % 3) * 0.9)).clamp(0.5, altura - 0.5);
    u
      ..guardaX = gx
      ..guardaY = gy
      ..tarefa = Tarefa.mover
      ..destinoX = gx
      ..destinoY = gy;
    _rota(u, gx, gy);
  }

  /// Aldeão novo vai sozinho para o recurso com menos gente (o jogo "pensa" por você).
  void _trabalhoNovo(Unidade u) {
    final r = recursoQueFalta(u.lado);
    var f = fonteMaisPerto(u.lado, r, x: u.x, y: u.y);
    for (final outro in Recurso.values) {
      if (f != null) break;
      if (pesos[u.lado]![outro]! > 0) f = fonteMaisPerto(u.lado, outro, x: u.x, y: u.y);
    }
    if (f != null) mandar([u.id], f);
  }

  /// O recurso mais longe do peso desejado (conta os aldeões em cada um).
  Recurso recursoQueFalta(Lado l) {
    final ofi = oficios(l);
    final peso = pesos[l]!;
    final total = Recurso.values.fold(0, (n, r) => n + ofi[r]!) + 1;
    var melhor = Recurso.comida;
    var falta = -double.infinity;
    for (final r in Recurso.values) {
      if (peso[r]! <= 0) continue;
      final f = peso[r]! - ofi[r]! / total;
      if (f > falta) {
        falta = f;
        melhor = r;
      }
    }
    return melhor;
  }

  void _passoUnidade(Unidade u, double dt) {
    u.recarga = max(0, u.recarga - dt);
    if (u.presoAte > tempo) {
      u.trabalhando = false;
      return;
    }
    // Herói se cura devagar.
    if (u.nivel >= 3 && u.vida < u.vidaMaxima) u.vida = min(u.vidaMaxima, u.vida + dt);
    // Ferido perto da base (Centro, quartel, QG; barco no porto) e fora da briga: se cura.
    if (u.vida < u.vidaMaxima &&
        !u.bicho &&
        tempo - u.apanhouEm > 5 &&
        !(u.tarefa == Tarefa.atacar && u.trabalhando) &&
        _naBase(u)) {
      u.vida = min(u.vidaMaxima, u.vida + curaNaBase * (temAgua(u.lado) ? curaComAgua : 1) * dt);
    }
    // Lobo que um aldeão vem domesticar fica quieto esperando (os outros do bando ainda mordem).
    if (_manso(u)) {
      u
        ..tarefa = Tarefa.parado
        ..alvo = null
        ..caminho = []
        ..trabalhando = false;
      return;
    }
    if (u.aldeao && (u.lado == Lado.jogador || populacaoLivre) && _fugir(u, dt)) return;
    switch (u.tarefa) {
      case Tarefa.parado:
        u.trabalhando = false;
        if (u.bicho) {
          if (!_vigiar(u, dt, longe: false) && sorte.nextDouble() < dt * 0.08) _passear(u);
        } else if (u.soldado) {
          if (_vigiar(u, dt, longe: false)) {
            u.ocioso = 0;
          } else {
            _voltarAoQuartel(u, dt);
          }
        } else if (u.tipo == TipoUnidade.navio) {
          _vigiar(u, dt, longe: false);
        }
      case Tarefa.mover:
        if (u.entrar != null && _entrouNoQuartel(u)) return;
        if (_andar(u, dt)) {
          u.tarefa = Tarefa.parado;
          if (u.entrar != null) _entrouNoQuartel(u);
        }
      case Tarefa.atacarMovendo:
        if (!_vigiar(u, dt, longe: true) && _andar(u, dt)) {
          u
            ..tarefa = Tarefa.parado
            ..guardaX = u.x
            ..guardaY = u.y;
        }
      case Tarefa.atacar:
        _passoAtaque(u, dt);
      case Tarefa.coletar:
        _passoColeta(u, dt);
      case Tarefa.construir:
        _passoObra(u, dt);
      case Tarefa.apagar:
        _passoApagar(u, dt);
      case Tarefa.embarcar:
        _passoEmbarque(u, dt);
      case Tarefa.buscar || Tarefa.levar:
        _passoBarco(u, dt);
      case Tarefa.domesticar:
        _passoDomar(u, dt);
    }
  }

  // ---------- aldeão foge do perigo ----------

  /// Soldado parado (de guarda) que leva flechada de torre e não foi mandado atacar sai do alcance dela.
  void _sairDoAlcance(Unidade u, Predio torre, double alcance) {
    if (!unidades.containsKey(u.id) || !u.soldado || u.bicho || u.tarefa != Tarefa.parado) return;
    if (u.lado != Lado.jogador && !populacaoLivre) return;
    final d = max(0.1, _dist(torre.cx, torre.cy, u.x, u.y));
    final longe = alcance + 1.5;
    final fx = (torre.cx + (u.x - torre.cx) / d * longe).clamp(0.5, largura - 0.5);
    final fy = (torre.cy + (u.y - torre.cy) / d * longe).clamp(0.5, altura - 0.5);
    u
      ..tarefa = Tarefa.mover
      ..destinoX = fx
      ..destinoY = fy
      ..guardaX = fx
      ..guardaY = fy;
    _rota(u, fx, fy);
  }

  /// Distância em que o aldeão vê um soldado (ou bicho bravo) inimigo e corre.
  static const distanciaDoPerigo = 4.5;

  /// O que ameaça quem está em (x, y): soldado ou bicho bravo inimigo perto, ou torre/Centro inimigo que alcança ali.
  Object? ameaca(Lado l, double x, double y) {
    for (final o in unidades.values) {
      if (!hostis(o.lado, l) || o.aldeao || o.tipo == TipoUnidade.barco || o.dados.ataque <= 0 || o.mansoAte > tempo) {
        continue;
      }
      final perto = o.dados.distancia ? max(distanciaDoPerigo, o.dados.alcance + 1.5) : distanciaDoPerigo;
      if ((o.x - x).abs() < perto && (o.y - y).abs() < perto && _dist(o.x, o.y, x, y) < perto) return o;
    }
    for (final p in predios.values) {
      if (p.dados.ataque <= 0 || !p.pronto || !hostis(p.lado, l)) continue;
      if (l == Lado.jogador && emPaz.contains(p.lado)) continue;
      final alcance = p.dados.alcance + (tem(p.lado, Tecnologia.torres) ? 1 : 0) + p.tamanho / 2 + 0.8;
      if (_dist(p.cx, p.cy, x, y) < alcance) return p;
    }
    return null;
  }

  void _pararDeFugir(Unidade u) {
    u
      ..fugindoAte = -100
      ..tarefaAntes = null
      ..alvoAntes = null
      ..ordemEm = tempo;
  }

  /// Aldeão que vê perigo larga o serviço e corre para o Centro; passado o perigo, volta ao que fazia
  /// (ou procura outro lugar longe dali). Devolve true enquanto está fugindo.
  bool _fugir(Unidade u, double dt) {
    if (u.tarefa == Tarefa.embarcar || u.tarefa == Tarefa.domesticar || u.tarefa == Tarefa.atacar) return false;
    if (u.fugindoAte > tempo) {
      if (u.caminho.isNotEmpty) _andar(u, dt);
      return true;
    }
    u._olharPerigo -= dt;
    if (u.tarefaAntes == null && (u._olharPerigo > 0 || tempo - u.ordemEm < 3)) return false;
    if (u._olharPerigo > 0) return true; // esperando em casa
    u._olharPerigo = 0.4;
    final perigo = ameaca(u.lado, u.x, u.y);
    if (perigo == null) {
      if (u.tarefaAntes == null) return false;
      _voltarDaFuga(u);
      return false;
    }
    // Para onde correr: o Centro (ou outro prédio que cura) mais perto que não esteja ameaçado.
    Predio? casa;
    var melhor = double.infinity;
    for (final p in prediosDe(u.lado)) {
      if (!_predioDeCura.contains(p.tipo) || !p.pronto) continue;
      final d = p.distancia(u.x, u.y);
      if (d < melhor && (d < 2.5 || ameaca(u.lado, p.cx, p.cy) == null)) {
        melhor = d;
        casa = p;
      }
    }
    final (px, py) = perigo is Unidade ? (perigo.x, perigo.y) : ((perigo as Predio).cx, perigo.cy);
    double fx, fy;
    if (casa != null && melhor >= 2.5) {
      (fx, fy) = (casa.cx, casa.cy + casa.tamanho / 2 + 0.8);
    } else if (casa != null) {
      // Já está em casa: fica quieto ali (o Centro e o exército defendem).
      u.tarefaAntes ??= u.tarefa;
      u.alvoAntes ??= u.alvo;
      u
        ..tarefa = Tarefa.parado
        ..trabalhando = false
        ..caminho = [];
      u._olharPerigo = 1;
      return true;
    } else {
      // Sem casa: corre para o lado contrário do perigo.
      final d = max(0.1, _dist(px, py, u.x, u.y));
      fx = (u.x + (u.x - px) / d * 5).clamp(0.5, largura - 0.5);
      fy = (u.y + (u.y - py) / d * 5).clamp(0.5, altura - 0.5);
    }
    u.tarefaAntes ??= u.tarefa;
    u.alvoAntes ??= u.alvo;
    u
      ..tarefa = Tarefa.mover
      ..trabalhando = false
      ..destinoX = fx
      ..destinoY = fy
      ..fugindoAte = tempo + 3;
    _rota(u, fx, fy);
    return true;
  }

  /// O perigo passou: volta ao serviço (se o lugar estiver seguro) ou procura outro.
  void _voltarDaFuga(Unidade u) {
    final tarefa = u.tarefaAntes, alvo = u.alvoAntes;
    u
      ..tarefaAntes = null
      ..alvoAntes = null
      ..fugindoAte = -100;
    final coisaAntes = alvo == null ? null : coisa(alvo);
    final seguro = switch (coisaAntes) {
      Fonte f => ameaca(u.lado, f.cx, f.cy) == null,
      Predio p => ameaca(u.lado, p.cx, p.cy) == null,
      _ => false,
    };
    if ((tarefa == Tarefa.coletar || tarefa == Tarefa.construir || tarefa == Tarefa.apagar) && seguro) {
      final ordem = u.ordemEm;
      mandar([u.id], alvo!);
      u.ordemEm = ordem;
      return;
    }
    u.tarefa = Tarefa.parado;
    _depoisDaBriga(u);
  }

  // ---------- cura ----------

  /// Vida por segundo que quem está ferido recupera perto da base.
  static const curaNaBase = 3.0;

  /// Prédios onde se cura (barcos só no porto).
  static const _predioDeCura = {TipoPredio.centro, TipoPredio.quartel, TipoPredio.quartelGeneral};

  bool _naBase(Unidade u) => prediosDe(u.lado).any(
    (p) =>
        p.pronto &&
        (u.barco ? p.tipo == TipoPredio.porto : _predioDeCura.contains(p.tipo)) &&
        p.distancia(u.x, u.y) <= (u.barco ? 3.5 : 3),
  );

  // ---------- domesticar lobos ----------

  /// Comida que o aldeão leva para domesticar um lobo.
  static const comidaParaDomar = 30.0;

  /// Segundos perto do lobo, sem apanhar, até ele virar cão.
  static const tempoParaDomar = 4.0;

  /// Cães (lobos domesticados) que um reino pode ter.
  static const maximoDeCaes = 5;

  /// Quando o último lobo foi domesticado e quando faltou comida ou havia cães demais (para os avisos).
  double? domouEm, semComidaParaDomar, caesDemais;

  int caesDe(Lado l) =>
      unidadesDe(l).where((u) => u.tipo == TipoUnidade.lobo).length +
      guarnicao.values.where((u) => u.lado == l && u.tipo == TipoUnidade.lobo).length +
      abordo.values.where((u) => u.lado == l && u.tipo == TipoUnidade.lobo).length;

  bool _sendoDomado(int id) => unidades.values.any((v) => v.tarefa == Tarefa.domesticar && v.alvo == id);

  /// Por quanto tempo o bando fica manso depois de um aldeão ir domesticar um dos lobos (dá tempo de domar o resto).
  static const tempoManso = 30.0;

  /// Bicho quieto: sendo domesticado ou do bando de um que está (ninguém ataca sozinho; só mandando).
  bool _manso(Unidade u) => u.bicho && (u.mansoAte > tempo || _sendoDomado(u.id));

  /// Bando com mais de um lobo: o exército que está à toa por perto vem fazer a escolta do aldeão.
  /// Fica de guarda em volta e só briga com lobo que avançar (o bando quieto ninguém mata: viram cães).
  void _escoltar(Unidade aldeao, Unidade lobo) {
    final outros = unidades.values.where(
      (b) => b.bicho && b.tipo == TipoUnidade.lobo && b.id != lobo.id && _dist(b.x, b.y, lobo.x, lobo.y) <= 5,
    );
    if (outros.isEmpty) return;
    final livres =
        unidadesDe(aldeao.lado)
            .where(
              (s) =>
                  s.soldado &&
                  s.tipo != TipoUnidade.lobo &&
                  s.tarefa == Tarefa.parado &&
                  _dist(s.x, s.y, lobo.x, lobo.y) < 18,
            )
            .toList()
          ..sort((a, b) => _dist(a.x, a.y, lobo.x, lobo.y).compareTo(_dist(b.x, b.y, lobo.x, lobo.y)));
    final escolta = livres.take(4).map((s) => s.id).toList();
    if (escolta.isEmpty) return;
    // Para do lado do aldeão (entre ele e o bando fica o próprio aldeão; a escolta chega por trás).
    final d = max(0.1, _dist(aldeao.x, aldeao.y, lobo.x, lobo.y));
    final ex = aldeao.x - (lobo.x - aldeao.x) / d * 1.5, ey = aldeao.y - (lobo.y - aldeao.y) / d * 1.5;
    final f = formacao;
    formacao = null;
    moverPara(escolta, ex.clamp(0.5, largura - 0.5), ey.clamp(0.5, altura - 0.5));
    formacao = f;
  }

  /// Acalma o bando em volta do lobo [lobo] (lobos selvagens a até 5 casas).
  void _acalmarBando(Unidade lobo) {
    for (final b in unidades.values) {
      if (b.bicho && b.tipo == TipoUnidade.lobo && _dist(b.x, b.y, lobo.x, lobo.y) <= 5) {
        b.mansoAte = max(b.mansoAte, tempo + tempoManso);
      }
    }
  }

  void _domesticar(Unidade u, Unidade lobo) {
    if (caesDe(u.lado) >= maximoDeCaes) {
      caesDemais = tempo;
      return;
    }
    _escoltar(u, lobo);
    u
      ..tarefa = Tarefa.domesticar
      ..alvo = lobo.id
      ..esperou = 0
      ..trabalhando = false
      ..caminho = [];
  }

  void _passoDomar(Unidade u, double dt) {
    final lobo = unidades[u.alvo];
    if (lobo == null || !lobo.bicho) {
      u
        ..tarefa = Tarefa.parado
        ..alvo = null
        ..trabalhando = false;
      return;
    }
    // O bando todo fica quieto enquanto um deles é domesticado (e um tempo depois, para domar o resto).
    _acalmarBando(lobo);
    final d = _dist(u.x, u.y, lobo.x, lobo.y);
    if (d > 1.3) {
      // Apanhou ou o lobo fugiu: recomeça quando chegar perto de novo.
      if (u.trabalhando) {
        u
          ..trabalhando = false
          ..esperou = 0;
      }
      u._refazerCaminho -= dt;
      if (u._refazerCaminho <= 0 || u.caminho.isEmpty) {
        u._refazerCaminho = 0.8;
        _rota(u, lobo.x, lobo.y);
      }
      _seguir(u, dt);
      return;
    }
    u.caminho = [];
    if (lobo.x != u.x) u.direcao = lobo.x > u.x ? 1 : -1;
    if (!u.trabalhando) {
      // Chegou: oferece a comida (paga uma vez).
      if (caesDe(u.lado) >= maximoDeCaes) {
        caesDemais = tempo;
        u
          ..tarefa = Tarefa.parado
          ..alvo = null;
        return;
      }
      if (recurso(u.lado, Recurso.comida) < comidaParaDomar) {
        semComidaParaDomar = tempo;
        u
          ..tarefa = Tarefa.parado
          ..alvo = null;
        return;
      }
      estoque[u.lado]![Recurso.comida] = recurso(u.lado, Recurso.comida) - comidaParaDomar;
      u
        ..trabalhando = true
        ..esperou = 0;
    }
    u.esperou += dt;
    if (u.esperou < tempoParaDomar) return;
    // Virou cão do reino.
    lobo
      ..lado = u.lado
      ..vida = lobo.vidaMaxima
      ..tarefa = Tarefa.parado
      ..alvo = null
      ..caminho = []
      ..guardaX = u.x + 0.6
      ..guardaY = u.y;
    u
      ..tarefa = Tarefa.parado
      ..alvo = null
      ..trabalhando = false
      ..esperou = 0;
    if (u.lado == Lado.jogador) domouEm = tempo;
    _depoisDaBriga(u);
  }

  // ---------- bichos ----------

  /// Bicho parado dá uma voltinha perto da toca.
  void _passear(Unidade u) {
    final a = sorte.nextDouble() * 2 * pi, r = 0.8 + sorte.nextDouble() * 2.2;
    final x = (u.guardaX + cos(a) * r).clamp(0.5, largura - 0.5), y = (u.guardaY + sin(a) * r).clamp(0.5, altura - 0.5);
    if (!livre(x.floor(), y.floor())) return;
    u
      ..tarefa = Tarefa.mover
      ..destinoX = x
      ..destinoY = y;
    _rota(u, x, y);
    // Passear não muda a toca.
    u
      ..guardaX = u.guardaX
      ..guardaY = u.guardaY;
  }

  /// Um bando novo num lugar livre longe de qualquer vila (os bichos voltam com o tempo no modo livre).
  bool soltarBando() {
    for (var tenta = 0; tenta < 30; tenta++) {
      final x = 1 + sorte.nextInt(largura - 2), y = 1 + sorte.nextInt(altura - 2);
      if (!livre(x, y)) continue;
      if (predios.values.any((p) => p.distancia(x + 0.5, y + 0.5) < 15)) continue;
      if (cenario != Cenario.deserto && sorte.nextDouble() < (cenario == Cenario.gelo ? 0.5 : 0.25)) {
        porBando(TipoUnidade.urso, 1, x + 0.5, y + 0.5);
      } else {
        porBando(TipoUnidade.lobo, 2 + sorte.nextInt(2), x + 0.5, y + 0.5);
      }
      return true;
    }
    return false;
  }

  /// Bando de bichos numa toca em (x, y).
  void porBando(TipoUnidade tipo, int n, double x, double y) {
    for (var i = 0; i < n; i++) {
      final b = porUnidade(Lado.natureza, tipo, x + (i % 2) * 0.7, y + (i ~/ 2) * 0.7);
      b
        ..guardaX = x
        ..guardaY = y;
    }
  }

  // ---------- barcos ----------

  int aBordo(Unidade barco) => abordo.values.where((u) => u.barcoId == barco.id).length;

  /// Quem vai atravessar o mar: chama um barco do lado e vai para a margem. Devolve false se não há barco.
  bool _embarcar(Unidade u, double x, double y) {
    final ilha = ilhaEm(u.x, u.y), destino = ilhaEm(x, y);
    // Só serve margem aonde dá para chegar a pé (não um cantinho fechado por prédio, árvore ou água).
    final chao = _chaoAlcancavel(u);
    Unidade? escolhido;
    Point<int>? cais;
    var melhor = double.infinity;
    for (final b in unidadesDe(u.lado)) {
      if (!b.transporte) continue;
      final mar = ilhaEm(b.x, b.y);
      // Barco já buscando gente nesta terra serve; senão o mais perto que alcança as duas margens.
      if (b.tarefa == Tarefa.buscar && ilhaEm(b.depoisX, b.depoisY) == destino) {
        final c = Point(b.guardaX.floor(), b.guardaY.floor());
        if (costa(ilha, mar, c.x + 0.5, c.y + 0.5, chao: chao) == c) {
          escolhido = b;
          cais = c;
          break;
        }
      }
      // Barco ocupado (levando, ou esperando gente noutra margem) não serve.
      if (b.tarefa == Tarefa.levar || b.tarefa == Tarefa.buscar) continue;
      final aqui = costa(ilha, mar, u.x, u.y, chao: chao);
      if (aqui == null || costa(destino, mar, x, y) == null) continue;
      final d = _dist(b.x, b.y, aqui.x + 0.5, aqui.y + 0.5);
      if (d < melhor) {
        melhor = d;
        escolhido = b;
        cais = aqui;
      }
    }
    if (escolhido == null || cais == null) return false;
    final b = escolhido;
    if (b.tarefa != Tarefa.buscar) {
      b
        ..tarefa = Tarefa.buscar
        ..guardaX = cais.x + 0.5
        ..guardaY = cais.y + 0.5
        ..esperou = 0;
      _rota(b, b.guardaX, b.guardaY);
    }
    b
      ..depoisX = x
      ..depoisY = y;
    u
      ..depois = u.tarefa
      ..alvoDepois = u.alvo
      ..depoisX = x
      ..depoisY = y
      ..tarefa = Tarefa.embarcar
      ..alvo = b.id
      ..caminho = [];
    return true;
  }

  /// Casas de chão livre aonde [u] chega andando (a partir de onde está, mesmo que esteja num lugar ocupado).
  Set<int> _chaoAlcancavel(Unidade u) {
    final sx = u.x.floor().clamp(0, largura - 1), sy = u.y.floor().clamp(0, altura - 1);
    final visto = <int>{sy * largura + sx};
    final fila = [sy * largura + sx];
    while (fila.isNotEmpty) {
      final c = fila.removeLast();
      final cx = c % largura, cy = c ~/ largura;
      for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final nx = cx + dx, ny = cy + dy;
        if (!dentro(nx, ny) || !livre(nx, ny)) continue;
        if (visto.add(ny * largura + nx)) fila.add(ny * largura + nx);
      }
    }
    return visto;
  }

  /// Quer atravessar o mar mas o lado não tem barco: fica onde está (e o jogador é avisado).
  void _semBarco(Unidade u) {
    u
      ..tarefa = Tarefa.parado
      ..alvo = null
      ..caminho = []
      ..guardaX = u.x
      ..guardaY = u.y;
    if (u.lado == Lado.jogador) faltouBarco = tempo;
  }

  /// Quando o jogador mandou alguém atravessar o mar sem ter barco (para o aviso).
  double? faltouBarco;

  // ---------- reinos novos (modo livre) ----------

  /// Quando chega o reino novo de cada lado que caiu (modo livre).
  final Map<Lado, double> reinoNovoEm = {};

  /// Quando cada reino novo nasceu: nos primeiros [tempoDeCrescer] segundos os outros reinos não o atacam
  /// (nem ele aos outros), para dar tempo de crescer.
  final Map<Lado, double> nasceuEm = {};
  static const tempoDeCrescer = 150.0;

  bool crescendo(Lado l) => tempo - (nasceuEm[l] ?? -1e9) < tempoDeCrescer;

  /// Quantos reinos novos já chegaram: cada um vem mais forte que o anterior.
  int geracao = 0;

  /// Quando o último reino novo chegou e o jeito dele (para o aviso).
  double? chegouReino;
  Jeito? jeitoQueChegou;

  /// Um reino novo se instala no lugar livre mais longe do jogador: Centro, aldeões, alguns guardas e recursos.
  /// Devolve false se não houver lugar.
  /// [exercito] são os tipos dos guardas que vêm junto (revezando), [guardas] quantos; [vila] os prédios que já vêm
  /// prontos em volta do Centro, [aldeoes] quantos aldeões e [recursos] o estoque de comida e madeira.
  bool novoReino(
    Lado l, {
    required int era,
    required bool emGuerra,
    int? guardas,
    List<TipoUnidade> exercito = const [TipoUnidade.guerreiro, TipoUnidade.arqueiro],
    List<TipoPredio> vila = const [],
    int? aldeoes,
    double? recursos,
  }) {
    final lugar = _lugarDeReinoNovo(l);
    if (lugar == null) return false;
    final c = porPredio(l, TipoPredio.centro, lugar.x, lugar.y);
    nasceuEm[l] = tempo;
    final r = recursos ?? 200.0 + era * 60;
    estoque[l] = {Recurso.comida: r, Recurso.madeira: r, Recurso.ouro: r * 0.4 + era * 50};
    // A vila já vem montada (casas, quartel, fazendas...), como um reino que existe há tempo.
    for (final tipo in vila) {
      final p = lugarPara(l, tipo);
      if (p != null) porPredio(l, tipo, p.x, p.y);
    }
    final n = aldeoes ?? 3 + era;
    for (var i = 0; i < n; i++) {
      final a = porUnidade(l, TipoUnidade.aldeao, c.cx - 1 + i % 4 * 0.8, c.y + c.tamanho + 0.6 + i ~/ 4 * 0.7);
      _trabalhoNovo(a);
    }
    final g = guardas ?? 1 + era;
    for (var i = 0; i < g; i++) {
      // Na frente do Centro, depois dos aldeões (atrás dele o desenho do castelo os esconderia).
      final s = porUnidade(
        l,
        exercito[i % exercito.length],
        c.cx - 1.8 + i % 5 * 0.9,
        c.y + c.tamanho + 2.2 + i ~/ 5 * 0.8,
      );
      s
        ..guardaX = s.x
        ..guardaY = s.y;
    }
    if (emGuerra) {
      emPaz.remove(l);
    } else {
      emPaz.add(l);
    }
    if (!lados.contains(l)) lados.add(l);
    chegouReino = tempo;
    _refazerTodosOsCaminhos();
    return true;
  }

  /// Onde nasce um reino novo: o lugar mais longe dos prédios e do exército do jogador e longe dos outros reinos,
  /// com espaço para a vila. Se o mato tomou o mapa, derruba as árvores do lugar. Null se não houver lugar nenhum.
  Point<int>? _lugarDeReinoNovo(Lado l) {
    final arvores = <int, int>{
      for (final f in fontes.values)
        if (f.tipo == TipoFonte.arvore) f.y * largura + f.x: f.id,
    };
    final meus = <Point<double>>[
      for (final p in prediosDe(Lado.jogador)) Point(p.cx, p.cy),
      for (final u in unidadesDe(Lado.jogador)) Point(u.x, u.y),
    ];
    final outros = <Point<double>>[
      for (final p in predios.values)
        if (p.lado != l && p.lado != Lado.jogador && p.tipo == TipoPredio.centro) Point(p.cx, p.cy),
    ];
    double perto(List<Point<double>> ps, double x, double y) =>
        ps.isEmpty ? 60.0 : ps.map((p) => _dist(p.x, p.y, x, y)).reduce(min);
    // Longe dos outros reinos também (ninguém é amigo: colado, um acaba com o outro logo que nasce).
    for (final (doJogador, dosOutros) in const [(14.0, 16.0), (10.0, 14.0), (7.0, 13.0)]) {
      Point<int>? melhor;
      var nota = -double.infinity;
      for (var x = 4; x < largura - 7; x += 2) {
        for (var y = 4; y < altura - 7; y += 2) {
          // Espaço para a vila: 9x9 em volta do Centro (3x3) sem água, prédio nem fonte (árvore pode, é derrubada).
          var cabe = true, mato = 0;
          for (var i = x - 3; i <= x + 5 && cabe; i++) {
            for (var j = y - 3; j <= y + 5 && cabe; j++) {
              if (arvores.containsKey(j * largura + i)) {
                mato++;
              } else if (!livre(i, j)) {
                cabe = false;
              }
            }
          }
          if (!cabe) continue;
          final cx = x + 1.5, cy = y + 1.5;
          final dj = perto(meus, cx, cy), dOutros = perto(outros, cx, cy);
          if (dj < doJogador || dOutros < dosOutros) continue;
          final n = min(dj, 30) + min(dOutros, 20) * 0.5 - mato * 0.08 + sorte.nextDouble() * 3;
          if (n > nota) {
            nota = n;
            melhor = Point(x, y);
          }
        }
      }
      if (melhor == null) continue;
      // Abre a clareira da vila (11x11 em volta do Centro).
      for (var i = melhor.x - 4; i <= melhor.x + 6; i++) {
        for (var j = melhor.y - 4; j <= melhor.y + 6; j++) {
          final a = arvores[j * largura + i];
          if (a == null) continue;
          fontes.remove(a);
          _bloqueado[j * largura + i] = false;
        }
      }
      return melhor;
    }
    return null;
  }

  void _passoEmbarque(Unidade u, double dt) {
    final b = unidades[u.alvo];
    if (b == null || !b.transporte) {
      u.tarefa = Tarefa.parado;
      return;
    }
    final px = b.guardaX, py = b.guardaY;
    final perto = _dist(u.x, u.y, px, py) <= 1.8;
    if (perto) {
      u.trabalhando = false;
      // Sobe quando o barco encosta (se couber; senão espera a próxima viagem).
      if (b.tarefa == Tarefa.buscar && _dist(b.x, b.y, px, py) < 0.6 && aBordo(b) < lugaresNoBarco) {
        unidades.remove(u.id);
        abordo[u.id] = u;
        u
          ..barcoId = b.id
          ..caminho = [];
      }
      return;
    }
    if (u.caminho.isEmpty) {
      u._procurar -= dt;
      if (u._procurar > 0) return;
      u._procurar = 1;
      final rota = _aEstrela(u, (cx, cy) => _dist(cx + 0.5, cy + 0.5, px, py) <= 1.5, px, py);
      if (rota == null) {
        // Não dá para chegar a pé até esse barco: procura outro (ou desiste e fica em terra).
        u
          ..tarefa = u.depois ?? Tarefa.parado
          ..alvo = u.alvoDepois;
        if (!_embarcar(u, u.depoisX, u.depoisY)) _semBarco(u);
        return;
      }
      u.caminho = rota;
      if (u.caminho.isEmpty) return;
    }
    _seguir(u, dt);
  }

  void _passoBarco(Unidade b, double dt) {
    if (b.caminho.isNotEmpty) {
      _seguir(b, dt);
      return;
    }
    if (b.tarefa == Tarefa.buscar) {
      if (_dist(b.x, b.y, b.guardaX, b.guardaY) > 0.5) {
        _passo(b, b.guardaX, b.guardaY, dt);
        return;
      }
      b.esperou += dt;
      final esperando = unidades.values.where((u) => u.tarefa == Tarefa.embarcar && u.alvo == b.id).length;
      final n = aBordo(b);
      if (n > 0 && (esperando == 0 || n >= lugaresNoBarco || b.esperou > 25)) {
        final mar = ilhaEm(b.x, b.y);
        final ali = costa(ilhaEm(b.depoisX, b.depoisY), mar, b.depoisX, b.depoisY);
        if (ali == null) return _desembarcar(b);
        b
          ..tarefa = Tarefa.levar
          ..destinoX = ali.x + 0.5
          ..destinoY = ali.y + 0.5
          ..esperou = 0;
        _rota(b, b.destinoX, b.destinoY);
      } else if (n == 0 && esperando == 0 && b.esperou > 3) {
        b.tarefa = Tarefa.parado;
      }
      return;
    }
    // Levando: chegou na outra margem.
    if (_dist(b.x, b.y, b.destinoX, b.destinoY) > 0.5) {
      _passo(b, b.destinoX, b.destinoY, dt);
      return;
    }
    _desembarcar(b);
  }

  /// Põe o pessoal do barco na terra e cada um segue com o que ia fazer; depois o barco volta se ficou gente.
  void _desembarcar(Unidade b) {
    final terra = <Point<int>>[];
    for (var r = 1; r <= 3 && terra.length < 4; r++) {
      for (var x = b.x.floor() - r; x <= b.x.floor() + r; x++) {
        for (var y = b.y.floor() - r; y <= b.y.floor() + r; y++) {
          if (livre(x, y) && !ehAgua(x, y)) terra.add(Point(x, y));
        }
      }
    }
    final gente = abordo.values.where((u) => u.barcoId == b.id).toList();
    if (terra.isEmpty && gente.isNotEmpty) return;
    for (final (i, u) in gente.indexed) {
      final c = terra[i % terra.length];
      abordo.remove(u.id);
      unidades[u.id] = u;
      final t = u.depois ?? Tarefa.mover;
      u
        ..barcoId = null
        ..depois = null
        ..x = c.x + 0.3 + (i % 3) * 0.2
        ..y = c.y + 0.3 + (i ~/ 3 % 3) * 0.2
        ..caminho = [];
      final alvo = u.alvoDepois;
      if (t == Tarefa.atacar && alvo != null && coisa(alvo) != null) {
        _atacar(u, alvo);
      } else {
        u
          ..tarefa = (t == Tarefa.atacar || t == Tarefa.atacarMovendo) ? Tarefa.atacarMovendo : Tarefa.mover
          ..destinoX = u.depoisX
          ..destinoY = u.depoisY
          ..guardaX = u.depoisX
          ..guardaY = u.depoisY;
        _rota(u, u.depoisX, u.depoisY);
      }
    }
    final esperando = unidades.values.any((u) => u.tarefa == Tarefa.embarcar && u.alvo == b.id);
    if (esperando) {
      b
        ..tarefa = Tarefa.buscar
        ..esperou = 0;
      _rota(b, b.guardaX, b.guardaY);
    } else {
      b.tarefa = Tarefa.parado;
    }
  }

  /// Guarda de um reino inimigo vendo gente de outro reino inimigo fora da própria vila: deixa passar.
  /// Os reinos brigam entre si quando o comandante manda o exército (e defendem a cidade), sem ficar se
  /// gastando na fronteira.
  bool _brigaDeFronteira(Unidade u, Object alvo) {
    if (u.lado == Lado.jogador || u.bicho) return false;
    final dono = alvo is Unidade ? alvo.lado : (alvo as Predio).lado;
    if (dono == Lado.jogador || dono == Lado.natureza) return false;
    if (crescendo(u.lado) || crescendo(dono)) return true; // reino recém-chegado: ninguém briga com ele ainda
    final (ax, ay) = alvo is Unidade ? (alvo.x, alvo.y) : ((alvo as Predio).cx, alvo.cy);
    return !prediosDe(u.lado).any((p) => p.distancia(ax, ay) < 5);
  }

  /// Procura briga perto. Devolve true se está atacando alguém.
  bool _vigiar(Unidade u, double dt, {required bool longe}) {
    u._procurar -= dt;
    if (u._procurar > 0) return false;
    u._procurar = 0.4;
    // Soldado de elite escolhe o inimigo contra quem leva vantagem.
    // Cão (lobo domesticado) tem faro: vê o inimigo de mais longe e corre para morder.
    final cao = u.tipo == TipoUnidade.lobo && !u.bicho;
    final alvo = _inimigoPerto(
      u.lado,
      u.x,
      u.y,
      cao ? visao + 3 : max(visao, alcanceDe(u) + 1),
      soUnidades: !longe,
      navios: u.barco || u.dados.distancia,
      prefere: u.nivel >= 2 ? u.dados.contra.keys : const [],
    );
    if (alvo != null && !longe && _brigaDeFronteira(u, alvo)) return false;
    if (alvo == null) {
      if (!longe && _dist(u.x, u.y, u.guardaX, u.guardaY) > 0.8) {
        u
          ..tarefa = Tarefa.mover
          ..destinoX = u.guardaX
          ..destinoY = u.guardaY;
        _rota(u, u.guardaX, u.guardaY);
      }
      return false;
    }
    final destinoX = u.tarefa == Tarefa.atacarMovendo ? u.destinoX : u.guardaX;
    final destinoY = u.tarefa == Tarefa.atacarMovendo ? u.destinoY : u.guardaY;
    final voltar = u.tarefa == Tarefa.atacarMovendo;
    _atacar(u, alvo is Unidade ? alvo.id : (alvo as Predio).id);
    u
      ..destinoX = destinoX
      ..destinoY = destinoY
      ..voltando = voltar;
    return true;
  }

  void _passoAtaque(Unidade u, double dt) {
    final alvo = coisa(u.alvo ?? -1);
    if (alvo == null || (alvo is! Unidade && alvo is! Predio)) {
      _depoisDaBriga(u);
      return;
    }
    // O alvo deixou de ser inimigo (reino conquistado, paz): para de bater.
    final dono = alvo is Unidade ? alvo.lado : (alvo as Predio).lado;
    if (dono == u.lado || (alvo is Unidade && _manso(alvo))) {
      u.alvo = null;
      _depoisDaBriga(u);
      return;
    }
    // Soldado que foi longe demais atrás de alguém desiste (a não ser que esteja atacando a base).
    if (u.soldado && !u.voltando && alvo is Unidade && _dist(u.x, u.y, u.guardaX, u.guardaY) > 10) {
      _depoisDaBriga(u);
      return;
    }
    // Atacando um prédio mas apareceu soldado inimigo perto: briga com ele primeiro
    // (menos a catapulta com estratégia, que continua derrubando).
    if (u.soldado && alvo is Predio && !(u.tipo == TipoUnidade.catapulta && u.foco != null)) {
      u._procurar -= dt;
      if (u._procurar <= 0) {
        u._procurar = 0.5;
        final perto = _inimigoPerto(
          u.lado,
          u.x,
          u.y,
          3.5,
          soUnidades: true,
          soSoldados: true,
          navios: u.barco || u.dados.distancia,
        );
        if (perto is Unidade) {
          u.alvo = perto.id;
          return;
        }
      }
    }
    final (ax, ay) = alvo is Unidade ? (alvo.x, alvo.y) : ((alvo as Predio).cx, alvo.cy);
    final d = alvo is Predio ? alvo.distancia(u.x, u.y) : _dist(u.x, u.y, ax, ay);
    // Barco na água: só quem atira de longe alcança (e vai até a margem para atirar).
    final naAgua = alvo is Unidade && alvo.barco && !u.barco;
    if (naAgua && !u.dados.distancia) {
      _depoisDaBriga(u);
      return;
    }
    // Estratégia de fogo: encostou (ou o arqueiro alcançou com flecha de fogo), acende e vai para o próximo.
    if (u.foco == Estrategia.incendiar && alvo is Predio && u.tipo != TipoUnidade.catapulta) {
      if (alvo.fogo >= fogoInicial || !queimavel(alvo)) {
        _depoisDaBriga(u);
        return;
      }
      if (d <= alcanceDe(u) + 0.35) {
        atearFogo(alvo, u.lado);
        if (u.dados.distancia) projeteis.add(Projetil(u.x, u.y, ax, ay, 0.3));
        _depoisDaBriga(u);
        return;
      }
    }
    // Arqueiro de elite não deixa o inimigo de espada encostar: recua um pouco e continua atirando.
    if (u.tipo == TipoUnidade.arqueiro && u.nivel >= 2 && alvo is Unidade && !alvo.dados.distancia && d < 1.4) {
      final fx = u.x + (u.x - ax) / max(d, 0.1), fy = u.y + (u.y - ay) / max(d, 0.1);
      if (livre(fx.floor(), fy.floor())) {
        u
          ..trabalhando = false
          ..caminho = [];
        _passo(u, fx, fy, dt);
        return;
      }
    }
    if (d <= alcanceDe(u) + 0.35) {
      u
        ..caminho = []
        ..trabalhando = true;
      if (ax != u.x) u.direcao = ax > u.x ? 1 : -1;
      if (u.recarga <= 0) {
        u.recarga = u.dados.recarga;
        if (alvo is Unidade) {
          _ferir(alvo, _forca(u) * (u.dados.contra[alvo.tipo] ?? 1), u.lado, quem: u);
        } else if (alvo is Predio) {
          _ferirPredio(alvo, _forca(u) * u.dados.contraPredio, u.lado, quem: u);
        }
        if (u.dados.distancia) {
          projeteis.add(
            Projetil(u.x, u.y, ax, ay, 0.3, pedra: u.tipo == TipoUnidade.catapulta || u.tipo == TipoUnidade.tanque),
          );
        }
      }
    } else {
      u.trabalhando = false;
      if (u.barco || naAgua) {
        // Navio indo até alcançar (por água), ou arqueiro indo até a margem para atirar no barco.
        u._refazerCaminho -= dt;
        if (u._refazerCaminho <= 0 || u.caminho.isEmpty) {
          u._refazerCaminho = 1.2;
          if (u.barco) {
            _rota(u, ax, ay);
          } else {
            final alcance = alcanceDe(u) - 0.3;
            u.caminho = _aEstrela(u, (cx, cy) => _dist(cx + 0.5, cy + 0.5, ax, ay) <= alcance, ax, ay) ?? [];
          }
          if (u.caminho.isEmpty) {
            // Não tem como chegar perto: desiste.
            _depoisDaBriga(u);
            return;
          }
        }
      } else if (alvo is Unidade) {
        u._refazerCaminho -= dt;
        if (u._refazerCaminho <= 0 || u.caminho.isEmpty) {
          // Alvo longe: refaz o caminho com menos frequência (ele muda pouco).
          u._refazerCaminho = _dist(u.x, u.y, ax, ay) < 6 ? 0.8 : 1.6;
          _rota(u, ax, ay);
          if (u.caminho.isEmpty && u.tarefa == Tarefa.atacar) {
            // Não tem como chegar até ele (atrás de muro, prédio ou água): procura outro.
            _depoisDaBriga(u);
            return;
          }
        }
      } else if (u.caminho.isEmpty) {
        _rotaAte(u, alvo is Predio ? alvo.id : u.alvo!);
      }
      _seguir(u, dt);
    }
  }

  void _depoisDaBriga(Unidade u) {
    u.trabalhando = false;
    if (u.aldeao) {
      u.tarefa = Tarefa.parado;
      if (u.oficio != null) {
        final f = fonteMaisPerto(u.lado, u.oficio!, x: u.x, y: u.y);
        if (f != null) mandar([u.id], f);
      }
      return;
    }
    final retomar = u.retomar;
    u.retomar = null;
    if (retomar == null && u.foco != null && _seguirFoco(u)) {
      u._procurar = 0;
      return;
    }
    // Acabou com esse mas tem mais inimigo por perto: continua a briga ali (não volta deixando os outros).
    // (Nas fases só os do jogador; no modo livre todo mundo.)
    if (retomar == null && u.soldado && (u.lado == Lado.jogador || populacaoLivre)) {
      final outro = _inimigoPerto(
        u.lado,
        u.x,
        u.y,
        visao,
        soUnidades: true,
        soSoldados: true,
        navios: u.barco || u.dados.distancia,
      );
      if (outro is Unidade && !outro.bicho && !_brigaDeFronteira(u, outro)) {
        final (gx, gy, volta) = (u.destinoX, u.destinoY, u.voltando);
        _atacar(u, outro.id);
        u
          ..destinoX = gx
          ..destinoY = gy
          ..voltando = volta;
        u._procurar = 0;
        return;
      }
    }
    if (retomar != null && coisa(retomar) != null) {
      final (gx, gy, volta) = (u.destinoX, u.destinoY, u.voltando);
      _atacar(u, retomar);
      u
        ..destinoX = gx
        ..destinoY = gy
        ..voltando = volta;
    } else if (u.voltando) {
      u
        ..tarefa = Tarefa.atacarMovendo
        ..voltando = false;
      _rota(u, u.destinoX, u.destinoY);
    } else {
      // Longe do ponto de guarda (a briga foi lá na frente): fica de guarda por ali mesmo, cada um no seu lugar,
      // em vez de todos voltarem para o mesmo ponto e ficarem embolados.
      if (_dist(u.x, u.y, u.guardaX, u.guardaY) > 8) {
        final (gx, gy) = _lugarDeGuarda(u.x, u.y, u.id);
        u
          ..guardaX = gx
          ..guardaY = gy;
      }
      u.tarefa = Tarefa.mover;
      u
        ..destinoX = u.guardaX
        ..destinoY = u.guardaY;
      _rota(u, u.guardaX, u.guardaY);
    }
    u._procurar = 0;
  }

  /// Um lugar livre perto de (x, y), diferente para cada soldado (espalhados num círculo).
  (double, double) _lugarDeGuarda(double x, double y, int id) {
    for (var tenta = 0; tenta < 6; tenta++) {
      final a = (id * 2.399 + tenta * 1.1) % (2 * pi), r = 1.2 + (id % 5) * 0.45 + tenta * 0.4;
      final gx = (x + cos(a) * r).clamp(0.5, largura - 0.5), gy = (y + sin(a) * r).clamp(0.5, altura - 0.5);
      if (livre(gx.floor(), gy.floor())) return (gx, gy);
    }
    return (x, y);
  }

  /// Onde o aldeão entrega a carga: o Centro ou, se estiver mais perto, a madeireira (madeira) ou a mina (ouro).
  Predio? _deposito(Unidade u) {
    Predio? melhor;
    var d = double.infinity;
    for (final p in prediosDe(u.lado)) {
      if (!p.pronto) continue;
      if (p.tipo != TipoPredio.centro && (depositoDe[p.tipo] != u.carga || u.carga == null)) continue;
      final dd = p.distancia(u.x, u.y);
      if (dd < d) {
        d = dd;
        melhor = p;
      }
    }
    return melhor;
  }

  void _passoColeta(Unidade u, double dt) {
    final c = u.voltando ? _deposito(u) : centroDe(u.lado);
    if (u.voltando) {
      if (c == null) {
        u.tarefa = Tarefa.parado;
        return;
      }
      if (c.distancia(u.x, u.y) <= 0.9) {
        if (u.carga != null) {
          estoque[u.lado]![u.carga!] = recurso(u.lado, u.carga!) + u.cargaQtd;
          coletado[u.lado]![u.carga!] = coletado[u.lado]![u.carga!]! + u.cargaQtd;
        }
        u
          ..carga = null
          ..cargaQtd = 0
          ..voltando = false;
        final alvo = coisa(u.alvo ?? -1);
        if (alvo == null || (alvo is Fonte && alvo.acabou)) {
          final outra = fonteMaisPerto(u.lado, u.oficio!, x: u.x, y: u.y);
          if (outra == null) {
            u.tarefa = Tarefa.parado;
            return;
          }
          u.alvo = outra;
        }
        _rotaAte(u, u.alvo!);
      } else {
        if (u.caminho.isEmpty || u._alvoDoCaminho != c.id) _rotaAte(u, c.id);
        if (u.caminho.isEmpty) {
          _passo(u, c.cx, c.cy, dt);
        } else {
          _seguir(u, dt);
        }
      }
      return;
    }
    final alvo = coisa(u.alvo ?? -1);
    final fazenda = alvo is Predio && producaoDoPredio.containsKey(alvo.tipo);
    if (alvo == null || (alvo is Fonte && alvo.acabou) || (alvo is Predio && !fazenda)) {
      final outra = fonteMaisPerto(u.lado, u.oficio!, x: u.x, y: u.y);
      if (outra == null) {
        u.tarefa = u.cargaQtd > 0 ? Tarefa.coletar : Tarefa.parado;
        if (u.cargaQtd > 0) {
          u.voltando = true;
          u.caminho = [];
        }
        return;
      }
      u.alvo = outra;
      _rotaAte(u, outra);
      return;
    }
    final d = alvo is Fonte ? _distCasa(u.x, u.y, alvo.x, alvo.y) : (alvo as Predio).distancia(u.x, u.y);
    if (d > 0.9) {
      u.trabalhando = false;
      if (u.caminho.isEmpty) {
        _rotaAte(u, u.alvo!);
      }
      if (u.caminho.isEmpty) {
        final (tx, ty) = alvo is Fonte ? (alvo.cx, alvo.cy) : ((alvo as Predio).cx, alvo.cy);
        _passo(u, tx, ty, dt); // sem rota: vai reto
      } else {
        _seguir(u, dt);
      }
      return;
    }
    u.trabalhando = true;
    if (alvo is Fonte) u.direcao = alvo.cx > u.x ? 1 : -1;
    final r = alvo is Fonte ? alvo.recurso : producaoDoPredio[(alvo as Predio).tipo]!;
    final ferramentas =
        (tem(u.lado, Tecnologia.ferramentas) ? 1.2 : 1.0) *
        (alvo is Predio && tem(u.lado, Tecnologia.agricultura) ? 1.25 : 1.0) *
        (r == Recurso.ouro && tem(u.lado, Tecnologia.mineracao) ? 1.15 : 1.0);
    final q = min(taxaDeColeta(r, fazenda: fazenda) * ferramentas * dt, alvo is Fonte ? alvo.quantidade : 999);
    u
      ..carga = r
      ..cargaQtd += q;
    if (alvo is Fonte) {
      alvo.quantidade -= q;
      if (alvo.acabou) {
        fontes.remove(alvo.id);
        _bloqueado[alvo.y * largura + alvo.x] = false;
      }
    }
    if (u.cargaQtd >= cargaMaxima || (alvo is Fonte && alvo.acabou)) {
      u
        ..voltando = true
        ..trabalhando = false
        ..caminho = [];
    }
  }

  void _passoObra(Unidade u, double dt) {
    final p = predios[u.alvo ?? -1];
    if (p == null || p.pronto) {
      _depoisDaObra(u, p);
      return;
    }
    if (p.distancia(u.x, u.y) > 0.9) {
      u.trabalhando = false;
      if (u.caminho.isEmpty) _rotaAte(u, p.id);
      if (u.caminho.isEmpty) {
        _passo(u, p.cx, p.cy, dt); // sem rota: vai reto
      } else {
        _seguir(u, dt);
      }
      return;
    }
    u.trabalhando = true;
    u.direcao = p.cx > u.x ? 1 : -1;
    final antes = p.obra;
    p.obra = min(1, p.obra + dt / p.dados.tempo * (tem(p.lado, Tecnologia.engenharia) ? 1.5 : 1));
    p.vida = min(p.vidaMaxima, p.vida + (p.obra - antes) * p.vidaMaxima * 0.9);
    if (p.pronto) _depoisDaObra(u, p);
  }

  void _depoisDaObra(Unidade u, Predio? p) {
    u.trabalhando = false;
    if (p != null && producaoDoPredio.containsKey(p.tipo) && _trabalhadores(p.id) == 0) {
      _coletar(u, p.id, producaoDoPredio[p.tipo]!);
      return;
    }
    // Outra obra começada perto? Ajuda.
    final outra = prediosDe(u.lado).where((o) => !o.pronto && o.distancia(u.x, u.y) < 6).firstOrNull;
    if (outra != null) {
      _construir(u, outra);
      return;
    }
    final ofi = u.oficio;
    final f = ofi == null ? null : fonteMaisPerto(u.lado, ofi, x: u.x, y: u.y);
    if (f != null) {
      mandar([u.id], f);
    } else {
      u.tarefa = Tarefa.parado;
      _trabalhoNovo(u);
    }
  }

  /// Briga entre o jogador e um vizinho em paz acaba a paz com esse vizinho (briga com bicho não conta).
  void _quebrarPaz(Lado a, Lado b) {
    if (emPaz.isEmpty) return;
    if (a == Lado.jogador && b != Lado.natureza) emPaz.remove(b);
    if (b == Lado.jogador && a != Lado.natureza) emPaz.remove(a);
  }

  void _ferir(Unidade alvo, double dano, Lado de, {Unidade? quem}) {
    _quebrarPaz(alvo.lado, de);
    alvo
      ..vida -= dano
      ..apanhouEm = tempo
      ..mansoAte = -100; // bicho que apanha volta a brigar
    if (quem != null) _ganharXp(quem, alvo.vida <= 0 ? 1.15 : 0.15);
    if (alvo.vida <= 0) {
      unidades.remove(alvo.id);
      // Bicho caçado vira comida para quem o derrubou.
      final carne = carneDo[alvo.tipo];
      if (carne != null && alvo.bicho && de != Lado.natureza) {
        if (de == Lado.jogador) {
          _saquear(alvo.x, alvo.y, {Recurso.comida: carne});
        } else {
          estoque[de]![Recurso.comida] = recurso(de, Recurso.comida) + carne;
        }
      }
      // Barco afundado: quem estava dentro vai junto.
      if (alvo.barco) abordo.removeWhere((_, u) => u.barcoId == alvo.id);
      // Aldeão inimigo derrubado: a carga dele é sua.
      final carga = alvo.carga;
      if (de == Lado.jogador && carga != null && alvo.cargaQtd >= 1) {
        _saquear(alvo.x, alvo.y, {carga: alvo.cargaQtd.floor()});
      }
      if (alvo.lado == Lado.jogador) {
        baixasJogador++;
      } else {
        baixasInimigo++;
      }
      return;
    }
    // Quem apanha parado reage (soldados atacam; aldeões continuam trabalhando).
    if (alvo.soldado && (alvo.tarefa == Tarefa.parado || alvo.tarefa == Tarefa.mover)) {
      final atacante = _inimigoPerto(alvo.lado, alvo.x, alvo.y, 7, soUnidades: true);
      if (atacante is Unidade && !(crescendo(alvo.lado) || crescendo(atacante.lado)) ||
          atacante is Unidade && atacante.lado == Lado.jogador) {
        _atacar(alvo, atacante.id);
      }
    }
  }

  void _ferirPredio(Predio p, double dano, Lado de, {Unidade? quem}) {
    _quebrarPaz(p.lado, de);
    p.vida -= dano;
    if (p.vida > 0) return;
    if (quem != null) _ganharXp(quem, 2);
    if (de == Lado.jogador && _ultimoCentro(p)) return _conquistar(p);
    // Um reino inimigo derrubou o Centro de uma vila que o jogador tinha conquistado: a vila passa a ser dele.
    if (p.tipo == TipoPredio.centro && p.conquistado && p.lado == Lado.jogador && de.inimigo && de != Lado.natureza) {
      return _tomarVila(p, de);
    }
    if (guardaEm(p)) soltar(p);
    predios.remove(p.id);
    if (p.tipo == TipoPredio.muro) _muroEm.remove(p.y * largura + p.x);
    if (armadilhas.contains(p.tipo)) {
      _marcarArmadilha(p, null);
      return;
    }
    for (var i = p.x; i < p.x + p.tamanho; i++) {
      for (var j = p.y; j < p.y + p.tamanho; j++) {
        _bloqueado[j * largura + i] = false;
      }
    }
    // Quem estava na fila volta como recurso.
    for (final t in p.fila) {
      pagar(p.lado, dadosDaUnidade[t]!.custo, sinal: 1);
    }
    if (p.lado != Lado.jogador) baixasInimigo++;
    if (de == Lado.jogador && p.lado != Lado.jogador) _saquearPredio(p);
    _refazerTodosOsCaminhos();
  }

  /// Inimigo que pisa numa armadilha pronta a dispara; o fogo aceso queima quem está perto.
  double _dtAtual = 0;

  void _passoArmadilhas(double dt) {
    _dtAtual = dt;
    if (_armadilhaEm.isNotEmpty) {
      for (final u in unidades.values.toList()) {
        if (!unidades.containsKey(u.id)) continue;
        final x = u.x.floor(), y = u.y.floor();
        if (!dentro(x, y)) continue;
        final p = predios[_armadilhaEm[y * largura + x] ?? -1];
        if (p == null || !p.pronto || !hostis(p.lado, u.lado)) continue;
        _disparar(p, u);
      }
    }
    fogos.removeWhere((f) => tempo >= f.ate);
    for (final f in fogos) {
      for (final u in unidades.values.toList()) {
        if (hostis(u.lado, f.lado) && unidades.containsKey(u.id) && _dist(u.x, u.y, f.x, f.y) <= raioDoFogo) {
          _ferir(u, danoDoFogo * dt, f.lado);
        }
      }
    }
  }

  void _marcarArmadilha(Predio p, int? id) {
    for (var i = p.x; i < p.x + p.tamanho; i++) {
      for (var j = p.y; j < p.y + p.tamanho; j++) {
        if (id == null) {
          _armadilhaEm.remove(j * largura + i);
        } else {
          _armadilhaEm[j * largura + i] = id;
        }
      }
    }
  }

  /// Areia movediça do inimigo na casa onde a unidade está.
  bool naAreia(Unidade u) {
    final x = u.x.floor(), y = u.y.floor();
    if (!dentro(x, y)) return false;
    final p = predios[_armadilhaEm[y * largura + x] ?? -1];
    return p != null && p.tipo == TipoPredio.areia && p.pronto && hostis(p.lado, u.lado);
  }

  void _disparar(Predio p, Unidade quem) {
    if (p.tipo == TipoPredio.areia) {
      _ferir(quem, danoDaAreia * _dtAtual, p.lado);
      return;
    }
    predios.remove(p.id);
    _marcarArmadilha(p, null);
    disparos.add(Disparo(p.cx, p.cy, p.tipo, tempo));
    switch (p.tipo) {
      case TipoPredio.armadilha:
        for (final u in unidades.values.toList()) {
          if (hostis(u.lado, p.lado) && _dist(u.x, u.y, p.cx, p.cy) <= 1.2) _ferir(u, danoDaArmadilha, p.lado);
        }
      case TipoPredio.buraco:
        quem
          ..presoAte = tempo + presoNoBuraco
          ..caminho = []
          ..x = p.cx
          ..y = p.cy;
        _ferir(quem, danoDoBuraco, p.lado);
      case TipoPredio.fogo:
        fogos.add(Fogo(p.cx, p.cy, p.lado, tempo + duracaoDoFogo));
      default:
        break;
    }
  }

  /// Saque: prédio inimigo derrubado dá parte do que custou. O Centro da Vila entrega metade do estoque do reino,
  /// e os aldeões dele que sobraram passam a trabalhar para você (se couber na população).
  bool _ultimoCentro(Predio p) =>
      p.tipo == TipoPredio.centro &&
      p.lado != Lado.jogador &&
      !predios.values.any((o) => o != p && o.lado == p.lado && o.tipo == TipoPredio.centro);

  /// Quando um reino inimigo tomou uma vila do jogador (para o aviso).
  double? perdeuVila;

  /// O reino [de] toma a vila conquistada do Centro [centro]: o Centro, os prédios em volta (os mais perto dele que
  /// de outro Centro do jogador) e os aldeões da vila passam para ele.
  void _tomarVila(Predio centro, Lado de) {
    final outros = predios.values
        .where((p) => p != centro && p.lado == Lado.jogador && p.tipo == TipoPredio.centro)
        .toList();
    for (final p in prediosDe(Lado.jogador).toList()) {
      if (p == centro) continue;
      final d = p.distancia(centro.cx, centro.cy);
      if (d > raioDaCidade || outros.any((o) => o.distancia(p.cx, p.cy) < d)) continue;
      if (guardaEm(p)) soltar(p);
      p
        ..fila.clear()
        ..pesquisa = null
        ..lado = de;
    }
    centro
      ..lado = de
      ..conquistado = false
      ..fila.clear()
      ..vida = centro.dados.vida * vidaDaConquista;
    for (final u in unidadesDe(Lado.jogador).where((u) => u.aldeao && u.vila == centro.id).toList()) {
      u
        ..lado = de
        ..vila = null
        ..tarefa = Tarefa.parado
        ..alvo = null
        ..caminho = [];
      _trabalhoNovo(u);
    }
    perdeuVila = tempo;
    _refazerTodosOsCaminhos();
  }

  /// Vida com que o Centro conquistado fica (parte da vida cheia).
  static const vidaDaConquista = 0.4;

  /// Aldeões que a vila conquistada mantém trabalhando (treina sozinha até esse número).
  static const aldeoesDaVila = 8;

  /// Aldeões que ficam na vila na hora da conquista (moradores que se rendem), se sobraram menos.
  static const moradoresDaConquista = 4;

  /// Impostos da vila conquistada, por segundo.
  static const impostos = {Recurso.comida: 0.4, Recurso.madeira: 0.4, Recurso.ouro: 0.2};

  /// Aldeões da vila conquistada (os que moravam nela e os que ela treinou).
  int _aldeoesDaVila(Predio p) => aldeoesDe(p.lado).where((u) => u.vila == p.id).length;

  /// Vila conquistada: paga impostos e, a cada 5 s, treina um aldeão se faltar gente (pagando do estoque).
  void _passoVilaConquistada(Predio p, double dt) {
    impostos.forEach((r, q) => _render(p.lado, r, q * dt));
    if ((tempo / 5).floor() == ((tempo - dt) / 5).floor()) return;
    if (p.fila.isNotEmpty || _aldeoesDaVila(p) >= aldeoesDaVila) return;
    if (populacao(p.lado) >= limitePopulacao(p.lado)) return;
    treinar(p.id, TipoUnidade.aldeao);
  }

  /// O jogador derrubou o último Centro de um reino: a vila inteira passa a ser dele (prédios, aldeões e o exército
  /// que sobrou se rende), mais metade do que o reino tinha guardado.
  void _conquistar(Predio centro) {
    final l = centro.lado;
    final ganho = <Recurso, int>{};
    for (final r in Recurso.values) {
      final metade = recurso(l, r) ~/ 2;
      estoque[l]![r] = recurso(l, r) - metade;
      ganho[r] = metade;
    }
    for (final p in prediosDe(l).toList()) {
      for (final t in p.fila) {
        pagar(Lado.jogador, dadosDaUnidade[t]!.custo, sinal: 1);
      }
      p
        ..fila.clear()
        ..lado = Lado.jogador;
    }
    centro
      ..vida = centro.dados.vida * vidaDaConquista
      ..conquistado = true;
    var aldeoes = 0;
    for (final u in [
      ...unidadesDe(l),
      ...guarnicao.values.where((u) => u.lado == l),
      ...abordo.values.where((u) => u.lado == l),
    ]) {
      if (u.aldeao) {
        aldeoes++;
        u.vila = centro.id;
      }
      u
        ..lado = Lado.jogador
        ..tarefa = Tarefa.parado
        ..alvo = null
        ..retomar = null
        ..entrar = null
        ..foco = null
        ..ritmo = 0
        ..caminho = []
        ..guardaX = u.x
        ..guardaY = u.y;
      if (u.aldeao && unidades.containsKey(u.id)) _trabalhoNovo(u);
    }
    // Os moradores que se escondiam voltam: a vila nunca fica sem ninguém para trabalhar.
    for (var i = _aldeoesDaVila(centro); i < moradoresDaConquista; i++) {
      final c = _casaPerto(centro);
      _trabalhoNovo(porUnidade(Lado.jogador, TipoUnidade.aldeao, c.x + 0.5, c.y + 0.5)..vila = centro.id);
      aldeoes++;
    }
    emPaz.remove(l);
    baixasInimigo++;
    // Os aldeões da vila voltam ao trabalho; os soldados que atacavam o Centro se espalham em volta dele.
    final cercando = unidadesDe(Lado.jogador).where((u) => u.soldado && u.alvo == centro.id).toList();
    for (final (i, u) in cercando.indexed) {
      final a = i * 2 * pi / max(1, min(cercando.length, 10)), r = 3.0 + (i ~/ 10) * 1.1;
      final (gx, gy) = _lugarDeGuarda(centro.cx + cos(a) * r, centro.cy + sin(a) * r, u.id);
      u
        ..tarefa = Tarefa.mover
        ..alvo = null
        ..foco = null
        ..destinoX = gx
        ..destinoY = gy
        ..guardaX = gx
        ..guardaY = gy;
      _rota(u, gx, gy);
    }
    _saquear(centro.cx, centro.cy, ganho, aldeoes: aldeoes, conquista: l);
    _refazerTodosOsCaminhos();
  }

  void _saquearPredio(Predio p) {
    final ganho = <Recurso, int>{
      for (final r in Recurso.values) r: (p.dados.custo.de(r) * parteDoSaque * (p.pronto ? 1 : p.obra)).floor(),
    };
    _saquear(p.cx, p.cy, ganho);
  }

  void _saquear(double x, double y, Map<Recurso, int> ganho, {int aldeoes = 0, Lado? conquista}) {
    ganho.removeWhere((_, q) => q <= 0);
    if (ganho.isEmpty && aldeoes == 0 && conquista == null) return;
    ganho.forEach((r, q) {
      estoque[Lado.jogador]![r] = recurso(Lado.jogador, r) + q;
      saqueado[r] = saqueado[r]! + q;
    });
    saques.add(Saque(x, y, ganho, tempo, aldeoes: aldeoes, conquista: conquista));
  }

  /// Inimigo mais perto num raio: unidades primeiro (soldados antes de aldeões quando perto), depois prédios.
  Object? _inimigoPerto(
    Lado l,
    double x,
    double y,
    double raio, {
    bool soUnidades = false,
    bool soSoldados = false,
    bool navios = true,
    Iterable<TipoUnidade> prefere = const [],
  }) {
    Unidade? melhor;
    var nota = double.infinity;
    for (final u in unidades.values) {
      if (!hostis(u.lado, l)) continue;
      // Quem briga de perto não alcança quem está na água.
      if (!navios && u.barco) continue;
      if (soSoldados && u.aldeao) continue;
      final d = _dist(x, y, u.x, u.y);
      if (d > raio) continue;
      // Lobo manso (sendo domesticado ou do bando dele): soldados, cães e torres deixam em paz.
      if (_manso(u)) continue;
      final n = d + (u.aldeao ? 2.5 : 0) - (prefere.contains(u.tipo) ? 2.5 : 0);
      if (n < nota) {
        nota = n;
        melhor = u;
      }
    }
    if (melhor != null || soUnidades) return melhor;
    Predio? pr;
    var dp = double.infinity;
    for (final p in predios.values) {
      if (!hostis(p.lado, l) || armadilhas.contains(p.tipo)) continue;
      final d = p.distancia(x, y);
      if (d <= raio && d < dp) {
        dp = d;
        pr = p;
      }
    }
    return pr;
  }

  // ---------- ondas e fim ----------

  void _ondas() {
    while (ondasEnviadas < ondas.length && tempo >= ondas[ondasEnviadas].tempo) {
      final o = ondas[ondasEnviadas++];
      final alvo = centroDe(Lado.jogador);
      var i = 0;
      o.unidades.forEach((tipo, n) {
        for (var k = 0; k < n; k++) {
          final x = (largura / 2 + (i - n) * 0.8 + sorte.nextDouble()).clamp(1.0, largura - 1.0);
          final u = porUnidade(Lado.vermelho, tipo, x, 0.5 + (i % 2) * 0.6);
          if (alvo != null) {
            u
              ..tarefa = Tarefa.atacarMovendo
              ..destinoX = alvo.cx
              ..destinoY = alvo.cy;
            _rota(u, alvo.cx, alvo.cy);
          }
          i++;
        }
      });
    }
  }

  void _conferirFim() {
    if (centroDe(Lado.jogador) == null) {
      fim = Fim.derrota;
      return;
    }
    switch (objetivo) {
      case Objetivo.destruir:
        final vivos = predios.values.any((p) => p.lado.inimigo && p.tipo == TipoPredio.centro);
        if (!vivos) fim = Fim.vitoria;
      case Objetivo.sobreviver:
        if (ondasEnviadas >= ondas.length && !unidades.values.any((u) => u.lado.inimigo)) fim = Fim.vitoria;
      case Objetivo.juntar:
        if (meta.entries.every((e) => coletado[Lado.jogador]![e.key]! >= e.value)) fim = Fim.vitoria;
      case Objetivo.livre:
        break;
    }
  }

  /// Segundos até a próxima onda (ou null se acabaram).
  double? get proximaOnda => ondasEnviadas < ondas.length ? max(0, ondas[ondasEnviadas].tempo - tempo) : null;

  // ---------- andar ----------

  /// Segue a rota; devolve true quando chegou.
  bool _andar(Unidade u, double dt) {
    if (u.caminho.isEmpty && u.barco) return true; // barco não sai da água
    if (u.caminho.isEmpty) {
      final d = _dist(u.x, u.y, u.destinoX, u.destinoY);
      if (d < 0.15) return true;
      // Sem caminho e a água no meio: para na margem (ninguém anda por cima do mar).
      if (!_passo(u, u.destinoX, u.destinoY, dt)) {
        u
          ..guardaX = u.x
          ..guardaY = u.y;
        return true;
      }
      return _dist(u.x, u.y, u.destinoX, u.destinoY) < 0.15;
    }
    _seguir(u, dt);
    return false;
  }

  /// Muro de outro lado na casa (x, y), se houver.
  Predio? _muroInimigo(int x, int y, Lado l) {
    if (!dentro(x, y)) return null;
    final p = predios[_muroEm[y * largura + x] ?? -1];
    return p != null && hostis(p.lado, l) ? p : null;
  }

  void _seguir(Unidade u, double dt) {
    if (u.caminho.isEmpty) return;
    final alvo = u.caminho.first;
    // Muro inimigo no caminho: derruba e depois segue para onde ia.
    final muro = livre(alvo.x, alvo.y) ? null : _muroInimigo(alvo.x, alvo.y, u.lado);
    if (muro != null && u.soldado) {
      final ia = u.tarefa, dx = u.destinoX, dy = u.destinoY, antes = u.alvo;
      _atacar(u, muro.id);
      if (ia == Tarefa.atacar && antes != null) u.retomar = antes;
      // Depois de derrubar, segue para onde ia (atacando pelo caminho).
      u
        ..voltando = ia == Tarefa.atacarMovendo || ia == Tarefa.mover
        ..destinoX = dx
        ..destinoY = dy;
      return;
    }
    var tx = alvo.x + 0.5, ty = alvo.y + 0.5;
    if (u.caminho.length == 1 && u.tarefa == Tarefa.mover ||
        u.tarefa == Tarefa.atacarMovendo && u.caminho.length == 1) {
      tx = u.destinoX;
      ty = u.destinoY;
    }
    _passo(u, tx, ty, dt);
    if (_dist(u.x, u.y, tx, ty) < 0.12) u.caminho.removeAt(0);
  }

  /// Anda em linha reta até (tx, ty). Quem é de terra não entra na água e barco não sai dela: desliza pela margem
  /// ou para. Devolve false se não conseguiu sair do lugar.
  bool _passo(Unidade u, double tx, double ty, double dt) {
    final dx = tx - u.x, dy = ty - u.y;
    final d = sqrt(dx * dx + dy * dy);
    if (d < 1e-6) return false;
    final emMarcha = u.ritmo > 0 && (u.tarefa == Tarefa.mover || u.tarefa == Tarefa.atacarMovendo);
    final s = min(
      d,
      (emMarcha ? min(u.dados.velocidade, u.ritmo) : u.dados.velocidade) *
          (u.soldado && tem(u.lado, Tecnologia.marcha) ? 1.15 : 1) *
          (_armadilhaEm.isNotEmpty && naAreia(u) ? lentidaoDaAreia : 1) *
          dt,
    );
    if (dx.abs() > 0.01) u.direcao = dx > 0 ? 1 : -1;
    final nx = u.x + dx / d * s, ny = u.y + dy / d * s;
    // Quem já está no lugar errado (salvo antigo) pode sair dele.
    bool pode(double x, double y) =>
        !dentro(x.floor(), y.floor()) ||
        ehAgua(x.floor(), y.floor()) == u.barco ||
        ehAgua(u.x.floor(), u.y.floor()) != u.barco;
    if (pode(nx, ny)) {
      u
        ..x = nx
        ..y = ny;
      return true;
    }
    // Desliza pela margem.
    if (dx.abs() > 1e-3 && pode(nx, u.y)) {
      u.x = nx;
      return true;
    }
    if (dy.abs() > 1e-3 && pode(u.x, ny)) {
      u.y = ny;
      return true;
    }
    return false;
  }

  /// Empurra um pouco as unidades que ficaram umas em cima das outras.
  void _afastar(double dt) {
    final lista = unidades.values.toList();
    for (var i = 0; i < lista.length; i++) {
      final a = lista[i];
      if (a.trabalhando && a.aldeao) continue;
      for (var j = i + 1; j < lista.length; j++) {
        final b = lista[j];
        if (a.barco != b.barco) continue;
        final dx = b.x - a.x, dy = b.y - a.y;
        final d2 = dx * dx + dy * dy;
        if (d2 > 0.25 || d2 < 1e-9) continue;
        final d = sqrt(d2);
        final f = (0.5 - d) * 0.5 * min(1, dt * 8);
        final nx = dx / d * f, ny = dy / d * f;
        if (!(a.trabalhando && a.aldeao)) _empurrar(a, -nx, -ny);
        if (!(b.trabalhando && b.aldeao)) _empurrar(b, nx, ny);
      }
    }
  }

  void _empurrar(Unidade u, double dx, double dy) {
    final nx = (u.x + dx).clamp(0.3, largura - 0.3), ny = (u.y + dy).clamp(0.3, altura - 0.3);
    if (u.barco ? ehAgua(nx.floor(), ny.floor()) : livre(nx.floor(), ny.floor())) {
      u
        ..x = nx
        ..y = ny;
    }
  }

  void _rota(Unidade u, double x, double y) {
    final gx = x.floor().clamp(0, largura - 1), gy = y.floor().clamp(0, altura - 1);
    u._alvoDoCaminho = null;
    if (u.barco) {
      // O navio para quando já alcança o alvo com os tiros.
      final perto = u.transporte ? 1.6 : max(1.6, u.dados.alcance - 0.4);
      u.caminho = _aEstrela(u, (cx, cy) => _dist(cx + 0.5, cy + 0.5, x, y) <= perto, x, y) ?? [];
      return;
    }
    if (u.tarefa != Tarefa.embarcar && separados(u.x, u.y, x, y)) {
      if (!_embarcar(u, x, y)) _semBarco(u);
      return;
    }
    // Caminho reto livre: anda direto (sem busca; é o caso comum de quem persegue alguém no campo).
    if (u.tarefa == Tarefa.atacar && _dist(u.x, u.y, x, y) < 12 && _retaLivre(u.x, u.y, x, y)) {
      u.caminho = [Point(gx, gy)];
      return;
    }
    if (livre(gx, gy)) {
      u.caminho = _aEstrela(u, (cx, cy) => cx == gx && cy == gy, gx + 0.5, gy + 0.5) ?? [];
    } else {
      u.caminho = _aEstrela(u, (cx, cy) => (cx - gx).abs() <= 1 && (cy - gy).abs() <= 1, gx + 0.5, gy + 0.5) ?? [];
    }
  }

  /// Rota até ficar encostado numa fonte, prédio ou unidade.
  void _rotaAte(Unidade u, int id) {
    final c = coisa(id);
    // Prédio do outro lado do mar: atravessa de barco antes.
    if (c is Predio && !u.barco && u.tarefa != Tarefa.embarcar && separados(u.x, u.y, c.cx, c.cy)) {
      if (!_embarcar(u, c.cx, c.cy)) _semBarco(u);
      return;
    }
    u._alvoDoCaminho = id;
    switch (c) {
      case Fonte f:
        u.caminho = _aEstrela(u, (x, y) => (x - f.x).abs() <= 1 && (y - f.y).abs() <= 1, f.cx, f.cy) ?? [];
      case Predio p:
        u.caminho =
            _aEstrela(
              u,
              (x, y) => x >= p.x - 1 && x <= p.x + p.tamanho && y >= p.y - 1 && y <= p.y + p.tamanho,
              p.cx,
              p.cy,
            ) ??
            [];
      case Unidade a:
        _rota(u, a.x, a.y);
      default:
        u.caminho = [];
    }
  }

  void _refazerTodosOsCaminhos() {
    for (final u in unidades.values) {
      if (u.caminho.isEmpty) continue;
      if (u._alvoDoCaminho != null) {
        // Só refaz quem teve o caminho cortado (refazer todos a cada obra fazia o jogo travar).
        if (u.caminho.any((p) => !livre(p.x, p.y))) _rotaAte(u, u._alvoDoCaminho!);
      } else {
        final fim = u.caminho.last;
        if (!livre(fim.x, fim.y) && u.tarefa != Tarefa.coletar) {
          _rota(u, fim.x + 0.5, fim.y + 0.5);
        } else if (u.caminho.any((p) => !livre(p.x, p.y))) {
          _rota(u, fim.x + 0.5, fim.y + 0.5);
        }
      }
    }
  }

  Float64List _custoA = Float64List(0);
  Int32List _veioA = Int32List(0), _marcaA = Int32List(0);
  int _geracaoA = 0;

  /// Linha reta de (x0, y0) até (x1, y1) sem obstáculo nem água (a última casa não conta: é onde está o alvo).
  bool _retaLivre(double x0, double y0, double x1, double y1) {
    final d = _dist(x0, y0, x1, y1);
    final passos = (d / 0.35).ceil();
    final fx = x1.floor(), fy = y1.floor();
    for (var i = 1; i < passos; i++) {
      final x = (x0 + (x1 - x0) * i / passos).floor(), y = (y0 + (y1 - y0) * i / passos).floor();
      if (x == fx && y == fy) continue;
      if (!livre(x, y)) return false;
    }
    return true;
  }

  /// A* na grade, 8 direções (sem cortar quina de obstáculo). Devolve as casas a visitar.
  List<Point<int>>? _aEstrela(Unidade u, bool Function(int x, int y) chegou, double hx, double hy) {
    final sx = u.x.floor().clamp(0, largura - 1), sy = u.y.floor().clamp(0, altura - 1);
    if (chegou(sx, sy)) return [];
    // Muro do próprio lado é como portão; muro inimigo só soldado atravessa (derrubando).
    bool passa(int x, int y) {
      if (u.barco) return ehAgua(x, y);
      if (livre(x, y)) return true;
      final muro = _muroEm[y * largura + x];
      if (muro == null || !dentro(x, y)) return false;
      return predios[muro]?.lado == u.lado || u.soldado;
    }

    final n = largura * altura;
    // Buffers reaproveitados entre buscas (marca de geração em vez de limpar tudo).
    if (_custoA.length != n) {
      _custoA = Float64List(n);
      _veioA = Int32List(n);
      _marcaA = Int32List(n);
    }
    final geracaoA = ++_geracaoA;
    final custo = _custoA, veio = _veioA, marca = _marcaA;
    double custoDe(int i) => marca[i] == geracaoA ? custo[i] : double.infinity;
    final fila = _Monte();
    final ini = sy * largura + sx;
    marca[ini] = geracaoA;
    custo[ini] = 0;
    fila.por(ini, 0);
    var visitados = 0;
    // Não varre o mapa todo atrás de quem não dá para alcançar: o limite cresce com a distância.
    final d0 = _dist(sx + 0.5, sy + 0.5, hx, hy);
    final limite = min(n, 800 + (30 * d0 * d0).round());
    while (fila.tamanho > 0) {
      final atual = fila.tirar();
      final ax = atual % largura, ay = atual ~/ largura;
      if (atual != ini && chegou(ax, ay)) {
        final rota = <Point<int>>[];
        var c = atual;
        while (c != ini) {
          rota.add(Point(c % largura, c ~/ largura));
          c = veio[c];
        }
        return rota.reversed.toList();
      }
      if (++visitados > limite) break;
      for (var dx = -1; dx <= 1; dx++) {
        for (var dy = -1; dy <= 1; dy++) {
          if (dx == 0 && dy == 0) continue;
          final nx = ax + dx, ny = ay + dy;
          if (!passa(nx, ny)) continue;
          if (dx != 0 && dy != 0 && (!passa(ax + dx, ay) || !passa(ax, ay + dy))) continue;
          final idx = ny * largura + nx;
          final c = custo[atual] + (dx != 0 && dy != 0 ? 1.414 : 1.0) + (_muroInimigo(nx, ny, u.lado) != null ? 8 : 0);
          if (c < custoDe(idx)) {
            marca[idx] = geracaoA;
            custo[idx] = c;
            veio[idx] = atual;
            fila.por(idx, c + _dist(nx + 0.5, ny + 0.5, hx, hy) * 0.9);
          }
        }
      }
    }
    return null;
  }

  /// Casa livre encostada no prédio, de preferência para o lado do meio do mapa.
  Point<int> _casaPerto(Predio p) {
    final paraCima = p.cy > altura / 2;
    Point<int>? melhor;
    var nota = double.infinity;
    for (var r = 1; r <= 4; r++) {
      for (var x = p.x - r; x < p.x + p.tamanho + r; x++) {
        for (var y = p.y - r; y < p.y + p.tamanho + r; y++) {
          if (!livre(x, y)) continue;
          final n =
              _dist(x + 0.5, y + 0.5, p.cx, paraCima ? p.y - 1.0 : p.y + p.tamanho + 1.0) + sorte.nextDouble() * 0.5;
          if (n < nota) {
            nota = n;
            melhor = Point(x, y);
          }
        }
      }
      if (melhor != null) return melhor;
    }
    return Point(p.x, p.y);
  }

  static double _dist(double ax, double ay, double bx, double by) {
    final dx = ax - bx, dy = ay - by;
    return sqrt(dx * dx + dy * dy);
  }

  static double _distCasa(double px, double py, int x, int y) {
    final dx = max(0.0, max(x - px, px - (x + 1)));
    final dy = max(0.0, max(y - py, py - (y + 1)));
    return sqrt(dx * dx + dy * dy);
  }

  static double distancia(double ax, double ay, double bx, double by) => _dist(ax, ay, bx, by);
}

/// Fila de prioridade mínima simples (monte binário).
class _Monte {
  final List<int> _itens = [];
  final List<double> _notas = [];
  int get tamanho => _itens.length;

  void por(int item, double nota) {
    _itens.add(item);
    _notas.add(nota);
    var i = _itens.length - 1;
    while (i > 0) {
      final pai = (i - 1) >> 1;
      if (_notas[pai] <= _notas[i]) break;
      _trocar(i, pai);
      i = pai;
    }
  }

  int tirar() {
    final topo = _itens.first;
    final ultimoItem = _itens.removeLast(), ultimaNota = _notas.removeLast();
    if (_itens.isNotEmpty) {
      _itens[0] = ultimoItem;
      _notas[0] = ultimaNota;
      var i = 0;
      while (true) {
        final e = 2 * i + 1, d = e + 1;
        var m = i;
        if (e < _itens.length && _notas[e] < _notas[m]) m = e;
        if (d < _itens.length && _notas[d] < _notas[m]) m = d;
        if (m == i) break;
        _trocar(i, m);
        i = m;
      }
    }
    return topo;
  }

  void _trocar(int a, int b) {
    final ti = _itens[a], tn = _notas[a];
    _itens[a] = _itens[b];
    _notas[a] = _notas[b];
    _itens[b] = ti;
    _notas[b] = tn;
  }
}
