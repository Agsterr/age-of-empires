import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Fundo dos menus: céu real em roxo com estrelas piscando e montanhas com castelinhos.
class FundoReino extends StatefulWidget {
  const FundoReino({super.key, required this.child, this.montanhas = true});

  final Widget child;
  final bool montanhas;

  @override
  State<FundoReino> createState() => _FundoReinoState();
}

class _FundoReinoState extends State<FundoReino> with SingleTickerProviderStateMixin {
  late final _tempo = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  @override
  void dispose() {
    _tempo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _Ceu(_tempo, widget.montanhas), child: widget.child);
}

class _Ceu extends CustomPainter {
  _Ceu(this.tempo, this.montanhas) : super(repaint: tempo);
  final Animation<double> tempo;
  final bool montanhas;

  @override
  void paint(Canvas canvas, Size size) {
    final tudo = Offset.zero & size;
    canvas.drawRect(
      tudo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Cores.fundoEscuro, Cores.fundoMeio, Cores.fundoClaro, Color(0xFFFF7AB6)],
          stops: [0, 0.45, 0.8, 1],
        ).createShader(tudo),
    );
    // Estrelas piscando.
    final sorte = Random(7);
    for (var i = 0; i < 60; i++) {
      final o = Offset(sorte.nextDouble() * size.width, sorte.nextDouble() * size.height * 0.75);
      final fase = sorte.nextDouble();
      final brilho = (0.35 + 0.65 * (0.5 + 0.5 * sin((tempo.value + fase) * 2 * pi))).clamp(0.0, 1.0);
      final raio = 0.8 + sorte.nextDouble() * 1.8;
      canvas.drawCircle(o, raio, Paint()..color = Colors.white.withValues(alpha: brilho * 0.85));
    }
    // Lua.
    final lua = Offset(size.width * 0.84, size.height * 0.1);
    canvas.drawCircle(
      lua,
      26,
      Paint()
        ..color = const Color(0x33FFF3B0)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawCircle(lua, 18, Paint()..color = const Color(0xFFFFF3B0));
    canvas.drawCircle(lua.translate(7, -5), 15, Paint()..color = Cores.fundoEscuro);
    if (!montanhas) return;
    _montanha(canvas, size, 0.86, const Color(0xFF5B2FC4), 0.0);
    _montanha(canvas, size, 0.92, const Color(0xFF3F1F9A), 1.7);
  }

  void _montanha(Canvas canvas, Size size, double base, Color cor, double fase) {
    final h = size.height;
    final w = size.width;
    final caminho = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 8) {
      final y = h * base - (sin(x / w * 2 * pi * 1.3 + fase) * 0.5 + 0.5) * h * 0.06 - sin(x / w * 9 + fase) * 6;
      caminho.lineTo(x, y);
    }
    caminho
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(caminho, Paint()..color = cor);
  }

  @override
  bool shouldRepaint(_Ceu old) => false;
}
