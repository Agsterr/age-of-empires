import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../jogo/fases.dart';
import '../jogo/regras.dart';
import '../l10n/l10n.dart';
import '../servicos/servicos.dart';
import '../tema.dart';
import '../widgets/botoes.dart';
import '../widgets/fundo.dart';
import '../widgets/mascote.dart';
import '../widgets/predios.dart';
import 'ajuda_tela.dart';
import 'livre_tela.dart';
import 'loja_tela.dart';
import 'mapa_tela.dart';
import 'partida_tela.dart';
import 'textos_do_jogo.dart';

class InicioTela extends StatefulWidget {
  const InicioTela({super.key, required this.servicos});

  final Servicos servicos;

  @override
  State<InicioTela> createState() => _InicioTelaState();
}

class _InicioTelaState extends State<InicioTela> {
  Servicos get s => widget.servicos;

  Future<void> _abrir(Widget tela) async {
    await Navigator.of(context).push(rota<void>(tela));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = s.progresso;
    final todas = p.faseLiberada > todasAsFases.length;
    final proxima = faseNumero(min(p.faseLiberada, todasAsFases.length));
    // Partida pela metade: o botão grande continua ela.
    final salva = p.partidaSalva;
    final continuar = salva != null && salva.fase <= todasAsFases.length ? faseNumero(salva.fase) : null;
    return Scaffold(
      body: FundoReino(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Row(
                  children: [
                    Selo(icone: Icons.star_rounded, valor: '${p.totalEstrelas}', cor: Cores.ouroEscuro),
                    const SizedBox(width: 8),
                    Selo(
                      icone: Icons.monetization_on_rounded,
                      valor: '${p.moedas}',
                      cor: const Color(0xFFF59E0B),
                      onTap: () => _abrir(LojaTela(servicos: s)),
                    ),
                    const Spacer(),
                    BotaoRedondo(icone: Icons.settings_rounded, dica: t.ajustes, onTap: _ajustes),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    // No tablet tudo cresce junto (até 1,5x); no celular fica no tamanho normal.
                    final k = (c.maxWidth / 440).clamp(1.0, 1.5);
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: c.maxHeight),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 440 * k),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  const Logo(),
                                  SizedBox(height: min(210 * k, c.maxHeight * 0.3), child: const _Cena()),
                                  BotaoGrande(
                                    key: const ValueKey('jogar'),
                                    texto: continuar != null ? t.continuarGrande : t.jogar,
                                    subtitulo: continuar != null
                                        ? '${t.faseN(continuar.numero)} · ${_relogio(salva!.tempo)}'
                                        : todas
                                        ? t.todasVencidas
                                        : '${t.faseN(proxima.numero)} · ${nomeDaEra(context, proxima.era)}',
                                    icone: continuar != null ? Icons.restore_rounded : Icons.play_arrow_rounded,
                                    altura: 76 * k,
                                    tamanhoTexto: 34 * k,
                                    cores: BotaoGrande.verde,
                                    corTexto: const Color(0xFF053B22),
                                    onTap: () => _abrir(
                                      continuar != null
                                          ? PartidaTela(servicos: s, fase: continuar)
                                          : todas
                                          ? MapaTela(servicos: s)
                                          : PartidaTela(servicos: s, fase: proxima),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  BotaoGrande(
                                    key: const ValueKey('modoLivre'),
                                    texto: t.modoLivreGrande,
                                    subtitulo: p.partidaLivre != null ? t.continuarGrande : t.modoLivreSub,
                                    icone: Icons.park_rounded,
                                    altura: 62 * k,
                                    tamanhoTexto: 24 * k,
                                    onTap: () => _abrir(LivreTela(servicos: s)),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: BotaoGrande(
                                          texto: t.fases,
                                          icone: Icons.map_rounded,
                                          altura: 56 * k,
                                          tamanhoTexto: 21 * k,
                                          cores: BotaoGrande.azul,
                                          corTexto: Colors.white,
                                          onTap: () => _abrir(MapaTela(servicos: s)),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: BotaoGrande(
                                          texto: t.tesouro,
                                          icone: Icons.diamond_rounded,
                                          altura: 56 * k,
                                          tamanhoTexto: 21 * k,
                                          cores: BotaoGrande.roxo,
                                          corTexto: Colors.white,
                                          onTap: () => _abrir(LojaTela(servicos: s)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  BotaoGrande(
                                    texto: t.comoJogar,
                                    icone: Icons.school_rounded,
                                    altura: 50 * k,
                                    tamanhoTexto: 20 * k,
                                    cores: BotaoGrande.rosa,
                                    corTexto: Colors.white,
                                    onTap: () => _abrir(AjudaTela(servicos: s)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              s.anuncios.banner(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _ajustes() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AjustesDialogo(servicos: s),
    );
    if (mounted) setState(() {});
  }
}

/// Idioma, vibração e rever o tutorial.
class AjustesDialogo extends StatefulWidget {
  const AjustesDialogo({super.key, required this.servicos});
  final Servicos servicos;

  @override
  State<AjustesDialogo> createState() => _AjustesDialogoState();
}

class _AjustesDialogoState extends State<AjustesDialogo> {
  Servicos get s => widget.servicos;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = s.progresso;
    final idiomas = <(String?, String)>[
      (null, t.idiomaAutomatico),
      ('pt', 'Português'),
      ('en', 'English'),
      ('es', 'Español'),
    ];
    return AlertDialog(
      title: Text(t.ajustes, style: estilo(26, cor: Cores.ouro)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.idioma, style: estilo(17)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (codigo, nome) in idiomas)
                  ChoiceChip(
                    label: Text(nome, style: estilo(15, peso: FontWeight.w600)),
                    selected: p.idioma == codigo,
                    onSelected: (_) async {
                      await s.trocarIdioma(codigo);
                      if (mounted) setState(() {});
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.vibracao, style: estilo(17)),
              value: p.vibrar,
              onChanged: (v) async {
                await p.setVibrar(v);
                if (mounted) setState(() {});
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.sons, style: estilo(17)),
              value: p.som,
              onChanged: (v) async {
                await p.setSom(v);
                if (mounted) setState(() {});
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.musica, style: estilo(17)),
              value: p.musica,
              onChanged: (v) async {
                await p.setMusica(v);
                if (mounted) setState(() {});
              },
            ),
            const SizedBox(height: 6),
            BotaoGrande(
              texto: t.reverTutorial,
              icone: Icons.school_rounded,
              altura: 46,
              tamanhoTexto: 17,
              cores: BotaoGrande.azul,
              corTexto: Colors.white,
              onTap: () async {
                await p.esquecerDicas();
                if (!context.mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.tutorialVolta)));
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.fechar, style: estilo(17, cor: Cores.ouro)),
        ),
      ],
    );
  }
}

/// "REINOS MAX" em letras grossas com degradê, contorno e uma coroa.
class Logo extends StatelessWidget {
  const Logo({super.key, this.escala = 1});
  final double escala;

  Widget _palavra(String texto, double tamanho, List<Color> cores) => Stack(
    children: [
      Text(
        texto,
        style: estilo(tamanho, altura: 1).copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = tamanho * 0.16
            ..strokeJoin = StrokeJoin.round
            ..color = const Color(0xFF1A1446),
          shadows: const [Shadow(color: Color(0xAA000000), offset: Offset(0, 5), blurRadius: 6)],
        ),
      ),
      ShaderMask(
        shaderCallback: (r) =>
            LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: cores).createShader(r),
        child: Text(texto, style: estilo(tamanho, altura: 1)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => FittedBox(
    child: Column(
      children: [
        Icon(Icons.workspace_premium_rounded, size: 44 * escala, color: Cores.ouro, shadows: sombraTexto),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: EdgeInsets.only(right: 44 * escala, bottom: 22 * escala),
              child: _palavra(context.t.logoReinos, 70 * escala, const [
                Color(0xFFFFF4B8),
                Cores.ouro,
                Color(0xFFFF8A1C),
              ]),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Transform.rotate(
                angle: -0.18,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10 * escala, vertical: 2 * escala),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Cores.rosa, Color(0xFFFF7A1C)]),
                    borderRadius: BorderRadius.circular(10 * escala),
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 6, offset: Offset(0, 3))],
                  ),
                  child: Text('MAX', style: estilo(26 * escala)),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Colina com o castelo azul, uma aldeia e o Leo acenando.
class _Cena extends StatefulWidget {
  const _Cena();

  @override
  State<_Cena> createState() => _CenaState();
}

class _CenaState extends State<_Cena> with SingleTickerProviderStateMixin {
  late final _balanco = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);

  @override
  void dispose() {
    _balanco.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final h = c.maxHeight;
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: CustomPaint(painter: _Colina())),
          Positioned(
            bottom: h * 0.06,
            right: c.maxWidth * 0.08,
            child: AnimatedBuilder(
              animation: _balanco,
              builder: (context, filho) => Transform.translate(
                offset: Offset(0, -_balanco.value * 6),
                child: Transform.rotate(angle: (_balanco.value - 0.5) * 0.1, child: filho),
              ),
              child: Mascote(tamanho: h * 0.62, humor: Humor.piscando),
            ),
          ),
        ],
      );
    },
  );
}

class _Colina extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final colina = Path()
      ..moveTo(0, h)
      ..quadraticBezierTo(w * 0.3, h * 0.45, w * 0.62, h * 0.72)
      ..quadraticBezierTo(w * 0.85, h * 0.82, w, h * 0.78)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      colina,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8BE36A), Color(0xFF2E8A3E)],
        ).createShader(Offset.zero & size),
    );
    final r = h * 0.3;
    pintarPredio(
      canvas,
      Rect.fromCenter(center: Offset(w * 0.56, h * 0.86), width: r * 0.9, height: r * 0.9),
      TipoPredio.fazenda,
      Lado.jogador,
      Era.medieval,
    );
    pintarCasa(canvas, Offset(w * 0.1, h * 0.92), r * 0.6, Lado.jogador, Era.medieval);
    pintarCastelo(canvas, Offset(w * 0.32, h * 0.5), r * 0.75, Lado.jogador, Era.medieval);
  }

  @override
  bool shouldRepaint(_Colina old) => false;
}

/// Tempo de jogo como 12:05.
String _relogio(double segundos) {
  final s = segundos.round();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}
