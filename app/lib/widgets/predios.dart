import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../jogo/fases.dart';
import '../jogo/regras.dart';
import '../tema.dart';

Color _parede(Era era) => switch (era) {
  Era.pedra => const Color(0xFFC9925A),
  Era.bronze => const Color(0xFFF0CC85),
  Era.medieval => const Color(0xFFF7EAD0),
  Era.imperial => const Color(0xFFE9EEF6),
  Era.ouro => const Color(0xFFFFF0D2),
  Era.lendaria => const Color(0xFFF1E9FF),
  Era.moderna => const Color(0xFFEFF3F6),
};

Color _pedraCastelo(Era era) => switch (era) {
  Era.pedra => const Color(0xFFB59A7A),
  Era.bronze => const Color(0xFFE2B76A),
  Era.medieval => const Color(0xFFC3C6D6),
  Era.imperial => const Color(0xFFF1F4FA),
  Era.ouro => const Color(0xFFF0CD7E),
  Era.lendaria => const Color(0xFFD9CBF7),
  Era.moderna => const Color(0xFFCBD5DF),
};

final _contorno = Paint()
  ..style = PaintingStyle.stroke
  ..color = const Color(0x66000000);

void pintarCasa(Canvas canvas, Offset base, double t, Lado dono, Era era) {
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

void pintarCastelo(Canvas canvas, Offset c, double r, Lado dono, Era era) {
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
    if (era.index >= Era.medieval.index) {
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

/// Prédio ocupando [area] (as casas do mapa dele). [obra] < 1 desenha a construção subindo.
///
/// [melhorado]: tecnologia pesquisada (torre forte com bandeira dourada, muro de pedra em vez de paliçada).
void pintarPredio(
  Canvas canvas,
  Rect area,
  TipoPredio tipo,
  Lado dono,
  Era era, {
  double obra = 1,
  bool melhorado = false,
}) {
  final t = area.width;
  // Armadilhas ficam no chão, sem lote (e mais apagadas enquanto montam).
  if (armadilhas.contains(tipo)) {
    canvas.saveLayer(area.inflate(t), Paint()..color = Color.fromRGBO(0, 0, 0, obra < 1 ? 0.5 : 1));
    _armadilha(canvas, area, tipo, dono);
    canvas.restore();
    return;
  }
  // Chão do lote.
  final lote = RRect.fromRectAndRadius(area.deflate(t * 0.04), Radius.circular(t * 0.12));
  canvas.drawRRect(lote.shift(Offset(0, t * 0.03)), Paint()..color = const Color(0x33000000));
  if (tipo != TipoPredio.fazenda && tipo != TipoPredio.viveiro && tipo != TipoPredio.muro) {
    canvas.drawRRect(lote, Paint()..color = Color.lerp(_parede(era), const Color(0xFF8A6A45), 0.55)!);
    canvas.drawRRect(
      lote,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.5, t * 0.035)
        ..color = dono.cor.withValues(alpha: 0.9),
    );
  }
  if (obra < 1) {
    canvas.save();
    // Só a parte de baixo do prédio aparece (sobe com a obra).
    final h = area.height * 1.6;
    canvas.clipRect(Rect.fromLTRB(area.left - t, area.bottom - h * max(0.15, obra), area.right + t, area.bottom + t));
  }
  switch (tipo) {
    case TipoPredio.centro:
      pintarCastelo(canvas, area.center.translate(0, t * 0.02), t * 0.44, dono, era);
    case TipoPredio.casa:
      pintarCasa(canvas, Offset(area.center.dx, area.bottom - t * 0.16), t * 0.72, dono, era);
    case TipoPredio.fazenda:
      _fazenda(canvas, area, dono);
    case TipoPredio.quartel:
      _quartel(canvas, area, dono, era);
    case TipoPredio.torre:
      _torre(canvas, area, dono, era, forte: melhorado);
    case TipoPredio.viveiro:
      _viveiro(canvas, area, dono);
    case TipoPredio.mina:
      _mina(canvas, area, dono);
    case TipoPredio.mercado:
      _mercado(canvas, area, dono, era);
    case TipoPredio.muro:
      _muro(canvas, area, dono, pedra: melhorado);
    case TipoPredio.ferraria:
      _ferraria(canvas, area, dono, era);
    case TipoPredio.madeireira:
      _madeireira(canvas, area, dono);
    case TipoPredio.centroPesquisa:
      _centroPesquisa(canvas, area, dono, era);
    case TipoPredio.centroBatalha:
      _centroBatalha(canvas, area, dono);
    case TipoPredio.quartelGeneral:
      _quartelGeneral(canvas, area, dono, era);
    case TipoPredio.balista:
      _balista(canvas, area, dono, era, forte: melhorado);
    case TipoPredio.poco:
      _poco(canvas, area, dono, era);
    case TipoPredio.porto:
      _porto(canvas, area, dono, era);
    case TipoPredio.eolica:
      _eolica(canvas, area, dono);
    case TipoPredio.estacaoAgua:
      _estacaoAgua(canvas, area, dono);
    case TipoPredio.usinaSolar:
      _usinaSolar(canvas, area, dono);
    case TipoPredio.armadilha || TipoPredio.buraco || TipoPredio.fogo || TipoPredio.areia:
      break;
  }
  if (obra < 1) {
    canvas.restore();
    _andaime(canvas, area);
  }
}

void _fazenda(Canvas canvas, Rect area, Lado dono) {
  final t = area.width;
  final campo = RRect.fromRectAndRadius(area.deflate(t * 0.06), Radius.circular(t * 0.1));
  canvas.drawRRect(campo, Paint()..color = const Color(0xFF9C6B3E));
  final linha = Paint()
    ..color = const Color(0xFFFFD34D)
    ..strokeWidth = max(1.5, t * 0.07)
    ..strokeCap = StrokeCap.round;
  final verde = Paint()
    ..color = const Color(0xFF5BC236)
    ..strokeWidth = max(1.2, t * 0.05)
    ..strokeCap = StrokeCap.round;
  for (var i = 0; i < 4; i++) {
    final y = campo.top + t * 0.14 + i * t * 0.2;
    canvas.drawLine(Offset(campo.left + t * 0.1, y), Offset(campo.right - t * 0.1, y), i.isEven ? linha : verde);
  }
  canvas.drawRRect(
    campo,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.5, t * 0.04)
      ..color = dono.cor,
  );
  // Espantalho com a cor do dono.
  final e = Offset(campo.right - t * 0.18, campo.top + t * 0.2);
  final pau = Paint()
    ..color = const Color(0xFF5A3418)
    ..strokeWidth = max(1, t * 0.035);
  canvas.drawLine(e, e.translate(0, t * 0.28), pau);
  canvas.drawLine(e.translate(-t * 0.1, t * 0.08), e.translate(t * 0.1, t * 0.08), pau);
  canvas.drawCircle(e, t * 0.06, Paint()..color = dono.cor);
}

void _quartel(Canvas canvas, Rect area, Lado dono, Era era) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.03);
  final corpo = Rect.fromLTWH(area.left + t * 0.1, area.top + t * 0.38, t * 0.8, t * 0.5);
  canvas.drawRect(corpo, Paint()..color = _pedraCastelo(era));
  canvas.drawRect(corpo, _contorno);
  final telhado = Path()
    ..moveTo(corpo.left - t * 0.06, corpo.top + t * 0.02)
    ..lineTo(corpo.left + t * 0.12, corpo.top - t * 0.22)
    ..lineTo(corpo.right - t * 0.12, corpo.top - t * 0.22)
    ..lineTo(corpo.right + t * 0.06, corpo.top + t * 0.02)
    ..close();
  canvas.drawPath(telhado, Paint()..color = dono.cor);
  canvas.drawPath(telhado, _contorno);
  // Portão e escudo com espadas cruzadas.
  final porta = Rect.fromLTWH(corpo.center.dx - t * 0.12, corpo.bottom - t * 0.26, t * 0.24, t * 0.26);
  canvas.drawRRect(
    RRect.fromRectAndCorners(porta, topLeft: Radius.circular(t * 0.12), topRight: Radius.circular(t * 0.12)),
    Paint()..color = const Color(0xFF5A3418),
  );
  final escudo = Offset(corpo.center.dx, corpo.top - t * 0.04);
  canvas.drawCircle(escudo, t * 0.13, Paint()..color = Colors.white);
  canvas.drawCircle(escudo, t * 0.13, _contorno);
  final espada = Paint()
    ..color = const Color(0xFF6B7280)
    ..strokeWidth = max(1.2, t * 0.035)
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(escudo.translate(-t * 0.08, t * 0.08), escudo.translate(t * 0.08, -t * 0.08), espada);
  canvas.drawLine(escudo.translate(t * 0.08, t * 0.08), escudo.translate(-t * 0.08, -t * 0.08), espada);
  // Boneco de treino ao lado.
  final b = Offset(corpo.right - t * 0.02, corpo.bottom - t * 0.02);
  canvas.drawLine(
    b,
    b.translate(0, -t * 0.22),
    Paint()
      ..color = const Color(0xFF7A4A22)
      ..strokeWidth = max(1, t * 0.03),
  );
  canvas.drawCircle(b.translate(0, -t * 0.25), t * 0.05, Paint()..color = const Color(0xFFE8C07A));
}

void _torre(Canvas canvas, Rect area, Lado dono, Era era, {bool forte = false}) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.05);
  final pedra = _pedraCastelo(era);
  final corpo = Rect.fromLTWH(area.center.dx - t * 0.26, area.bottom - t * 1.25, t * 0.52, t * 1.15);
  canvas.drawRect(corpo, Paint()..color = pedra);
  canvas.drawRect(
    Rect.fromLTWH(corpo.right - t * 0.13, corpo.top, t * 0.13, corpo.height),
    Paint()..color = const Color(0x22000000),
  );
  canvas.drawRect(corpo, _contorno);
  final topo = Rect.fromLTWH(corpo.left - t * 0.08, corpo.top - t * 0.14, corpo.width + t * 0.16, t * 0.16);
  canvas.drawRect(topo, Paint()..color = pedra);
  canvas.drawRect(topo, _contorno);
  final cone = Path()
    ..moveTo(topo.left, topo.top)
    ..lineTo(topo.center.dx, topo.top - t * 0.42)
    ..lineTo(topo.right, topo.top)
    ..close();
  canvas.drawPath(cone, Paint()..color = dono.cor);
  canvas.drawPath(cone, _contorno);
  canvas.drawRect(
    Rect.fromLTWH(corpo.center.dx - t * 0.07, corpo.top + t * 0.25, t * 0.14, t * 0.2),
    Paint()..color = const Color(0xFF3A2A1A),
  );
  if (forte) {
    // Torre forte: faixa dourada e bandeirinha no topo.
    canvas.drawRect(
      Rect.fromLTWH(corpo.left, corpo.top + t * 0.58, corpo.width, t * 0.1),
      Paint()..color = const Color(0xFFFFC233),
    );
    final mastro = Offset(topo.center.dx, topo.top - t * 0.42);
    canvas.drawLine(
      mastro,
      mastro.translate(0, -t * 0.28),
      Paint()
        ..color = const Color(0xFF5A3418)
        ..strokeWidth = max(1, t * 0.04),
    );
    final bandeira = Path()
      ..moveTo(mastro.dx, mastro.dy - t * 0.28)
      ..lineTo(mastro.dx + t * 0.26, mastro.dy - t * 0.21)
      ..lineTo(mastro.dx, mastro.dy - t * 0.13)
      ..close();
    canvas.drawPath(bandeira, Paint()..color = const Color(0xFFFFC233));
  }
}

/// Balista: base de pedra baixa com uma besta gigante virada para a frente (contra catapultas).
void _balista(Canvas canvas, Rect area, Lado dono, Era era, {bool forte = false}) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.05);
  final pedra = _pedraCastelo(era);
  // Base.
  final base = Rect.fromLTWH(area.left + t * 0.08, area.bottom - t * 0.62, t * 0.84, t * 0.56);
  canvas.drawRect(base, Paint()..color = pedra);
  canvas.drawRect(Rect.fromLTWH(base.left, base.top, base.width, t * 0.1), Paint()..color = dono.cor);
  canvas.drawRect(
    Rect.fromLTWH(base.right - t * 0.16, base.top, t * 0.16, base.height),
    Paint()..color = const Color(0x22000000),
  );
  canvas.drawRect(base, _contorno);
  if (forte) {
    canvas.drawRect(
      Rect.fromLTWH(base.left, base.bottom - t * 0.16, base.width, t * 0.08),
      Paint()..color = const Color(0xFFFFC233),
    );
  }
  // Suporte de madeira.
  final madeira = Paint()..color = const Color(0xFF8B5A2B);
  final c = Offset(area.center.dx, base.top - t * 0.16);
  canvas.drawRect(Rect.fromCenter(center: c.translate(0, t * 0.09), width: t * 0.14, height: t * 0.2), madeira);
  // Trilho (corpo da besta) apontando para cima-frente.
  final trilho = RRect.fromRectAndRadius(
    Rect.fromCenter(center: c, width: t * 0.16, height: t * 0.62),
    Radius.circular(t * 0.04),
  );
  canvas.drawRRect(trilho, madeira);
  canvas.drawRRect(trilho, _contorno);
  // Arco.
  final arco = Path()
    ..moveTo(c.dx - t * 0.46, c.dy - t * 0.02)
    ..quadraticBezierTo(c.dx, c.dy - t * 0.5, c.dx + t * 0.46, c.dy - t * 0.02);
  canvas.drawPath(
    arco,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(2, t * 0.1)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF5A3418),
  );
  // Corda puxada e a flecha grande.
  final corda = Paint()
    ..color = Colors.white
    ..strokeWidth = max(1, t * 0.025);
  final puxada = c.translate(0, t * 0.16);
  canvas.drawLine(Offset(c.dx - t * 0.46, c.dy - t * 0.02), puxada, corda);
  canvas.drawLine(Offset(c.dx + t * 0.46, c.dy - t * 0.02), puxada, corda);
  canvas.drawLine(
    puxada,
    c.translate(0, -t * 0.38),
    Paint()
      ..color = const Color(0xFF3B2414)
      ..strokeWidth = max(1.5, t * 0.05),
  );
  final ponta = Path()
    ..moveTo(c.dx, c.dy - t * 0.5)
    ..lineTo(c.dx - t * 0.08, c.dy - t * 0.36)
    ..lineTo(c.dx + t * 0.08, c.dy - t * 0.36)
    ..close();
  canvas.drawPath(ponta, Paint()..color = const Color(0xFFB8C2D1));
  canvas.drawPath(ponta, _contorno);
}

/// Poço: mureta redonda de pedra com água, telhadinho de madeira e balde.
void _poco(Canvas canvas, Rect area, Lado dono, Era era) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.045);
  final pedra = _pedraCastelo(era);
  final c = Offset(area.center.dx, area.bottom - t * 0.3);
  // Mureta (vista de lado: um cilindro baixo).
  final boca = Rect.fromCenter(center: c, width: t * 0.78, height: t * 0.3);
  final corpo = Rect.fromLTRB(boca.left, c.dy, boca.right, c.dy + t * 0.22);
  canvas.drawRect(corpo, Paint()..color = pedra);
  canvas.drawOval(boca.translate(0, t * 0.22), Paint()..color = pedra);
  canvas.drawLine(corpo.bottomLeft, corpo.topLeft, _contorno);
  canvas.drawLine(corpo.bottomRight, corpo.topRight, _contorno);
  canvas.drawArc(boca.translate(0, t * 0.22), 0, pi, false, _contorno);
  canvas.drawOval(boca, Paint()..color = pedra);
  canvas.drawOval(boca.deflate(t * 0.07), Paint()..color = const Color(0xFF3FA9F5));
  canvas.drawOval(boca, _contorno);
  // Postes e telhadinho.
  final madeira = Paint()
    ..color = const Color(0xFF8B5A2B)
    ..strokeWidth = max(1.5, t * 0.06)
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(Offset(boca.left + t * 0.06, c.dy), Offset(boca.left + t * 0.06, area.top + t * 0.3), madeira);
  canvas.drawLine(Offset(boca.right - t * 0.06, c.dy), Offset(boca.right - t * 0.06, area.top + t * 0.3), madeira);
  final telhado = Path()
    ..moveTo(area.left + t * 0.02, area.top + t * 0.34)
    ..lineTo(area.center.dx, area.top + t * 0.08)
    ..lineTo(area.right - t * 0.02, area.top + t * 0.34)
    ..close();
  canvas.drawPath(telhado, Paint()..color = dono.cor);
  canvas.drawPath(telhado, _contorno);
  // Corda e balde.
  final corda = Paint()
    ..color = const Color(0xFF5A3418)
    ..strokeWidth = max(1, t * 0.02);
  canvas.drawLine(Offset(area.center.dx, area.top + t * 0.32), Offset(area.center.dx, c.dy - t * 0.14), corda);
  final balde = Rect.fromCenter(center: Offset(area.center.dx, c.dy - t * 0.1), width: t * 0.16, height: t * 0.12);
  canvas.drawRect(balde, Paint()..color = const Color(0xFFB8C2D1));
  canvas.drawRect(balde, _contorno);
}

/// Plantação de mudinhas de árvore em fileiras.
void _viveiro(Canvas canvas, Rect area, Lado dono) {
  final t = area.width;
  final campo = RRect.fromRectAndRadius(area.deflate(t * 0.06), Radius.circular(t * 0.1));
  canvas.drawRRect(campo, Paint()..color = const Color(0xFF7A5232));
  final tronco = Paint()
    ..color = const Color(0xFF5A3418)
    ..strokeWidth = max(1, t * 0.03);
  for (var i = 0; i < 3; i++) {
    for (var j = 0; j < 3; j++) {
      final b = Offset(campo.left + t * (0.18 + i * 0.27), campo.top + t * (0.3 + j * 0.25));
      final g = 0.06 + ((i + j) % 3) * 0.02;
      canvas.drawLine(b, b.translate(0, -t * 0.08), tronco);
      canvas.drawCircle(b.translate(0, -t * 0.12), t * g, Paint()..color = const Color(0xFF3FAE4F));
      canvas.drawCircle(b.translate(-t * 0.02, -t * 0.14), t * g * 0.45, Paint()..color = const Color(0xFF8BE07A));
    }
  }
  canvas.drawRRect(
    campo,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.5, t * 0.04)
      ..color = dono.cor,
  );
}

/// Entrada de mina com vigas de madeira e um carrinho de ouro.
void _mina(Canvas canvas, Rect area, Lado dono) {
  final t = area.width;
  final c = area.center;
  final morro = Path()
    ..moveTo(area.left + t * 0.04, area.bottom - t * 0.1)
    ..quadraticBezierTo(c.dx, area.top - t * 0.3, area.right - t * 0.04, area.bottom - t * 0.1)
    ..close();
  canvas.drawPath(morro, Paint()..color = const Color(0xFF8E8A9A));
  _contorno.strokeWidth = max(1, t * 0.04);
  canvas.drawPath(morro, _contorno);
  final boca = Rect.fromLTWH(c.dx - t * 0.2, c.dy - t * 0.08, t * 0.4, t * 0.38);
  canvas.drawRRect(
    RRect.fromRectAndCorners(boca, topLeft: Radius.circular(t * 0.2), topRight: Radius.circular(t * 0.2)),
    Paint()..color = const Color(0xFF241A14),
  );
  final viga = Paint()
    ..color = const Color(0xFFB07A3E)
    ..strokeWidth = max(1.5, t * 0.07)
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(boca.bottomLeft, boca.topLeft.translate(0, t * 0.06), viga);
  canvas.drawLine(boca.bottomRight, boca.topRight.translate(0, t * 0.06), viga);
  canvas.drawLine(boca.topLeft.translate(-t * 0.04, t * 0.06), boca.topRight.translate(t * 0.04, t * 0.06), viga);
  // Pepitas e bandeirinha do dono.
  for (final (dx, dy) in [(-0.3, 0.32), (0.28, 0.3), (0.33, 0.2)]) {
    canvas.drawCircle(c.translate(t * dx, t * dy), t * 0.07, Paint()..color = const Color(0xFFFFC233));
  }
  final mastro = Offset(area.left + t * 0.22, area.top + t * 0.12);
  canvas.drawLine(
    mastro,
    mastro.translate(0, t * 0.3),
    Paint()
      ..color = const Color(0xFF5A3418)
      ..strokeWidth = max(1, t * 0.04),
  );
  canvas.drawRect(Rect.fromLTWH(mastro.dx, mastro.dy, t * 0.2, t * 0.12), Paint()..color = dono.cor);
}

/// Barraca de feira com toldo listrado e caixotes.
void _mercado(Canvas canvas, Rect area, Lado dono, Era era) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.025);
  final balcao = Rect.fromLTWH(area.left + t * 0.12, area.top + t * 0.52, t * 0.76, t * 0.3);
  canvas.drawRect(balcao, Paint()..color = const Color(0xFFC98A4B));
  canvas.drawRect(balcao, _contorno);
  final pau = Paint()
    ..color = const Color(0xFF7A4A22)
    ..strokeWidth = max(1.2, t * 0.03);
  canvas.drawLine(Offset(balcao.left + t * 0.03, balcao.top), Offset(balcao.left + t * 0.03, area.top + t * 0.3), pau);
  canvas.drawLine(
    Offset(balcao.right - t * 0.03, balcao.top),
    Offset(balcao.right - t * 0.03, area.top + t * 0.3),
    pau,
  );
  // Toldo listrado (cor do dono e branco).
  final toldo = Rect.fromLTWH(area.left + t * 0.06, area.top + t * 0.14, t * 0.88, t * 0.2);
  for (var i = 0; i < 6; i++) {
    final faixa = Path()
      ..moveTo(toldo.left + toldo.width * i / 6, toldo.top)
      ..lineTo(toldo.left + toldo.width * (i + 1) / 6, toldo.top)
      ..lineTo(toldo.left + toldo.width * (i + 1) / 6, toldo.bottom)
      ..quadraticBezierTo(
        toldo.left + toldo.width * (i + 0.5) / 6,
        toldo.bottom + t * 0.06,
        toldo.left + toldo.width * i / 6,
        toldo.bottom,
      )
      ..close();
    canvas.drawPath(faixa, Paint()..color = i.isEven ? dono.cor : Colors.white);
  }
  canvas.drawRect(toldo, _contorno);
  // Mercadorias: frutas, toras e ouro.
  canvas.drawCircle(
    Offset(balcao.left + t * 0.15, balcao.top - t * 0.04),
    t * 0.06,
    Paint()..color = const Color(0xFFE53950),
  );
  canvas.drawCircle(
    Offset(balcao.left + t * 0.25, balcao.top - t * 0.05),
    t * 0.06,
    Paint()..color = const Color(0xFFFF9F1C),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(balcao.center.dx - t * 0.1, balcao.top - t * 0.1, t * 0.2, t * 0.08),
      Radius.circular(t * 0.04),
    ),
    Paint()..color = const Color(0xFF9C6B3E),
  );
  canvas.drawCircle(
    Offset(balcao.right - t * 0.18, balcao.top - t * 0.05),
    t * 0.065,
    Paint()..color = const Color(0xFFFFC233),
  );
}

/// Pedaço de muro: paliçada de estacas ou (com a tecnologia) blocos de pedra com ameias.
void _muro(Canvas canvas, Rect area, Lado dono, {bool pedra = false}) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.05);
  if (pedra) {
    final bloco = Rect.fromLTWH(area.left, area.top + t * 0.12, t, t * 0.82);
    canvas.drawRect(bloco, Paint()..color = const Color(0xFFB9B3C4));
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(area.left + t * (0.04 + i * 0.34), area.top - t * 0.04, t * 0.24, t * 0.18),
        Paint()..color = const Color(0xFFB9B3C4),
      );
    }
    final junta = Paint()
      ..color = const Color(0x55000000)
      ..strokeWidth = max(1, t * 0.03);
    canvas.drawLine(Offset(bloco.left, bloco.top + t * 0.4), Offset(bloco.right, bloco.top + t * 0.4), junta);
    canvas.drawLine(Offset(bloco.center.dx, bloco.top), Offset(bloco.center.dx, bloco.top + t * 0.4), junta);
    canvas.drawRect(bloco, _contorno);
  } else {
    for (var i = 0; i < 4; i++) {
      final x = area.left + t * (0.02 + i * 0.245);
      final estaca = Path()
        ..moveTo(x, area.bottom - t * 0.06)
        ..lineTo(x, area.top + t * 0.14)
        ..lineTo(x + t * 0.11, area.top)
        ..lineTo(x + t * 0.22, area.top + t * 0.14)
        ..lineTo(x + t * 0.22, area.bottom - t * 0.06)
        ..close();
      canvas.drawPath(estaca, Paint()..color = i.isEven ? const Color(0xFFB07A3E) : const Color(0xFF9C6B3E));
      canvas.drawPath(estaca, _contorno);
    }
  }
  // Faixa na cor do dono.
  canvas.drawRect(Rect.fromLTWH(area.left, area.top + t * 0.55, t, t * 0.12), Paint()..color = dono.cor);
}

/// Forja: casa de pedra com chaminé fumegando e uma bigorna na frente.
void _ferraria(Canvas canvas, Rect area, Lado dono, Era era) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.025);
  final corpo = Rect.fromLTWH(area.left + t * 0.1, area.top + t * 0.4, t * 0.62, t * 0.46);
  canvas.drawRect(corpo, Paint()..color = _pedraCastelo(era));
  canvas.drawRect(corpo, _contorno);
  final telhado = Path()
    ..moveTo(corpo.left - t * 0.05, corpo.top + t * 0.02)
    ..lineTo(corpo.center.dx, corpo.top - t * 0.24)
    ..lineTo(corpo.right + t * 0.05, corpo.top + t * 0.02)
    ..close();
  canvas.drawPath(telhado, Paint()..color = dono.cor);
  canvas.drawPath(telhado, _contorno);
  final chamine = Rect.fromLTWH(corpo.right - t * 0.18, corpo.top - t * 0.32, t * 0.12, t * 0.3);
  canvas.drawRect(chamine, Paint()..color = const Color(0xFF8A6A55));
  canvas.drawRect(chamine, _contorno);
  for (final (dx, dy, r) in [(0.0, -0.08, 0.07), (0.06, -0.18, 0.09), (0.02, -0.3, 0.11)]) {
    canvas.drawCircle(
      Offset(chamine.center.dx + t * dx, chamine.top + t * dy),
      t * r,
      Paint()..color = const Color(0x99E8E4F0),
    );
  }
  // Fogo da forja na porta.
  final porta = Rect.fromLTWH(corpo.left + t * 0.12, corpo.bottom - t * 0.26, t * 0.2, t * 0.26);
  canvas.drawRect(porta, Paint()..color = const Color(0xFF3A2414));
  canvas.drawCircle(porta.center.translate(0, t * 0.05), t * 0.07, Paint()..color = const Color(0xFFFF7A1C));
  canvas.drawCircle(porta.center.translate(0, t * 0.06), t * 0.035, Paint()..color = const Color(0xFFFFE066));
  // Bigorna.
  final b = Offset(area.right - t * 0.16, area.bottom - t * 0.16);
  final bigorna = Path()
    ..moveTo(b.dx - t * 0.13, b.dy - t * 0.12)
    ..lineTo(b.dx + t * 0.13, b.dy - t * 0.12)
    ..lineTo(b.dx + t * 0.06, b.dy - t * 0.05)
    ..lineTo(b.dx + t * 0.06, b.dy)
    ..lineTo(b.dx - t * 0.06, b.dy)
    ..lineTo(b.dx - t * 0.06, b.dy - t * 0.05)
    ..close();
  canvas.drawPath(bigorna, Paint()..color = const Color(0xFF4B5563));
}

/// Madeireira: telheiro aberto com pilha de toras e um machado.
void _madeireira(Canvas canvas, Rect area, Lado dono) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.025);
  final pau = Paint()
    ..color = const Color(0xFF7A4A22)
    ..strokeWidth = max(1.5, t * 0.045);
  final esq = area.left + t * 0.14, dir = area.right - t * 0.14, topo = area.top + t * 0.3;
  canvas.drawLine(Offset(esq, area.bottom - t * 0.12), Offset(esq, topo), pau);
  canvas.drawLine(Offset(dir, area.bottom - t * 0.12), Offset(dir, topo), pau);
  final telhado = Path()
    ..moveTo(esq - t * 0.08, topo + t * 0.04)
    ..lineTo(area.center.dx, topo - t * 0.2)
    ..lineTo(dir + t * 0.08, topo + t * 0.04)
    ..close();
  canvas.drawPath(telhado, Paint()..color = dono.cor);
  canvas.drawPath(telhado, _contorno);
  // Toras empilhadas (pontas redondas).
  for (var fila = 0; fila < 3; fila++) {
    for (var i = 0; i < 3 - fila; i++) {
      final c = Offset(area.center.dx + t * ((i - (2 - fila) / 2) * 0.17), area.bottom - t * (0.2 + fila * 0.14));
      canvas.drawCircle(c, t * 0.08, Paint()..color = const Color(0xFFC98A4B));
      canvas.drawCircle(c, t * 0.04, Paint()..color = const Color(0xFFE8C07A));
      canvas.drawCircle(
        c,
        t * 0.08,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(1, t * 0.02)
          ..color = const Color(0xFF7A4A22),
      );
    }
  }
}

void _andaime(Canvas canvas, Rect area) {
  final t = area.width;
  final madeira = Paint()
    ..color = const Color(0xFFB07A3E)
    ..strokeWidth = max(1.2, t * 0.035)
    ..strokeCap = StrokeCap.round;
  final r = area.deflate(t * 0.1);
  canvas.drawLine(r.bottomLeft, r.topLeft.translate(0, t * 0.1), madeira);
  canvas.drawLine(r.bottomRight, r.topRight.translate(0, t * 0.1), madeira);
  canvas.drawLine(r.centerLeft, r.centerRight, madeira);
  canvas.drawLine(r.bottomLeft, r.centerRight, madeira);
}

/// Centro de pesquisa: prédio de pedra com cúpula de observatório, luneta e livro aberto na frente.
void _centroPesquisa(Canvas canvas, Rect area, Lado dono, Era era) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.025);
  final corpo = Rect.fromLTWH(area.left + t * 0.14, area.top + t * 0.42, t * 0.72, t * 0.44);
  canvas.drawRect(corpo, Paint()..color = _pedraCastelo(era));
  canvas.drawRect(corpo, _contorno);
  // Colunas.
  for (var i = 0; i < 4; i++) {
    final x = corpo.left + t * (0.08 + i * 0.18);
    canvas.drawRect(
      Rect.fromLTWH(x, corpo.top + t * 0.06, t * 0.06, t * 0.3),
      Paint()..color = const Color(0x33000000),
    );
  }
  // Cúpula na cor do dono com a fenda da luneta.
  final cupula = Rect.fromCenter(center: Offset(corpo.center.dx, corpo.top), width: t * 0.56, height: t * 0.56);
  canvas.drawArc(cupula, pi, pi, true, Paint()..color = dono.cor);
  canvas.drawArc(cupula, pi, pi, true, _contorno);
  canvas.drawRect(
    Rect.fromLTWH(corpo.center.dx - t * 0.04, cupula.top + t * 0.04, t * 0.08, t * 0.22),
    Paint()..color = const Color(0xFF2A2350),
  );
  final luneta = Paint()
    ..color = const Color(0xFFFFC233)
    ..strokeWidth = max(1.5, t * 0.06)
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(
    Offset(corpo.center.dx, cupula.top + t * 0.12),
    Offset(corpo.center.dx + t * 0.2, cupula.top - t * 0.06),
    luneta,
  );
  // Livro aberto na porta.
  final livro = Offset(corpo.center.dx, corpo.bottom - t * 0.1);
  for (final lado in [-1.0, 1.0]) {
    final pagina = Path()
      ..moveTo(livro.dx, livro.dy)
      ..lineTo(livro.dx + lado * t * 0.14, livro.dy - t * 0.04)
      ..lineTo(livro.dx + lado * t * 0.14, livro.dy - t * 0.16)
      ..lineTo(livro.dx, livro.dy - t * 0.12)
      ..close();
    canvas.drawPath(pagina, Paint()..color = Colors.white);
    canvas.drawPath(pagina, _contorno);
  }
}

/// Centro de batalha: arena cercada com boneco de treino, alvo de flechas e bandeira com espadas cruzadas.
void _centroBatalha(Canvas canvas, Rect area, Lado dono) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.025);
  final arena = Rect.fromLTWH(area.left + t * 0.08, area.top + t * 0.3, t * 0.84, t * 0.6);
  canvas.drawOval(arena, Paint()..color = const Color(0xFFE2C084));
  canvas.drawOval(
    arena,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(2, t * 0.06)
      ..color = const Color(0xFF9C6B3E),
  );
  // Alvo de flechas.
  final alvo = Offset(arena.left + t * 0.22, arena.center.dy - t * 0.02);
  for (final (r, cor) in [(0.13, Colors.white), (0.09, const Color(0xFFE53950)), (0.04, Colors.white)]) {
    canvas.drawCircle(alvo, t * r, Paint()..color = cor);
  }
  canvas.drawCircle(alvo, t * 0.13, _contorno);
  // Boneco de palha.
  final b = Offset(arena.right - t * 0.24, arena.center.dy + t * 0.1);
  final palha = Paint()
    ..color = const Color(0xFFD9A441)
    ..strokeWidth = max(1.5, t * 0.05)
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(b, b.translate(0, -t * 0.3), palha);
  canvas.drawLine(b.translate(-t * 0.12, -t * 0.2), b.translate(t * 0.12, -t * 0.2), palha);
  canvas.drawCircle(b.translate(0, -t * 0.36), t * 0.07, Paint()..color = const Color(0xFFD9A441));
  // Mastro com bandeira e espadas cruzadas.
  final m = Offset(area.center.dx, area.top + t * 0.04);
  canvas.drawLine(
    m,
    m.translate(0, t * 0.5),
    Paint()
      ..color = const Color(0xFF5A3418)
      ..strokeWidth = max(1.2, t * 0.04),
  );
  final bandeira = Rect.fromLTWH(m.dx, m.dy, t * 0.3, t * 0.2);
  canvas.drawRect(bandeira, Paint()..color = dono.cor);
  canvas.drawRect(bandeira, _contorno);
  final espada = Paint()
    ..color = Colors.white
    ..strokeWidth = max(1, t * 0.025)
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(
    bandeira.topLeft.translate(t * 0.06, t * 0.04),
    bandeira.bottomRight.translate(-t * 0.06, -t * 0.04),
    espada,
  );
  canvas.drawLine(
    bandeira.bottomLeft.translate(t * 0.06, -t * 0.04),
    bandeira.topRight.translate(-t * 0.06, t * 0.04),
    espada,
  );
}

/// Quartel General: fortaleza de pedra baixa com portão grande, ameias, escudo com espadas e bandeira.
void _quartelGeneral(Canvas canvas, Rect area, Lado dono, Era era) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.025);
  final pedra = Paint()..color = const Color(0xFF8E97A8);
  final escura = Paint()..color = const Color(0xFF6B7385);
  // Sombra no chão.
  canvas.drawOval(
    Rect.fromCenter(center: Offset(area.center.dx, area.bottom - t * 0.06), width: t * 0.96, height: t * 0.2),
    Paint()..color = Colors.black26,
  );
  // Corpo.
  final corpo = RRect.fromRectAndRadius(
    Rect.fromLTRB(area.left + t * 0.06, area.top + t * 0.36, area.right - t * 0.06, area.bottom - t * 0.06),
    Radius.circular(t * 0.05),
  );
  canvas.drawRRect(corpo, pedra);
  // Pedras.
  final linha = Paint()
    ..color = escura.color
    ..strokeWidth = max(1, t * 0.015);
  for (var i = 1; i < 4; i++) {
    final y = corpo.top + corpo.height * i / 4;
    canvas.drawLine(Offset(corpo.left, y), Offset(corpo.right, y), linha);
  }
  // Ameias.
  final n = 6;
  final w = corpo.width / (n * 2 - 1);
  for (var i = 0; i < n; i++) {
    final r = Rect.fromLTWH(corpo.left + i * 2 * w, corpo.top - t * 0.09, w, t * 0.1);
    canvas.drawRect(r, pedra);
    canvas.drawRect(r, _contorno);
  }
  canvas.drawRRect(corpo, _contorno);
  // Faixa da cor do dono.
  final faixa = Rect.fromLTWH(corpo.left, corpo.top + t * 0.03, corpo.width, t * 0.07);
  canvas.drawRect(faixa, Paint()..color = dono.cor);
  // Portão grande (por onde os soldados entram).
  final portao = Rect.fromCenter(
    center: Offset(area.center.dx, corpo.bottom - t * 0.13),
    width: t * 0.34,
    height: t * 0.26,
  );
  final arco = Path()
    ..moveTo(portao.left, portao.bottom)
    ..lineTo(portao.left, portao.top + portao.width / 2)
    ..arcToPoint(Offset(portao.right, portao.top + portao.width / 2), radius: Radius.circular(portao.width / 2))
    ..lineTo(portao.right, portao.bottom)
    ..close();
  canvas.drawPath(arco, Paint()..color = const Color(0xFF3B2414));
  final grade = Paint()
    ..color = const Color(0xFF8B6A44)
    ..strokeWidth = max(1, t * 0.015);
  for (var i = 1; i < 4; i++) {
    final x = portao.left + portao.width * i / 4;
    canvas.drawLine(Offset(x, portao.top + t * 0.04), Offset(x, portao.bottom), grade);
  }
  canvas.drawPath(arco, _contorno);
  // Escudo com espadas cruzadas em cima do portão.
  final e = Offset(area.center.dx, portao.top - t * 0.1);
  final escudo = Path()
    ..moveTo(e.dx - t * 0.1, e.dy - t * 0.08)
    ..lineTo(e.dx + t * 0.1, e.dy - t * 0.08)
    ..lineTo(e.dx + t * 0.1, e.dy + t * 0.02)
    ..quadraticBezierTo(e.dx + t * 0.08, e.dy + t * 0.1, e.dx, e.dy + t * 0.13)
    ..quadraticBezierTo(e.dx - t * 0.08, e.dy + t * 0.1, e.dx - t * 0.1, e.dy + t * 0.02)
    ..close();
  canvas.drawPath(escudo, Paint()..color = const Color(0xFFFFC83D));
  canvas.drawPath(escudo, _contorno);
  final espada = Paint()
    ..color = Colors.white
    ..strokeWidth = max(1, t * 0.025)
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(e.translate(-t * 0.06, -t * 0.05), e.translate(t * 0.06, t * 0.07), espada);
  canvas.drawLine(e.translate(t * 0.06, -t * 0.05), e.translate(-t * 0.06, t * 0.07), espada);
  // Mastro com a bandeira.
  final m = Offset(corpo.right - t * 0.14, area.top + t * 0.04);
  canvas.drawLine(
    m,
    m.translate(0, t * 0.26),
    Paint()
      ..color = const Color(0xFF5A3418)
      ..strokeWidth = max(1.2, t * 0.035),
  );
  final bandeira = Path()
    ..moveTo(m.dx, m.dy)
    ..lineTo(m.dx - t * 0.22, m.dy + t * 0.06)
    ..lineTo(m.dx, m.dy + t * 0.12)
    ..close();
  canvas.drawPath(bandeira, Paint()..color = dono.cor);
  canvas.drawPath(bandeira, _contorno);
}

/// Armadilhas no chão: estacas, buraco coberto de folhas, barril de fogo e areia movediça.
void _armadilha(Canvas canvas, Rect area, TipoPredio tipo, Lado dono) {
  final t = area.width;
  final c = area.center;
  final marca = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = max(1, t * 0.04)
    ..color = dono.cor.withValues(alpha: 0.7);
  switch (tipo) {
    case TipoPredio.armadilha:
      canvas.drawOval(
        Rect.fromCenter(center: c, width: t * 0.86, height: t * 0.6),
        Paint()..color = const Color(0xFF6B4A2B),
      );
      final estaca = Paint()..color = const Color(0xFFE8D2A6);
      for (final (dx, dy) in [(-0.22, 0.05), (0.0, -0.06), (0.22, 0.05), (-0.1, 0.14), (0.12, 0.14)]) {
        final base = c.translate(t * dx, t * dy);
        final ponta = Path()
          ..moveTo(base.dx - t * 0.06, base.dy)
          ..lineTo(base.dx, base.dy - t * 0.22)
          ..lineTo(base.dx + t * 0.06, base.dy)
          ..close();
        canvas.drawPath(ponta, estaca);
      }
      canvas.drawOval(Rect.fromCenter(center: c, width: t * 0.86, height: t * 0.6), marca);
    case TipoPredio.buraco:
      canvas.drawOval(
        Rect.fromCenter(center: c, width: t * 0.84, height: t * 0.62),
        Paint()..color = const Color(0xFF2A1A10),
      );
      for (final (dx, dy, cor) in [
        (-0.18, -0.08, const Color(0xFF6FBF4A)),
        (0.16, -0.04, const Color(0xFF8BD45A)),
        (-0.02, 0.1, const Color(0xFF4E9A3A)),
        (0.2, 0.12, const Color(0xFFB7D96A)),
      ]) {
        canvas.drawOval(
          Rect.fromCenter(center: c.translate(t * dx, t * dy), width: t * 0.34, height: t * 0.18),
          Paint()..color = cor,
        );
      }
      canvas.drawOval(Rect.fromCenter(center: c, width: t * 0.84, height: t * 0.62), marca);
    case TipoPredio.fogo:
      final barril = Rect.fromCenter(center: c.translate(0, t * 0.05), width: t * 0.46, height: t * 0.56);
      canvas.drawRRect(
        RRect.fromRectAndRadius(barril, Radius.circular(t * 0.12)),
        Paint()..color = const Color(0xFF8A4B22),
      );
      for (final y in [barril.top + t * 0.12, barril.bottom - t * 0.12]) {
        canvas.drawLine(
          Offset(barril.left, y),
          Offset(barril.right, y),
          Paint()
            ..color = const Color(0xFF3A2414)
            ..strokeWidth = max(1, t * 0.04),
        );
      }
      // Gota de óleo e a chama de aviso.
      canvas.drawCircle(barril.center, t * 0.08, Paint()..color = const Color(0xFFFF7A1C));
      canvas.drawCircle(barril.center, t * 0.04, Paint()..color = const Color(0xFFFFE066));
      canvas.drawRRect(RRect.fromRectAndRadius(barril, Radius.circular(t * 0.12)), marca);
    case TipoPredio.areia:
      final poca = Rect.fromCenter(center: c, width: t * 0.94, height: t * 0.8);
      canvas.drawOval(poca, Paint()..color = const Color(0xFFC9A15E));
      final giro = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1, t * 0.025)
        ..color = const Color(0xFF8A6A35);
      for (var i = 1; i <= 3; i++) {
        canvas.drawArc(
          Rect.fromCenter(center: c, width: poca.width * i / 3.4, height: poca.height * i / 3.4),
          i * 1.3,
          pi * 1.3,
          false,
          giro,
        );
      }
      canvas.drawOval(poca, marca);
    default:
      break;
  }
}

/// Porto: cais de tábuas sobre estacas, um galpão com telhado na cor do reino e um guindaste.
void _porto(Canvas canvas, Rect area, Lado dono, Era era) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.022);
  final madeira = Paint()..color = const Color(0xFFA0642E);
  final escura = Paint()
    ..color = const Color(0xFF6B3E18)
    ..strokeWidth = max(1, t * 0.02);
  // Cais.
  final cais = Rect.fromLTRB(area.left + t * 0.04, area.top + t * 0.55, area.right - t * 0.04, area.bottom - t * 0.1);
  for (final x in [0.12, 0.38, 0.62, 0.88]) {
    canvas.drawLine(
      Offset(area.left + t * x, cais.bottom),
      Offset(area.left + t * x, area.bottom - t * 0.02),
      escura..strokeWidth = max(1.2, t * 0.035),
    );
  }
  canvas.drawRect(cais, madeira);
  for (var i = 1; i < 6; i++) {
    final x = cais.left + cais.width * i / 6;
    canvas.drawLine(Offset(x, cais.top), Offset(x, cais.bottom), escura..strokeWidth = max(1, t * 0.012));
  }
  canvas.drawRect(cais, _contorno);
  // Galpão.
  final galpao = Rect.fromLTWH(area.left + t * 0.1, area.top + t * 0.3, t * 0.46, t * 0.3);
  canvas.drawRect(galpao, Paint()..color = const Color(0xFFF3E2C3));
  canvas.drawRect(galpao, _contorno);
  final telhado = Path()
    ..moveTo(galpao.left - t * 0.04, galpao.top)
    ..lineTo(galpao.center.dx, area.top + t * 0.1)
    ..lineTo(galpao.right + t * 0.04, galpao.top)
    ..close();
  canvas.drawPath(telhado, Paint()..color = dono.cor);
  canvas.drawPath(telhado, _contorno);
  canvas.drawRect(
    Rect.fromLTWH(galpao.center.dx - t * 0.06, galpao.bottom - t * 0.16, t * 0.12, t * 0.16),
    Paint()..color = const Color(0xFF6B3E18),
  );
  // Guindaste com corda e caixa.
  final pe = Offset(area.right - t * 0.2, cais.top);
  final topo = Offset(area.right - t * 0.2, area.top + t * 0.12);
  final grosso = Paint()
    ..color = const Color(0xFF6B3E18)
    ..strokeWidth = max(1.5, t * 0.04)
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(pe, topo, grosso);
  canvas.drawLine(topo, topo.translate(-t * 0.16, t * 0.04), grosso);
  final ponta = topo.translate(-t * 0.16, t * 0.04);
  canvas.drawLine(
    ponta,
    ponta.translate(0, t * 0.2),
    Paint()
      ..color = const Color(0xFF3A2A1A)
      ..strokeWidth = max(1, t * 0.012),
  );
  final caixa = Rect.fromCenter(center: ponta.translate(0, t * 0.25), width: t * 0.1, height: t * 0.08);
  canvas.drawRect(caixa, Paint()..color = const Color(0xFFD9A35B));
  canvas.drawRect(caixa, _contorno);
  // Bandeirinha.
  canvas.drawPath(
    Path()
      ..moveTo(topo.dx, topo.dy)
      ..lineTo(topo.dx + t * 0.12, topo.dy + t * 0.04)
      ..lineTo(topo.dx, topo.dy + t * 0.08)
      ..close(),
    Paint()..color = dono.cor,
  );
}

/// Torre eólica (1x1): mastro branco alto, cabine na cor do reino e três pás.
void _eolica(Canvas canvas, Rect area, Lado dono) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.04);
  final pe = Offset(area.center.dx, area.bottom - t * 0.1);
  final eixo = Offset(area.center.dx, area.top - t * 0.55);
  // Mastro afinando para cima.
  final mastro = Path()
    ..moveTo(pe.dx - t * 0.1, pe.dy)
    ..lineTo(eixo.dx - t * 0.04, eixo.dy)
    ..lineTo(eixo.dx + t * 0.04, eixo.dy)
    ..lineTo(pe.dx + t * 0.1, pe.dy)
    ..close();
  canvas.drawPath(mastro, Paint()..color = const Color(0xFFF7F9FB));
  canvas.drawPath(mastro, _contorno);
  // Pás (uma para cima, duas para os lados de baixo).
  final pa = Paint()..color = const Color(0xFFFFFFFF);
  for (var i = 0; i < 3; i++) {
    final a = -pi / 2 + i * 2 * pi / 3 + 0.25;
    final ponta = eixo + Offset(cos(a), sin(a)) * t * 0.62;
    final lado = Offset(-sin(a), cos(a)) * t * 0.06;
    final p = Path()
      ..moveTo(eixo.dx + lado.dx, eixo.dy + lado.dy)
      ..quadraticBezierTo(ponta.dx + lado.dx, ponta.dy + lado.dy, ponta.dx, ponta.dy)
      ..lineTo(eixo.dx - lado.dx, eixo.dy - lado.dy)
      ..close();
    canvas.drawPath(p, pa);
    canvas.drawPath(p, _contorno);
  }
  canvas.drawCircle(eixo, t * 0.09, Paint()..color = dono.cor);
  canvas.drawCircle(eixo, t * 0.09, _contorno);
  // Raiozinho amarelo na base (é energia).
  final raio = Path()
    ..moveTo(pe.dx + t * 0.22, pe.dy - t * 0.34)
    ..lineTo(pe.dx + t * 0.14, pe.dy - t * 0.16)
    ..lineTo(pe.dx + t * 0.22, pe.dy - t * 0.16)
    ..lineTo(pe.dx + t * 0.15, pe.dy + t * 0.02)
    ..lineTo(pe.dx + t * 0.32, pe.dy - t * 0.22)
    ..lineTo(pe.dx + t * 0.24, pe.dy - t * 0.22)
    ..close();
  canvas.drawPath(raio, Paint()..color = const Color(0xFFFFD233));
  canvas.drawPath(raio, _contorno);
}

/// Estação de água (2x2): caixa d'água redonda em pernas, tanque azul e uma gota.
void _estacaoAgua(Canvas canvas, Rect area, Lado dono) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.022);
  // Tanque baixo de tratamento (água azul aparecendo).
  final tanque = Rect.fromLTWH(area.left + t * 0.08, area.top + t * 0.52, t * 0.5, t * 0.36);
  canvas.drawRRect(
    RRect.fromRectAndRadius(tanque, Radius.circular(t * 0.06)),
    Paint()..color = const Color(0xFFDDE4EA),
  );
  final agua = tanque.deflate(t * 0.05);
  canvas.drawRRect(RRect.fromRectAndRadius(agua, Radius.circular(t * 0.04)), Paint()..color = const Color(0xFF3FB6F2));
  canvas.drawLine(
    agua.centerLeft.translate(t * 0.04, -t * 0.03),
    agua.center.translate(0, -t * 0.03),
    Paint()
      ..color = const Color(0xAAFFFFFF)
      ..strokeWidth = max(1, t * 0.02),
  );
  canvas.drawRRect(RRect.fromRectAndRadius(tanque, Radius.circular(t * 0.06)), _contorno);
  // Caixa d'água alta.
  final perna = Paint()
    ..color = const Color(0xFF7B8794)
    ..strokeWidth = max(1.2, t * 0.03);
  final caixa = Rect.fromCenter(
    center: Offset(area.right - t * 0.26, area.top + t * 0.12),
    width: t * 0.4,
    height: t * 0.3,
  );
  for (final dx in [-0.14, 0.14]) {
    canvas.drawLine(
      Offset(caixa.center.dx + dx * t, caixa.bottom),
      Offset(caixa.center.dx + dx * t * 1.2, area.bottom - t * 0.08),
      perna,
    );
  }
  canvas.drawRRect(RRect.fromRectAndRadius(caixa, Radius.circular(t * 0.12)), Paint()..color = dono.cor);
  canvas.drawRRect(RRect.fromRectAndRadius(caixa, Radius.circular(t * 0.12)), _contorno);
  // Gota branca na caixa.
  final g = caixa.center.translate(0, t * 0.02);
  final gota = Path()
    ..moveTo(g.dx, g.dy - t * 0.1)
    ..quadraticBezierTo(g.dx + t * 0.08, g.dy, g.dx, g.dy + t * 0.06)
    ..quadraticBezierTo(g.dx - t * 0.08, g.dy, g.dx, g.dy - t * 0.1)
    ..close();
  canvas.drawPath(gota, Paint()..color = Colors.white);
}

/// Usina solar (2x2): quatro painéis azuis inclinados e um poste com a bandeira do reino.
void _usinaSolar(Canvas canvas, Rect area, Lado dono) {
  final t = area.width;
  _contorno.strokeWidth = max(1, t * 0.02);
  final painel = Paint()..color = const Color(0xFF2559B8);
  final grade = Paint()
    ..color = const Color(0x88BFD8FF)
    ..strokeWidth = max(1, t * 0.008);
  for (var i = 0; i < 4; i++) {
    final x = area.left + t * (0.08 + (i % 2) * 0.44);
    final y = area.top + t * (0.22 + (i ~/ 2) * 0.36);
    final p = Path()
      ..moveTo(x, y + t * 0.24)
      ..lineTo(x + t * 0.06, y)
      ..lineTo(x + t * 0.4, y)
      ..lineTo(x + t * 0.36, y + t * 0.24)
      ..close();
    canvas.drawPath(p, painel);
    for (final f in [0.33, 0.66]) {
      canvas.drawLine(
        Offset(x + t * (0.03 + 0.06 * (1 - f)), y + t * 0.24 * f),
        Offset(x + t * 0.38, y + t * 0.24 * f),
        grade,
      );
      canvas.drawLine(Offset(x + t * (0.06 + 0.34 * f), y), Offset(x + t * 0.36 * f, y + t * 0.24), grade);
    }
    canvas.drawPath(p, _contorno);
  }
  // Sol pequeno brilhando no canto.
  final sol = Offset(area.right - t * 0.1, area.top + t * 0.08);
  canvas.drawCircle(sol, t * 0.07, Paint()..color = const Color(0xFFFFC93C));
  canvas.drawRect(
    Rect.fromLTWH(area.left + t * 0.44, area.top + t * 0.04, t * 0.1, t * 0.06),
    Paint()..color = dono.cor,
  );
}
