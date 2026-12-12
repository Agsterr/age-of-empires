import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../jogo/comandante.dart';
import '../jogo/fases.dart';
import '../jogo/mundo.dart';
import '../l10n/l10n.dart';
import '../servicos/servicos.dart';
import '../servicos/som.dart';
import '../tema.dart';
import '../widgets/botoes.dart';
import '../widgets/campo.dart';
import '../widgets/dica.dart';
import '../widgets/mascote.dart';
import '../widgets/miniatura.dart';
import 'textos_do_jogo.dart';

enum _Menu { reino, construir, colocar, ataque }

/// Categorias do menu Construir (quando há prédios demais para uma fila só).
enum _Categoria { economia, exercito, defesa }

_Categoria _categoriaDe(TipoPredio p) => switch (p) {
  TipoPredio.quartel ||
  TipoPredio.quartelGeneral ||
  TipoPredio.ferraria ||
  TipoPredio.centroBatalha => _Categoria.exercito,
  TipoPredio.torre ||
  TipoPredio.balista ||
  TipoPredio.muro ||
  TipoPredio.armadilha ||
  TipoPredio.buraco ||
  TipoPredio.areia ||
  TipoPredio.fogo => _Categoria.defesa,
  _ => _Categoria.economia,
};

/// A partida em tempo real: recursos em cima, mapa no meio, comandos embaixo.
class PartidaTela extends StatefulWidget {
  const PartidaTela({super.key, required this.servicos, required this.fase, this.jogo, this.parado = false});

  final Servicos servicos;
  final Fase fase;

  /// Partida já andando (testes e capturas). Sem ela, começa do zero.
  final Jogo? jogo;

  /// Não avança o tempo sozinho (testes e capturas).
  final bool parado;

  @override
  State<PartidaTela> createState() => PartidaTelaState();
}

class PartidaTelaState extends State<PartidaTela> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  Servicos get s => widget.servicos;
  Fase get fase => widget.fase;

  late Jogo jogo = widget.jogo ?? _salvaOuNova();

  /// A partida veio do que estava salvo no aparelho (continua de onde parou).
  bool retomada = false;

  /// Depois de terminar ou recomeçar, não salva mais esta partida.
  bool _naoSalvar = false;
  double _ultimoSalvo = 0;

  Jogo _salvaOuNova() {
    if (fase.modoLivre) {
      final livre = s.progresso.partidaLivre;
      if (livre != null && livre.modo.semente == fase.livre!.semente) {
        final j = Jogo.continuar(fase, livre.jogo);
        if (j != null) {
          retomada = true;
          _segundaChance = livre.jogo['segundaChance'] == true;
          return j;
        }
      }
      return fase.nova();
    }
    final salva = fase.tutorial ? null : s.progresso.partidaSalva;
    if (salva != null && salva.fase == fase.numero) {
      final j = Jogo.continuar(fase, salva.jogo);
      if (j != null) {
        retomada = true;
        _segundaChance = salva.jogo['segundaChance'] == true;
        return j;
      }
    }
    return fase.nova();
  }

  /// Guarda a partida no aparelho (a cada poucos segundos, ao pausar, sair ou o app ir para o fundo).
  void salvarAgora() {
    if (_naoSalvar || fase.tutorial || m.fim != Fim.emAndamento || m.tempo < 1) return;
    _ultimoSalvo = relogio.value;
    final dados = {...jogo.salvar(), 'segundaChance': _segundaChance};
    if (fase.modoLivre) {
      s.progresso.salvarPartidaLivre(fase.livre!, m.tempo, dados);
    } else {
      s.progresso.salvarPartida(fase.numero, m.tempo, dados);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) salvarAgora();
    s.som.pausar(state != AppLifecycleState.resumed);
  }

  Mundo get m => jogo.mundo;

  late final Ticker _ticker;
  final relogio = ValueNotifier<double>(0);
  Duration _ultimo = Duration.zero;
  double _redesenhar = 0;
  double _pensarLeo = 0;
  int velocidade = 1;

  /// Diálogos abertos param o tempo.
  int _pausas = 0;

  final selecionadas = <int>{};
  int? predioSelecionado;
  _Menu _menu = _Menu.reino;
  _Categoria _categoria = _Categoria.economia;
  TipoPredio? colocando;
  (TipoPredio, int, int, bool)? _fantasma;
  final _marcas = <Marca>[];
  Offset? _arrasteInicio, _arrasteFim;

  /// Câmera: centro do pedaço visível (em casas) e zoom. No mapa grande se anda arrastando o dedo.
  Offset? camera;
  double zoom = 1;
  double _zoomInicio = 1;

  final conselheiro = Conselheiro();

  /// Modo automático (botão Auto). Fica desligado no tutorial.
  final auto = Automatico();
  Conselho conselho = Conselho.tudoCerto;

  bool _registrado = false;
  bool _segundaChance = false;
  double _saqueVisto = 0;
  double _semBarcoVisto = -1;
  double _reinoVisto = -1;
  double _vilaVista = -1;
  double _terraVista = -1;
  int _moedasGanhas = 0;
  int _estrelas = 0;
  bool _dobrou = false;

  /// Passo do tutorial da fase 1 (null = sem tutorial).
  int? passo;

  final _chaveMapa = GlobalKey();
  final _chavePilha = GlobalKey();
  final _chaveConstruir = GlobalKey();
  final _chaveAtacar = GlobalKey();
  final _chaveTreino = <TipoUnidade, GlobalKey>{for (final u in TipoUnidade.values) u: GlobalKey()};
  final _chaveCartao = <TipoPredio, GlobalKey>{for (final p in TipoPredio.values) p: GlobalKey()};
  double _fatoVisto = -1;
  int _baixasOuvidas = 0;
  double _disparoOuvido = -1;
  final _chaveRecursos = GlobalKey();
  final _chaveLeo = GlobalKey();
  final _chavePoderes = GlobalKey();

  @override
  void initState() {
    super.initState();
    jogo; // monta (ou continua) a partida antes de tudo
    WidgetsBinding.instance.addObserver(this);
    s.som.musica(true);
    _ticker = createTicker(_quadro);
    if (!widget.parado) _ticker.start();
    conselho = conselheiro.olhar(m);
    final casa = m.lugarDoCentro[Lado.jogador];
    // Começa olhando para a vila do jogador (um pouco à frente dela).
    if (casa != null) camera = Offset(casa.x + 1.5, casa.y - 4.0);
    if (!fase.tutorial) {
      auto
        ..aldeoes = s.progresso.autoLigado('aldeoes')
        ..construcoes = s.progresso.autoLigado('construcoes')
        ..soldados = s.progresso.autoLigado('soldados');
      final f = s.progresso.formacao;
      if (f != null) m.formacao ??= Formacao.values.asNameMap()[f];
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _abertura());
  }

  @override
  void dispose() {
    salvarAgora();
    s.som.musica(false);
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    relogio.dispose();
    super.dispose();
  }

  bool get _rodando => _pausas == 0 && m.fim == Fim.emAndamento;

  void _quadro(Duration agora) {
    final dtReal = min(0.1, (agora - _ultimo).inMicroseconds / 1e6);
    _ultimo = agora;
    relogio.value += dtReal;
    if (!_rodando) return;
    avancar(dtReal * velocidade);
    if (relogio.value - _ultimoSalvo > 5) salvarAgora();
  }

  /// Avança o jogo (o relógio da tela chama a cada quadro; os testes chamam direto).
  void avancar(double segundos) {
    var resta = segundos;
    while (resta > 0 && m.fim == Fim.emAndamento) {
      final dt = min(0.05, resta);
      auto.passo(m, dt);
      jogo.passo(dt);
      resta -= dt;
    }
    _redesenhar += segundos;
    _pensarLeo -= segundos;
    if (_pensarLeo <= 0) {
      _pensarLeo = 1.2;
      conselho = conselheiro.olhar(m);
    }
    // Some quem morreu da seleção.
    selecionadas.removeWhere((id) => !m.unidades.containsKey(id));
    if (predioSelecionado != null && !m.predios.containsKey(predioSelecionado)) predioSelecionado = null;
    _marcas.removeWhere((mk) => relogio.value - mk.nasceu > 1);
    final chegou = m.chegouReino;
    if (chegou != null && chegou > _reinoVisto) {
      _reinoVisto = chegou;
      if (mounted) {
        final t = context.t;
        _aviso(switch (m.jeitoQueChegou) {
          null => t.reinoNovo,
          Jeito.cavaleiros => t.reinoCavaleiros,
          Jeito.arqueiros => t.reinoArqueiros,
          Jeito.fortaleza => t.reinoFortaleza,
          Jeito.mercador => t.reinoMercador,
          Jeito.horda => t.reinoHorda,
        });
      }
    }
    for (final (quando, texto) in [
      (m.domouEm, context.t.loboDomesticado),
      (m.semComidaParaDomar, context.t.semComidaParaDomar(Mundo.comidaParaDomar.round())),
      (m.caesDemais, context.t.caesDemais(Mundo.maximoDeCaes)),
      (m.exercitoCheio, context.t.exercitoCheio(m.limiteDoExercito(Lado.jogador))),
      (m.ouroNovoEm, context.t.ouroNovo),
    ]) {
      if (quando != null && quando > _domarVisto) {
        _domarVisto = quando;
        if (mounted) _aviso(texto);
        if (quando == m.domouEm) _vibrar();
      }
    }
    final perdeu = m.perdeuVila;
    if (perdeu != null && perdeu > _vilaVista) {
      _vilaVista = perdeu;
      if (mounted) {
        _aviso(context.t.vilaTomada);
        _vibrar();
        s.som.tocar(Efeito.alerta);
      }
    }
    final terra = m.abriuTerraEm;
    if (terra != null && terra > _terraVista) {
      _terraVista = terra;
      if (mounted) {
        _aviso(context.t.terraNova);
        _vibrar();
        s.som.tocar(Efeito.terraNova);
      }
    }
    final fato = m.acontecimentoEm;
    if (fato != null && fato > _fatoVisto) {
      _fatoVisto = fato;
      if (mounted) {
        final t = context.t;
        _aviso(switch (Acontecimento.values[m.acontecimento]) {
          Acontecimento.colheita => t.fatoColheita,
          Acontecimento.lenhadores => t.fatoLenhadores,
          Acontecimento.mercador => t.fatoMercador,
          Acontecimento.refugiados => t.fatoRefugiados,
        });
        s.som.tocar(Efeito.moeda);
      }
    }
    final semBarco = m.faltouBarco;
    if (semBarco != null && semBarco > _semBarcoVisto) {
      _semBarcoVisto = semBarco;
      if (mounted) _aviso(context.t.precisaBarco);
    }
    for (final sq in m.saques) {
      if (sq.tempo <= _saqueVisto) continue;
      _saqueVisto = sq.tempo;
      if (sq.conquista != null && mounted) {
        _aviso(context.t.conquista);
        _vibrar();
        s.som.tocar(Efeito.conquista);
      } else if (sq.conquista == null) {
        s.som.tocar(Efeito.moeda);
      }
    }
    _sonsDoCombate();
    if (passo != null) _conferirTutorial();
    if (m.fim != Fim.emAndamento) {
      _verificarFim();
    } else if (_redesenhar >= 0.2) {
      _redesenhar = 0;
      if (mounted) setState(() {});
    }
  }

  /// Pancadas das baixas e estouro das armadilhas (sons curtos e espaçados, para não virar barulheira).
  void _sonsDoCombate() {
    final baixas = m.baixasJogador + m.baixasInimigo;
    if (baixas > _baixasOuvidas) s.som.tocar(Efeito.espada);
    _baixasOuvidas = baixas;
    for (final d in m.disparos) {
      if (d.tempo <= _disparoOuvido) continue;
      _disparoOuvido = d.tempo;
      s.som.tocar(d.tipo == TipoPredio.armadilha ? Efeito.canhao : Efeito.catapulta);
    }
  }

  // ------------------------------------------------------------------ abertura, tutorial e dicas

  Future<T> _pausado<T>(Future<T> Function() f) async {
    _pausas++;
    try {
      return await f();
    } finally {
      _pausas--;
    }
  }

  Future<void> _abertura() async {
    if (!mounted) return;
    final t = context.t;
    if (retomada) {
      _aviso(t.partidaRetomada);
      return;
    }
    if (!s.mostrarDicas) return;
    final p = s.progresso;
    if (fase.modoLivre) {
      await _pausado(
        () => mostrarDica(
          context,
          progresso: p,
          id: 'livre',
          titulo: t.livreDicaTitulo,
          texto: t.livreDicaTexto,
          humor: Humor.uau,
        ),
      );
      return;
    }
    if (fase.tutorial && !p.viuDica('tutorial_fim') && widget.jogo == null) {
      await _pausado(() => mostrarBalao(context, titulo: t.tutOlaTitulo, texto: t.tutOlaTexto, humor: Humor.piscando));
      if (!mounted) return;
      setState(() => passo = 1);
      return;
    }
    await _pausado(() async {
      if (fase.numeroNaEra == 1 && fase.numero > 1) {
        await mostrarDica(
          context,
          progresso: p,
          id: 'era_${fase.era.name}',
          titulo: nomeDaEra(context, fase.era),
          texto: textoDaEra(context, fase.era),
          humor: Humor.uau,
        );
      }
      for (final n in fase.novidades) {
        if (!mounted) return;
        final (titulo, texto) = switch (n) {
          Novidade.tutorial => (t.tutOlaTitulo, t.tutOlaTexto),
          Novidade.fazenda => (t.novFazendaTitulo, t.novFazendaTexto),
          Novidade.torre => (t.novTorreTitulo, t.novTorreTexto),
          Novidade.sobreviver => (t.novSobreviverTitulo, t.novSobreviverTexto),
          Novidade.juntar => (t.novJuntarTitulo, t.novJuntarTexto),
          Novidade.arqueiro => (t.novArqueiroTitulo, t.novArqueiroTexto),
          Novidade.cavaleiro => (t.novCavaleiroTitulo, t.novCavaleiroTexto),
          Novidade.catapulta => (t.novCatapultaTitulo, t.novCatapultaTexto),
          Novidade.doisInimigos => (t.novDoisInimigosTitulo, t.novDoisInimigosTexto),
          Novidade.imperador => (t.novImperadorTitulo, t.novImperadorTexto),
          Novidade.tresInimigos => (t.novTresInimigosTitulo, t.novTresInimigosTexto),
          Novidade.rio => (t.novRioTitulo, t.novRioTexto),
          Novidade.madeireira => (t.novMadeireiraTitulo, t.novMadeireiraTexto),
          Novidade.muroEVeteranos => (t.novMuroTitulo, t.novMuroTexto),
          Novidade.mercado => (t.novMercadoTitulo, t.novMercadoTexto),
          Novidade.ferraria => (t.novFerrariaTitulo, t.novFerrariaTexto),
          Novidade.mina => (t.novMinaTitulo, t.novMinaTexto),
          Novidade.viveiro => (t.novViveiroTitulo, t.novViveiroTexto),
          Novidade.centroPesquisa => (t.novCentroPesquisaTitulo, t.novCentroPesquisaTexto),
          Novidade.centroBatalha => (t.novCentroBatalhaTitulo, t.novCentroBatalhaTexto),
          Novidade.armadilhas => (t.novArmadilhasTitulo, t.novArmadilhasTexto),
          Novidade.areia => (t.novAreiaTitulo, t.novAreiaTexto),
          Novidade.quartelGeneral => (t.novQgTitulo, t.novQgTexto),
          Novidade.balista => (t.novBalistaTitulo, t.novBalistaTexto),
          Novidade.estrategias => (t.novEstrategiasTitulo, t.novEstrategiasTexto),
          Novidade.fogo => (t.novFogoTitulo, t.novFogoTexto),
          Novidade.energia => (t.novEnergiaTitulo, t.novEnergiaTexto),
          Novidade.agua => (t.novAguaTitulo, t.novAguaTexto),
          Novidade.tanque => (t.novTanqueTitulo, t.novTanqueTexto),
          Novidade.solar => (t.novSolarTitulo, t.novSolarTexto),
        };
        await mostrarDica(context, progresso: p, id: 'nov_${n.name}', titulo: titulo, texto: texto, humor: Humor.uau);
      }
      if (!mounted) return;
      if (fase.numero == 5) {
        await mostrarDica(
          context,
          progresso: p,
          id: 'poderes',
          titulo: t.novPoderesTitulo,
          texto: t.novPoderesTexto,
          alvo: _chavePoderes,
        );
      }
    });
  }

  /// Texto da instrução do tutorial em cada passo.
  String? _instrucao(Textos t) => switch (passo) {
    1 => t.tut1,
    2 => t.tut2,
    3 => t.tut3,
    4 => t.tut4,
    5 => t.tut5,
    6 => t.tut6,
    7 => t.tut7,
    8 => t.tut8,
    9 => t.tut9,
    10 => t.tut10,
    _ => null,
  };

  Fonte? _fontePerto(TipoFonte tipo) {
    final c = m.centroDe(Lado.jogador);
    if (c == null) return null;
    Fonte? melhor;
    var d = double.infinity;
    for (final f in m.fontes.values.where((f) => f.tipo == tipo)) {
      final dd = c.distancia(f.cx, f.cy);
      if (dd < d) {
        d = dd;
        melhor = f;
      }
    }
    return melhor;
  }

  Predio? _meu(TipoPredio tipo) => m.prediosDe(Lado.jogador).where((p) => p.tipo == tipo).firstOrNull;

  void _conferirTutorial() {
    final c = m.centroDe(Lado.jogador);
    final aldeoes = m.aldeoesDe(Lado.jogador);
    final novo = switch (passo) {
      1 when predioSelecionado == c?.id => 2,
      2 when (c?.fila.isNotEmpty ?? false) || aldeoes.length > 2 => 3,
      3 when aldeoes.any((u) => u.tarefa == Tarefa.coletar && u.oficio == Recurso.madeira) => 4,
      4 when aldeoes.any((u) => u.tarefa == Tarefa.coletar && u.oficio == Recurso.comida) => 5,
      5 when _meu(TipoPredio.casa) != null => 6,
      6 when _meu(TipoPredio.quartel) != null => 7,
      7 when predioSelecionado != null && predioSelecionado == _meu(TipoPredio.quartel)?.id => 8,
      8 when m.soldadosDe(Lado.jogador).length + (_meu(TipoPredio.quartel)?.fila.length ?? 0) >= 4 => 9,
      9 when m.soldadosDe(Lado.jogador).any((u) => u.tarefa == Tarefa.atacarMovendo || u.tarefa == Tarefa.atacar) => 10,
      _ => passo,
    };
    if (novo != passo) {
      passo = novo;
      if (novo == 3 || novo == 9) predioSelecionado = null;
      _vibrar();
    }
  }

  /// Onde a mãozinha aponta no mapa (em casas), ou null.
  Offset? get _dedoNoMapa {
    switch (passo) {
      case 1:
        final c = m.centroDe(Lado.jogador);
        return c == null ? null : Offset(c.cx, c.cy);
      case 3:
        if (predioSelecionado != null) return null;
        final f = _fontePerto(TipoFonte.arvore);
        return f == null ? null : Offset(f.cx, f.cy);
      case 4:
        final f = _fontePerto(TipoFonte.frutas);
        return f == null ? null : Offset(f.cx, f.cy);
      case 5 || 6:
        if (_menu != _Menu.colocar || _fantasma != null) return null;
        final sug = _sugestao;
        if (sug == null) return null;
        final t = dadosDoPredio[sug.$1]!.tamanho;
        return Offset(sug.$2 + t / 2, sug.$3 + t / 2);
      case 7:
        final q = _meu(TipoPredio.quartel);
        return q == null || !q.pronto || predioSelecionado == q.id ? null : Offset(q.cx, q.cy);
      default:
        return null;
    }
  }

  /// Botão do painel para onde a mãozinha aponta (fora do mapa).
  GlobalKey? get _dedoNoPainel => switch (passo) {
    2 => predioSelecionado == null ? null : _chaveTreino[TipoUnidade.aldeao],
    5 =>
      _menu == _Menu.reino && predioSelecionado == null
          ? _chaveConstruir
          : (_menu == _Menu.construir ? _chaveCartao[TipoPredio.casa] : null),
    6 =>
      _menu == _Menu.reino && predioSelecionado == null
          ? _chaveConstruir
          : (_menu == _Menu.construir ? _chaveCartao[TipoPredio.quartel] : null),
    8 => predioSelecionado == null ? null : _chaveTreino[TipoUnidade.guerreiro],
    9 => predioSelecionado == null && selecionadas.isEmpty ? _chaveAtacar : null,
    _ => null,
  };

  // ------------------------------------------------------------------ toques no mapa

  void _vibrar() {
    if (s.progresso.vibrar) HapticFeedback.selectionClick();
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(texto), duration: const Duration(milliseconds: 1600)));
  }

  void _marca(double x, double y, Color cor) => _marcas.add(Marca(x, y, cor, relogio.value));

  Disposicao? get _disposicao {
    final caixa = _chaveMapa.currentContext?.findRenderObject() as RenderBox?;
    if (caixa == null || !caixa.hasSize) return null;
    return Disposicao(caixa.size, m.largura, m.altura, centro: camera, zoom: zoom, folga: _folga(caixa.size));
  }

  /// Leva a câmera até a casa (x, y) se ela estiver fora da tela (ou perto da borda).
  void olharPara(double x, double y) {
    final d = _disposicao;
    if (d == null || d.cabeInteiro) return;
    if (d.vista.deflate(1.5).contains(Offset(x, y))) return;
    setState(() => camera = Offset(x, y));
  }

  /// Mapinha do canto aberto (o jogador pode fechar para ver o canto do mapa).
  bool mapinhaAberto = true;

  double _domarVisto = -1;

  /// Com o mapinha aberto, o mapa pode passar um pouco da borda para o canto sair de baixo dele.
  Size _folga(Size tela) => mapinhaAberto ? Disposicao.folgaDoMapinha(tela, m.largura, m.altura) : Size.zero;

  void _moverCamera(Offset centro, {double? novoZoom}) {
    final d = _disposicao;
    if (d == null) return;
    final z = (novoZoom ?? zoom).clamp(d.zoomMinimo, Disposicao.zoomMaximo);
    // Prende a câmera dentro do mapa (a Disposição já não deixa ver fora).
    final nova = Disposicao(d.tamanho, m.largura, m.altura, centro: centro, zoom: z, folga: _folga(d.tamanho));
    setState(() {
      zoom = z;
      camera = nova.vista.center;
    });
  }

  void _escalaComeca(ScaleStartDetails d) => _zoomInicio = zoom;

  void _escalaMuda(ScaleUpdateDetails e) {
    final d = _disposicao;
    if (d == null) return;
    _moverCamera(
      d.vista.center - e.focalPointDelta / d.escala,
      novoZoom: e.pointerCount >= 2 ? _zoomInicio * e.scale : null,
    );
  }

  /// Toque no mapa, em pixels do widget do mapa.
  void tocarNoMapa(Offset local) {
    final d = _disposicao;
    if (d == null || m.fim != Fim.emAndamento) return;
    final p = d.casa(local);
    tocarEm(p.dx, p.dy);
  }

  /// Toque no mapa, em casas (testes chamam direto).
  void tocarEm(double x, double y) {
    final t = context.t;
    if (_menu == _Menu.colocar && colocando != null) {
      final tipo = colocando!;
      final lado = dadosDoPredio[tipo]!.tamanho;
      final cx = (x - lado / 2).round(), cy = (y - lado / 2).round();
      _colocar(tipo, cx, cy);
      return;
    }
    final unidade = _unidadeEm(x, y, Lado.jogador);
    final predio = m.predios.values.where((p) => p.ocupa(x.floor(), y.floor())).firstOrNull;
    final fonte =
        m.fontes.values.where((f) => f.x == x.floor() && f.y == y.floor()).firstOrNull ??
        m.fontes.values.where((f) => Mundo.distancia(f.cx, f.cy, x, y) < 0.75).firstOrNull;
    final inimigo = _unidadeEm(x, y, null);
    final aldeoesSel = selecionadas.where((id) => m.unidades[id]?.aldeao ?? false).toList();

    setState(() {
      if (unidade != null) {
        if (selecionadas.length == 1 && selecionadas.contains(unidade.id)) {
          // Segundo toque: todos do mesmo tipo.
          selecionadas.addAll(m.unidadesDe(Lado.jogador).where((u) => u.tipo == unidade.tipo).map((u) => u.id));
        } else {
          selecionadas
            ..clear()
            ..add(unidade.id);
        }
        predioSelecionado = null;
        _menu = _Menu.reino;
        _vibrar();
        return;
      }
      // Aldeão escolhido e toque num lobo selvagem: o aldeão mais perto vai domesticar.
      if (inimigo != null && inimigo.bicho && inimigo.tipo == TipoUnidade.lobo && aldeoesSel.isNotEmpty) {
        aldeoesSel.sort(
          (a, b) => Mundo.distancia(
            m.unidades[a]!.x,
            m.unidades[a]!.y,
            inimigo.x,
            inimigo.y,
          ).compareTo(Mundo.distancia(m.unidades[b]!.x, m.unidades[b]!.y, inimigo.x, inimigo.y)),
        );
        m.mandar([aldeoesSel.first], inimigo.id);
        _marca(x, y, Cores.menta);
        _vibrar();
        return;
      }
      if (inimigo != null || (predio != null && predio.lado != Lado.jogador)) {
        final alvo = inimigo?.id ?? predio!.id;
        var quem = selecionadas.toList();
        if (quem.isEmpty) {
          m.soltarTodos(Lado.jogador);
          quem = m.soldadosDe(Lado.jogador).map((u) => u.id).toList();
        }
        if (quem.isEmpty) {
          _aviso(t.semSoldados);
          return;
        }
        m.mandar(quem, alvo);
        _marca(x, y, Cores.rosa);
        _vibrar();
        return;
      }
      if (predio != null) {
        if (aldeoesSel.isNotEmpty &&
            (!predio.pronto || predio.tipo == TipoPredio.fazenda || depositoDe.containsKey(predio.tipo))) {
          m.mandar(aldeoesSel, predio.id);
          _marca(predio.cx, predio.cy, Cores.menta);
        } else {
          predioSelecionado = predio.id;
          selecionadas.clear();
          _menu = _Menu.reino;
        }
        _vibrar();
        return;
      }
      if (fonte != null) {
        if (aldeoesSel.isNotEmpty) {
          m.mandar(aldeoesSel, fonte.id);
        } else {
          final u = m.aldeaoMaisPerto(Lado.jogador, fonte.cx, fonte.cy, menos: fonte.recurso);
          if (u == null) {
            _aviso(t.semAldeao);
            return;
          }
          m.mandar([u.id], fonte.id);
        }
        _marca(fonte.cx, fonte.cy, fonte.recurso.cor);
        _vibrar();
        return;
      }
      if (selecionadas.isNotEmpty) {
        final soldados = selecionadas.any((id) => m.unidades[id]?.soldado ?? false);
        m.moverPara(selecionadas, x, y, atacando: soldados);
        _marca(x, y, Colors.white);
        return;
      }
      predioSelecionado = null;
      if (_menu == _Menu.construir) _menu = _Menu.reino;
    });
  }

  Unidade? _unidadeEm(double x, double y, Lado? lado) {
    Unidade? melhor;
    var d = 0.7;
    for (final u in m.unidades.values) {
      if (lado == null ? u.lado == Lado.jogador : u.lado != lado) continue;
      if (m.escondido(u)) continue;
      final dd = Mundo.distancia(u.x, u.y - 0.3, x, y);
      if (dd < d) {
        d = dd;
        melhor = u;
      }
    }
    return melhor;
  }

  void _arrastar(Offset inicio, Offset fim) {
    final d = _disposicao;
    if (d == null) return;
    final a = d.casa(inicio), b = d.casa(fim);
    final r = Rect.fromPoints(a, b).inflate(0.3);
    final dentro = m.unidadesDe(Lado.jogador).where((u) => r.contains(Offset(u.x, u.y))).toList();
    final soldados = dentro.where((u) => u.soldado).toList();
    setState(() {
      selecionadas
        ..clear()
        ..addAll((soldados.isNotEmpty ? soldados : dentro).map((u) => u.id));
      predioSelecionado = null;
      _menu = _Menu.reino;
    });
  }

  // ------------------------------------------------------------------ comandos do painel

  void treinar(int predio, TipoUnidade tipo) {
    final t = context.t;
    final p = m.predios[predio];
    if (p == null) return;
    if (!m.unidadesLiberadas.contains(tipo)) return _aviso(t.liberaNaFase(faseQueLibera(tipo)));
    if (m.populacao(Lado.jogador) >= m.limitePopulacao(Lado.jogador)) return _aviso(t.populacaoCheia);
    if (m.mundoCheio) return _aviso(t.mundoCheio);
    if (!m.podePagar(Lado.jogador, dadosDaUnidade[tipo]!.custo)) return _aviso(t.faltaRecurso);
    if (m.treinar(predio, tipo)) {
      _vibrar();
      s.som.tocar(Efeito.treinar);
    }
    setState(() {});
  }

  /// Abre o painel de um prédio (os testes usam; o toque no mapa faz o mesmo).
  void abrirPredio(int id) => setState(() {
    selecionadas.clear();
    predioSelecionado = id;
    _menu = _Menu.reino;
  });

  void escolherPredio(TipoPredio tipo) {
    final t = context.t;
    if (!m.prediosLiberados.contains(tipo)) return _aviso(t.liberaNaFase(faseQueLiberaPredio(tipo)));
    if (!m.podePagar(Lado.jogador, dadosDoPredio[tipo]!.custo)) return _aviso(t.faltaRecurso);
    if (m.obrasNoLimite(Lado.jogador)) return _aviso(t.limiteDeObras(maximoDePrediosDoLivre));
    setState(() {
      _menu = _Menu.colocar;
      colocando = tipo;
      _fantasma = null;
    });
    final sug = _sugestao;
    if (sug != null) olharPara(sug.$2 + 1.0, sug.$3 + 1.0);
  }

  (TipoPredio, int, int)? get _sugestao {
    final tipo = colocando;
    if (_menu != _Menu.colocar || tipo == null) return null;
    final p = m.lugarPara(Lado.jogador, tipo);
    return p == null ? null : (tipo, p.x, p.y);
  }

  void _colocar(TipoPredio tipo, int x, int y) {
    final t = context.t;
    if (!m.podeConstruirEm(Lado.jogador, tipo, x, y)) {
      setState(() => _fantasma = (tipo, x, y, false));
      _aviso(t.aquiNao);
      return;
    }
    final aldeoes = selecionadas.where((id) => m.unidades[id]?.aldeao ?? false).toList();
    final feito = m.construir(Lado.jogador, tipo, x, y, construtores: aldeoes.isEmpty ? null : aldeoes);
    if (feito == null) {
      _aviso(m.aldeoesDe(Lado.jogador).isEmpty ? t.semAldeao : t.faltaRecurso);
      return;
    }
    _vibrar();
    s.som.tocar(Efeito.construir);
    // Muro: continua colocando, um pedaço depois do outro, enquanto houver madeira.
    if ((tipo == TipoPredio.muro || armadilhas.contains(tipo)) &&
        m.podePagar(Lado.jogador, dadosDoPredio[tipo]!.custo)) {
      setState(() => _fantasma = null);
      return;
    }
    setState(() {
      _menu = _Menu.reino;
      colocando = null;
      _fantasma = null;
      selecionadas.clear();
    });
  }

  void colocarNoSugerido() {
    final sug = _sugestao;
    if (sug == null) return _aviso(context.t.aquiNao);
    _colocar(sug.$1, sug.$2, sug.$3);
  }

  /// Atacar!: abre a escolha da estratégia (no tutorial, ataca direto).
  void atacar() {
    if (m.exercitoDe(Lado.jogador).isEmpty) return _aviso(context.t.semSoldados);
    if (fase.numero != 1) {
      setState(() {
        predioSelecionado = null;
        _menu = _Menu.ataque;
      });
      return;
    }
    final ids = selecionadas.where((id) => m.unidades[id]?.soldado ?? false).toList();
    setState(() {
      if (ids.isEmpty) {
        m.atacarBase(Lado.jogador);
      } else {
        final alvo = m.predios.values.where((p) => p.lado != Lado.jogador && p.tipo == TipoPredio.centro).firstOrNull;
        if (alvo != null) {
          m.moverPara(ids, alvo.cx, alvo.cy, atacando: true);
        } else {
          m.atacarBase(Lado.jogador);
        }
      }
      selecionadas.clear();
    });
    _vibrar();
  }

  /// Ordem do painel de ataque: a estratégia (ou recuar) vale para os escolhidos ou para o exército todo.
  void ordem(Estrategia? e) {
    final ids = selecionadas.where((id) => m.unidades[id]?.soldado ?? false).toList();
    setState(() {
      if (e == null) {
        m.recuar(Lado.jogador, ids: ids.isEmpty ? null : ids);
      } else {
        m.atacarCom(Lado.jogador, e, ids: ids.isEmpty ? null : ids);
      }
      selecionadas.clear();
      _menu = _Menu.reino;
    });
    _vibrar();
  }

  void defender() {
    setState(() {
      final ids = selecionadas.where((id) => m.unidades[id]?.soldado ?? false).toList();
      if (ids.isEmpty) {
        m.defender(Lado.jogador);
      } else {
        final c = m.centroDe(Lado.jogador);
        if (c != null) m.moverPara(ids, c.cx, c.y - 1.5, atacando: true);
      }
      selecionadas.clear();
    });
  }

  void maisAldeoes(Recurso r) {
    final ids = selecionadas.where((id) => m.unidades[id]?.aldeao ?? false).toList();
    setState(() {
      if (ids.isNotEmpty) {
        final f = m.fonteMaisPerto(Lado.jogador, r);
        if (f == null) {
          _aviso(context.t.semFonte(nomeDoRecurso(context.t, r)));
        } else {
          m.mandar(ids, f);
        }
        selecionadas.clear();
      } else if (!m.aldeaoPara(Lado.jogador, r)) {
        _aviso(
          m.fonteMaisPerto(Lado.jogador, r) == null
              ? context.t.semFonte(nomeDoRecurso(context.t, r))
              : context.t.semAldeao,
        );
      }
    });
    _vibrar();
  }

  /// Faz o que o Leo aconselhou.
  void seguirConselho() {
    final c = conselheiro.olhar(m);
    final onde = conselheiro.fazer(m, c);
    if (onde != null) {
      _marca(onde.x, onde.y, Cores.ouro);
      olharPara(onde.x, onde.y);
    }
    setState(() {
      conselho = conselheiro.olhar(m);
      _pensarLeo = 1.2;
    });
    _vibrar();
  }

  Future<void> _poder(bool reforco) async {
    final t = context.t;
    final p = s.progresso;
    final tem = reforco ? p.reforcos : p.carrocas;
    if (tem <= 0) {
      final ganhou = await _pausado(() => s.anuncios.mostrarPremiado());
      if (!mounted) return;
      if (!ganhou) return _aviso(t.anuncioFalhou);
      if (reforco) {
        await p.somarReforco(1);
      } else {
        await p.somarCarroca(1);
      }
    }
    if (reforco) {
      if (!m.reforco(Lado.jogador)) return;
      await p.somarReforco(-1);
    } else {
      m.carroca(Lado.jogador);
      await p.somarCarroca(-1);
    }
    _vibrar();
    if (mounted) setState(() {});
  }

  // ------------------------------------------------------------------ fim da fase

  void _verificarFim() {
    if (m.fim == Fim.emAndamento || _registrado) return;
    _registrado = true;
    s.som.musica(false);
    s.som.tocar(m.fim == Fim.vitoria ? Efeito.vitoria : Efeito.derrota);
    if (fase.modoLivre) {
      s.progresso.apagarPartidaLivre();
      if (s.progresso.vibrar) HapticFeedback.heavyImpact();
      if (mounted) {
        setState(() {
          selecionadas.clear();
          predioSelecionado = null;
          _menu = _Menu.reino;
        });
      }
      return;
    }
    s.progresso.apagarPartida();
    final venceu = m.fim == Fim.vitoria;
    _estrelas = venceu ? fase.estrelas(m.tempo) : 0;
    _moedasGanhas = venceu ? fase.premio + _estrelas * 5 : 0;
    s.progresso.terminarFase(fase.numero, estrelas: _estrelas, moedas: _moedasGanhas);
    if (fase.tutorial && venceu) s.progresso.marcarDica('tutorial_fim');
    if (s.progresso.vibrar) HapticFeedback.heavyImpact();
    if (mounted) {
      setState(() {
        passo = null;
        selecionadas.clear();
        predioSelecionado = null;
        _menu = _Menu.reino;
      });
    }
  }

  Future<void> _dobrarMoedas() async {
    final ganhou = await s.anuncios.mostrarPremiado();
    if (!mounted) return;
    if (!ganhou) return _aviso(context.t.anuncioFalhou);
    await s.progresso.somarMoedas(_moedasGanhas);
    setState(() => _dobrou = true);
  }

  Future<void> segundaChanceAnuncio() async {
    final ganhou = await s.anuncios.mostrarPremiado();
    if (!mounted) return;
    if (!ganhou) return _aviso(context.t.anuncioFalhou);
    m.segundaChance(Lado.jogador);
    setState(() {
      _segundaChance = true;
      _registrado = false;
    });
  }

  Future<void> _sair(Widget? proxima) async {
    await s.anuncios.talvezIntersticial(rodadas: s.progresso.rodadas);
    if (!mounted) return;
    if (proxima == null) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(rota<void>(proxima));
    }
  }

  Future<void> _pausa() async {
    final t = context.t;
    salvarAgora();
    final escolha = await _pausado(
      () => showDialog<int>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.pausa, style: estilo(26, cor: Cores.ouro)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BotaoGrande(
                texto: t.continuar,
                icone: Icons.play_arrow_rounded,
                altura: 52,
                tamanhoTexto: 20,
                cores: BotaoGrande.verde,
                corTexto: const Color(0xFF053B22),
                onTap: () => Navigator.pop(context, 0),
              ),
              const SizedBox(height: 10),
              BotaoGrande(
                texto: fase.modoLivre ? t.livreNovo : t.recomecar,
                icone: Icons.refresh_rounded,
                altura: 48,
                tamanhoTexto: 18,
                cores: BotaoGrande.azul,
                corTexto: Colors.white,
                onTap: () => Navigator.pop(context, 1),
              ),
              const SizedBox(height: 10),
              BotaoGrande(
                texto: fase.modoLivre ? t.sair : t.sairDaFase,
                icone: Icons.map_rounded,
                altura: 48,
                tamanhoTexto: 18,
                cores: BotaoGrande.rosa,
                corTexto: Colors.white,
                onTap: () => Navigator.pop(context, 2),
              ),
              if (!fase.tutorial) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.save_rounded, color: Colors.white70, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        t.salvaSozinha,
                        style: estilo(14, cor: Colors.white70, peso: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (escolha == 1 && fase.modoLivre) {
      _naoSalvar = true;
      await s.progresso.apagarPartidaLivre();
      if (mounted) Navigator.of(context).pushReplacement(rota<void>(PartidaTela(servicos: s, fase: _outroReino())));
    } else if (escolha == 1) {
      _naoSalvar = true;
      await s.progresso.apagarPartida();
      await s.progresso.terminarFase(fase.numero, estrelas: 0, moedas: 0);
      if (mounted) Navigator.of(context).pushReplacement(rota<void>(PartidaTela(servicos: s, fase: fase)));
    } else if (escolha == 2) {
      Navigator.of(context).pop();
    }
  }

  /// Modo livre: o mesmo jeito de reino num mapa novo.
  Fase _outroReino() => fase.livre!.outroMapa(DateTime.now().millisecondsSinceEpoch % 1000000).fase;

  // ------------------------------------------------------------------ tela

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final terminou = m.fim != Fim.emAndamento && _registrado;
    final instrucao = _instrucao(t);
    return PopScope(
      canPop: terminou,
      onPopInvokedWithResult: (podeSair, _) {
        if (!podeSair) _pausa();
      },
      child: Scaffold(
        backgroundColor: Cores.fundoEscuro,
        body: SafeArea(
          child: Stack(
            key: _chavePilha,
            children: [
              Column(
                children: [
                  _topo(t),
                  if (!terminou)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
                      child: _Leo(
                        key: _chaveLeo,
                        texto: instrucao ?? textoDoConselho(t, conselho),
                        tutorial: instrucao != null,
                        acao: instrucao == null && conselho != Conselho.tudoCerto ? t.fazer : null,
                        onTap: instrucao == null && conselho != Conselho.tudoCerto ? seguirConselho : null,
                      ),
                    ),
                  if (!terminou) _ferramentas(t),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 2, 4, 2),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapUp: (d) => tocarNoMapa(d.localPosition),
                              // Arrastar anda pelo mapa; dois dedos dão zoom.
                              onScaleStart: _escalaComeca,
                              onScaleUpdate: _escalaMuda,
                              // Segurar e arrastar faz um quadro que escolhe vários de uma vez.
                              onLongPressStart: (d) => setState(() {
                                _arrasteInicio = d.localPosition;
                                _arrasteFim = d.localPosition;
                              }),
                              onLongPressMoveUpdate: (d) => setState(() => _arrasteFim = d.localPosition),
                              onLongPressEnd: (_) {
                                if (_arrasteInicio != null && _arrasteFim != null) {
                                  _arrastar(_arrasteInicio!, _arrasteFim!);
                                }
                                setState(() => _arrasteInicio = _arrasteFim = null);
                              },
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: Campo(
                                      key: _chaveMapa,
                                      mundo: m,
                                      era: fase.era,
                                      relogio: relogio,
                                      selecionadas: selecionadas,
                                      predioSelecionado: predioSelecionado,
                                      fantasma: _fantasma,
                                      sugestao: _sugestao,
                                      dedo: _dedoNoMapa,
                                      marcas: _marcas,
                                      camera: camera,
                                      zoom: zoom,
                                      mapinha: mapinhaAberto,
                                    ),
                                  ),
                                  if (_arrasteInicio != null && _arrasteFim != null)
                                    Positioned.fromRect(
                                      rect: Rect.fromPoints(_arrasteInicio!, _arrasteFim!),
                                      child: IgnorePointer(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.15),
                                            border: Border.all(color: Colors.white, width: 2),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (!terminou) _mapinha(),
                      ],
                    ),
                  ),
                  if (!terminou) _painel(t),
                ],
              ),
              if (!terminou && _dedoNoPainel != null)
                _DedoSobre(alvo: _dedoNoPainel!, pilha: _chavePilha, relogio: relogio),
              if (terminou) Positioned.fill(child: _resultado(t)),
            ],
          ),
        ),
      ),
    );
  }

  /// Mapinha, botão de fechar/abrir o mapinha e botão "minha vila" no canto, quando o mapa não cabe inteiro na tela.
  Widget _mapinha() => Positioned.fill(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 2),
      child: LayoutBuilder(
        builder: (context, caixa) {
          // O mesmo tamanho do Campo (o Padding acima é só deste canto).
          final tela = Size(caixa.maxWidth + 8, caixa.maxHeight + 4);
          final d = Disposicao(tela, m.largura, m.altura, centro: camera, zoom: zoom, folga: _folga(tela));
          if (d.cabeInteiro) return const SizedBox.shrink();
          final casa = m.lugarDoCentro[Lado.jogador];
          return Stack(
            children: [
              Positioned(
                top: 6,
                right: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (mapinhaAberto) ...[
                      MapaPequeno(
                        key: const ValueKey('mapinha'),
                        mundo: m,
                        era: fase.era,
                        relogio: relogio,
                        vista: d.vista,
                        largura: Disposicao.larguraDoMapinha(tela),
                        irPara: (c) => _moverCamera(c),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _BotaoRedondo(
                          key: const ValueKey('abrirMapinha'),
                          cor: Cores.fundoMeio,
                          icone: mapinhaAberto ? Icons.close_rounded : Icons.map_rounded,
                          aoTocar: () {
                            mapinhaAberto = !mapinhaAberto;
                            // Refaz a câmera com a folga nova (sem o mapinha, nada passa da borda).
                            _moverCamera(d.vista.center);
                          },
                        ),
                        if (casa != null) ...[
                          const SizedBox(width: 6),
                          _BotaoRedondo(
                            key: const ValueKey('minhaVila'),
                            cor: Lado.jogador.cor,
                            icone: Icons.home_rounded,
                            aoTocar: () => _moverCamera(Offset(casa.x + 1.5, casa.y - 4.0)),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  /// Barra entre o Leo e o mapa: velocidade, modo automático e poderes (fora do mapa para não tapar nada).
  Widget _ferramentas(Textos t) => Padding(
    key: _chavePoderes,
    padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
    child: Row(
      children: [
        _Ferramenta(
          icone: Icons.fast_forward_rounded,
          texto: '${velocidade}x',
          cor: velocidade > 1 ? Cores.ouro : Colors.white,
          dica: t.velocidade,
          ativo: velocidade > 1,
          onTap: () => setState(() => velocidade = velocidade == 1 ? 2 : 1),
        ),
        if (!fase.tutorial) ...[
          const SizedBox(width: 6),
          _Ferramenta(
            icone: Icons.smart_toy_rounded,
            texto: auto.ligado ? t.autoLigado : t.auto,
            cor: Cores.menta,
            dica: t.autoTitulo,
            ativo: auto.ligado,
            onTap: abrirAuto,
          ),
        ],
        const Spacer(),
        if (fase.numero >= 5 || fase.modoLivre) ...[
          _Ferramenta(
            icone: Icons.add_moderator_rounded,
            texto: '${s.progresso.reforcos}',
            cor: Cores.turquesa,
            dica: t.reforco,
            anuncio: s.progresso.reforcos == 0,
            onTap: () => _poder(true),
          ),
          const SizedBox(width: 6),
          _Ferramenta(
            icone: Icons.local_shipping_rounded,
            texto: '${s.progresso.carrocas}',
            cor: Cores.ouro,
            dica: t.carroca,
            anuncio: s.progresso.carrocas == 0,
            onTap: () => _poder(false),
          ),
        ],
      ],
    ),
  );

  /// Painel do modo automático: o jogador liga o que a vila faz sozinha.
  Future<void> abrirAuto() async {
    final t = context.t;
    final p = s.progresso;
    await _pausado(
      () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: Cores.painel,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (context) => StatefulBuilder(
          builder: (context, refazer) {
            Widget chave(
              String parte,
              IconData icone,
              String titulo,
              String texto,
              bool valor,
              void Function(bool) mudar,
            ) => SwitchListTile(
              key: ValueKey('auto_$parte'),
              value: valor,
              activeThumbColor: Cores.menta,
              secondary: Icon(icone, color: Cores.ouro, size: 30),
              title: Text(titulo, style: estilo(18)),
              subtitle: Text(
                texto,
                style: estilo(13.5, cor: Cores.textoSuave, peso: FontWeight.w500),
              ),
              onChanged: (v) {
                mudar(v);
                p.setAuto(parte, v);
                refazer(() {});
                setState(() {});
              },
            );
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(t.autoTitulo, style: estilo(22, cor: Cores.ouro)),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        t.autoTexto,
                        textAlign: TextAlign.center,
                        style: estilo(14, cor: Cores.textoSuave, peso: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(height: 8),
                    chave(
                      'aldeoes',
                      Icons.agriculture_rounded,
                      t.autoAldeoes,
                      t.autoAldeoesTexto,
                      auto.aldeoes,
                      (v) => auto.aldeoes = v,
                    ),
                    chave(
                      'construcoes',
                      Icons.home_work_rounded,
                      t.autoConstrucoes,
                      t.autoConstrucoesTexto,
                      auto.construcoes,
                      (v) => auto.construcoes = v,
                    ),
                    chave(
                      'soldados',
                      Icons.shield_rounded,
                      t.autoSoldados,
                      t.autoSoldadosTexto,
                      auto.soldados,
                      (v) => auto.soldados = v,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _topo(Textos t) {
    final est = m.estoque[Lado.jogador]!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
      child: Column(
        children: [
          Row(
            children: [
              BotaoRedondo(icone: Icons.pause_rounded, dica: t.pausa, onTap: _pausa),
              const SizedBox(width: 6),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    key: _chaveRecursos,
                    spacing: 6,
                    children: [
                      for (final r in Recurso.values)
                        _Numero(icone: r.icone, cor: r.cor, valor: '${est[r]!.floor()}', legenda: nomeDoRecurso(t, r)),
                      _Numero(
                        icone: Icons.groups_rounded,
                        cor: Colors.white,
                        valor: '${m.populacao(Lado.jogador)}/${m.limitePopulacao(Lado.jogador)}',
                        legenda: t.populacao,
                        alerta: m.populacao(Lado.jogador) >= m.limitePopulacao(Lado.jogador),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _Objetivo(fase: fase, mundo: m),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ painel de baixo

  Widget _painel(Textos t) {
    final Widget conteudo;
    final p = m.predios[predioSelecionado ?? -1];
    if (p != null) {
      conteudo = _painelPredio(t, p);
    } else if (_menu == _Menu.colocar && colocando != null) {
      conteudo = _painelColocar(t, colocando!);
    } else if (_menu == _Menu.construir) {
      conteudo = _painelConstruir(t);
    } else if (_menu == _Menu.ataque) {
      conteudo = _painelAtaque(t);
    } else if (selecionadas.isNotEmpty) {
      conteudo = _painelSelecao(t);
    } else {
      conteudo = _painelReino(t);
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Cores.painelClaro, Cores.painel],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, -3))],
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 150),
            alignment: Alignment.topCenter,
            child: conteudo,
          ),
        ),
      ),
    );
  }

  Widget _painelReino(Textos t) {
    final ofi = m.oficios(Lado.jogador);
    final c = m.centroDe(Lado.jogador);
    final soldados = m.exercitoDe(Lado.jogador).length;
    final parados = ofi[null]!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                t.aldeoes,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: estilo(13, cor: Cores.textoSuave),
              ),
            ),
            if (parados > 0)
              GestureDetector(
                onTap: seguirConselho,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Cores.rosa, borderRadius: BorderRadius.circular(10)),
                  child: Text(t.parados(parados), style: estilo(12)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final r in Recurso.values) ...[
              Expanded(
                child: _Oficio(
                  recurso: r,
                  quantos: ofi[r]!,
                  legenda: nomeDoRecurso(t, r),
                  onMais: () => maisAldeoes(r),
                ),
              ),
              if (r != Recurso.ouro) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _BotaoPainel(
                chave: _chaveTreino[TipoUnidade.aldeao],
                figura: const Miniatura.unidade(TipoUnidade.aldeao, tamanho: 34),
                texto: t.aldeao,
                custo: dadosDaUnidade[TipoUnidade.aldeao]!.custo,
                fila: c?.fila.length ?? 0,
                progresso: c?.progressoFila,
                onTap: c == null ? null : () => treinar(c.id, TipoUnidade.aldeao),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _BotaoPainel(
                chave: _chaveConstruir,
                figura: Miniatura.predio(TipoPredio.casa, tamanho: 34, era: fase.era),
                texto: t.construir,
                cores: BotaoGrande.verde,
                onTap: () => setState(() => _menu = _Menu.construir),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _BotaoPainel(
                chave: _chaveAtacar,
                figura: const Miniatura.unidade(TipoUnidade.guerreiro, tamanho: 34),
                texto: _podeAtacar ? t.atacar : t.exercito,
                contador: soldados,
                cores: BotaoGrande.rosa,
                onTap: _podeAtacar ? atacar : _selecionarExercito,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// "Atacar!" manda o exército ao Centro inimigo; sem inimigo para atacar, o botão só escolhe o exército.
  /// Pôr fogo e apagar: a partir da fase do fogo e no modo livre.
  bool get _temFogo => fase.modoLivre || fase.numero >= faseDoFogo;

  bool get _podeAtacar =>
      fase.objetivo == Objetivo.destruir ||
      (fase.modoLivre && m.predios.values.any((p) => p.lado.inimigo && p.tipo == TipoPredio.centro));

  void _selecionarExercito() {
    m.soltarTodos(Lado.jogador);
    final ids = m.soldadosDe(Lado.jogador).map((u) => u.id);
    if (ids.isEmpty) return _aviso(context.t.semSoldados);
    setState(() {
      selecionadas
        ..clear()
        ..addAll(ids);
    });
  }

  Widget _cabecalho(String titulo, {Widget? figura, String? sub, double? vida, Color cor = Cores.menta}) => Row(
    children: [
      ?figura,
      const SizedBox(width: 6),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: estilo(18, altura: 1.1)),
            if (sub != null)
              Text(
                sub,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: estilo(12.5, cor: Cores.textoSuave, peso: FontWeight.w500, altura: 1.15),
              ),
            if (vida != null)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: vida,
                    minHeight: 7,
                    color: cor,
                    backgroundColor: const Color(0x55000000),
                  ),
                ),
              ),
          ],
        ),
      ),
      BotaoRedondo(
        icone: Icons.close_rounded,
        dica: context.t.fechar,
        onTap: () => setState(() {
          predioSelecionado = null;
          selecionadas.clear();
          _menu = _Menu.reino;
          colocando = null;
          _fantasma = null;
        }),
      ),
    ],
  );

  Widget _painelPredio(Textos t, Predio p) {
    final meu = p.lado == Lado.jogador;
    final opcoes = meu && p.pronto ? (treinaEm[p.tipo] ?? const <TipoUnidade>[]) : const <TipoUnidade>[];
    final sub = !p.pronto ? t.construindo((p.obra * 100).round()) : (meu ? descricaoDoPredio(t, p.tipo) : t.doInimigo);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _cabecalho(
          nomeDoPredio(t, p.tipo),
          figura: Miniatura.predio(p.tipo, tamanho: 40, lado: p.lado, era: fase.era),
          sub: sub,
          vida: p.pronto ? p.vida / p.vidaMaxima : p.obra,
          cor: p.pronto ? p.lado.cor : Cores.ouro,
        ),
        if (meu && p.queimando) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: BotaoGrande(
              key: const Key('apagar'),
              texto: t.apagarFogo,
              icone: Icons.water_drop_rounded,
              altura: 48,
              tamanhoTexto: 20,
              cores: BotaoGrande.azul,
              corTexto: Colors.white,
              onTap: () {
                if (m.mandarApagar(p) == 0 && !m.unidades.values.any((u) => u.alvo == p.id)) {
                  return _aviso(t.semAldeoes);
                }
                _vibrar();
                setState(() => predioSelecionado = null);
              },
            ),
          ),
        ],
        if (meu && p.pronto && p.tipo == TipoPredio.mercado) ...[const SizedBox(height: 8), _mercado(t)],
        if (meu && p.pronto && prediosDePesquisa.contains(p.tipo)) ...[const SizedBox(height: 8), _forja(t, p)],
        if (meu && p.pronto && p.tipo == TipoPredio.quartelGeneral) ...[
          const SizedBox(height: 8),
          _quartelGeneral(t, p),
        ],
        if (opcoes.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final u in opcoes)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: SizedBox(
                      width: opcoes.length == 1 ? 140 : 102,
                      child: _BotaoPainel(
                        chave: _chaveTreino[u],
                        figura: Miniatura.unidade(u, tamanho: 34),
                        texto: nomeDaUnidade(t, u),
                        custo: dadosDaUnidade[u]!.custo,
                        bloqueado: !m.unidadesLiberadas.contains(u),
                        fila: p.fila.where((f) => f == u).length,
                        progresso: p.fila.isNotEmpty && p.fila.first == u ? p.progressoFila : null,
                        onTap: () => treinar(p.id, u),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (p.fila.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() => m.cancelar(p.id)),
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: Text(t.cancelar, style: estilo(13)),
              ),
            ),
        ] else if (!meu) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: BotaoGrande(
                  texto: t.atacar,
                  icone: Icons.sports_martial_arts_rounded,
                  altura: 48,
                  tamanhoTexto: 20,
                  cores: BotaoGrande.rosa,
                  corTexto: Colors.white,
                  onTap: () {
                    m.soltarTodos(Lado.jogador);
                    final ids = m.soldadosDe(Lado.jogador).map((u) => u.id).toList();
                    if (ids.isEmpty) return _aviso(t.semSoldados);
                    m.mandar(ids, p.id);
                    setState(() => predioSelecionado = null);
                  },
                ),
              ),
              if (_temFogo && m.queimavel(p)) ...[
                const SizedBox(width: 6),
                Expanded(
                  child: BotaoGrande(
                    key: const Key('atearFogo'),
                    texto: t.atearFogo,
                    icone: Icons.local_fire_department_rounded,
                    altura: 48,
                    tamanhoTexto: 18,
                    cores: BotaoGrande.laranja,
                    corTexto: Colors.white,
                    onTap: () {
                      final escolhidos = selecionadas.where((id) => m.unidades[id]?.soldado ?? false).toList();
                      if (escolhidos.isEmpty) m.soltarTodos(Lado.jogador);
                      final ids = escolhidos.isNotEmpty
                          ? escolhidos
                          : (m.soldadosDe(Lado.jogador).toList()
                                  ..sort((a, b) => p.distancia(a.x, a.y).compareTo(p.distancia(b.x, b.y))))
                                .take(4)
                                .map((u) => u.id)
                                .toList();
                      if (ids.isEmpty) return _aviso(t.semSoldados);
                      m.atearFogoCom(ids, p);
                      _marca(p.cx, p.cy, Cores.laranja);
                      _vibrar();
                      setState(() {
                        predioSelecionado = null;
                        selecionadas.clear();
                      });
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  /// Quartel General: quem está guardado e os botões de soltar e de guardar todo o exército.
  Widget _quartelGeneral(Textos t, Predio p) {
    final dentro = m.guardadosEm(p).toList();
    final fora = m.soldadosDe(Lado.jogador).where((u) => u.entrar == null).length;
    final porTipo = <TipoUnidade, int>{};
    for (final u in dentro) {
      porTipo[u.tipo] = (porTipo[u.tipo] ?? 0) + 1;
    }
    return SizedBox(
      height: 92,
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              key: const Key('guarnicao'),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(16)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    child: Text(
                      t.qgGuardados(dentro.length, vagasDoQuartelGeneral),
                      style: estilo(15, cor: Cores.ouro),
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (dentro.isEmpty)
                    Text(t.qgVazio, style: estilo(12, cor: Colors.white70), maxLines: 2)
                  else
                    FittedBox(
                      child: Row(
                        children: [
                          for (final e in porTipo.entries) ...[
                            Miniatura.unidade(e.key, tamanho: 24),
                            Text('${e.value}', style: estilo(15)),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 3,
            child: _BotaoPainel(
              chave: const Key('soltarQG'),
              icone: Icons.logout_rounded,
              texto: t.qgSoltar,
              cores: BotaoGrande.rosa,
              bloqueado: dentro.isEmpty,
              onTap: () {
                if (dentro.isEmpty) return;
                final ids = m.soltar(p);
                setState(() {
                  selecionadas
                    ..clear()
                    ..addAll(ids);
                  predioSelecionado = null;
                });
                _vibrar();
              },
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 3,
            child: _BotaoPainel(
              chave: const Key('guardarQG'),
              icone: Icons.login_rounded,
              texto: t.qgGuardar,
              bloqueado: fora == 0,
              onTap: () {
                final ids = m.soldadosDe(Lado.jogador).map((u) => u.id).toList();
                if (m.guardarNoQuartelGeneral(ids) == 0) return _aviso(t.semSoldados);
                setState(() => selecionadas.clear());
                _vibrar();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _mercado(Textos t) => Row(
    children: [
      for (final r in [Recurso.comida, Recurso.madeira]) ...[
        Expanded(
          child: _BotaoPainel(
            chave: Key('vender_${r.name}'),
            icone: r.icone,
            corIcone: r.cor,
            texto: t.vender,
            ganho: Custo(ouro: m.precoDeVenda(r)),
            cores: BotaoGrande.verde,
            bloqueado: m.recurso(Lado.jogador, r) < 100,
            onTap: () {
              if (!m.vender(Lado.jogador, r)) return _aviso(t.faltaRecurso);
              _vibrar();
              setState(() {});
            },
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: _BotaoPainel(
            chave: Key('comprar_${r.name}'),
            icone: r.icone,
            corIcone: r.cor,
            texto: t.comprar,
            custo: Custo(ouro: m.precoDeCompra(r)),
            bloqueado: m.recurso(Lado.jogador, Recurso.ouro) < m.precoDeCompra(r),
            onTap: () {
              if (!m.comprar(Lado.jogador, r)) return _aviso(t.faltaRecurso);
              _vibrar();
              setState(() {});
            },
          ),
        ),
        if (r == Recurso.comida) const SizedBox(width: 8),
      ],
    ],
  );

  Widget _forja(Textos t, Predio p) => SizedBox(
    height: 92,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(top: 6),
      children: [
        for (final x in Tecnologia.values.where((x) => x.onde == p.tipo))
          Padding(
            padding: const EdgeInsets.only(right: 5),
            child: SizedBox(
              width: 104,
              child: Builder(
                builder: (_) {
                  final pronta = m.tem(Lado.jogador, x);
                  final aqui = p.pesquisa == x;
                  final falta = x.requer != null && !m.tem(Lado.jogador, x.requer!) ? x.requer : null;
                  final ocupada = p.pesquisa != null || m.prediosDe(Lado.jogador).any((o) => o.pesquisa == x);
                  return _BotaoPainel(
                    chave: Key('tec_${x.name}'),
                    icone: pronta ? Icons.check_circle_rounded : iconeDaTecnologia(x),
                    corIcone: Colors.white,
                    texto: nomeDaTecnologia(t, x),
                    custo: pronta || aqui ? null : x.custo,
                    progresso: aqui ? p.progressoPesquisa : null,
                    cores: pronta ? BotaoGrande.verde : BotaoGrande.azul,
                    bloqueado: falta != null,
                    onTap: falta != null
                        ? () => _aviso(t.precisaDe(nomeDaTecnologia(t, falta)))
                        : pronta
                        ? () => _aviso('${t.pesquisada}: ${descricaoDaTecnologia(t, x)}')
                        : ocupada
                        ? (aqui ? () => _aviso(t.pesquisando((p.progressoPesquisa * 100).round())) : null)
                        : () {
                            if (!m.pesquisar(p.id, x)) return _aviso(t.faltaRecurso);
                            _vibrar();
                            _aviso(descricaoDaTecnologia(t, x));
                            setState(() {});
                          },
                  );
                },
              ),
            ),
          ),
      ],
    ),
  );

  Widget _painelSelecao(Textos t) {
    final us = selecionadas.map((id) => m.unidades[id]).whereType<Unidade>().toList();
    final contagem = <TipoUnidade, int>{};
    for (final u in us) {
      contagem[u.tipo] = (contagem[u.tipo] ?? 0) + 1;
    }
    final aldeoes = us.every((u) => u.aldeao);
    final primeiro = us.isEmpty ? TipoUnidade.aldeao : us.first.tipo;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _cabecalho(
          us.length == 1 ? nomeDaUnidade(t, primeiro) : t.selecionados(us.length),
          figura: Miniatura.unidade(primeiro, tamanho: 40),
          sub: us.length == 1
              ? (us.first.soldado && us.first.nivel > 0
                    ? '${nomeDoNivel(t, us.first.nivel)} · ${t.descRank}'
                    : descricaoDaUnidade(t, primeiro))
              : contagem.entries.map((e) => '${e.value} ${nomeDaUnidade(t, e.key)}').join(' · '),
          vida: us.length == 1 ? us.first.vida / us.first.vidaMaxima : null,
          cor: Lado.jogador.cor,
        ),
        const SizedBox(height: 6),
        Text(
          aldeoes ? t.dicaAldeaoSelecionado : t.dicaSoldadoSelecionado,
          textAlign: TextAlign.center,
          style: estilo(12.5, cor: Cores.textoSuave, peso: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        if (aldeoes)
          Row(
            children: [
              for (final r in Recurso.values) ...[
                Expanded(
                  child: _BotaoPainel(
                    icone: r.icone,
                    corIcone: r.cor,
                    texto: nomeDoRecurso(t, r),
                    onTap: () => maisAldeoes(r),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: _BotaoPainel(
                  icone: Icons.construction_rounded,
                  corIcone: Colors.white,
                  texto: t.construir,
                  cores: BotaoGrande.verde,
                  onTap: () => setState(() => _menu = _Menu.construir),
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _BotaoPainel(
                  icone: Icons.sports_martial_arts_rounded,
                  corIcone: Colors.white,
                  texto: t.atacar,
                  cores: BotaoGrande.rosa,
                  onTap: atacar,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _BotaoPainel(
                  icone: Icons.shield_rounded,
                  corIcone: Colors.white,
                  texto: t.defender,
                  onTap: defender,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _painelAtaque(Textos t) {
    final escolhidos = selecionadas.where((id) => m.unidades[id]?.soldado ?? false).length;
    final n = escolhidos > 0 ? escolhidos : m.exercitoDe(Lado.jogador).length;
    final catapultas = m.exercitoDe(Lado.jogador).any((u) => u.tipo == TipoUnidade.catapulta);
    Widget botao(Estrategia? e, IconData icone, String texto, List<Color> cores) => Expanded(
      child: SizedBox(
        height: 74,
        child: _BotaoPainel(
          chave: Key('estrategia_${e?.name ?? 'recuar'}'),
          icone: icone,
          texto: texto,
          cores: cores,
          onTap: () => ordem(e),
        ),
      ),
    );
    Widget formacao(Formacao f, IconData icone, String nome) {
      final ligada = m.formacao == f;
      return Expanded(
        child: GestureDetector(
          key: Key('formacao_${f.name}'),
          onTap: () {
            setState(() => m.formacao = ligada ? null : f);
            s.progresso.setFormacao(m.formacao?.name);
            _vibrar();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: ligada ? Cores.ouro : Colors.black26,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ligada ? Colors.white : Colors.white24, width: 1.5),
            ),
            child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    Icon(icone, size: 18, color: ligada ? Cores.fundoEscuro : Colors.white),
                    const SizedBox(width: 3),
                    Text(nome, style: estilo(13, cor: ligada ? Cores.fundoEscuro : Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _cabecalho(
          t.estrategiaTitulo,
          sub: catapultas ? '${t.estrategiaSub(n)} ${t.estrategiaCatapulta}' : t.estrategiaSub(n),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            formacao(Formacao.linha, Icons.more_horiz_rounded, t.formacaoLinha),
            formacao(Formacao.bloco, Icons.grid_view_rounded, t.formacaoBloco),
            formacao(Formacao.cunha, Icons.change_history_rounded, t.formacaoCunha),
            formacao(Formacao.espalhada, Icons.scatter_plot_rounded, t.formacaoEspalhada),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            botao(Estrategia.frente, Icons.sports_martial_arts_rounded, t.estrategiaFrente, BotaoGrande.rosa),
            const SizedBox(width: 5),
            botao(Estrategia.aldeoes, Icons.agriculture_rounded, t.estrategiaAldeoes, BotaoGrande.rosa),
            const SizedBox(width: 5),
            botao(Estrategia.predios, Icons.house_rounded, t.estrategiaPredios, BotaoGrande.rosa),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            botao(Estrategia.centro, Icons.fort_rounded, t.estrategiaCentro, BotaoGrande.rosa),
            const SizedBox(width: 5),
            if (_temFogo) ...[
              botao(Estrategia.incendiar, Icons.local_fire_department_rounded, t.estrategiaFogo, BotaoGrande.laranja),
              const SizedBox(width: 5),
            ],
            botao(null, Icons.undo_rounded, t.recuar, BotaoGrande.azul),
          ],
        ),
      ],
    );
  }

  Widget _painelConstruir(Textos t) {
    // Os liberados primeiro; dos trancados, só o próximo (para não encher a lista de cadeados).
    // Porto só onde há água e ele está liberado (modo livre).
    final todos = TipoPredio.values
        .where((p) => p != TipoPredio.centro)
        .where((p) => p != TipoPredio.porto || (m.prediosLiberados.contains(p) && m.agua.isNotEmpty))
        .toList();
    final liberados = todos.where(m.prediosLiberados.contains).toList();
    final trancados = todos.where((p) => !m.prediosLiberados.contains(p)).toList()
      ..sort((a, b) => faseQueLiberaPredio(a).compareTo(faseQueLiberaPredio(b)));
    var tipos = [...liberados, ...trancados.take(1)];
    // Muitos prédios: separa em Economia, Exército e Defesa (no tutorial, a aba de onde a mãozinha aponta).
    final abas = liberados.length > 6;
    final aba = passo == 5 ? _Categoria.economia : (passo == 6 ? _Categoria.exercito : _categoria);
    if (abas) tipos = tipos.where((p) => _categoriaDe(p) == aba).toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _cabecalho(t.construir, sub: t.escolhaPredio),
        if (abas) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              for (final (i, c) in _Categoria.values.indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _AbaDeCategoria(
                    chave: Key('aba-${c.name}'),
                    texto: switch (c) {
                      _Categoria.economia => t.catEconomia,
                      _Categoria.exercito => t.catExercito,
                      _Categoria.defesa => t.catDefesa,
                    },
                    icone: switch (c) {
                      _Categoria.economia => Icons.agriculture_rounded,
                      _Categoria.exercito => Icons.shield_rounded,
                      _Categoria.defesa => Icons.fort_rounded,
                    },
                    ativa: c == aba,
                    onTap: () => setState(() => _categoria = c),
                  ),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, c) {
            // Até 4 cabem inteiros; mais que isso a lista rola de lado e o 5º aparece pela metade (convite a rolar).
            final largura = tipos.length <= 4 ? (c.maxWidth - 5 * (tipos.length - 1)) / tipos.length : c.maxWidth / 4.5;
            return SizedBox(
              height: 92,
              child: ListView(
                key: const Key('listaConstruir'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(top: 6),
                children: [
                  for (final (i, p) in tipos.indexed)
                    Padding(
                      padding: EdgeInsets.only(right: i == tipos.length - 1 ? 0 : 5),
                      child: SizedBox(
                        width: largura,
                        child: _BotaoPainel(
                          chave: _chaveCartao[p],
                          figura: Miniatura.predio(p, tamanho: 36, era: fase.era),
                          texto: nomeDoPredio(t, p),
                          custo: dadosDoPredio[p]!.custo,
                          bloqueado: !m.prediosLiberados.contains(p),
                          onTap: () => escolherPredio(p),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _painelColocar(Textos t, TipoPredio tipo) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _cabecalho(
        nomeDoPredio(t, tipo),
        figura: Miniatura.predio(tipo, tamanho: 40, era: fase.era),
        sub: t.colocarOnde,
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        child: BotaoGrande(
          texto: t.lugarSugerido,
          icone: Icons.auto_awesome_rounded,
          altura: 46,
          tamanhoTexto: 18,
          cores: BotaoGrande.verde,
          corTexto: const Color(0xFF053B22),
          onTap: colocarNoSugerido,
        ),
      ),
    ],
  );

  // ------------------------------------------------------------------ resultado

  Widget _resultado(Textos t) {
    final venceu = m.fim == Fim.vitoria;
    final proxima = fase.numero < todasAsFases.length ? faseNumero(fase.numero + 1) : null;
    return ColoredBox(
      color: const Color(0xAA0D0626),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: venceu
                      ? const [Color(0xFF7B4DFF), Color(0xFF3B1C8C)]
                      : const [Color(0xFF5B3A7A), Color(0xFF2A1A4E)],
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: venceu ? Cores.ouro : Colors.white38, width: 3),
                boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 24, offset: Offset(0, 10))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Em tela baixa o Leo encolhe para os botões caberem sem rolar.
                  Mascote(
                    tamanho: MediaQuery.sizeOf(context).height < 700 ? 64 : 110,
                    humor: venceu ? Humor.feliz : Humor.triste,
                  ),
                  Text(
                    venceu ? t.vitoria : t.derrota,
                    textAlign: TextAlign.center,
                    style: estilo(
                      40,
                      cor: venceu ? Cores.ouro : Colors.white,
                      altura: 1.05,
                    ).copyWith(shadows: sombraTexto),
                  ),
                  const SizedBox(height: 6),
                  if (venceu) ...[
                    _Estrelas(quantas: _estrelas),
                    const SizedBox(height: 6),
                    Text(
                      t.venceuEm(tempoEmTexto(m.tempo), tempoEmTexto(fase.metaSegundos.toDouble())),
                      textAlign: TextAlign.center,
                      style: estilo(16, cor: Cores.textoSuave, peso: FontWeight.w500),
                    ),
                    const SizedBox(height: 10),
                    Selo(
                      icone: Icons.monetization_on_rounded,
                      valor: '+${_dobrou ? _moedasGanhas * 2 : _moedasGanhas}',
                      cor: const Color(0xFFF59E0B),
                    ),
                    const SizedBox(height: 14),
                    if (!_dobrou) ...[
                      BotaoGrande(
                        texto: t.dobrarMoedas,
                        icone: Icons.ondemand_video_rounded,
                        altura: 50,
                        tamanhoTexto: 19,
                        cores: BotaoGrande.roxo,
                        corTexto: Colors.white,
                        selo: const SeloAnuncio(),
                        onTap: _dobrarMoedas,
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (proxima != null)
                      BotaoGrande(
                        texto: t.proximaFase,
                        icone: Icons.play_arrow_rounded,
                        altura: 58,
                        tamanhoTexto: 24,
                        cores: BotaoGrande.verde,
                        corTexto: const Color(0xFF053B22),
                        onTap: () => _sair(PartidaTela(servicos: s, fase: proxima)),
                      )
                    else
                      Text(
                        t.zerouOJogo,
                        textAlign: TextAlign.center,
                        style: estilo(18, cor: Cores.ouro),
                      ),
                  ] else ...[
                    Text(
                      fase.modoLivre ? t.livreCaiuTexto : t.derrotaTexto,
                      textAlign: TextAlign.center,
                      style: estilo(16, cor: Cores.textoSuave, peso: FontWeight.w500),
                    ),
                    const SizedBox(height: 14),
                    if (!_segundaChance) ...[
                      BotaoGrande(
                        texto: t.segundaChance,
                        subtitulo: t.segundaChanceTexto,
                        icone: Icons.ondemand_video_rounded,
                        altura: 58,
                        tamanhoTexto: 21,
                        cores: BotaoGrande.roxo,
                        corTexto: Colors.white,
                        selo: const SeloAnuncio(),
                        onTap: segundaChanceAnuncio,
                      ),
                      const SizedBox(height: 10),
                    ],
                    BotaoGrande(
                      texto: t.tentarDeNovo,
                      icone: Icons.refresh_rounded,
                      altura: 54,
                      tamanhoTexto: 22,
                      cores: BotaoGrande.verde,
                      corTexto: const Color(0xFF053B22),
                      onTap: () => _sair(PartidaTela(servicos: s, fase: fase.modoLivre ? _outroReino() : fase)),
                    ),
                  ],
                  const SizedBox(height: 10),
                  BotaoGrande(
                    texto: fase.modoLivre ? t.sair : t.mapaDeFases,
                    icone: Icons.map_rounded,
                    altura: 46,
                    tamanhoTexto: 18,
                    cores: BotaoGrande.azul,
                    corTexto: Colors.white,
                    onTap: () => _sair(null),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================================== peças da tela

/// Número com ícone na barra de cima (recursos, população).
class _Numero extends StatelessWidget {
  const _Numero({
    required this.icone,
    required this.cor,
    required this.valor,
    required this.legenda,
    this.alerta = false,
  });
  final IconData icone;
  final Color cor;
  final String valor;
  final String legenda;
  final bool alerta;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$legenda $valor',
    child: ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 3, 8, 3),
        decoration: BoxDecoration(
          color: alerta ? Cores.rosa.withValues(alpha: 0.6) : const Color(0x55000000),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 18, color: cor),
            const SizedBox(width: 3),
            Text(valor, style: estilo(15)),
          ],
        ),
      ),
    ),
  );
}

/// O que a fase pede (e quanto falta).
class _Objetivo extends StatelessWidget {
  const _Objetivo({required this.fase, required this.mundo});
  final Fase fase;
  final Mundo mundo;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final texto = switch (fase.objetivo) {
      Objetivo.destruir => t.objDestruir,
      Objetivo.sobreviver =>
        mundo.proximaOnda == null
            ? t.objUltimaOnda
            : t.objSobreviver(mundo.ondasEnviadas, mundo.ondas.length, mundo.proximaOnda!.ceil()),
      Objetivo.juntar => t.objJuntar(
        mundo.meta.entries
            .map(
              (e) =>
                  '${nomeDoRecurso(t, e.key)} ${min(e.value, mundo.coletado[Lado.jogador]![e.key]!.floor())}/${e.value}',
            )
            .join(' · '),
      ),
      Objetivo.livre => () {
        final vizinhos = mundo.lados.where((l) => l != Lado.jogador && mundo.centroDe(l) != null).length;
        if (vizinhos == 0) return t.objLivreSozinho;
        return fase.livre!.guerra ? t.objLivreGuerra(vizinhos) : t.objLivrePaz(vizinhos);
      }(),
    };
    final icone = switch (fase.objetivo) {
      Objetivo.destruir => Icons.flag_rounded,
      Objetivo.sobreviver => Icons.shield_rounded,
      Objetivo.juntar => Icons.inventory_2_rounded,
      Objetivo.livre => Icons.park_rounded,
    };
    return Row(
      children: [
        Text(fase.modoLivre ? t.modoLivre : t.faseN(fase.numero), style: estilo(14, cor: Cores.ouro)),
        const SizedBox(width: 8),
        Icon(icone, size: 16, color: Colors.white70),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: estilo(13, cor: Colors.white, peso: FontWeight.w600),
          ),
        ),
        Icon(
          Icons.timer_rounded,
          size: 15,
          color: !fase.modoLivre && mundo.tempo <= fase.metaSegundos ? Cores.ouro : Colors.white54,
        ),
        Text(' ${tempoEmTexto(mundo.tempo)}', style: estilo(13, cor: Colors.white70)),
      ],
    );
  }
}

/// Balão do Leo em cima do mapa: o passo do tutorial ou o conselho do momento (toque para fazer).
class _Leo extends StatelessWidget {
  const _Leo({super.key, required this.texto, required this.tutorial, this.acao, this.onTap});
  final String texto;
  final bool tutorial;
  final String? acao;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: tutorial
              ? const [Color(0xF25A35D6), Color(0xF22E1784)]
              : const [Color(0xD95A35D6), Color(0xD92E1784)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tutorial ? Cores.ouro : Colors.white38, width: tutorial ? 2 : 1.5),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          Mascote(tamanho: tutorial ? 44 : 36, humor: tutorial ? Humor.piscando : Humor.feliz),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              texto,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: estilo(tutorial ? 15 : 13.5, peso: FontWeight.w600, altura: 1.15),
            ),
          ),
          if (acao != null)
            Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: BotaoGrande.verde),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(acao!, style: estilo(13, cor: const Color(0xFF053B22))),
            ),
        ],
      ),
    ),
  );
}

/// Quantos aldeões estão num recurso, com "+" para mandar mais um.
class _Oficio extends StatelessWidget {
  const _Oficio({required this.recurso, required this.quantos, required this.legenda, required this.onMais});
  final Recurso recurso;
  final int quantos;
  final String legenda;
  final VoidCallback onMais;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$legenda: $quantos. +1',
    child: GestureDetector(
      onTap: onMais,
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(left: 6, right: 3),
        decoration: BoxDecoration(
          color: const Color(0x44000000),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: recurso.cor.withValues(alpha: 0.7), width: 1.5),
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              Icon(recurso.icone, size: 20, color: recurso.cor),
              const SizedBox(width: 4),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text('$quantos', style: estilo(18)),
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(color: recurso.cor, shape: BoxShape.circle),
                child: const Icon(Icons.add_rounded, size: 22, color: Color(0xFF1A1446)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Botão do painel com desenho, nome e custo.
class _BotaoPainel extends StatelessWidget {
  const _BotaoPainel({
    this.chave,
    this.figura,
    this.icone,
    this.corIcone = Colors.white,
    required this.texto,
    this.custo,
    this.ganho,
    this.fila = 0,
    this.progresso,
    this.contador,
    this.bloqueado = false,
    this.cores = BotaoGrande.azul,
    required this.onTap,
  });

  final Key? chave;
  final Widget? figura;
  final IconData? icone;
  final Color corIcone;
  final String texto;
  final Custo? custo;

  /// O que se ganha ao tocar (mostrado com "+", em verde-menta).
  final Custo? ganho;
  final int fila;
  final double? progresso;
  final int? contador;
  final bool bloqueado;
  final List<Color> cores;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ativo = onTap != null && !bloqueado;
    return Semantics(
      button: true,
      label: texto,
      child: GestureDetector(
        key: chave,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.passthrough,
          children: [
            Container(
              height: 86,
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: ativo ? cores : const [Color(0xFF5B5480), Color(0xFF3D3766)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: ativo ? 0.55 : 0.2), width: 1.5),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: bloqueado ? 0.4 : 1,
                      child: figura ?? Icon(icone, size: 28, color: corIcone),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(texto, maxLines: 1, style: estilo(14, cor: ativo ? Colors.white : Colors.white60)),
                    ),
                    if (custo != null) _Custo(custo: custo!, apagado: !ativo),
                    if (ganho != null) _Custo(custo: ganho!, apagado: !ativo, ganho: true),
                    if (progresso != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: SizedBox(
                          width: 70,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: progresso,
                              minHeight: 5,
                              color: Cores.menta,
                              backgroundColor: const Color(0x55000000),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (bloqueado)
              const Positioned(top: 4, right: 4, child: Icon(Icons.lock_rounded, size: 16, color: Colors.white70)),
            if (fila > 0 || (contador ?? 0) > 0)
              Positioned(
                top: -6,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: fila > 0 ? Cores.menta : Cores.ouro,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(fila > 0 ? '+$fila' : '$contador', style: estilo(12, cor: const Color(0xFF1A1446))),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Custo extends StatelessWidget {
  const _Custo({required this.custo, this.apagado = false, this.ganho = false});
  final Custo custo;
  final bool apagado;
  final bool ganho;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final r in Recurso.values)
          if (custo.de(r) > 0) ...[
            Icon(r.icone, size: 12, color: apagado ? Colors.white38 : r.cor),
            Text('${ganho ? '+' : ''}${custo.de(r)} ', style: estilo(12, cor: apagado ? Colors.white38 : Colors.white)),
          ],
      ],
    ),
  );
}

/// Botão pequeno da barra de cima do mapa (ícone + texto; selo de anúncio quando o poder acabou).
class _Ferramenta extends StatelessWidget {
  const _Ferramenta({
    required this.icone,
    required this.texto,
    required this.cor,
    required this.dica,
    required this.onTap,
    this.ativo = false,
    this.anuncio = false,
  });
  final IconData icone;
  final String texto;
  final Color cor;
  final String dica;
  final VoidCallback onTap;
  final bool ativo;
  final bool anuncio;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$dica $texto',
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.only(left: 8, right: 10),
        decoration: BoxDecoration(
          color: ativo ? cor.withValues(alpha: 0.25) : const Color(0x55000000),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: cor.withValues(alpha: ativo ? 1 : 0.7), width: 2),
        ),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, color: cor, size: 22),
              const SizedBox(width: 4),
              if (anuncio)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(color: Cores.rosa, borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.play_circle_fill_rounded, size: 14, color: Colors.white),
                )
              else
                Text(texto, maxLines: 1, style: estilo(15, cor: Colors.white)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Mãozinha do tutorial apontando para um botão do painel.
class _DedoSobre extends StatelessWidget {
  const _DedoSobre({required this.alvo, required this.pilha, required this.relogio});
  final GlobalKey alvo;
  final GlobalKey pilha;
  final ValueNotifier<double> relogio;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(child: CustomPaint(painter: _PintorDedo(alvo, pilha, relogio))),
  );
}

class _PintorDedo extends CustomPainter {
  _PintorDedo(this.alvo, this.pilha, this.relogio) : super(repaint: relogio);
  final GlobalKey alvo, pilha;
  final ValueNotifier<double> relogio;

  @override
  void paint(Canvas canvas, Size size) {
    final a = alvo.currentContext?.findRenderObject() as RenderBox?;
    final p = pilha.currentContext?.findRenderObject() as RenderBox?;
    if (a == null || p == null || !a.attached || !a.hasSize) return;
    final centro = p.globalToLocal(a.localToGlobal(a.size.center(Offset.zero)));
    pintarDedo(canvas, centro, 22, relogio.value);
  }

  @override
  bool shouldRepaint(_PintorDedo velho) => true;
}

class _Estrelas extends StatelessWidget {
  const _Estrelas({required this.quantas});
  final int quantas;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < 3; i++)
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 400 + i * 250),
          curve: Curves.elasticOut,
          builder: (context, v, filho) => Transform.scale(scale: i < quantas ? v : 1, child: filho),
          child: Padding(
            padding: EdgeInsets.only(bottom: i == 1 ? 12 : 0),
            child: Icon(
              Icons.star_rounded,
              size: i == 1 ? 64 : 52,
              color: i < quantas ? Cores.ouro : Colors.white24,
              shadows: i < quantas ? const [Shadow(color: Color(0xAAE08A00), blurRadius: 12)] : null,
            ),
          ),
        ),
    ],
  );
}

/// Botão redondo pequeno do canto do mapa.
class _BotaoRedondo extends StatelessWidget {
  const _BotaoRedondo({super.key, required this.cor, required this.icone, required this.aoTocar});
  final Color cor;
  final IconData icone;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Material(
    color: cor,
    shape: const CircleBorder(side: BorderSide(color: Colors.white, width: 2)),
    elevation: 3,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.all(7),
        child: Icon(icone, color: Colors.white, size: 20),
      ),
    ),
  );
}

/// Aba de categoria do menu Construir.
class _AbaDeCategoria extends StatelessWidget {
  const _AbaDeCategoria({
    required this.chave,
    required this.texto,
    required this.icone,
    required this.ativa,
    required this.onTap,
  });
  final Key chave;
  final String texto;
  final IconData icone;
  final bool ativa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    key: chave,
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: ativa ? Cores.menta : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: ativa ? Cores.menta : Colors.white24, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icone, size: 17, color: ativa ? const Color(0xFF053B22) : Colors.white70),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: estilo(13, cor: ativa ? const Color(0xFF053B22) : Colors.white70),
            ),
          ),
        ],
      ),
    ),
  );
}
