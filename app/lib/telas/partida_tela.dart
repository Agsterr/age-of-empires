import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../jogo/fases.dart';
import '../jogo/mapa.dart';
import '../jogo/partida.dart';
import '../jogo/robo.dart';
import '../l10n/l10n.dart';
import '../servicos/servicos.dart';
import '../tema.dart';
import '../widgets/botoes.dart';
import '../widgets/dica.dart';
import '../widgets/mascote.dart';
import '../widgets/tabuleiro.dart';
import 'textos_do_jogo.dart';

enum _Poder { reforco, catapulta }

/// A partida: mapa no meio, informações em cima, ações embaixo.
class PartidaTela extends StatefulWidget {
  const PartidaTela({super.key, required this.servicos, required this.fase, this.partida});

  final Servicos servicos;
  final Fase fase;

  /// Partida já em andamento (testes e capturas). Sem ela, começa do zero.
  final Partida? partida;

  @override
  State<PartidaTela> createState() => PartidaTelaState();
}

class PartidaTelaState extends State<PartidaTela> with SingleTickerProviderStateMixin {
  Servicos get s => widget.servicos;
  Fase get fase => widget.fase;

  late Partida partida = widget.partida ?? fase.nova();

  /// Foto do começo do turno do jogador (a segunda chance volta para ela).
  late Partida _inicioDoTurno;
  late final _anim = AnimationController(vsync: this);

  int? selecionada;
  bool metade = false;
  bool _ocupado = false;
  Marcha? _marcha;
  int? _dedo;
  String? _instrucao;
  _Poder? _mirando;
  bool _segundaChance = false;
  bool _registrado = false;
  int _moedasGanhas = 0;
  int _estrelas = 0;
  bool _dobrou = false;

  /// Passo do tutorial guiado da fase 1 (null = sem tutorial).
  int? _passo;

  final _tab = GlobalKey<TabuleiroState>();
  final _chaveOuro = GlobalKey();
  final _chaveFim = GlobalKey();
  final _chavePoderes = GlobalKey();
  final _chaveConselho = GlobalKey();
  final _chaveAcoes = GlobalKey();

  Map<Dono, String> get _nomes => nomesDosReinos(context);

  @override
  void initState() {
    super.initState();
    _inicioDoTurno = partida.copia();
    WidgetsBinding.instance.addPostFrameCallback((_) => _abertura());
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ tutorial e dicas

  Future<void> _abertura() async {
    if (!mounted) return;
    if (!partida.emAndamento) return _verificarFim();
    if (!s.mostrarDicas) return;
    final t = context.t;
    final p = s.progresso;
    if (fase.numero == 1 && !p.viuDica('tutorial_fim') && widget.partida == null) {
      await mostrarBalao(context, titulo: t.tutOlaTitulo, texto: t.tutOlaTexto, humor: Humor.piscando);
      if (!mounted) return;
      await mostrarBalao(
        context,
        titulo: t.tutCasteloTitulo,
        texto: t.tutCasteloTexto,
        area: _tab.currentState?.retangulo(0),
      );
      if (!mounted) return;
      setState(() {
        _passo = 1;
        _dedo = 0;
        _instrucao = t.tutPasso1;
      });
      return;
    }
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
      await _novidade(n);
    }
  }

  Future<void> _novidade(Novidade n) async {
    final t = context.t;
    final p = s.progresso;
    Future<void> dica(String titulo, String texto, {GlobalKey? alvo, Rect? area, Humor humor = Humor.feliz}) =>
        mostrarDica(
          context,
          progresso: p,
          id: 'nov_${n.name}',
          titulo: titulo,
          texto: texto,
          alvo: alvo,
          area: area,
          humor: humor,
        );
    switch (n) {
      case Novidade.conquistar:
        return;
      case Novidade.treinar:
        await dica(t.novTreinarTitulo, t.novTreinarTexto(Partida.tropasTreino, Partida.custoTreino), alvo: _chaveOuro);
        if (!mounted) return;
        await mostrarDica(
          context,
          progresso: p,
          id: 'conselho',
          titulo: t.novConselhoTitulo,
          texto: t.novConselhoTexto,
          alvo: _chaveConselho,
        );
      case Novidade.fazendas:
        final fazenda = partida.mapa.terras.where((x) => x.tipo == Tipo.fazenda).firstOrNull;
        await dica(
          t.novFazendasTitulo,
          t.novFazendasTexto,
          area: fazenda == null ? null : _tab.currentState?.retangulo(fazenda.id),
        );
      case Novidade.evoluir:
        await dica(t.novEvoluirTitulo, t.novEvoluirTexto);
      case Novidade.poderes:
        if (!p.viuDica('nov_poderes')) {
          await p.somarReforco(1);
          await p.somarCatapulta(1);
          if (mounted) setState(() {});
        }
        if (!mounted) return;
        await dica(t.novPoderesTitulo, t.novPoderesTexto(Partida.tropasReforco), alvo: _chavePoderes, humor: Humor.uau);
      case Novidade.metade:
        await dica(t.novMetadeTitulo, t.novMetadeTexto);
      case Novidade.inimigoEsperto:
        await dica(t.novEspertoTitulo, t.novEspertoTexto, humor: Humor.uau);
      case Novidade.doisInimigos:
        await dica(t.novDoisTitulo, t.novDoisTexto, humor: Humor.uau);
      case Novidade.imperador:
        await dica(t.novImperadorTitulo, t.novImperadorTexto, humor: Humor.uau);
    }
  }

  /// Territórios que o tutorial deixa tocar agora (null = todos).
  Set<int>? get _permitidos => switch (_passo) {
    1 => {0},
    2 => {1},
    3 => <int>{},
    4 => {1, 3},
    _ => null,
  };

  void _avancarTutorial() {
    final passo = _passo;
    if (passo == null) return;
    final t = context.t;
    setState(() {
      switch (passo) {
        case 1 when selecionada == 0:
          _passo = 2;
          _dedo = 1;
          _instrucao = t.tutPasso2;
        case 2 when partida.mapa[1].dono == Dono.jogador:
          _passo = 3;
          _dedo = null;
          _instrucao = t.tutPasso3;
        case 4:
          _dedo = selecionada == 1 ? 3 : 1;
          _instrucao = selecionada == 1 ? t.tutPasso4b : t.tutPasso4;
      }
    });
  }

  Future<void> _tutorialNovoTurno() async {
    if (_passo != 3) return;
    final t = context.t;
    await mostrarBalao(
      context,
      titulo: t.tutTurnoTitulo,
      texto: t.tutTurnoTexto,
      area: _tab.currentState?.retangulo(3),
      humor: Humor.uau,
    );
    if (!mounted) return;
    setState(() {
      _passo = 4;
      _dedo = 1;
      _instrucao = t.tutPasso4;
    });
  }

  // ------------------------------------------------------------------ jogadas do jogador

  void _vibrar() {
    if (s.progresso.vibrar) HapticFeedback.mediumImpact();
  }

  Future<void> tocar(int id) async {
    if (_ocupado || !partida.emAndamento || partida.vez != Dono.jogador) return;
    final permitidos = _permitidos;
    if (permitidos != null && !permitidos.contains(id)) return;
    final poder = _mirando;
    if (poder != null) return _usarPoder(poder, id);
    final sel = selecionada;
    if (sel != null && partida.podeMarchar(sel, id)) {
      await _jogar(Marchar(sel, id, metade: metade));
      return;
    }
    setState(() {
      selecionada = sel == id ? null : id;
      if (_passo == null) {
        _dedo = null;
        _instrucao = null;
      }
    });
    _avancarTutorial();
  }

  Future<void> _jogar(Acao acao) async {
    if (!partida.pode(acao)) return;
    setState(() {
      _ocupado = true;
      if (_passo == null) {
        _dedo = null;
        _instrucao = null;
      }
    });
    if (acao is Marchar) await _animarMarcha(acao, rapido: true);
    final r = partida.aplicar(acao);
    if (!mounted) return;
    if (r != null && r.conquistou) _vibrar();
    setState(() {
      _ocupado = false;
      _marcha = null;
      if (acao is Marchar) selecionada = null;
    });
    if (r?.eliminou case final d? when d != Dono.jogador && partida.emAndamento) {
      _aviso(context.t.reinoCaiu(_nomes[d]!));
    }
    _avancarTutorial();
    _verificarFim();
  }

  Future<void> _animarMarcha(Marchar m, {bool rapido = false}) async {
    final ms = (s.ritmo.inMilliseconds * (rapido ? 0.7 : 1)).round();
    if (ms == 0) return;
    final a = partida.mapa[m.de];
    setState(
      () => _marcha = Marcha(
        de: m.de,
        para: m.para,
        tropas: a.enviar(metade: m.metade),
        dono: a.dono,
      ),
    );
    _anim.duration = Duration(milliseconds: ms);
    await _anim.forward(from: 0);
  }

  Future<void> fimDoTurno() async {
    if (_ocupado || !partida.emAndamento || partida.vez != Dono.jogador) return;
    if (_passo != null && _passo != 3) return;
    setState(() {
      _ocupado = true;
      selecionada = null;
      _mirando = null;
      if (_passo == null) {
        _dedo = null;
        _instrucao = null;
      }
    });
    partida.passarVez();
    while (partida.emAndamento && partida.vez != Dono.jogador) {
      setState(() {});
      final robo = Robo(fase.nivelIa, sorte: s.sorte);
      for (var i = 0; i < 200 && partida.emAndamento; i++) {
        final acao = robo.proxima(partida, partida.vez);
        if (acao == null) break;
        if (acao is Marchar) {
          await _animarMarcha(acao);
        } else if (s.ritmo > Duration.zero) {
          await Future<void>.delayed(s.ritmo * 0.4);
        }
        if (!mounted) return;
        final r = partida.aplicar(acao);
        if (r?.eliminou case final d? when d != Dono.jogador && partida.emAndamento) {
          _aviso(context.t.reinoCaiu(_nomes[d]!));
        }
        setState(() => _marcha = null);
      }
      partida.passarVez();
    }
    if (!mounted) return;
    if (partida.emAndamento) _inicioDoTurno = partida.copia();
    setState(() => _ocupado = false);
    _verificarFim();
    if (partida.emAndamento) await _tutorialNovoTurno();
  }

  Future<void> _treinar() async {
    final sel = selecionada;
    if (sel == null) return;
    await _jogar(Treinar(sel));
    setState(() => selecionada = sel);
  }

  Future<void> _evoluir() async {
    final sel = selecionada;
    if (sel == null) return;
    await _jogar(Evoluir(sel));
    setState(() => selecionada = sel);
  }

  /// Conselho do Leo: a jogada que o robô mais esperto faria agora.
  void conselho() {
    if (_ocupado || !partida.emAndamento) return;
    final t = context.t;
    final acao = Robo(3, sorte: s.sorte).proxima(partida, Dono.jogador);
    setState(() {
      _mirando = null;
      switch (acao) {
        case Marchar(:final de, :final para, metade: final m):
          selecionada = de;
          metade = m;
          _dedo = para;
          final alvo = partida.mapa[para];
          _instrucao = alvo.dono == Dono.jogador
              ? t.conselhoMarchar(nomeDoTipo(context, alvo.tipo).toLowerCase())
              : t.conselhoAtacar(nomeDoTipo(context, alvo.tipo).toLowerCase());
        case Treinar(:final terra):
          selecionada = terra;
          _dedo = terra;
          _instrucao = t.conselhoTreinar;
        case Evoluir(:final terra):
          selecionada = terra;
          _dedo = terra;
          _instrucao = t.conselhoEvoluir;
        case null:
          selecionada = null;
          _dedo = null;
          _instrucao = t.conselhoPassar;
      }
    });
  }

  Future<void> _tocarPoder(_Poder poder) async {
    if (_ocupado || !partida.emAndamento) return;
    final p = s.progresso;
    final tem = poder == _Poder.reforco ? p.reforcos : p.catapultas;
    if (tem == 0) {
      final ganhou = await s.anuncios.mostrarPremiado();
      if (!mounted) return;
      if (!ganhou) return _aviso(context.t.anuncioFalhou);
      poder == _Poder.reforco ? await p.somarReforco(1) : await p.somarCatapulta(1);
    }
    if (!mounted) return;
    setState(() {
      _mirando = _mirando == poder ? null : poder;
      selecionada = null;
      _dedo = null;
      _instrucao = null;
    });
  }

  Future<void> _usarPoder(_Poder poder, int id) async {
    final p = s.progresso;
    final ok = poder == _Poder.reforco ? partida.reforcar(id) : partida.catapultar(id);
    if (!ok) {
      _aviso(poder == _Poder.reforco ? context.t.reforcoOnde : context.t.catapultaOnde);
      return;
    }
    _vibrar();
    poder == _Poder.reforco ? await p.somarReforco(-1) : await p.somarCatapulta(-1);
    if (mounted) setState(() => _mirando = null);
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(texto), duration: const Duration(seconds: 2)));
  }

  // ------------------------------------------------------------------ fim da fase

  void _verificarFim() {
    if (partida.emAndamento || _registrado) return;
    _registrado = true;
    final venceu = partida.estado == Estado.vitoria;
    _estrelas = venceu ? fase.estrelas(partida.turno) : 0;
    _moedasGanhas = venceu ? fase.premio + _estrelas * 5 : 0;
    s.progresso.terminarFase(fase.numero, estrelas: _estrelas, moedas: _moedasGanhas);
    if (fase.numero == 1 && venceu) s.progresso.marcarDica('tutorial_fim');
    _vibrar();
    setState(() {
      _passo = null;
      _dedo = null;
      _instrucao = null;
      selecionada = null;
    });
  }

  Future<void> _dobrarMoedas() async {
    final ganhou = await s.anuncios.mostrarPremiado();
    if (!mounted) return;
    if (!ganhou) return _aviso(context.t.anuncioFalhou);
    await s.progresso.somarMoedas(_moedasGanhas);
    setState(() => _dobrou = true);
  }

  Future<void> _segundaChanceAnuncio() async {
    final ganhou = await s.anuncios.mostrarPremiado();
    if (!mounted) return;
    if (!ganhou) return _aviso(context.t.anuncioFalhou);
    final volta = _inicioDoTurno.copia();
    final castelo = volta.mapa.castelo(Dono.jogador);
    if (castelo != null) castelo.tropas += Partida.tropasReforco;
    setState(() {
      partida = volta;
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
    final escolha = await showDialog<int>(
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
              texto: t.recomecar,
              icone: Icons.refresh_rounded,
              altura: 48,
              tamanhoTexto: 18,
              cores: BotaoGrande.azul,
              corTexto: Colors.white,
              onTap: () => Navigator.pop(context, 1),
            ),
            const SizedBox(height: 10),
            BotaoGrande(
              texto: t.sairDaFase,
              icone: Icons.map_rounded,
              altura: 48,
              tamanhoTexto: 18,
              cores: BotaoGrande.rosa,
              corTexto: Colors.white,
              onTap: () => Navigator.pop(context, 2),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (escolha == 1) {
      await s.progresso.terminarFase(fase.numero, estrelas: 0, moedas: 0);
      if (mounted) Navigator.of(context).pushReplacement(rota<void>(PartidaTela(servicos: s, fase: fase)));
    } else if (escolha == 2) {
      Navigator.of(context).pop();
    }
  }

  // ------------------------------------------------------------------ tela

  @override
  Widget build(BuildContext context) {
    final terminou = !partida.emAndamento && _registrado;
    return PopScope(
      canPop: terminou,
      onPopInvokedWithResult: (podeSair, _) {
        if (!podeSair) _pausa();
      },
      child: Scaffold(
        backgroundColor: Cores.fundoEscuro,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _topo(),
                  _BarraDePoder(partida: partida, nomes: _nomes),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Tabuleiro(
                              key: _tab,
                              partida: partida,
                              era: fase.era,
                              semente: fase.numero,
                              selecionada: selecionada,
                              metade: metade,
                              mostrarAlvos: !_ocupado && _mirando == null,
                              dedo: _dedo,
                              marcha: _marcha,
                              progressoMarcha: _anim,
                              onToque: tocar,
                            ),
                          ),
                          if (_instrucao != null)
                            Positioned(left: 8, right: 8, top: 8, child: _Instrucao(texto: _instrucao!)),
                        ],
                      ),
                    ),
                  ),
                  _painel(),
                ],
              ),
              if (terminou) Positioned.fill(child: _resultado()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topo() {
    final t = context.t;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
      child: Row(
        children: [
          BotaoRedondo(icone: Icons.pause_rounded, dica: t.pausa, onTap: _pausa),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.faseN(fase.numero),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: estilo(20, altura: 1.1).copyWith(shadows: sombraTexto),
                ),
                Text(
                  t.turnoMeta(partida.turno, fase.metaTurnos),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: estilo(13, cor: Cores.textoSuave, peso: FontWeight.w500),
                ),
              ],
            ),
          ),
          KeyedSubtree(
            key: _chaveOuro,
            child: Selo(icone: Icons.paid_rounded, valor: '${partida.ouroDe(Dono.jogador)}', cor: Cores.ouroEscuro),
          ),
        ],
      ),
    );
  }

  Widget _painel() {
    final t = context.t;
    final p = s.progresso;
    final tutorialPreso = _passo != null && _passo != 3;
    Widget conteudo;
    if (_ocupado && partida.vez != Dono.jogador) {
      conteudo = _Vez(dono: partida.vez, texto: t.vezDe(_nomes[partida.vez]!));
    } else if (_mirando != null) {
      conteudo = _Linha(
        icone: _mirando == _Poder.reforco ? Icons.add_moderator_rounded : Icons.local_fire_department_rounded,
        texto: _mirando == _Poder.reforco ? t.reforcoOnde : t.catapultaOnde,
        cor: Cores.ouro,
      );
    } else {
      conteudo = _infoSelecionada();
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Cores.painelClaro, Cores.painel],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, -3))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KeyedSubtree(key: _chaveAcoes, child: conteudo),
          const SizedBox(height: 8),
          Row(
            children: [
              KeyedSubtree(
                key: _chaveConselho,
                child: _BotaoQuadrado(
                  icone: Icons.lightbulb_rounded,
                  texto: t.conselho,
                  cor: const Color(0xFFFFC83D),
                  onTap: tutorialPreso || _ocupado ? null : conselho,
                ),
              ),
              const SizedBox(width: 6),
              KeyedSubtree(
                key: _chavePoderes,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BotaoQuadrado(
                      icone: Icons.add_moderator_rounded,
                      texto: t.reforco,
                      cor: const Color(0xFF3BE08A),
                      contador: p.reforcos,
                      ativo: _mirando == _Poder.reforco,
                      onTap: tutorialPreso || _ocupado ? null : () => _tocarPoder(_Poder.reforco),
                    ),
                    const SizedBox(width: 6),
                    _BotaoQuadrado(
                      icone: Icons.local_fire_department_rounded,
                      texto: t.catapulta,
                      cor: const Color(0xFFFF6B4A),
                      contador: p.catapultas,
                      ativo: _mirando == _Poder.catapulta,
                      onTap: tutorialPreso || _ocupado ? null : () => _tocarPoder(_Poder.catapulta),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: KeyedSubtree(
                  key: _chaveFim,
                  child: BotaoGrande(
                    texto: t.fimDoTurno,
                    icone: Icons.double_arrow_rounded,
                    altura: 52,
                    tamanhoTexto: 19,
                    cores: _passo == 3 ? BotaoGrande.rosa : BotaoGrande.verde,
                    corTexto: _passo == 3 ? Colors.white : const Color(0xFF053B22),
                    onTap: tutorialPreso || _ocupado || !partida.emAndamento ? null : fimDoTurno,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoSelecionada() {
    final t = context.t;
    final sel = selecionada;
    if (sel == null) {
      return _Linha(icone: Icons.touch_app_rounded, texto: t.toqueNoSeu, cor: Dono.jogador.corClara);
    }
    final terra = partida.mapa[sel];
    final nome = nomeDoTipo(context, terra.tipo);
    if (terra.dono != Dono.jogador) {
      final dono = _nomes[terra.dono]!;
      return _Linha(
        icone: iconeDoTipo(terra.tipo),
        texto: '$nome · $dono',
        cor: terra.dono.corClara,
        chips: [
          (Icons.shield_rounded, '${terra.defesa}', t.defesa),
          (Icons.group_rounded, '${terra.tropas}', t.tropas),
          if (terra.bonusDefesa > 0) (Icons.fort_rounded, '+${terra.bonusDefesa}', t.muralha),
        ],
      );
    }
    final podeMarchar = !terra.cansada && terra.podeEnviar > 0;
    final custoEvoluir = terra.nivel < Terra.nivelMaximo ? Partida.custoEvoluir(terra.nivel) : null;
    final tutorial = _passo != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Linha(
          icone: iconeDoTipo(terra.tipo),
          texto: t.infoSeu(nome, terra.nivel),
          cor: Dono.jogador.corClara,
          chips: [
            (Icons.group_rounded, '+${terra.producao}', t.tropasPorTurno),
            (Icons.paid_rounded, '+${terra.renda}', t.ouroPorTurno),
            if (terra.bonusDefesa > 0) (Icons.shield_rounded, '+${terra.bonusDefesa}', t.muralha),
          ],
          // Em tela baixa, o mapa precisa do espaço mais do que a dica.
          extra: MediaQuery.sizeOf(context).height < 680
              ? null
              : (terra.cansada ? t.descansando : (podeMarchar ? t.toqueVizinho : null)),
        ),
        if (!tutorial) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              _Alternador(
                metade: metade,
                ativo: podeMarchar,
                todas: t.enviarTodas(terra.enviar()),
                metadeTexto: t.enviarMetade(terra.enviar(metade: true)),
                onMudar: (m) => setState(() => metade = m),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _BotaoAcao(
                  texto: t.treinar(Partida.tropasTreino),
                  custo: Partida.custoTreino,
                  icone: Icons.group_add_rounded,
                  onTap: partida.podeTreinar(sel) && !_ocupado ? _treinar : null,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _BotaoAcao(
                  texto: custoEvoluir == null ? t.nivelMaximo : t.evoluir,
                  custo: custoEvoluir,
                  icone: Icons.upgrade_rounded,
                  onTap: partida.podeEvoluir(sel) && !_ocupado ? _evoluir : null,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _resultado() {
    final t = context.t;
    final venceu = partida.estado == Estado.vitoria;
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
                  Mascote(tamanho: 110, humor: venceu ? Humor.feliz : Humor.triste),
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
                      t.venceuEmTurnos(partida.turno, fase.metaTurnos),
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
                      t.derrotaTexto,
                      textAlign: TextAlign.center,
                      style: estilo(16, cor: Cores.textoSuave, peso: FontWeight.w500),
                    ),
                    const SizedBox(height: 14),
                    if (!_segundaChance) ...[
                      BotaoGrande(
                        texto: t.segundaChance,
                        subtitulo: t.segundaChanceTexto(Partida.tropasReforco),
                        icone: Icons.ondemand_video_rounded,
                        altura: 58,
                        tamanhoTexto: 21,
                        cores: BotaoGrande.roxo,
                        corTexto: Colors.white,
                        selo: const SeloAnuncio(),
                        onTap: _segundaChanceAnuncio,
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
                      onTap: () => _sair(PartidaTela(servicos: s, fase: fase)),
                    ),
                  ],
                  const SizedBox(height: 10),
                  BotaoGrande(
                    texto: t.mapaDeFases,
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

/// Balão do Leo em cima do mapa com a instrução do momento.
class _Instrucao extends StatelessWidget {
  const _Instrucao({required this.texto});
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xF25A35D6), Color(0xF22E1784)]),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Cores.ouro, width: 2),
      boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 4))],
    ),
    child: Row(
      children: [
        const Mascote(tamanho: 48, humor: Humor.piscando),
        const SizedBox(width: 8),
        Expanded(
          child: Text(texto, style: estilo(16, peso: FontWeight.w600, altura: 1.2)),
        ),
      ],
    ),
  );
}

/// Quanto cada reino tem de tropas, numa barra colorida.
class _BarraDePoder extends StatelessWidget {
  const _BarraDePoder({required this.partida, required this.nomes});
  final Partida partida;
  final Map<Dono, String> nomes;

  @override
  Widget build(BuildContext context) {
    final total = <Dono, int>{};
    final terras = <Dono, int>{};
    for (final t in partida.mapa.terras) {
      total[t.dono] = (total[t.dono] ?? 0) + t.tropas;
      terras[t.dono] = (terras[t.dono] ?? 0) + 1;
    }
    final ordem = [Dono.jogador, Dono.vermelho, Dono.laranja, Dono.neutro].where((d) => (total[d] ?? 0) > 0).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 2),
      child: Row(
        children: [
          for (final d in ordem.where((d) => d != Dono.neutro)) ...[
            Icon(Icons.flag_rounded, size: 16, color: d.cor),
            Text('${terras[d]}', style: estilo(14, cor: d.corClara)),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Semantics(
              label: context.t.poder,
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white24),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final d in ordem)
                        Expanded(
                          flex: max(1, total[d]!),
                          child: Container(color: d.cor),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.icone, required this.texto, required this.cor, this.extra, this.chips = const []});
  final IconData icone;
  final String texto;
  final Color cor;
  final String? extra;

  /// Números com ícone (ex.: +2 tropas por turno), com a legenda para leitores de tela.
  final List<(IconData, String, String)> chips;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: cor.withValues(alpha: 0.25), shape: BoxShape.circle),
        child: Icon(icone, color: cor, size: 22),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(texto, style: estilo(16, altura: 1.2)),
                for (final (icone, valor, legenda) in chips)
                  Semantics(
                    label: '$valor $legenda',
                    child: ExcludeSemantics(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(4, 1, 7, 1),
                        decoration: BoxDecoration(
                          color: const Color(0x44000000),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icone, size: 15, color: cor),
                            const SizedBox(width: 2),
                            Text(valor, style: estilo(14, cor: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (extra != null)
              Text(
                extra!,
                style: estilo(13, cor: Cores.textoSuave, peso: FontWeight.w500, altura: 1.2),
              ),
          ],
        ),
      ),
    ],
  );
}

class _Vez extends StatelessWidget {
  const _Vez({required this.dono, required this.texto});
  final Dono dono;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(Icons.flag_rounded, color: dono.cor, size: 30),
      const SizedBox(width: 8),
      Expanded(
        child: Text(texto, style: estilo(17, cor: dono.corClara)),
      ),
      SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 3, color: dono.cor)),
    ],
  );
}

/// "Todas" ou "Metade" das tropas.
class _Alternador extends StatelessWidget {
  const _Alternador({
    required this.metade,
    required this.ativo,
    required this.todas,
    required this.metadeTexto,
    required this.onMudar,
  });
  final bool metade;
  final bool ativo;
  final String todas;
  final String metadeTexto;
  final ValueChanged<bool> onMudar;

  @override
  Widget build(BuildContext context) {
    Widget opcao(String texto, bool escolhida, bool valor) => GestureDetector(
      onTap: ativo ? () => onMudar(valor) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: const BoxConstraints(minWidth: 58, minHeight: 44),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: escolhida && ativo ? Dono.jogador.cor : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: estilo(13, cor: ativo ? Colors.white : Colors.white38, altura: 1.1),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0x55000000),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [opcao(todas, !metade, false), opcao(metadeTexto, metade, true)],
      ),
    );
  }
}

class _BotaoAcao extends StatelessWidget {
  const _BotaoAcao({required this.texto, required this.custo, required this.icone, required this.onTap});
  final String texto;
  final int? custo;
  final IconData icone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ativo = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: ativo ? const [Color(0xFF4FD8FF), Color(0xFF1C7CF0)] : const [Color(0xFF5B5480), Color(0xFF3D3766)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: ativo ? 0.6 : 0.2), width: 1.5),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icone, size: 18, color: ativo ? Colors.white : Colors.white54),
                  const SizedBox(width: 3),
                  Text(texto, style: estilo(15, cor: ativo ? Colors.white : Colors.white54)),
                ],
              ),
              if (custo != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.paid_rounded, size: 14, color: ativo ? Cores.ouro : Colors.white38),
                    const SizedBox(width: 2),
                    Text('$custo', style: estilo(13, cor: ativo ? Cores.ouro : Colors.white38)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botão pequeno com ícone e legenda (Conselho, poderes).
class _BotaoQuadrado extends StatelessWidget {
  const _BotaoQuadrado({
    required this.icone,
    required this.texto,
    required this.cor,
    required this.onTap,
    this.contador,
    this.ativo = false,
  });
  final IconData icone;
  final String texto;
  final Color cor;
  final VoidCallback? onTap;
  final int? contador;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    final ligado = onTap != null;
    return Semantics(
      button: true,
      label: texto,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: ativo ? cor.withValues(alpha: 0.45) : const Color(0x44000000),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: ativo ? Colors.white : cor.withValues(alpha: ligado ? 0.8 : 0.3),
                  width: ativo ? 3 : 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icone, color: ligado ? cor : cor.withValues(alpha: 0.35), size: 26),
                  FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Text(texto, style: estilo(11, cor: ligado ? Colors.white : Colors.white38)),
                    ),
                  ),
                ],
              ),
            ),
            if (contador != null)
              Positioned(
                top: -6,
                right: -6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: contador! > 0 ? cor : Cores.rosa,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: contador! > 0
                      ? Text('$contador', style: estilo(12, cor: const Color(0xFF1A1446)))
                      : const Icon(Icons.play_circle_fill_rounded, size: 13, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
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
