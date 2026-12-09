import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../jogo/fases.dart';
import '../l10n/l10n.dart';
import '../servicos/servicos.dart';
import '../tema.dart';
import '../widgets/botoes.dart';
import '../widgets/cabecalho.dart';
import '../widgets/fundo.dart';
import 'partida_tela.dart';
import 'textos_do_jogo.dart';

/// As 60 fases, separadas pelas 6 eras.
class MapaTela extends StatefulWidget {
  const MapaTela({super.key, required this.servicos});

  final Servicos servicos;

  @override
  State<MapaTela> createState() => _MapaTelaState();
}

class _MapaTelaState extends State<MapaTela> {
  Servicos get s => widget.servicos;
  final _eraAtual = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Abre já na era em que o jogador está.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _eraAtual.currentContext;
      if (ctx != null) Scrollable.ensureVisible(ctx, alignment: 0.05);
    });
  }

  Future<void> _jogar(Fase f) async {
    await Navigator.of(context).push(rota<void>(PartidaTela(servicos: s, fase: f)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = s.progresso;
    final eraAtual = faseNumero(p.faseLiberada.clamp(1, todasAsFases.length)).era;
    return Scaffold(
      body: FundoReino(
        montanhas: false,
        child: SafeArea(
          child: Column(
            children: [
              Cabecalho(
                titulo: t.fases,
                subtitulo: t.estrelasDe(p.totalEstrelas, todasAsFases.length * 3),
                direita: Selo(icone: Icons.monetization_on_rounded, valor: '${p.moedas}', cor: const Color(0xFFF59E0B)),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        children: [
                          for (final era in Era.values)
                            _SecaoEra(key: era == eraAtual ? _eraAtual : null, era: era, servicos: s, onJogar: _jogar),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              s.anuncios.banner(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecaoEra extends StatelessWidget {
  const _SecaoEra({super.key, required this.era, required this.servicos, required this.onJogar});

  final Era era;
  final Servicos servicos;
  final ValueChanged<Fase> onJogar;

  @override
  Widget build(BuildContext context) {
    final p = servicos.progresso;
    final fases = todasAsFases.where((f) => f.era == era).toList();
    final estrelas = fases.fold(0, (s, f) => s + p.estrelas(f.numero));
    final travada = fases.first.numero > p.faseLiberada;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: era.degrade.first.withValues(alpha: 0.6), width: 2),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: era.degrade),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              children: [
                Icon(era.icone, color: Colors.white, size: 30, shadows: sombraTexto),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    nomeDaEra(context, era),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: estilo(21).copyWith(shadows: sombraTexto),
                  ),
                ),
                if (travada)
                  const Icon(Icons.lock_rounded, color: Colors.white70)
                else ...[
                  const Icon(Icons.star_rounded, color: Colors.white, size: 20),
                  Text(' $estrelas/${fases.length * 3}', style: estilo(16).copyWith(shadows: sombraTexto)),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
            child: LayoutBuilder(
              builder: (context, c) {
                final lado = ((c.maxWidth - 4 * 8) / 5).clamp(48.0, 92.0);
                return Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 10,
                  children: [
                    for (final f in fases)
                      _BotaoFase(
                        fase: f,
                        lado: lado,
                        estrelas: p.estrelas(f.numero),
                        liberada: f.numero <= p.faseLiberada,
                        atual: f.numero == p.faseLiberada,
                        salva: f.numero == p.partidaSalva?.fase,
                        onTap: () => onJogar(f),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BotaoFase extends StatefulWidget {
  const _BotaoFase({
    required this.fase,
    required this.lado,
    required this.estrelas,
    required this.liberada,
    required this.atual,
    this.salva = false,
    required this.onTap,
  });

  final Fase fase;
  final double lado;
  final int estrelas;
  final bool liberada;
  final bool atual;

  /// Tem partida pela metade salva nesta fase (tocar continua).
  final bool salva;
  final VoidCallback onTap;

  @override
  State<_BotaoFase> createState() => _BotaoFaseState();
}

class _BotaoFaseState extends State<_BotaoFase> with SingleTickerProviderStateMixin {
  late final _pulso = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void initState() {
    super.initState();
    if (widget.atual) _pulso.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.fase;
    final lado = widget.lado;
    final cores = !widget.liberada
        ? const [Color(0xFF6B6490), Color(0xFF423B6B)]
        : widget.atual
        ? const [Color(0xFF5BF08F), Color(0xFF14B86A)]
        : f.era.degrade;
    return Semantics(
      button: true,
      label: context.t.faseN(f.numero),
      child: GestureDetector(
        onTap: widget.liberada ? widget.onTap : null,
        child: SizedBox(
          width: lado,
          child: Column(
            children: [
              AnimatedBuilder(
                animation: _pulso,
                builder: (context, filho) => Transform.scale(scale: 1 + _pulso.value * 0.07, child: filho),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: lado * 0.86,
                      height: lado * 0.86,
                      decoration: BoxDecoration(
                        shape: f.chefe ? BoxShape.rectangle : BoxShape.circle,
                        borderRadius: f.chefe ? BorderRadius.circular(lado * 0.22) : null,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: cores,
                        ),
                        border: Border.all(
                          color: widget.atual ? Colors.white : Colors.white54,
                          width: widget.atual ? 3.5 : 2,
                        ),
                        boxShadow: [
                          const BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 4)),
                          if (widget.atual) const BoxShadow(color: Color(0x885BF08F), blurRadius: 16),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: !widget.liberada
                          ? Icon(Icons.lock_rounded, color: Colors.white60, size: lado * 0.36)
                          : f.chefe
                          ? Icon(Icons.castle_rounded, color: Colors.white, size: lado * 0.46, shadows: sombraTexto)
                          : FittedBox(
                              child: Text('${f.numero}', style: estilo(lado * 0.38).copyWith(shadows: sombraTexto)),
                            ),
                    ),
                    if (widget.salva)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          key: const ValueKey('faseSalva'),
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Cores.ouro,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(Icons.restore_rounded, size: lado * 0.22, color: const Color(0xFF4A2B00)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    Icon(
                      Icons.star_rounded,
                      size: lado * 0.22,
                      color: i < widget.estrelas ? Cores.ouro : Colors.white24,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
