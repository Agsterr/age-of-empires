import 'dart:math';

import 'package:material_ui/material_ui.dart';

enum Humor { feliz, uau, triste, piscando }

/// Leo, o leão conselheiro: ensina o jogo e dá conselhos. Desenhado em código (sem imagem para manter).
class Mascote extends StatelessWidget {
  const Mascote({super.key, this.tamanho = 90, this.humor = Humor.feliz});

  final double tamanho;
  final Humor humor;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamanho,
    child: CustomPaint(painter: PintorLeo(humor)),
  );
}

class PintorLeo extends CustomPainter {
  PintorLeo(this.humor);
  final Humor humor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s * 0.55);
    final r = s * 0.26;

    // Juba: estrela redonda de pontas grossas, em dois tons.
    Path juba(double raio, double ponta, int n, double giro) {
      final p = Path();
      for (var i = 0; i <= n * 2; i++) {
        final ang = giro + i * pi / n;
        final d = i.isEven ? raio + ponta : raio;
        final pt = c + Offset(cos(ang) * d, sin(ang) * d);
        i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
      }
      return p..close();
    }

    canvas.drawPath(
      juba(r * 1.42, r * 0.28, 12, 0).shift(Offset(0, s * 0.025)),
      Paint()..color = const Color(0x44000000),
    );
    canvas.drawPath(juba(r * 1.42, r * 0.28, 12, 0), Paint()..color = const Color(0xFFE2621B));
    canvas.drawPath(juba(r * 1.22, r * 0.22, 12, pi / 12), Paint()..color = const Color(0xFFFF8A2A));

    // Orelhas.
    for (final lado in [-1.0, 1.0]) {
      final o = c + Offset(lado * r * 0.72, -r * 0.78);
      canvas.drawCircle(o, r * 0.3, Paint()..color = const Color(0xFFFFC266));
      canvas.drawCircle(o, r * 0.16, Paint()..color = const Color(0xFFFF9C8A));
    }

    // Rosto.
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFC266));
    // Focinho claro.
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, r * 0.38), width: r * 1.15, height: r * 0.78),
      Paint()..color = const Color(0xFFFFE6B8),
    );

    // Bochechas.
    final bochecha = Paint()..color = const Color(0x55FF5A7A);
    for (final lado in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: c.translate(lado * r * 0.62, r * 0.25), width: r * 0.38, height: r * 0.22),
        bochecha,
      );
    }

    // Olhos.
    final olho = Paint()..color = const Color(0xFF3A1E0A);
    final brilho = Paint()..color = Colors.white;
    final linha = Paint()
      ..color = const Color(0xFF3A1E0A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.1
      ..strokeCap = StrokeCap.round;
    for (final lado in [-1.0, 1.0]) {
      final o = c + Offset(lado * r * 0.38, -r * 0.12);
      final fechado = (humor == Humor.piscando && lado > 0) || humor == Humor.triste;
      if (fechado) {
        final arco = Rect.fromCenter(center: o.translate(0, r * 0.04), width: r * 0.3, height: r * 0.2);
        canvas.drawArc(arco, humor == Humor.triste ? pi * 1.1 : 0.15, pi * 0.8, false, linha);
      } else {
        final tam = humor == Humor.uau ? r * 0.2 : r * 0.16;
        canvas.drawOval(Rect.fromCenter(center: o, width: tam * 1.6, height: tam * 2), olho);
        canvas.drawCircle(o.translate(-tam * 0.25, -tam * 0.4), tam * 0.38, brilho);
      }
    }

    // Nariz.
    final nariz = Path()
      ..moveTo(c.dx - r * 0.16, c.dy + r * 0.16)
      ..lineTo(c.dx + r * 0.16, c.dy + r * 0.16)
      ..quadraticBezierTo(c.dx + r * 0.1, c.dy + r * 0.32, c.dx, c.dy + r * 0.34)
      ..quadraticBezierTo(c.dx - r * 0.1, c.dy + r * 0.32, c.dx - r * 0.16, c.dy + r * 0.16)
      ..close();
    canvas.drawPath(nariz, Paint()..color = const Color(0xFF7A3B1A));

    // Boca.
    final boca = Paint()
      ..color = const Color(0xFF7A3B1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08
      ..strokeCap = StrokeCap.round;
    final b = c.translate(0, r * 0.42);
    switch (humor) {
      case Humor.uau:
        canvas.drawOval(
          Rect.fromCenter(center: b.translate(0, r * 0.12), width: r * 0.28, height: r * 0.32),
          Paint()..color = const Color(0xFF7A2B1A),
        );
      case Humor.triste:
        canvas.drawArc(
          Rect.fromCenter(center: b.translate(0, r * 0.22), width: r * 0.5, height: r * 0.26),
          pi * 1.15,
          pi * 0.7,
          false,
          boca,
        );
      case Humor.feliz || Humor.piscando:
        canvas.drawArc(
          Rect.fromCenter(center: b.translate(-r * 0.14, 0), width: r * 0.3, height: r * 0.3),
          0.2,
          pi * 0.8,
          false,
          boca,
        );
        canvas.drawArc(
          Rect.fromCenter(center: b.translate(r * 0.14, 0), width: r * 0.3, height: r * 0.3),
          0,
          pi * 0.8,
          false,
          boca,
        );
        // Língua.
        canvas.drawOval(
          Rect.fromCenter(center: b.translate(0, r * 0.17), width: r * 0.2, height: r * 0.14),
          Paint()..color = const Color(0xFFFF6B7F),
        );
    }

    // Coroa dourada com joias.
    final base = c.dy - r * 1.02;
    final largura = r * 1.25;
    final coroa = Path()
      ..moveTo(c.dx - largura / 2, base)
      ..lineTo(c.dx - largura / 2 - r * 0.06, base - r * 0.55)
      ..lineTo(c.dx - largura * 0.25, base - r * 0.28)
      ..lineTo(c.dx, base - r * 0.7)
      ..lineTo(c.dx + largura * 0.25, base - r * 0.28)
      ..lineTo(c.dx + largura / 2 + r * 0.06, base - r * 0.55)
      ..lineTo(c.dx + largura / 2, base)
      ..close();
    canvas.drawPath(coroa.shift(Offset(0, r * 0.06)), Paint()..color = const Color(0x55000000));
    canvas.drawPath(
      coroa,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF09A), Color(0xFFFFC83D), Color(0xFFE08A00)],
        ).createShader(Rect.fromLTWH(c.dx - largura / 2, base - r * 0.7, largura, r * 0.7)),
    );
    canvas.drawRect(
      Rect.fromLTWH(c.dx - largura / 2, base - r * 0.14, largura, r * 0.16),
      Paint()..color = const Color(0xFFE08A00),
    );
    canvas.drawCircle(Offset(c.dx, base - r * 0.08), r * 0.09, Paint()..color = const Color(0xFFFF3D5A));
    canvas.drawCircle(
      Offset(c.dx - largura * 0.3, base - r * 0.08),
      r * 0.06,
      Paint()..color = const Color(0xFF2EE6D6),
    );
    canvas.drawCircle(
      Offset(c.dx + largura * 0.3, base - r * 0.08),
      r * 0.06,
      Paint()..color = const Color(0xFF2EE6D6),
    );
    for (final pt in [
      Offset(c.dx, base - r * 0.7),
      Offset(c.dx - largura / 2 - r * 0.06, base - r * 0.55),
      Offset(c.dx + largura / 2 + r * 0.06, base - r * 0.55),
    ]) {
      canvas.drawCircle(pt, r * 0.07, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(PintorLeo old) => old.humor != humor;
}
