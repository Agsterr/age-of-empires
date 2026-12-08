import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../jogo/fases.dart';
import '../jogo/mapa.dart';
import '../tema.dart';

/// Desenha um território (chão, prédio e bandeira) com centro em [c] e raio [r].
/// A cor do dono aparece no anel do chão, nos telhados e na bandeira.
void pintarTerra(Canvas canvas, Offset c, double r, {required Tipo tipo, required Dono dono, required Era era}) {
  // Sombra e chão (uma "ilha" oval com anel na cor do dono).
  final chao = Rect.fromCenter(center: c.translate(0, r * 0.42), width: r * 2.1, height: r * 1.15);
  canvas.drawOval(chao.shift(Offset(0, r * 0.12)), Paint()..color = const Color(0x55000000));
  canvas.drawOval(chao, Paint()..color = dono.cor);
  canvas.drawOval(
    chao.deflate(r * 0.12),
    Paint()..shader = RadialGradient(colors: [era.chao[0], era.chao[1]]).createShader(chao),
  );
  switch (tipo) {
    case Tipo.aldeia:
      _casa(canvas, c.translate(-r * 0.36, r * 0.18), r * 0.5, dono, era);
      _casa(canvas, c.translate(r * 0.3, r * 0.05), r * 0.62, dono, era);
      _arvore(canvas, c.translate(r * 0.8, r * 0.42), r * 0.22, era);
    case Tipo.fazenda:
      _campo(canvas, c.translate(-r * 0.22, r * 0.42), r);
      _celeiro(canvas, c.translate(r * 0.42, r * 0.12), r * 0.55, dono, era);
    case Tipo.castelo:
      _castelo(canvas, c, r, dono, era);
  }
}

Color _parede(Era era) => switch (era) {
  Era.pedra => const Color(0xFFC9925A),
  Era.bronze => const Color(0xFFF0CC85),
  Era.medieval => const Color(0xFFF7EAD0),
  Era.imperial => const Color(0xFFE9EEF6),
};

Color _pedraCastelo(Era era) => switch (era) {
  Era.pedra => const Color(0xFFB59A7A),
  Era.bronze => const Color(0xFFE2B76A),
  Era.medieval => const Color(0xFFC3C6D6),
  Era.imperial => const Color(0xFFF1F4FA),
};

final _contorno = Paint()
  ..style = PaintingStyle.stroke
  ..color = const Color(0x66000000);

void _casa(Canvas canvas, Offset base, double t, Dono dono, Era era) {
  _contorno.strokeWidth = max(1, t * 0.06);
  final corpo = Rect.fromCenter(center: base.translate(0, -t * 0.28), width: t * 0.9, height: t * 0.62);
  if (era == Era.pedra) {
    // Cabana redonda de palha com o topo na cor do dono.
    final cabana = Rect.fromCenter(center: base.translate(0, -t * 0.32), width: t * 1.0, height: t * 0.95);
    final caminho = Path()..addArc(cabana, pi, pi);
    caminho.lineTo(cabana.left, cabana.center.dy);
    final telhado = Path()
      ..moveTo(cabana.left, cabana.center.dy)
      ..lineTo(cabana.right, cabana.center.dy)
      ..lineTo(base.dx + t * 0.5, base.dy)
      ..lineTo(base.dx - t * 0.5, base.dy)
      ..close();
    canvas.drawPath(telhado, Paint()..color = _parede(era));
    canvas.drawPath(telhado, _contorno);
    canvas.drawPath(caminho, Paint()..color = dono.cor);
    canvas.drawPath(caminho, _contorno);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: base.translate(0, -t * 0.12), width: t * 0.26, height: t * 0.3),
        Radius.circular(t * 0.13),
      ),
      Paint()..color = const Color(0xFF5A3418),
    );
    return;
  }
  canvas.drawRect(corpo, Paint()..color = _parede(era));
  canvas.drawRect(corpo, _contorno);
  final telhado = Path();
  if (era == Era.bronze) {
    // Telhado reto com beiral.
    telhado.addRect(Rect.fromLTWH(corpo.left - t * 0.08, corpo.top - t * 0.18, corpo.width + t * 0.16, t * 0.2));
  } else {
    telhado
      ..moveTo(corpo.left - t * 0.1, corpo.top + t * 0.02)
      ..lineTo(corpo.center.dx, corpo.top - t * (era == Era.imperial ? 0.32 : 0.45))
      ..lineTo(corpo.right + t * 0.1, corpo.top + t * 0.02)
      ..close();
  }
  canvas.drawPath(telhado, Paint()..color = dono.cor);
  canvas.drawPath(telhado, _contorno);
  // Porta e janela.
  canvas.drawRect(
    Rect.fromLTWH(corpo.center.dx - t * 0.1, corpo.bottom - t * 0.3, t * 0.2, t * 0.3),
    Paint()..color = const Color(0xFF6B3E1E),
  );
  canvas.drawRect(
    Rect.fromLTWH(corpo.left + t * 0.1, corpo.top + t * 0.12, t * 0.16, t * 0.14),
    Paint()..color = const Color(0xFFFFE27A),
  );
}

void _arvore(Canvas canvas, Offset base, double t, Era era) {
  canvas.drawRect(
    Rect.fromLTWH(base.dx - t * 0.12, base.dy - t * 0.5, t * 0.24, t * 0.5),
    Paint()..color = const Color(0xFF7A4A22),
  );
  final copa = era == Era.imperial
      ? const Color(0xFF2F8F6A)
      : (era == Era.bronze ? const Color(0xFF4CA83A) : const Color(0xFF1F8F45));
  canvas.drawCircle(base.translate(0, -t * 0.8), t * 0.55, Paint()..color = copa);
  canvas.drawCircle(
    base.translate(-t * 0.15, -t * 0.95),
    t * 0.22,
    Paint()..color = Colors.white.withValues(alpha: 0.25),
  );
  if (era == Era.imperial) canvas.drawCircle(base.translate(0, -t * 1.15), t * 0.3, Paint()..color = Colors.white);
}

void _campo(Canvas canvas, Offset c, double r) {
  final campo = RRect.fromRectAndRadius(
    Rect.fromCenter(center: c, width: r * 1.0, height: r * 0.62),
    Radius.circular(r * 0.12),
  );
  canvas.drawRRect(campo, Paint()..color = const Color(0xFFFFD34D));
  final risco = Paint()
    ..color = const Color(0xFFE0A21A)
    ..strokeWidth = max(1, r * 0.06)
    ..strokeCap = StrokeCap.round;
  for (var i = 0; i < 4; i++) {
    final y = campo.top + r * 0.1 + i * r * 0.14;
    canvas.drawLine(Offset(campo.left + r * 0.1, y), Offset(campo.right - r * 0.1, y), risco);
  }
  canvas.drawRRect(campo, _contorno..strokeWidth = max(1, r * 0.04));
}

void _celeiro(Canvas canvas, Offset base, double t, Dono dono, Era era) {
  _contorno.strokeWidth = max(1, t * 0.06);
  final corpo = Rect.fromCenter(center: base.translate(0, -t * 0.25), width: t * 0.95, height: t * 0.7);
  canvas.drawRect(corpo, Paint()..color = dono.cor);
  canvas.drawRect(corpo, _contorno);
  final telhado = Path()
    ..moveTo(corpo.left - t * 0.1, corpo.top + t * 0.04)
    ..lineTo(corpo.left + t * 0.12, corpo.top - t * 0.3)
    ..lineTo(corpo.right - t * 0.12, corpo.top - t * 0.3)
    ..lineTo(corpo.right + t * 0.1, corpo.top + t * 0.04)
    ..close();
  canvas.drawPath(telhado, Paint()..color = dono.corEscura);
  canvas.drawPath(telhado, _contorno);
  // Porta em X de celeiro.
  final porta = Rect.fromLTWH(corpo.center.dx - t * 0.18, corpo.bottom - t * 0.4, t * 0.36, t * 0.4);
  canvas.drawRect(porta, Paint()..color = Colors.white);
  final x = Paint()
    ..color = dono.cor
    ..strokeWidth = max(1, t * 0.06);
  canvas.drawLine(porta.topLeft, porta.bottomRight, x);
  canvas.drawLine(porta.topRight, porta.bottomLeft, x);
}

void _castelo(Canvas canvas, Offset c, double r, Dono dono, Era era) {
  final pedra = _pedraCastelo(era);
  final escura = Color.lerp(pedra, Colors.black, 0.25)!;
  _contorno.strokeWidth = max(1, r * 0.05);
  final chaoY = c.dy + r * 0.45;

  void torre(double cx, double largura, double altura, {bool bandeira = false}) {
    final corpo = Rect.fromLTWH(cx - largura / 2, chaoY - altura, largura, altura);
    canvas.drawRect(corpo, Paint()..color = pedra);
    canvas.drawRect(
      Rect.fromLTWH(corpo.right - largura * 0.25, corpo.top, largura * 0.25, altura),
      Paint()..color = escura.withValues(alpha: 0.35),
    );
    canvas.drawRect(corpo, _contorno);
    // Ameias.
    final ameia = largura / 5;
    for (var i = 0; i < 3; i++) {
      final a = Rect.fromLTWH(corpo.left + i * ameia * 2, corpo.top - ameia * 0.9, ameia, ameia * 0.9);
      canvas.drawRect(a, Paint()..color = pedra);
      canvas.drawRect(a, _contorno);
    }
    if (era == Era.imperial || era == Era.medieval) {
      // Telhado cônico na cor do dono.
      final cone = Path()
        ..moveTo(corpo.left - largura * 0.08, corpo.top - ameia * 0.9)
        ..lineTo(cx, corpo.top - ameia * 0.9 - largura * 0.9)
        ..lineTo(corpo.right + largura * 0.08, corpo.top - ameia * 0.9)
        ..close();
      canvas.drawPath(cone, Paint()..color = dono.cor);
      canvas.drawPath(cone, _contorno);
    }
    if (bandeira) {
      final topo = corpo.top - ameia * 0.9 - (era.index >= 2 ? largura * 0.9 : 0);
      final mastro = Offset(cx, topo);
      canvas.drawLine(
        mastro,
        mastro.translate(0, -r * 0.55),
        Paint()
          ..color = const Color(0xFF4A3420)
          ..strokeWidth = max(1.5, r * 0.06),
      );
      final pano = Path()
        ..moveTo(mastro.dx, mastro.dy - r * 0.55)
        ..quadraticBezierTo(mastro.dx + r * 0.25, mastro.dy - r * 0.6, mastro.dx + r * 0.5, mastro.dy - r * 0.48)
        ..lineTo(mastro.dx + r * 0.42, mastro.dy - r * 0.38)
        ..lineTo(mastro.dx + r * 0.5, mastro.dy - r * 0.27)
        ..quadraticBezierTo(mastro.dx + r * 0.25, mastro.dy - r * 0.36, mastro.dx, mastro.dy - r * 0.3)
        ..close();
      canvas.drawPath(pano, Paint()..color = dono.cor);
      canvas.drawPath(pano, _contorno);
    }
  }

  torre(c.dx - r * 0.62, r * 0.42, r * 0.95);
  torre(c.dx + r * 0.62, r * 0.42, r * 0.95);
  // Muralha do meio.
  final muro = Rect.fromLTWH(c.dx - r * 0.45, chaoY - r * 0.62, r * 0.9, r * 0.62);
  canvas.drawRect(muro, Paint()..color = pedra);
  canvas.drawRect(muro, _contorno);
  torre(c.dx, r * 0.5, r * 1.2, bandeira: true);
  // Portão.
  final portao = Path()
    ..moveTo(c.dx - r * 0.17, chaoY)
    ..lineTo(c.dx - r * 0.17, chaoY - r * 0.28)
    ..arcToPoint(Offset(c.dx + r * 0.17, chaoY - r * 0.28), radius: Radius.circular(r * 0.17))
    ..lineTo(c.dx + r * 0.17, chaoY)
    ..close();
  canvas.drawPath(portao, Paint()..color = const Color(0xFF5A3418));
  // Faixa na cor do dono acima do portão.
  canvas.drawRect(Rect.fromLTWH(c.dx - r * 0.25, chaoY - r * 0.72, r * 0.5, r * 0.12), Paint()..color = dono.cor);
}
