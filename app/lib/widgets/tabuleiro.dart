import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../jogo/fases.dart';
import '../jogo/mapa.dart';
import '../jogo/partida.dart';
import '../tema.dart';
import 'predios.dart';

/// Tropas andando pela estrada (animação de marcha ou ataque).
class Marcha {
  const Marcha({required this.de, required this.para, required this.tropas, required this.dono});
  final int de;
  final int para;
  final int tropas;
  final Dono dono;
}

/// O mapa da partida: chão da era, estradas, territórios, tropas, seleção e o dedo do tutorial.
class Tabuleiro extends StatefulWidget {
  const Tabuleiro({
    super.key,
    required this.partida,
    required this.era,
    this.semente = 1,
    this.selecionada,
    this.metade = false,
    this.mostrarAlvos = true,
    this.dedo,
    this.marcha,
    this.progressoMarcha,
    this.onToque,
  });

  final Partida partida;
  final Era era;

  /// Muda as árvores e pedras do chão de uma fase para outra.
  final int semente;
  final int? selecionada;

  /// Prévia com metade das tropas.
  final bool metade;
  final bool mostrarAlvos;

  /// Território onde o dedo do tutorial/conselho aponta.
  final int? dedo;
  final Marcha? marcha;
  final Animation<double>? progressoMarcha;
  final ValueChanged<int>? onToque;

  @override
  State<Tabuleiro> createState() => TabuleiroState();
}

class TabuleiroState extends State<Tabuleiro> with SingleTickerProviderStateMixin {
  late final _pulso = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
  Disposicao? _disposicao;

  @override
  void dispose() {
    _pulso.dispose();
    super.dispose();
  }

  /// Retângulo do território na tela (para o tutorial iluminar).
  Rect? retangulo(int id) {
    final d = _disposicao;
    final caixa = context.findRenderObject() as RenderBox?;
    if (d == null || caixa == null || !caixa.hasSize) return null;
    final c = caixa.localToGlobal(d.posicao(widget.partida.mapa[id]));
    return Rect.fromCenter(center: c.translate(0, d.raio * 0.2), width: d.raio * 2.6, height: d.raio * 2.8);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limites) {
      final tamanho = limites.biggest;
      final d = _disposicao = Disposicao(tamanho, widget.partida.mapa);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: widget.onToque == null
            ? null
            : (e) {
                final id = d.tocado(e.localPosition, widget.partida.mapa);
                if (id != null) widget.onToque!(id);
              },
        child: CustomPaint(
          size: tamanho,
          painter: _Pintor(widget, d, Listenable.merge([_pulso, ?widget.progressoMarcha]), _pulso),
        ),
      );
    },
  );
}

/// Onde cada território fica na tela e o tamanho dele.
class Disposicao {
  Disposicao(this.tamanho, Mapa mapa) {
    // Menor distância entre dois territórios define o tamanho (cabe tudo sem encostar).
    final primeiro = _raio((Offset.zero & tamanho).deflate(34), mapa);
    area = Rect.fromLTRB(
      primeiro * 1.15 + 6,
      primeiro * 1.75 + 6,
      tamanho.width - primeiro * 1.15 - 6,
      tamanho.height - primeiro * 1.35 - 6,
    );
    raio = min(primeiro, _raio(area, mapa));
  }

  final Size tamanho;
  late final Rect area;
  late final double raio;

  static double _raio(Rect area, Mapa mapa) {
    var menor = double.infinity;
    for (final a in mapa.terras) {
      for (final b in mapa.terras) {
        if (a.id < b.id) {
          final d =
              (Offset(a.x * area.width, a.y * area.height) - Offset(b.x * area.width, b.y * area.height)).distance;
          menor = min(menor, d);
        }
      }
    }
    return (menor * 0.44).clamp(17.0, 46.0);
  }

  Offset posicao(Terra t) => Offset(area.left + t.x * area.width, area.top + t.y * area.height);

  /// Território tocado (o mais perto do dedo, se estiver perto o bastante).
  int? tocado(Offset ponto, Mapa mapa) {
    int? melhor;
    var dist = raio * 1.45;
    for (final t in mapa.terras) {
      final d = (posicao(t) - ponto).distance;
      if (d < dist) {
        dist = d;
        melhor = t.id;
      }
    }
    return melhor;
  }
}

class _Pintor extends CustomPainter {
  _Pintor(this.w, this.d, Listenable repintar, this.pulso) : super(repaint: repintar);

  final Tabuleiro w;
  final Disposicao d;
  final Animation<double> pulso;

  Partida get p => w.partida;
  double get r => d.raio;

  @override
  void paint(Canvas canvas, Size size) {
    _chao(canvas, size);
    _estradas(canvas);
    final sel = w.selecionada;
    final alvos = <int, Previsao>{};
    if (sel != null && w.mostrarAlvos && p.mapa[sel].dono == p.vez && !p.mapa[sel].cansada) {
      for (final v in p.mapa.vizinhos(sel)) {
        if (p.podeMarchar(sel, v.id)) alvos[v.id] = p.previsao(sel, v.id, metade: w.metade);
      }
    }
    if (sel != null) _brilho(canvas, d.posicao(p.mapa[sel]), Cores.ouro, 1);
    for (final id in alvos.keys) {
      _brilho(canvas, d.posicao(p.mapa[id]), Colors.white, 0.55);
    }
    // De cima para baixo: quem está mais embaixo fica na frente.
    final ordem = [...p.mapa.terras]..sort((a, b) => a.y.compareTo(b.y));
    for (final t in ordem) {
      pintarTerra(canvas, d.posicao(t), r, tipo: t.tipo, dono: t.dono, era: w.era);
    }
    for (final t in ordem) {
      _placa(canvas, t);
    }
    alvos.forEach((id, prev) => _selo(canvas, p.mapa[id], prev));
    _marcha(canvas);
    final dedo = w.dedo;
    if (dedo != null) _dedo(canvas, d.posicao(p.mapa[dedo]));
  }

  void _chao(Canvas canvas, Size size) {
    final agua = Offset.zero & size;
    canvas.drawRect(
      agua,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [w.era.agua, Color.lerp(w.era.agua, const Color(0xFF1A1446), 0.45)!],
        ).createShader(agua),
    );
    // Brilhos na água.
    final onda = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final sorte = Random(w.semente);
    for (var i = 0; i < 26; i++) {
      final o = Offset(sorte.nextDouble() * size.width, sorte.nextDouble() * size.height);
      canvas.drawLine(o, o.translate(10, 0), onda);
    }
    // Terra: um retângulo bem arredondado com borda de areia.
    final terra = RRect.fromRectAndRadius((Offset.zero & size).deflate(8), const Radius.circular(36));
    canvas.drawRRect(terra.shift(const Offset(0, 6)), Paint()..color = const Color(0x44000000));
    canvas.drawRRect(terra, Paint()..color = const Color(0xFFF7E2A6));
    final grama = terra.deflate(7);
    canvas.drawRRect(
      grama,
      Paint()
        ..shader = RadialGradient(
          radius: 0.9,
          colors: w.era.chao,
          stops: const [0, 0.65, 1],
        ).createShader(grama.outerRect),
    );
    _enfeites(canvas, grama.outerRect.deflate(10), sorte);
  }

  /// Árvores, pedras e flores longe dos territórios e das estradas.
  void _enfeites(Canvas canvas, Rect area, Random sorte) {
    final posicoes = [for (final t in p.mapa.terras) d.posicao(t)];
    final estradas = [for (final (a, b) in p.mapa.estradas) (posicoes[a], posicoes[b])];
    bool livre(Offset o) {
      for (final q in posicoes) {
        if ((q - o).distance < r * 1.7) return false;
      }
      for (final (a, b) in estradas) {
        if (_distSegmento(o, a, b) < r * 0.55) return false;
      }
      return true;
    }

    for (var i = 0; i < 90; i++) {
      final o = Offset(area.left + sorte.nextDouble() * area.width, area.top + sorte.nextDouble() * area.height);
      if (!livre(o)) continue;
      final t = r * (0.22 + sorte.nextDouble() * 0.16);
      switch (sorte.nextInt(5)) {
        case 0 || 1:
          _arbusto(canvas, o, t);
        case 2:
          canvas.drawOval(
            Rect.fromCenter(center: o, width: t * 1.3, height: t * 0.9),
            Paint()..color = w.era == Era.imperial ? const Color(0xFFB7C6DA) : const Color(0xFF9AA0AC),
          );
          canvas.drawOval(
            Rect.fromCenter(center: o.translate(-t * 0.15, -t * 0.15), width: t * 0.6, height: t * 0.35),
            Paint()..color = Colors.white.withValues(alpha: 0.35),
          );
        default:
          final flor = [const Color(0xFFFF6FA8), const Color(0xFFFFF27A), Colors.white][sorte.nextInt(3)];
          canvas.drawCircle(o, t * 0.22, Paint()..color = flor);
          canvas.drawCircle(o.translate(t * 0.5, t * 0.2), t * 0.18, Paint()..color = flor);
      }
    }
  }

  void _arbusto(Canvas canvas, Offset o, double t) {
    final cor = switch (w.era) {
      Era.pedra => const Color(0xFF2F9A45),
      Era.bronze => const Color(0xFF6BA83A),
      Era.medieval => const Color(0xFF1F8A62),
      Era.imperial => const Color(0xFF3E8F78),
    };
    canvas.drawOval(
      Rect.fromCenter(center: o.translate(0, t * 0.5), width: t * 1.8, height: t * 0.6),
      Paint()..color = const Color(0x33000000),
    );
    canvas.drawCircle(o.translate(-t * 0.4, 0), t * 0.55, Paint()..color = cor);
    canvas.drawCircle(o.translate(t * 0.4, 0), t * 0.55, Paint()..color = cor);
    canvas.drawCircle(o.translate(0, -t * 0.35), t * 0.6, Paint()..color = cor);
    canvas.drawCircle(
      o.translate(-t * 0.15, -t * 0.5),
      t * 0.22,
      Paint()..color = Colors.white.withValues(alpha: 0.25),
    );
    if (w.era == Era.imperial) canvas.drawCircle(o.translate(0, -t * 0.7), t * 0.32, Paint()..color = Colors.white);
  }

  static double _distSegmento(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / (ab.distanceSquared + 1e-9)).clamp(0.0, 1.0);
    return (p - (a + ab * t)).distance;
  }

  void _estradas(Canvas canvas) {
    final borda = Paint()
      ..color = const Color(0x55603A12)
      ..strokeWidth = r * 0.42
      ..strokeCap = StrokeCap.round;
    final terra = Paint()
      ..color = const Color(0xFFF3D38B)
      ..strokeWidth = r * 0.3
      ..strokeCap = StrokeCap.round;
    final risco = Paint()
      ..color = const Color(0xFFD9A85A)
      ..strokeWidth = max(1.5, r * 0.06)
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in p.mapa.estradas) {
      final pa = d.posicao(p.mapa[a]).translate(0, r * 0.4);
      final pb = d.posicao(p.mapa[b]).translate(0, r * 0.4);
      canvas.drawLine(pa, pb, borda);
    }
    for (final (a, b) in p.mapa.estradas) {
      final pa = d.posicao(p.mapa[a]).translate(0, r * 0.4);
      final pb = d.posicao(p.mapa[b]).translate(0, r * 0.4);
      canvas.drawLine(pa, pb, terra);
      // Tracinhos no meio da estrada.
      final dist = (pb - pa).distance;
      final passo = r * 0.5;
      final dir = (pb - pa) / dist;
      for (var s = passo; s < dist - passo; s += passo * 2) {
        canvas.drawLine(pa + dir * s, pa + dir * (s + passo * 0.6), risco);
      }
    }
  }

  void _brilho(Canvas canvas, Offset c, Color cor, double forca) {
    final v = pulso.value;
    final centro = c.translate(0, r * 0.42);
    final oval = Rect.fromCenter(center: centro, width: r * (2.5 + v * 0.35), height: r * (1.5 + v * 0.22));
    canvas.drawOval(
      oval,
      Paint()
        ..color = cor.withValues(alpha: (0.55 - v * 0.3) * forca)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawOval(
      oval.deflate(r * 0.08),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = cor.withValues(alpha: 0.9 * forca),
    );
  }

  /// Número de tropas e nível, numa plaquinha embaixo do território.
  void _placa(Canvas canvas, Terra t) {
    final c = d.posicao(t).translate(0, r * 0.98);
    final letra = max(r * 0.52, 12.5);
    final texto = _texto('${t.tropas}', letra, Colors.white);
    final altura = letra * 1.4;
    final largura = max(altura * 1.3, texto.width + letra * 0.8);
    final placa = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: largura, height: altura),
      Radius.circular(altura / 2),
    );
    final apagada = t.cansada && t.dono == p.vez;
    canvas.drawRRect(placa.shift(Offset(0, r * 0.07)), Paint()..color = const Color(0x66000000));
    canvas.drawRRect(placa, Paint()..color = apagada ? Color.lerp(t.dono.cor, Colors.grey, 0.6)! : t.dono.cor);
    canvas.drawRRect(
      placa,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.5, r * 0.07)
        ..color = Colors.white,
    );
    texto.paint(canvas, c - Offset(texto.width / 2, texto.height / 2));
    // Estrelinhas de nível.
    for (var i = 0; i < t.nivel - 1; i++) {
      final s = c.translate(-largura / 2 - r * 0.05 + i * r * 0.0, -r * 0.42 - i * r * 0.3);
      _estrela(canvas, s, r * 0.2);
    }
    if (apagada) {
      final z = _texto('z', r * 0.36, Colors.white);
      z.paint(canvas, c.translate(largura / 2 - r * 0.05, -r * 0.65));
    }
  }

  void _estrela(Canvas canvas, Offset c, double raio) {
    final caminho = Path();
    for (var i = 0; i < 10; i++) {
      final ang = -pi / 2 + i * pi / 5;
      final d = i.isEven ? raio : raio * 0.45;
      final pt = c + Offset(cos(ang) * d, sin(ang) * d);
      i == 0 ? caminho.moveTo(pt.dx, pt.dy) : caminho.lineTo(pt.dx, pt.dy);
    }
    caminho.close();
    canvas.drawPath(caminho, Paint()..color = Cores.ouro);
    canvas.drawPath(
      caminho,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFF8A4B00),
    );
  }

  /// Selo em cima do alvo: verde = conquista, vermelho = não vence, azul = marcha.
  void _selo(Canvas canvas, Terra t, Previsao prev) {
    final c = d.posicao(t).translate(r * 0.85, -r * 0.75 - pulso.value * r * 0.08);
    final (cor, icone) = !prev.ataque
        ? (const Color(0xFF2F8CFF), Icons.arrow_upward_rounded)
        : prev.conquista
        ? (const Color(0xFF22C55E), Icons.check_rounded)
        : (const Color(0xFFEF4444), Icons.close_rounded);
    canvas.drawCircle(c.translate(0, 2), r * 0.42, Paint()..color = const Color(0x66000000));
    canvas.drawCircle(c, r * 0.42, Paint()..color = cor);
    canvas.drawCircle(
      c,
      r * 0.42,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white,
    );
    final ic = _icone(icone, r * 0.58, Colors.white);
    ic.paint(canvas, c - Offset(ic.width / 2, ic.height / 2));
  }

  void _marcha(Canvas canvas) {
    final m = w.marcha;
    final t = w.progressoMarcha?.value;
    if (m == null || t == null) return;
    final a = d.posicao(p.mapa[m.de]).translate(0, r * 0.4);
    final b = d.posicao(p.mapa[m.para]).translate(0, r * 0.4);
    final curva = Curves.easeInOut.transform(t);
    final pos = Offset.lerp(a, b, curva)! - Offset(0, sin(curva * pi) * r * 0.5);
    // Rastro.
    canvas.drawLine(
      a,
      Offset.lerp(a, b, curva)!,
      Paint()
        ..color = m.dono.cor.withValues(alpha: 0.6)
        ..strokeWidth = r * 0.16
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(pos.translate(0, 3), r * 0.5, Paint()..color = const Color(0x66000000));
    canvas.drawCircle(pos, r * 0.5, Paint()..color = m.dono.cor);
    canvas.drawCircle(
      pos,
      r * 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white,
    );
    final ic = _icone(Icons.shield_rounded, r * 0.4, Colors.white.withValues(alpha: 0.35));
    ic.paint(canvas, pos - Offset(ic.width / 2, ic.height / 2));
    final n = _texto('${m.tropas}', r * 0.5, Colors.white);
    n.paint(canvas, pos - Offset(n.width / 2, n.height / 2));
  }

  /// Mãozinha que aponta e "bate" no território (tutorial e conselho).
  void _dedo(Canvas canvas, Offset alvo) {
    final v = sin(pulso.value * 2 * pi);
    final ponta = alvo.translate(r * 0.25, -r * 0.3 + v * r * 0.18);
    canvas.drawCircle(
      alvo.translate(0, -r * 0.1),
      r * (0.5 + (1 - pulso.value) * 0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withValues(alpha: pulso.value * 0.9),
    );
    final sombra = _icone(Icons.touch_app_rounded, r * 1.5, const Color(0x88000000));
    sombra.paint(canvas, ponta.translate(-sombra.width * 0.32 + 3, 4));
    final mao = _icone(Icons.touch_app_rounded, r * 1.5, Colors.white);
    mao.paint(canvas, ponta.translate(-mao.width * 0.32, 0));
    final borda = _icone(Icons.touch_app_outlined, r * 1.5, const Color(0xFF3B1C8C));
    borda.paint(canvas, ponta.translate(-borda.width * 0.32, 0));
  }

  TextPainter _texto(String s, double tamanho, Color cor) => TextPainter(
    text: TextSpan(
      text: s,
      style: estilo(
        tamanho,
        cor: cor,
        altura: 1,
      ).copyWith(shadows: const [Shadow(color: Color(0x88000000), blurRadius: 2)]),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  TextPainter _icone(IconData icone, double tamanho, Color cor) => TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icone.codePoint),
      style: TextStyle(
        fontFamily: icone.fontFamily,
        package: icone.fontPackage,
        fontSize: tamanho,
        color: cor,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  bool shouldRepaint(_Pintor old) => true;
}
