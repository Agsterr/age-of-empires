import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../jogo/fases.dart';
import '../jogo/mundo.dart';
import '../tema.dart';
import 'predios.dart';

/// Converte casas do mapa em pixels da tela.
///
/// Mostra no máximo [larguraDoMapa] x [alturaDoMapa] casas de uma vez (com [zoom] 1); o mapa grande passa disso e
/// a câmera ([centro], em casas) escolhe o pedaço visível, sem deixar ver fora do mapa.
class Disposicao {
  Disposicao(this.tamanho, this.largura, this.altura, {Offset? centro, double zoom = 1, Size folga = Size.zero}) {
    base = min(tamanho.width / min(largura, larguraDoMapa), tamanho.height / min(altura, alturaDoMapa));
    inteiro = min(tamanho.width / largura, tamanho.height / altura);
    escala = max(inteiro, min(base * zoom, base * zoomMaximo));
    final c = centro ?? Offset(largura / 2, altura / 2);
    // [antes]/[depois]: quanto dá para arrastar além da borda (para o canto sair de baixo do mapinha).
    double eixo(double tela, int casas, double meio, double antes, double depois) {
      final total = casas * escala;
      if (total <= tela) return (tela - total) / 2;
      return (tela / 2 - meio * escala).clamp(tela - total - depois, antes);
    }

    origem = Offset(
      eixo(tamanho.width, largura, c.dx, 0, folga.width),
      eixo(tamanho.height, altura, c.dy, folga.height, 0),
    );
  }

  static const zoomMaximo = 2.0;

  /// Largura do mapinha do canto para uma tela desse tamanho.
  static double larguraDoMapinha(Size tela) => tela.width > 508 ? 110 : 72;

  /// Quanto o mapa pode passar da borda de cima e da direita para nada ficar escondido atrás do mapinha.
  static Size folgaDoMapinha(Size tela, int largura, int altura) {
    final w = larguraDoMapinha(tela);
    return Size(w + 16, w * altura / largura + 16);
  }

  final Size tamanho;
  final int largura, altura;
  late final double escala, base, inteiro;
  late final Offset origem;

  /// Menor zoom que ainda faz sentido (o mapa inteiro na tela).
  double get zoomMinimo => min(1, inteiro / base);

  Offset tela(double x, double y) => origem + Offset(x * escala, y * escala);
  Offset casa(Offset p) => (p - origem) / escala;
  Rect retangulo(int x, int y, int tamanho) =>
      Rect.fromLTWH(origem.dx + x * escala, origem.dy + y * escala, tamanho * escala, tamanho * escala);

  /// Pedaço do mapa que aparece, em casas.
  Rect get vista => Rect.fromPoints(casa(Offset.zero), casa(Offset(tamanho.width, tamanho.height)));

  /// O mapa inteiro cabe na tela (não precisa arrastar).
  bool get cabeInteiro => largura * escala <= tamanho.width + 0.5 && altura * escala <= tamanho.height + 0.5;
}

/// Toque que aparece por um instante (onde o jogador mandou alguém ir).
class Marca {
  Marca(this.x, this.y, this.cor, this.nasceu);
  final double x, y;
  final Color cor;
  final double nasceu;
}

/// O mapa da partida, desenhado a cada quadro.
class Campo extends StatelessWidget {
  const Campo({
    super.key,
    required this.mundo,
    required this.era,
    required this.relogio,
    this.selecionadas = const {},
    this.predioSelecionado,
    this.fantasma,
    this.sugestao,
    this.dedo,
    this.marcas = const [],
    this.camera,
    this.zoom = 1,
    this.mapinha = false,
  });

  final Mundo mundo;
  final Era era;

  /// Tempo em segundos (anima andar, ferramentas e o dedo). Redesenha quando muda.
  final ValueNotifier<double> relogio;
  final Set<int> selecionadas;
  final int? predioSelecionado;

  /// Prédio sendo posicionado: tipo, casa e se pode.
  final (TipoPredio, int, int, bool)? fantasma;

  /// Lugar sugerido para o prédio (brilha).
  final (TipoPredio, int, int)? sugestao;

  /// Mãozinha do tutorial, em casas do mapa.
  final Offset? dedo;
  final List<Marca> marcas;

  /// Centro da câmera em casas (mapa grande) e zoom (1 = normal).
  final Offset? camera;
  final double zoom;

  /// Mapinha aberto no canto: dá para arrastar o mapa além das bordas de cima e da direita.
  final bool mapinha;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(size: Size.infinite, painter: _Pintor(this)),
  );
}

class _Pintor extends CustomPainter {
  _Pintor(this.c) : super(repaint: c.relogio);
  final Campo c;

  static final Map<(int, Era, Cenario), _Chao> _chaos = {};

  @override
  void paint(Canvas canvas, Size size) {
    final m = c.mundo;
    final d = Disposicao(
      size,
      m.largura,
      m.altura,
      centro: c.camera,
      zoom: c.zoom,
      folga: c.mapinha ? Disposicao.folgaDoMapinha(size, m.largura, m.altura) : Size.zero,
    );
    final t = d.escala;
    final agora = c.relogio.value;
    final mapa = Rect.fromLTWH(d.origem.dx, d.origem.dy, m.largura * t, m.altura * t);

    // Chão.
    final chao = _chaos.putIfAbsent((
      m.largura * 1000 + m.altura,
      c.era,
      m.cenario,
    ), () => _Chao(m.largura, m.altura, c.era, m.cenario));
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.clipRRect(RRect.fromRectAndRadius(mapa, Radius.circular(t * 0.8)));
    chao.pintar(canvas, d, size);
    _rio(canvas, d, m, agora);
    _nevoa(canvas, d, m, agora);

    // Fazendas e marcas no chão primeiro (ficam por baixo de tudo).
    bool noChao(Predio p) => p.tipo == TipoPredio.fazenda || armadilhas.contains(p.tipo);
    final predios = m.predios.values.toList();
    // Soldado inimigo parado em casa não aparece até um dos seus chegar perto.
    final unidades = m.unidades.values.where((u) => !m.escondido(u)).toList();
    for (final p in predios.where(noChao)) {
      pintarPredio(
        canvas,
        d.retangulo(p.x, p.y, p.tamanho),
        p.tipo,
        p.lado,
        c.era,
        obra: p.obra,
        melhorado: _melhorado(m, p),
      );
      if (p.id == c.predioSelecionado) _anelPredio(canvas, d.retangulo(p.x, p.y, p.tamanho), t);
    }
    final sug = c.sugestao;
    if (sug != null) {
      final r = d.retangulo(sug.$2, sug.$3, dadosDoPredio[sug.$1]!.tamanho);
      final brilho = 0.35 + 0.3 * sin(agora * 5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(r.deflate(2), Radius.circular(t * 0.2)),
        Paint()..color = Cores.ouro.withValues(alpha: brilho),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r.deflate(2), Radius.circular(t * 0.2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = Colors.white,
      );
    }
    for (final mk in c.marcas) {
      final idade = (agora - mk.nasceu) / 0.7;
      if (idade < 0 || idade > 1) continue;
      final centro = d.tela(mk.x, mk.y);
      canvas.drawCircle(
        centro,
        t * (0.25 + idade * 0.6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - idade) + 1
          ..color = mk.cor.withValues(alpha: 1 - idade),
      );
    }
    // Anéis de seleção no chão.
    for (final id in c.selecionadas) {
      final u = m.unidades[id];
      if (u == null) continue;
      canvas.drawOval(
        Rect.fromCenter(center: d.tela(u.x, u.y + 0.22), width: t * 0.95, height: t * 0.45),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white,
      );
    }

    // Tudo que tem altura, de trás para a frente.
    final coisas = <(double, void Function())>[];
    for (final f in m.fontes.values) {
      coisas.add((f.y + 0.9, () => _fonte(canvas, d, f, agora)));
    }
    for (final p in predios.where((p) => !noChao(p))) {
      coisas.add((
        p.y + p.tamanho - 0.05,
        () {
          final r = d.retangulo(p.x, p.y, p.tamanho);
          pintarPredio(canvas, r, p.tipo, p.lado, c.era, obra: p.obra, melhorado: _melhorado(m, p));
          if (p.id == c.predioSelecionado) _anelPredio(canvas, r, t);
          if (p.queimando) _incendio(canvas, r, t, agora, p.fogo, p.id);
        },
      ));
    }
    for (final u in unidades) {
      coisas.add((
        u.y + 0.3,
        () {
          pintarUnidade(canvas, d.tela(u.x, u.y), t, u, agora, cenario: m.cenario);
          if (u.barco) _passageiros(canvas, d.tela(u.x, u.y), t, u, m.aBordo(u), agora);
        },
      ));
    }
    coisas.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (_, pintar) in coisas) {
      pintar();
    }

    // Barras de vida e da obra/fila por cima.
    for (final p in predios) {
      final r = d.retangulo(p.x, p.y, p.tamanho);
      if (!p.pronto) {
        _barra(
          canvas,
          Rect.fromLTWH(r.left + t * 0.15, r.top - t * 0.05, r.width - t * 0.3, max(4, t * 0.16)),
          p.obra,
          Cores.ouro,
        );
      } else if (p.vida < p.vidaMaxima - 0.5) {
        _barra(
          canvas,
          Rect.fromLTWH(r.left + t * 0.15, r.top - t * 0.05, r.width - t * 0.3, max(4, t * 0.16)),
          p.vida / p.vidaMaxima,
          p.lado.cor,
        );
      }
      if (p.tipo == TipoPredio.quartelGeneral && p.lado == Lado.jogador) {
        final n = m.guardadosEm(p).length;
        if (n > 0) _placa(canvas, Offset(r.right - t * 0.25, r.top + t * 0.2), t, n);
      }
      if (p.fila.isNotEmpty && p.lado == Lado.jogador) {
        _barra(
          canvas,
          Rect.fromLTWH(r.left + t * 0.15, r.bottom - t * 0.1, r.width - t * 0.3, max(4, t * 0.14)),
          p.progressoFila,
          Cores.menta,
        );
      }
    }
    for (final u in unidades) {
      final p = d.tela(u.x, u.y);
      final ferido = u.vida < u.vidaMaxima - 0.05;
      if (ferido) {
        _barra(
          canvas,
          Rect.fromCenter(center: p.translate(0, -t * 0.78), width: t * 0.8, height: max(3, t * 0.12)),
          u.vida / u.vidaMaxima,
          u.lado.cor,
        );
      }
      // Estrelas do posto (Veterano, Elite, Herói) por cima da cabeça.
      final n = u.nivel;
      if (n > 0 && u.soldado) {
        final raio = max(3.0, t * 0.13);
        final y = p.dy - t * (ferido ? 0.98 : 0.82);
        for (var i = 0; i < n; i++) {
          _estrela(canvas, Offset(p.dx + (i - (n - 1) / 2) * raio * 2.1, y), raio, n >= 3);
        }
      }
    }

    // Aldeões jogando água no fogo.
    for (final u in unidades) {
      if (u.tarefa != Tarefa.apagar || !u.trabalhando) continue;
      final p = m.predios[u.alvo ?? -1];
      if (p != null) _agua(canvas, d.tela(u.x, u.y), d.tela(p.cx, p.cy), t, agora + u.id);
    }

    // Flechas e pedras.
    for (final pr in m.projeteis) {
      final k = pr.t / pr.duracao;
      final a = d.tela(pr.x0, pr.y0), b = d.tela(pr.x1, pr.y1);
      final p = Offset.lerp(a, b, k)!.translate(0, -sin(k * pi) * t * 0.6);
      if (pr.pedra) {
        canvas.drawCircle(p, t * 0.16, Paint()..color = const Color(0xFF6B6B6B));
      } else {
        final dir = (b - a);
        final n = dir / max(1, dir.distance);
        canvas.drawLine(
          p - n * t * 0.3,
          p,
          Paint()
            ..color = const Color(0xFF4A3420)
            ..strokeWidth = max(1.2, t * 0.06),
        );
      }
    }

    // Fogo das armadilhas e o estalo das que dispararam.
    for (final f in m.fogos) {
      _chamas(canvas, d.tela(f.x, f.y), t, agora, (f.ate - m.tempo) / duracaoDoFogo);
    }
    for (final x in m.disparos) {
      _estalo(canvas, d.tela(x.x, x.y), t, x.tipo, (m.tempo - x.tempo) / 1.2);
    }

    // Saques: o que foi tomado do inimigo sobe do lugar e some.
    for (final sq in m.saques) {
      _saque(canvas, d.tela(sq.x, sq.y), t, sq, m.tempo - sq.tempo);
    }

    // Prédio sendo posicionado.
    final f = c.fantasma;
    if (f != null) {
      final r = d.retangulo(f.$2, f.$3, dadosDoPredio[f.$1]!.tamanho);
      canvas.saveLayer(r.inflate(t), Paint()..color = const Color(0xB0FFFFFF));
      pintarPredio(canvas, r, f.$1, Lado.jogador, c.era);
      canvas.restore();
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(t * 0.15)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = f.$4 ? Cores.menta : Cores.rosa,
      );
    }
    canvas.restore();

    // Borda do mapa.
    canvas.drawRRect(
      RRect.fromRectAndRadius(mapa, Radius.circular(t * 0.8)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0x66FFFFFF),
    );

    final dedo = c.dedo;
    if (dedo != null) pintarDedo(canvas, d.tela(dedo.dx, dedo.dy), t, agora);
  }

  void _anelPredio(Canvas canvas, Rect r, double t) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(r.inflate(2), Radius.circular(t * 0.2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white,
    );
  }

  void _barra(Canvas canvas, Rect r, double v, Color cor) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));
    canvas.drawRRect(rr, Paint()..color = const Color(0xAA000000));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(r.left + 1, r.top + 1, max(0, (r.width - 2) * v.clamp(0, 1)), r.height - 2),
        Radius.circular(r.height / 2),
      ),
      Paint()..color = cor,
    );
  }

  void _fonte(Canvas canvas, Disposicao d, Fonte f, double agora) {
    final t = d.escala;
    final base = d.tela(f.cx, f.y + 0.95);
    final cheio = (f.quantidade / f.tipo.quantidade).clamp(0.0, 1.0);
    switch (f.tipo) {
      case TipoFonte.arvore:
        pintarArvore(canvas, base, t, c.era, f.x * 31 + f.y * 17, cenario: c.mundo.cenario);
      case TipoFonte.frutas:
        final centro = base.translate(0, -t * 0.32);
        canvas.drawOval(
          Rect.fromCenter(center: base.translate(0, -t * 0.05), width: t * 0.9, height: t * 0.25),
          Paint()..color = const Color(0x33000000),
        );
        canvas.drawCircle(centro.translate(-t * 0.18, t * 0.04), t * 0.3, Paint()..color = const Color(0xFF2E9E44));
        canvas.drawCircle(centro.translate(t * 0.18, t * 0.04), t * 0.3, Paint()..color = const Color(0xFF2E9E44));
        canvas.drawCircle(centro.translate(0, -t * 0.12), t * 0.32, Paint()..color = const Color(0xFF3DBB55));
        final n = (cheio * 6).ceil();
        for (var i = 0; i < n; i++) {
          final a = i * 2.1 + f.id;
          final p = centro.translate(cos(a) * t * 0.24, sin(a) * t * 0.16 - t * 0.04);
          canvas.drawCircle(p, t * 0.085, Paint()..color = const Color(0xFFE5304F));
          canvas.drawCircle(p.translate(-t * 0.025, -t * 0.025), t * 0.03, Paint()..color = const Color(0x99FFFFFF));
        }
      case TipoFonte.mina:
        final centro = base.translate(0, -t * 0.3);
        final pedra = Paint()..color = const Color(0xFF9AA0B5);
        final sombra = Paint()..color = const Color(0xFF6E7488);
        canvas.drawOval(
          Rect.fromCenter(center: centro.translate(0, t * 0.08), width: t * 1.0, height: t * 0.62),
          sombra,
        );
        canvas.drawOval(Rect.fromCenter(center: centro, width: t * 0.9, height: t * 0.56), pedra);
        final n = max(1, (cheio * 4).ceil());
        for (var i = 0; i < n; i++) {
          final a = i * 1.7 + f.id;
          final p = centro.translate(cos(a) * t * 0.2, sin(a) * t * 0.1);
          final brilho = 0.75 + 0.25 * sin(agora * 3 + i + f.id);
          canvas.drawCircle(p, t * 0.11, Paint()..color = Color.lerp(Cores.ouroEscuro, Cores.ouro, brilho)!);
          canvas.drawCircle(p.translate(-t * 0.03, -t * 0.03), t * 0.035, Paint()..color = Colors.white70);
        }
    }
  }

  /// Água do rio (com ondinhas que andam) e as pontes de tábuas.
  /// Terras novas (modo livre): os blocos ainda fechados ficam sob uma névoa roxa, com nuvens que respiram.
  void _nevoa(Canvas canvas, Disposicao d, Mundo m, double agora) {
    if (!m.temTerras) return;
    final b = Mundo.blocoDeTerra, t = d.escala;
    final tela = Offset.zero & d.tamanho;
    final fundo = Paint()..color = const Color(0xFF241B45);
    final nuvem = Paint()..color = const Color(0xFF3B2E6B).withValues(alpha: 0.85);
    final luz = Paint()..color = const Color(0xFF5B4B9E).withValues(alpha: 0.35);
    for (var j = 0; j < m.altura; j += b) {
      for (var i = 0; i < m.largura; i += b) {
        if (!m.fechado(i, j)) continue;
        final r = d.retangulo(i, j, b);
        if (!r.overlaps(tela)) continue;
        canvas.drawRect(r.inflate(0.5), fundo);
        for (var k = 0; k < 5; k++) {
          final fase = agora * 0.35 + k * 1.7 + i * 0.13 + j * 0.07;
          final cx = r.left + r.width * (0.2 + 0.15 * k) + sin(fase) * t * 0.35;
          final cy = r.top + r.height * (0.25 + 0.12 * ((k * 3) % 5)) + cos(fase * 0.8) * t * 0.3;
          canvas.drawCircle(Offset(cx, cy), t * (1.5 + 0.25 * (k % 3)), nuvem);
          canvas.drawCircle(Offset(cx - t * 0.3, cy - t * 0.3), t * 0.7, luz);
        }
        // Borda aberta ao lado de terra livre: um brilho para dizer "dá para chegar aqui".
        for (final (dx, dy) in const [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
          if (m.dentro(i + dx * b, j + dy * b) && !m.fechado(i + dx * b, j + dy * b)) {
            final faixa = switch ((dx, dy)) {
              (-1, 0) => Rect.fromLTWH(r.left, r.top, t * 0.5, r.height),
              (1, 0) => Rect.fromLTWH(r.right - t * 0.5, r.top, t * 0.5, r.height),
              (0, -1) => Rect.fromLTWH(r.left, r.top, r.width, t * 0.5),
              _ => Rect.fromLTWH(r.left, r.bottom - t * 0.5, r.width, t * 0.5),
            };
            canvas.drawRect(faixa, luz);
          }
        }
      }
    }
  }

  void _rio(Canvas canvas, Disposicao d, Mundo m, double agora) {
    if (m.agua.isEmpty) return;
    final t = d.escala;
    final agua = Paint()..color = c.era.aguaNo(m.cenario);
    final onda = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1, t * 0.06)
      ..strokeCap = StrokeCap.round;
    final tela = Offset.zero & d.tamanho;
    for (final a in m.agua) {
      final r = d.retangulo(a.x, a.y, 1);
      if (!r.overlaps(tela)) continue;
      canvas.drawRect(r.inflate(0.5), agua);
      final fase = (agora * 0.6 + a.x * 0.37 + a.y * 0.21) % 1.0;
      final y = r.top + r.height * (0.3 + 0.4 * fase);
      canvas.drawLine(Offset(r.left + t * 0.2, y), Offset(r.left + t * 0.55, y), onda);
    }
    final tabua = Paint()..color = const Color(0xFFA0642E);
    final risco = Paint()
      ..color = const Color(0xFF6B3E18)
      ..strokeWidth = max(1, t * 0.05);
    for (final p in m.pontes) {
      final r = d.retangulo(p.x, p.y, 1);
      canvas.drawRect(r.inflate(0.5), tabua);
      for (var i = 1; i < 4; i++) {
        final y = r.top + r.height * i / 4;
        canvas.drawLine(Offset(r.left, y), Offset(r.right, y), risco);
      }
    }
  }

  @override
  bool shouldRepaint(_Pintor velho) => true;
}

/// Chão com tufos e flores (sorteados uma vez por mapa, era e cenário): grama, areia com pedrinhas ou neve.
class _Chao {
  _Chao(this.largura, this.altura, this.era, this.cenario) {
    final r = Random(largura * 7 + altura + era.index * 101 + cenario.index * 13);
    for (var i = 0; i < largura * altura ~/ 3; i++) {
      tufos.add((r.nextDouble() * largura, r.nextDouble() * altura, r.nextInt(5)));
    }
  }
  final int largura, altura;
  final Era era;
  final Cenario cenario;
  final List<(double, double, int)> tufos = [];

  void pintar(Canvas canvas, Disposicao d, Size tela) {
    final t = d.escala;
    final cores = era.chaoNo(cenario);
    final area = Rect.fromLTWH(d.origem.dx, d.origem.dy, largura * t, altura * t);
    canvas.drawRect(
      area,
      Paint()
        ..shader = RadialGradient(
          colors: [cores[0], cores[1], cores[2]],
          stops: const [0, 0.6, 1],
          radius: 0.9,
        ).createShader(area),
    );
    // Só o pedaço que aparece na tela (o mapa gigante tem milhares de casas).
    final x0 = max(0, (-d.origem.dx / t).floor()), x1 = min(largura, ((tela.width - d.origem.dx) / t).ceil() + 1);
    final y0 = max(0, (-d.origem.dy / t).floor()), y1 = min(altura, ((tela.height - d.origem.dy) / t).ceil() + 1);
    // Xadrez bem leve (dá noção das casas).
    final xadrez = Paint()..color = const Color(0x0D000000);
    for (var x = x0; x < x1; x++) {
      for (var y = y0; y < y1; y++) {
        if ((x + y).isEven) canvas.drawRect(d.retangulo(x, y, 1), xadrez);
      }
    }
    final grama = Paint()
      ..color = Color.lerp(cores[2], Colors.black, 0.1)!.withValues(alpha: 0.5)
      ..strokeWidth = max(1, t * 0.05)
      ..strokeCap = StrokeCap.round;
    final pedra = Paint()..color = const Color(0x66A0703A);
    final duna = Paint()
      ..color = const Color(0x55C98A3A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1, t * 0.07)
      ..strokeCap = StrokeCap.round;
    final neve = Paint()..color = Colors.white;
    final brilho = Paint()..color = const Color(0xFF9FD4FF);
    for (final (x, y, k) in tufos) {
      if (x < x0 || x > x1 || y < y0 || y > y1) continue;
      final p = d.tela(x, y);
      switch (cenario) {
        case Cenario.deserto:
          // Pedrinhas e um cacto miúdo de vez em quando.
          if (k < 2) {
            canvas.drawOval(Rect.fromCenter(center: p, width: t * 0.16, height: t * 0.09), pedra);
          } else if (k == 4) {
            // Duna: arco de areia mais escura.
            canvas.drawArc(
              Rect.fromCenter(center: p, width: t * 1.1, height: t * 0.5),
              pi * 1.1,
              pi * 0.8,
              false,
              duna,
            );
          }
        case Cenario.gelo:
          if (k < 2) {
            canvas.drawCircle(p, t * 0.05, brilho);
          } else {
            canvas.drawOval(Rect.fromCenter(center: p, width: t * 0.3, height: t * 0.12), neve);
          }
        case Cenario.campo:
          if (k == 0) {
            canvas.drawCircle(p, t * 0.07, Paint()..color = const Color(0xFFFFF3A0));
          } else if (k == 1) {
            canvas.drawCircle(p, t * 0.07, Paint()..color = const Color(0xFFFF9EC7));
          } else {
            canvas.drawLine(p, p.translate(-t * 0.08, -t * 0.18), grama);
            canvas.drawLine(p, p.translate(t * 0.02, -t * 0.22), grama);
            canvas.drawLine(p, p.translate(t * 0.1, -t * 0.16), grama);
          }
      }
    }
  }
}

/// Deserto: palmeira (às vezes um cacto).
void _palmeira(Canvas canvas, Offset base, double t, int semente) {
  canvas.drawOval(
    Rect.fromCenter(center: base.translate(0, -t * 0.04), width: t * 0.7, height: t * 0.2),
    Paint()..color = const Color(0x33000000),
  );
  if (semente % 4 == 0) {
    final verde = Paint()..color = const Color(0xFF3E9E4A);
    final braco = Paint()
      ..color = const Color(0xFF3E9E4A)
      ..strokeWidth = t * 0.14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(base.dx - t * 0.11, base.dy - t * 0.85, t * 0.22, t * 0.82),
        Radius.circular(t * 0.11),
      ),
      verde,
    );
    final bracos = Path()
      ..moveTo(base.dx - t * 0.1, base.dy - t * 0.4)
      ..lineTo(base.dx - t * 0.3, base.dy - t * 0.4)
      ..lineTo(base.dx - t * 0.3, base.dy - t * 0.62)
      ..moveTo(base.dx + t * 0.1, base.dy - t * 0.5)
      ..lineTo(base.dx + t * 0.28, base.dy - t * 0.5)
      ..lineTo(base.dx + t * 0.28, base.dy - t * 0.72);
    canvas.drawPath(bracos, braco);
    return;
  }
  final tronco = Paint()
    ..color = const Color(0xFF9A6A3A)
    ..strokeWidth = t * 0.13
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  final topo = base.translate(t * 0.12, -t * 0.95);
  canvas.drawPath(
    Path()
      ..moveTo(base.dx, base.dy - t * 0.05)
      ..quadraticBezierTo(base.dx - t * 0.05, base.dy - t * 0.6, topo.dx, topo.dy),
    tronco,
  );
  final folha = Paint()..color = const Color(0xFF2FA85A);
  for (final (dx, dy) in [(-0.42, 0.12), (0.42, 0.14), (-0.3, -0.12), (0.3, -0.1), (0.0, -0.2)]) {
    final ponta = topo.translate(t * dx, t * dy);
    canvas.drawPath(
      Path()
        ..moveTo(topo.dx, topo.dy)
        ..quadraticBezierTo((topo.dx + ponta.dx) / 2, min(topo.dy, ponta.dy) - t * 0.12, ponta.dx, ponta.dy)
        ..quadraticBezierTo((topo.dx + ponta.dx) / 2, (topo.dy + ponta.dy) / 2, topo.dx, topo.dy),
      folha,
    );
  }
  canvas.drawCircle(topo.translate(0, t * 0.04), t * 0.07, Paint()..color = const Color(0xFF7A4A22));
}

/// Gelo: pinheiro com neve.
void _pinheiro(Canvas canvas, Offset base, double t, int semente) {
  canvas.drawOval(
    Rect.fromCenter(center: base.translate(0, -t * 0.04), width: t * 0.7, height: t * 0.2),
    Paint()..color = const Color(0x332A4A6A),
  );
  canvas.drawRect(
    Rect.fromLTWH(base.dx - t * 0.07, base.dy - t * 0.3, t * 0.14, t * 0.28),
    Paint()..color = const Color(0xFF6B4423),
  );
  final verde = Paint()..color = semente.isEven ? const Color(0xFF1F6B5A) : const Color(0xFF247A55);
  final neve = Paint()..color = Colors.white;
  for (var i = 0; i < 3; i++) {
    final y = base.dy - t * (0.25 + i * 0.27);
    final meia = t * (0.42 - i * 0.1);
    final tri = Path()
      ..moveTo(base.dx - meia, y)
      ..lineTo(base.dx + meia, y)
      ..lineTo(base.dx, y - t * 0.42)
      ..close();
    canvas.drawPath(tri, verde);
    canvas.drawPath(
      Path()
        ..moveTo(base.dx - meia * 0.45, y - t * 0.22)
        ..lineTo(base.dx + meia * 0.45, y - t * 0.22)
        ..lineTo(base.dx, y - t * 0.42)
        ..close(),
      neve,
    );
  }
}

/// Árvore redonda e fofinha (neve no topo na era imperial).
void pintarArvore(Canvas canvas, Offset base, double t, Era era, int semente, {Cenario cenario = Cenario.campo}) {
  if (cenario == Cenario.deserto) return _palmeira(canvas, base, t, semente);
  if (cenario == Cenario.gelo) return _pinheiro(canvas, base, t, semente);
  final copa = switch (era) {
    Era.pedra => const Color(0xFF1F8F45),
    Era.bronze => const Color(0xFF4CA83A),
    Era.medieval => const Color(0xFF178A5A),
    Era.imperial => const Color(0xFF2F7F6A),
    Era.ouro => const Color(0xFFE07A26),
    Era.lendaria => const Color(0xFF2FB3A6),
    Era.moderna => const Color(0xFF3DAA5C),
  };
  final clara = Color.lerp(copa, Colors.white, 0.25)!;
  final w = 1 + (semente % 3) * 0.06;
  canvas.drawOval(
    Rect.fromCenter(center: base.translate(0, -t * 0.04), width: t * 0.8, height: t * 0.24),
    Paint()..color = const Color(0x33000000),
  );
  canvas.drawRect(
    Rect.fromLTWH(base.dx - t * 0.08, base.dy - t * 0.45, t * 0.16, t * 0.42),
    Paint()..color = const Color(0xFF7A4A22),
  );
  canvas.drawCircle(base.translate(-t * 0.18, -t * 0.55), t * 0.3 * w, Paint()..color = copa);
  canvas.drawCircle(base.translate(t * 0.18, -t * 0.55), t * 0.3 * w, Paint()..color = copa);
  canvas.drawCircle(base.translate(0, -t * 0.82), t * 0.36 * w, Paint()..color = copa);
  canvas.drawCircle(base.translate(-t * 0.1, -t * 0.9), t * 0.15, Paint()..color = clara);
  if (era == Era.imperial) {
    canvas.drawCircle(base.translate(0, -t * 1.0), t * 0.2, Paint()..color = Colors.white);
  }
  if (era == Era.ouro) {
    // Folhas de outono de várias cores.
    canvas.drawCircle(base.translate(t * 0.2, -t * 0.62), t * 0.14, Paint()..color = const Color(0xFFD9442B));
    canvas.drawCircle(base.translate(-t * 0.22, -t * 0.75), t * 0.12, Paint()..color = const Color(0xFFFFC233));
  }
  if (era == Era.lendaria) {
    // Brilhinhos mágicos.
    final brilho = Paint()..color = const Color(0xFFFFF6A8);
    canvas.drawCircle(base.translate(t * 0.22, -t * 0.95), t * 0.06, brilho);
    canvas.drawCircle(base.translate(-t * 0.26, -t * 0.62), t * 0.05, brilho);
    canvas.drawCircle(base.translate(t * 0.05, -t * 0.6), t * 0.04, Paint()..color = const Color(0xFFFF9EE6));
  }
}

/// Aldeão ou soldado em [p] (pés), com [t] = tamanho de uma casa.
void pintarUnidade(Canvas canvas, Offset p, double t, Unidade u, double agora, {Cenario cenario = Cenario.campo}) {
  if (u.bicho || u.tipo == TipoUnidade.lobo || u.tipo == TipoUnidade.urso) {
    return _pintarBicho(canvas, p, t, u, agora, cenario);
  }
  final cor = u.lado.cor;
  final andando = !u.trabalhando && u.tarefa != Tarefa.parado;
  final pulo = andando ? (sin(agora * 14 + u.id) * t * 0.05).abs() : 0.0;
  final balanco = u.trabalhando ? sin(agora * 9 + u.id) : 0.0;
  final s = u.direcao;
  final escala = switch (u.tipo) {
    TipoUnidade.aldeao => 1.15,
    TipoUnidade.cavaleiro || TipoUnidade.catapulta => 1.45,
    TipoUnidade.tanque => 1.6,
    _ => 1.3,
  };
  final k = t * escala;
  canvas.drawOval(
    Rect.fromCenter(center: p.translate(0, k * 0.12), width: k * 0.62, height: k * 0.2),
    Paint()..color = const Color(0x44000000),
  );
  final contorno = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = max(1, k * 0.045)
    ..color = const Color(0x88000000);
  final pele = Paint()..color = const Color(0xFFF2C49B);

  if (u.barco) return _pintarBarco(canvas, p, t, u, agora, contorno);
  if (u.tipo == TipoUnidade.tanque) return _pintarTanque(canvas, p, k, u, agora, contorno);
  if (u.tipo == TipoUnidade.catapulta) {
    final base = Rect.fromCenter(center: p.translate(0, -k * 0.2), width: k * 0.8, height: k * 0.22);
    canvas.drawRect(base, Paint()..color = const Color(0xFF8B5A2B));
    canvas.drawRect(base, contorno);
    for (final dx in [-0.25, 0.25]) {
      canvas.drawCircle(p.translate(dx * k, -k * 0.05), k * 0.13, Paint()..color = const Color(0xFF4A3420));
    }
    final braco = sin(agora * 2 + u.id) * (u.trabalhando ? 0.6 : 0.1);
    final ombro = p.translate(-s * k * 0.1, -k * 0.3);
    final ponta = ombro + Offset(s * cos(-1.2 + braco) * k * 0.55, sin(-1.2 + braco) * k * 0.55);
    canvas.drawLine(
      ombro,
      ponta,
      Paint()
        ..color = const Color(0xFFB07A3E)
        ..strokeWidth = k * 0.08,
    );
    canvas.drawCircle(ponta, k * 0.09, Paint()..color = const Color(0xFF6B6B6B));
    canvas.drawRect(
      Rect.fromCenter(center: p.translate(0, -k * 0.2), width: k * 0.2, height: k * 0.1),
      Paint()..color = cor,
    );
    return;
  }

  final montado = u.tipo == TipoUnidade.cavaleiro;
  var corpoTopo = p.translate(0, -k * 0.55 - pulo);
  if (montado) {
    _cavalo(canvas, p, k, u, agora, contorno, andando, pulo);
    corpoTopo = p.translate(0, -k * 0.82 - pulo);
  } else {
    // Perninhas com botas, que se alternam ao andar.
    final passoPerna = andando ? sin(agora * 14 + u.id) * k * 0.07 : 0.0;
    final perna = Paint()
      ..color = Color.lerp(cor, const Color(0xFF3A2A1A), 0.55)!
      ..strokeWidth = k * 0.11
      ..strokeCap = StrokeCap.round;
    for (final f in [-1.0, 1.0]) {
      final topo = p.translate(f * k * 0.09, -k * 0.2 - pulo);
      final pe = p.translate(f * k * 0.09 + f * passoPerna, f * passoPerna.abs() * -0.3);
      canvas.drawLine(topo, pe, perna);
      canvas.drawOval(
        Rect.fromCenter(center: pe.translate(s * k * 0.03, -k * 0.01), width: k * 0.17, height: k * 0.09),
        Paint()..color = const Color(0xFF4A3420),
      );
    }
  }

  final tunica = Paint()..color = cor;
  final corpo = Rect.fromCenter(center: corpoTopo.translate(0, k * 0.16), width: k * 0.42, height: k * 0.38);
  final forma = RRect.fromRectAndRadius(corpo, Radius.circular(k * 0.15));
  canvas.drawRRect(forma, tunica);
  canvas.save();
  canvas.clipRRect(forma);
  // Sombra embaixo e um brilho em cima, para dar volume.
  canvas.drawRect(
    Rect.fromLTWH(corpo.left, corpo.top + corpo.height * 0.6, corpo.width, corpo.height * 0.4),
    Paint()..color = const Color(0x26000000),
  );
  canvas.drawOval(
    Rect.fromCenter(
      center: corpo.topLeft.translate(corpo.width * 0.32, corpo.height * 0.25),
      width: k * 0.16,
      height: k * 0.2,
    ),
    Paint()..color = const Color(0x33FFFFFF),
  );
  // Cinto com fivela.
  final cinto = Rect.fromLTWH(corpo.left, corpo.top + corpo.height * 0.62, corpo.width, k * 0.06);
  canvas.drawRect(cinto, Paint()..color = const Color(0xFF5A3A1E));
  canvas.drawRect(
    Rect.fromCenter(center: cinto.center.translate(s * k * 0.05, 0), width: k * 0.07, height: k * 0.06),
    Paint()..color = const Color(0xFFF2C94C),
  );
  canvas.restore();
  canvas.drawRRect(forma, contorno);

  // Escudo e carga ficam do lado de trás; a mão de trás aparece por baixo.
  final maoTras = corpoTopo.translate(-s * k * 0.22, k * 0.2);
  final mao = corpoTopo.translate(s * k * 0.24, k * 0.16);

  // Cabeça grande e simpática.
  final cabeca = corpoTopo.translate(0, -k * 0.14);
  final r = k * 0.19;
  canvas.drawCircle(cabeca, r, pele);
  canvas.drawCircle(cabeca.translate(s * r * 0.5, r * 0.3), r * 0.2, Paint()..color = const Color(0x40E5304F));
  canvas.drawCircle(cabeca, r, contorno);
  // Olho: branco com pupila olhando para onde vai, e sobrancelha.
  final olho = cabeca.translate(s * r * 0.38, -r * 0.02);
  canvas.drawOval(Rect.fromCenter(center: olho, width: r * 0.5, height: r * 0.6), Paint()..color = Colors.white);
  canvas.drawCircle(olho.translate(s * r * 0.08, 0), r * 0.15, Paint()..color = const Color(0xFF2A1A0A));
  canvas.drawLine(
    olho.translate(-r * 0.22, -r * 0.34),
    olho.translate(r * 0.22, -r * (u.tipo == TipoUnidade.guerreiro ? 0.22 : 0.4)),
    Paint()
      ..color = const Color(0xFF3A2410)
      ..strokeWidth = max(1, k * 0.03)
      ..strokeCap = StrokeCap.round,
  );
  // Sorrisinho.
  canvas.drawArc(
    Rect.fromCenter(center: cabeca.translate(s * r * 0.35, r * 0.5), width: r * 0.5, height: r * 0.3),
    0.3,
    pi - 0.6,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF7A3E2A)
      ..strokeWidth = max(1, k * 0.025),
  );

  Paint metal(Color c) => Paint()..color = c;
  void maos(Offset a) {
    canvas.drawCircle(a, k * 0.065, pele);
    canvas.drawCircle(a, k * 0.065, contorno);
  }

  switch (u.tipo) {
    case TipoUnidade.aldeao:
      // Cabelo e chapéu de palha com fita.
      canvas.drawArc(
        Rect.fromCircle(center: cabeca, radius: r * 1.02),
        pi * 0.95,
        pi * 1.1,
        true,
        metal(const Color(0xFF6B4423)),
      );
      final aba = Rect.fromCenter(center: cabeca.translate(0, -r * 0.55), width: k * 0.56, height: k * 0.12);
      canvas.drawOval(aba, metal(const Color(0xFFE8C46A)));
      canvas.drawOval(aba, contorno);
      final copa = Rect.fromCenter(center: cabeca.translate(0, -r * 0.8), width: k * 0.3, height: k * 0.2);
      canvas.drawArc(copa, pi, pi, true, metal(const Color(0xFFF0D27F)));
      canvas.drawRect(
        Rect.fromLTWH(copa.left, cabeca.dy - r * 0.78, copa.width, k * 0.04),
        metal(const Color(0xFFD2452E)),
      );
      maos(maoTras);
      final ofi = u.tarefa == Tarefa.construir ? null : u.oficio;
      _ferramenta(canvas, mao, k, s, balanco, u.tarefa == Tarefa.construir ? 3 : (ofi?.index ?? -1));
      maos(mao);
      if (u.cargaQtd > 0 && u.carga != null) {
        final saco = corpoTopo.translate(-s * k * 0.26, k * 0.1);
        canvas.drawCircle(saco, k * 0.13, Paint()..color = u.carga!.cor);
        canvas.drawCircle(saco.translate(-k * 0.04, -k * 0.04), k * 0.04, Paint()..color = const Color(0x55FFFFFF));
        canvas.drawCircle(saco, k * 0.13, contorno);
      }
    case TipoUnidade.guerreiro || TipoUnidade.cavaleiro:
      final cav = u.tipo == TipoUnidade.cavaleiro;
      // Capacete com protetor de nariz e penacho na cor do reino.
      final capacete = Rect.fromCircle(center: cabeca.translate(0, -r * 0.05), radius: r * 1.1);
      final penacho = Path()
        ..moveTo(cabeca.dx - s * r * 0.2, cabeca.dy - r * 1.05)
        ..quadraticBezierTo(
          cabeca.dx - s * r * 1.2,
          cabeca.dy - r * (1.5 + (andando ? sin(agora * 14 + u.id) * 0.25 : 0.0)),
          cabeca.dx - s * r * 1.35,
          cabeca.dy - r * 0.35,
        )
        ..quadraticBezierTo(cabeca.dx - s * r * 0.7, cabeca.dy - r * 0.8, cabeca.dx - s * r * 0.2, cabeca.dy - r * 0.7)
        ..close();
      canvas.drawPath(penacho, tunica);
      canvas.drawPath(penacho, contorno);
      canvas.drawArc(capacete, pi, pi, true, metal(cav ? const Color(0xFFD7DCE3) : const Color(0xFF9CA3AF)));
      canvas.drawArc(
        capacete.deflate(r * 0.3),
        pi * 1.1,
        pi * 0.5,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0x66FFFFFF)
          ..strokeWidth = max(1, k * 0.04),
      );
      canvas.drawArc(capacete, pi, pi, true, contorno);
      canvas.drawLine(
        cabeca.translate(s * r * 0.78, -r * 0.4),
        cabeca.translate(s * r * 0.78, r * 0.1),
        Paint()
          ..color = const Color(0xFF6B7280)
          ..strokeWidth = max(1.5, k * 0.05)
          ..strokeCap = StrokeCap.round,
      );
      if (cav) {
        // Lança com bandeirola.
        final base = mao.translate(-s * k * 0.12, k * 0.08);
        final topo = mao + Offset(s * k * 0.5, -k * 0.5);
        canvas.drawLine(
          base,
          topo,
          Paint()
            ..color = const Color(0xFF8B5A2B)
            ..strokeWidth = max(1.5, k * 0.06)
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawLine(
          topo,
          topo.translate(s * k * 0.08, -k * 0.1),
          Paint()
            ..color = const Color(0xFFE5E7EB)
            ..strokeWidth = max(1.5, k * 0.07)
            ..strokeCap = StrokeCap.round,
        );
        final vento = sin(agora * 8 + u.id) * k * 0.03;
        final bandeira = Path()
          ..moveTo(topo.dx - s * k * 0.01, topo.dy + k * 0.02)
          ..quadraticBezierTo(
            topo.dx - s * k * 0.13,
            topo.dy + k * 0.0 + vento,
            topo.dx - s * k * 0.24,
            topo.dy + k * 0.06 + vento,
          )
          ..lineTo(topo.dx - s * k * 0.01, topo.dy + k * 0.12)
          ..close();
        canvas.drawPath(bandeira, tunica);
        maos(maoTras);
        maos(mao);
      } else {
        // Escudo redondo com detalhe, no braço de trás, e espada com guarda no da frente.
        final escudo = corpoTopo.translate(-s * k * 0.2, k * 0.2);
        canvas.drawCircle(escudo, k * 0.17, metal(Color.lerp(cor, Colors.white, 0.3)!));
        canvas.drawCircle(
          escudo,
          k * 0.17,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = const Color(0xFFB8BEC9)
            ..strokeWidth = k * 0.045,
        );
        canvas.drawCircle(escudo, k * 0.06, metal(const Color(0xFFF2C94C)));
        canvas.drawCircle(escudo, k * 0.17, contorno);
        final ang = -0.9 + balanco * 0.9;
        final dir = Offset(s * cos(ang), sin(ang));
        final ponta = mao + dir * k * 0.46;
        canvas.drawLine(
          mao,
          ponta,
          Paint()
            ..color = const Color(0xAA000000)
            ..strokeWidth = max(2.4, k * 0.1)
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawLine(
          mao,
          ponta,
          Paint()
            ..color = const Color(0xFFEFF2F6)
            ..strokeWidth = max(1.5, k * 0.065)
            ..strokeCap = StrokeCap.round,
        );
        final lado = Offset(-dir.dy, dir.dx);
        canvas.drawLine(
          mao + lado * k * 0.09,
          mao - lado * k * 0.09,
          Paint()
            ..color = const Color(0xFFF2C94C)
            ..strokeWidth = max(1.5, k * 0.05)
            ..strokeCap = StrokeCap.round,
        );
        maos(mao);
      }
    case TipoUnidade.arqueiro:
      // Capuz verde pontudo com pena, aljava nas costas e arco (que estica ao atirar).
      final aljava = corpoTopo.translate(-s * k * 0.2, k * 0.1);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: aljava, width: k * 0.1, height: k * 0.3),
          Radius.circular(k * 0.04),
        ),
        metal(const Color(0xFF7A4E2D)),
      );
      for (final dx in [-0.02, 0.03]) {
        canvas.drawLine(
          aljava.translate(dx * k, -k * 0.15),
          aljava.translate(dx * k - s * k * 0.02, -k * 0.24),
          Paint()
            ..color = const Color(0xFFE5E7EB)
            ..strokeWidth = max(1.5, k * 0.04),
        );
      }
      final capuz = Rect.fromCircle(center: cabeca.translate(0, -r * 0.05), radius: r * 1.1);
      final ponta = Path()
        ..moveTo(cabeca.dx - s * r * 0.9, cabeca.dy - r * 0.2)
        ..quadraticBezierTo(cabeca.dx - s * r * 1.4, cabeca.dy - r * 1.4, cabeca.dx - s * r * 0.2, cabeca.dy - r * 1.05)
        ..close();
      canvas.drawPath(ponta, metal(const Color(0xFF2F8F4F)));
      canvas.drawArc(capuz, pi * 0.9, pi * 1.2, true, metal(const Color(0xFF2F8F4F)));
      canvas.drawArc(capuz, pi * 0.9, pi * 1.2, true, contorno);
      canvas.drawLine(
        cabeca.translate(s * r * 0.1, -r * 1.1),
        cabeca.translate(s * r * 0.55, -r * 1.7),
        Paint()
          ..color = const Color(0xFFE5304F)
          ..strokeWidth = max(1.5, k * 0.045)
          ..strokeCap = StrokeCap.round,
      );
      final puxa = u.trabalhando ? (sin(agora * 5 + u.id) * 0.5 + 0.5) : 0.0;
      final arcoMao = mao.translate(s * k * 0.1, -k * 0.02);
      final arco = Rect.fromCenter(center: arcoMao, width: k * 0.3, height: k * 0.64);
      canvas.drawArc(
        arco,
        s > 0 ? -pi / 2 : pi / 2,
        pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xFF8B5A2B)
          ..strokeCap = StrokeCap.round
          ..strokeWidth = max(1.5, k * 0.07),
      );
      final corda = arcoMao.translate(-s * k * 0.1 * puxa, 0);
      final fio = Paint()
        ..color = Colors.white70
        ..strokeWidth = 1;
      canvas.drawLine(arco.topCenter, corda, fio);
      canvas.drawLine(corda, arco.bottomCenter, fio);
      if (u.trabalhando) {
        canvas.drawLine(
          corda,
          corda.translate(s * k * 0.34, 0),
          Paint()
            ..color = const Color(0xFFD9C9A0)
            ..strokeWidth = max(1.2, k * 0.035),
        );
      }
      maos(maoTras);
      maos(mao);
    case TipoUnidade.catapulta ||
        TipoUnidade.barco ||
        TipoUnidade.navio ||
        TipoUnidade.lobo ||
        TipoUnidade.urso ||
        TipoUnidade.tanque:
      break;
  }
}

/// Cavalo do cavaleiro: pescoço, cabeça, crina, cauda, patas com cascos e manta na cor do reino.
void _cavalo(Canvas canvas, Offset p, double k, Unidade u, double agora, Paint contorno, bool andando, double pulo) {
  final s = u.direcao;
  final pelo = const Color(0xFF9A6234);
  final escuro = const Color(0xFF4A2C14);
  final passo = andando ? sin(agora * 14 + u.id) * k * 0.09 : 0.0;
  final perna = Paint()
    ..color = Color.lerp(pelo, escuro, 0.45)!
    ..strokeWidth = k * 0.08
    ..strokeCap = StrokeCap.round;
  void pata(double dx, double f) {
    final topo = p.translate(dx * k, -k * 0.25 - pulo);
    final pe = p.translate(dx * k + passo * f, passo.abs() * -0.25);
    canvas.drawLine(topo, pe, perna);
    canvas.drawCircle(pe, k * 0.045, Paint()..color = escuro);
  }

  // Patas de trás do corpo (mais escuras) primeiro, depois o corpo, depois as da frente.
  pata(-s * 0.26, -1);
  pata(s * 0.2, 1);
  // Cauda balançando.
  final balanco = sin(agora * 5 + u.id) * k * 0.05;
  final cauda = Path()
    ..moveTo(p.dx - s * k * 0.36, p.dy - k * 0.38 - pulo)
    ..quadraticBezierTo(p.dx - s * k * 0.55, p.dy - k * 0.3 + balanco, p.dx - s * k * 0.5, p.dy - k * 0.12 + balanco);
  canvas.drawPath(
    cauda,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = escuro
      ..strokeWidth = k * 0.09
      ..strokeCap = StrokeCap.round,
  );
  final corpo = Rect.fromCenter(center: p.translate(0, -k * 0.34 - pulo), width: k * 0.78, height: k * 0.32);
  canvas.drawOval(corpo, Paint()..color = pelo);
  canvas.drawOval(
    Rect.fromCenter(center: p.translate(0, -k * 0.27 - pulo), width: k * 0.6, height: k * 0.14),
    Paint()..color = const Color(0x22000000),
  );
  canvas.drawOval(corpo, contorno);
  pata(-s * 0.12, 1);
  pata(s * 0.3, -1);
  // Pescoço e cabeça.
  final base = p.translate(s * k * 0.28, -k * 0.42 - pulo);
  final topo = p.translate(s * k * 0.42, -k * 0.66 - pulo);
  canvas.drawLine(
    base,
    topo,
    Paint()
      ..color = pelo
      ..strokeWidth = k * 0.2
      ..strokeCap = StrokeCap.round,
  );
  final cabeca = Rect.fromCenter(center: topo.translate(s * k * 0.1, k * 0.03), width: k * 0.3, height: k * 0.17);
  canvas.drawOval(cabeca, Paint()..color = pelo);
  canvas.drawOval(cabeca, contorno);
  canvas.drawOval(
    Rect.fromCenter(center: topo.translate(s * k * 0.22, k * 0.06), width: k * 0.1, height: k * 0.09),
    Paint()..color = const Color(0xFFD9B08A),
  );
  canvas.drawCircle(topo.translate(s * k * 0.08, -k * 0.01), k * 0.022, Paint()..color = const Color(0xFF1A0E06));
  final orelha = Path()
    ..moveTo(topo.dx - s * k * 0.02, topo.dy - k * 0.04)
    ..lineTo(topo.dx - s * k * 0.05, topo.dy - k * 0.17)
    ..lineTo(topo.dx + s * k * 0.05, topo.dy - k * 0.06)
    ..close();
  canvas.drawPath(orelha, Paint()..color = pelo);
  // Crina ao longo do pescoço.
  for (var i = 0; i < 4; i++) {
    final f = i / 3;
    final c = Offset.lerp(base, topo, f)!.translate(-s * k * 0.1, -k * 0.05);
    canvas.drawCircle(c, k * 0.055, Paint()..color = escuro);
  }
  // Manta de sela na cor do reino.
  final manta = RRect.fromRectAndRadius(
    Rect.fromCenter(center: p.translate(0, -k * 0.42 - pulo), width: k * 0.34, height: k * 0.14),
    Radius.circular(k * 0.04),
  );
  canvas.drawRRect(manta, Paint()..color = u.lado.cor);
  canvas.drawRRect(
    manta,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFF2C94C)
      ..strokeWidth = max(1, k * 0.025),
  );
}

/// Tanque (Era Moderna): esteiras, casco na cor do lado e torre com canhão virado para onde vai (recua ao atirar).
void _pintarTanque(Canvas canvas, Offset p, double k, Unidade u, double agora, Paint contorno) {
  final s = u.direcao;
  final andando = !u.trabalhando && u.tarefa != Tarefa.parado;
  final tremor = andando ? sin(agora * 30 + u.id) * k * 0.01 : 0.0;
  final recuo = u.trabalhando ? max(0.0, sin(agora * 2.4 + u.id)) * k * 0.06 : 0.0;
  // Esteiras (com as rodinhas andando quando ele anda).
  final esteira = RRect.fromRectAndRadius(
    Rect.fromCenter(center: p.translate(0, -k * 0.1 + tremor), width: k * 0.86, height: k * 0.2),
    Radius.circular(k * 0.1),
  );
  canvas.drawRRect(esteira, Paint()..color = const Color(0xFF3A3F47));
  canvas.drawRRect(esteira, contorno);
  final giro = andando ? (agora * 6) % 1 : 0.0;
  for (var i = 0; i < 4; i++) {
    final x = (-0.3 + i * 0.2 + giro * 0.05 * s) * k;
    canvas.drawCircle(p.translate(x, -k * 0.1 + tremor), k * 0.055, Paint()..color = const Color(0xFF8A929C));
  }
  // Casco.
  final cor = u.lado.cor;
  final casco = Path()
    ..moveTo(p.dx - k * 0.4, p.dy - k * 0.2 + tremor)
    ..lineTo(p.dx + k * 0.4, p.dy - k * 0.2 + tremor)
    ..lineTo(p.dx + k * 0.32, p.dy - k * 0.38 + tremor)
    ..lineTo(p.dx - k * 0.32, p.dy - k * 0.38 + tremor)
    ..close();
  canvas.drawPath(casco, Paint()..color = Color.lerp(cor, const Color(0xFF4B5563), 0.25)!);
  canvas.drawPath(casco, contorno);
  // Torre e canhão.
  final torre = p.translate(-s * k * 0.04 - s * recuo * 0.3, -k * 0.46 + tremor);
  canvas.drawLine(
    torre.translate(s * k * 0.1, 0),
    torre.translate(s * (k * 0.52 - recuo), -k * 0.04),
    Paint()
      ..color = const Color(0xFF4B5563)
      ..strokeWidth = k * 0.08
      ..strokeCap = StrokeCap.round,
  );
  final cupula = Rect.fromCenter(center: torre, width: k * 0.38, height: k * 0.24);
  canvas.drawOval(cupula, Paint()..color = cor);
  canvas.drawOval(cupula, contorno);
  canvas.drawCircle(torre.translate(-s * k * 0.06, -k * 0.04), k * 0.04, Paint()..color = const Color(0x66FFFFFF));
  // Clarão na boca do canhão ao atirar.
  if (u.trabalhando && recuo > k * 0.045) {
    canvas.drawCircle(torre.translate(s * k * 0.6, -k * 0.05), k * 0.08, Paint()..color = const Color(0xFFFFD45C));
  }
}

/// Lobo (cinza; cor de areia no deserto) e urso (marrom; branco no gelo), de quatro patas, andando.
/// O lobo tem focinho comprido, orelhas pontudas e cauda cheia; o urso é largo, com a corcova nos ombros e orelhas redondas.
void _pintarBicho(Canvas canvas, Offset p, double t, Unidade u, double agora, Cenario cenario) {
  final urso = u.tipo == TipoUnidade.urso;
  final k = t * (urso ? 1.5 : 1.15);
  final s = u.direcao;
  final andando = u.tarefa != Tarefa.parado;
  final atacando = u.trabalhando;
  final base = urso
      ? (cenario == Cenario.gelo ? const Color(0xFFF4F7FB) : const Color(0xFF7A4E2D))
      : (cenario == Cenario.deserto ? const Color(0xFFC9A26B) : const Color(0xFF8E96A3));
  final pelo = Paint()..color = base;
  final escuro = Paint()..color = Color.lerp(base, Colors.black, 0.38)!;
  final claro = Paint()..color = Color.lerp(base, Colors.white, urso ? 0.28 : 0.45)!;
  final contorno = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = max(1, k * 0.04)
    ..color = const Color(0x99000000);
  final respira = sin(agora * 3 + u.id) * k * 0.012;
  canvas.drawOval(
    Rect.fromCenter(center: p.translate(0, k * 0.05), width: k * 0.86, height: k * 0.18),
    Paint()..color = const Color(0x44000000),
  );
  // Patas: as do outro lado ficam mais escuras e vão para trás do corpo.
  final passo = andando ? sin(agora * 12 + u.id) * k * 0.08 : 0.0;
  final grossura = k * (urso ? 0.13 : 0.075);
  void pata(double dx, double f, Paint tinta) {
    final topo = p.translate(s * dx * k, -k * 0.24);
    final pe = p.translate(s * dx * k + passo * f, passo.abs() * -0.2);
    canvas.drawLine(
      topo,
      pe,
      Paint()
        ..color = tinta.color
        ..strokeWidth = grossura
        ..strokeCap = StrokeCap.round,
    );
    // Garrinhas claras na ponta.
    canvas.drawCircle(pe.translate(s * k * 0.02, 0), grossura * 0.5, Paint()..color = tinta.color);
    if (urso) {
      for (final g in [-1, 0, 1]) {
        canvas.drawCircle(
          pe.translate(s * k * 0.05 + g * k * 0.025, k * 0.005),
          k * 0.014,
          Paint()..color = const Color(0xFFEDE6D6),
        );
      }
    }
  }

  pata(-0.22, -1, escuro);
  pata(0.2, 1, escuro);
  // Cauda: fina e curta no urso, grande e cheia no lobo (balança).
  final rabo = sin(agora * 6 + u.id) * k * 0.05;
  if (urso) {
    canvas.drawCircle(p.translate(-s * k * 0.38, -k * 0.34), k * 0.06, pelo);
  } else {
    final cauda = Path()
      ..moveTo(p.dx - s * k * 0.34, p.dy - k * 0.34)
      ..quadraticBezierTo(p.dx - s * k * 0.6, p.dy - k * 0.36 + rabo, p.dx - s * k * 0.56, p.dy - k * 0.14 + rabo)
      ..quadraticBezierTo(p.dx - s * k * 0.46, p.dy - k * 0.3, p.dx - s * k * 0.3, p.dy - k * 0.28)
      ..close();
    canvas.drawPath(cauda, pelo);
    canvas.drawPath(cauda, contorno);
    canvas.drawCircle(p.translate(-s * k * 0.56, -k * 0.14 + rabo), k * 0.045, claro);
  }
  // Corpo, com barriga clara, corcova (urso) ou pelos eriçados no lombo (lobo).
  final altura = k * (urso ? 0.42 : 0.28);
  final corpo = Rect.fromCenter(center: p.translate(0, -k * 0.32 + respira), width: k * 0.78, height: altura);
  canvas.drawOval(corpo, pelo);
  canvas.save();
  canvas.clipPath(Path()..addOval(corpo));
  canvas.drawOval(
    Rect.fromCenter(center: corpo.center.translate(0, altura * 0.42), width: k * 0.7, height: altura * 0.6),
    claro,
  );
  canvas.drawRect(
    Rect.fromLTWH(corpo.left, corpo.top, corpo.width, altura * 0.28),
    Paint()..color = const Color(0x22000000),
  );
  canvas.restore();
  canvas.drawOval(corpo, contorno);
  if (urso) {
    canvas.drawOval(
      Rect.fromCenter(center: p.translate(s * k * 0.14, -k * 0.5 + respira), width: k * 0.34, height: k * 0.22),
      pelo,
    );
  } else {
    final lombo = Path()..moveTo(p.dx - s * k * 0.3, p.dy - k * 0.44);
    for (var i = 1; i <= 5; i++) {
      final f = i / 5;
      lombo
        ..lineTo(p.dx - s * k * (0.3 - 0.52 * f) - s * k * 0.04, p.dy - k * (0.5 + (i.isOdd ? 0.04 : 0.0)))
        ..lineTo(p.dx - s * k * (0.3 - 0.52 * f), p.dy - k * 0.45);
    }
    canvas.drawPath(
      lombo,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = escuro.color
        ..strokeWidth = k * 0.035
        ..strokeJoin = StrokeJoin.round,
    );
  }
  pata(-0.1, 1, pelo);
  pata(0.3, -1, pelo);
  // Cabeça.
  final cabeca = p.translate(s * k * (urso ? 0.4 : 0.42), -k * (urso ? 0.46 : 0.45) + respira);
  final r = k * (urso ? 0.17 : 0.125);
  // Orelhas: redondas no urso, pontudas no lobo.
  for (final dx in [-0.55, 0.45]) {
    final o = cabeca.translate(dx * r, -r * 0.85);
    if (urso) {
      canvas.drawCircle(o, r * 0.42, pelo);
      canvas.drawCircle(o, r * 0.22, escuro);
    } else {
      final orelha = Path()
        ..moveTo(o.dx - r * 0.4, o.dy + r * 0.3)
        ..lineTo(o.dx, o.dy - r * 0.9)
        ..lineTo(o.dx + r * 0.45, o.dy + r * 0.3)
        ..close();
      canvas.drawPath(orelha, escuro);
      canvas.drawPath(orelha, contorno);
    }
  }
  canvas.drawCircle(cabeca, r, pelo);
  canvas.drawCircle(cabeca, r, contorno);
  // Focinho: curto e claro no urso; comprido e fino no lobo, com a boca abrindo ao atacar.
  final comp = urso ? 0.7 : 1.35;
  final focinho = Rect.fromCenter(
    center: cabeca.translate(s * r * (urso ? 0.75 : 0.95), r * 0.3),
    width: r * comp,
    height: r * (urso ? 0.7 : 0.5),
  );
  canvas.drawOval(focinho, urso ? claro : pelo);
  canvas.drawOval(focinho, contorno);
  canvas.drawCircle(
    cabeca.translate(s * r * (urso ? 1.05 : 1.55), r * 0.2),
    r * (urso ? 0.2 : 0.16),
    Paint()..color = const Color(0xFF1A1008),
  );
  if (atacando) {
    final dente = Paint()..color = Colors.white;
    for (final dx in [0.8, 1.15]) {
      canvas.drawCircle(cabeca.translate(s * r * dx, r * 0.55), r * 0.07, dente);
    }
    canvas.drawLine(
      cabeca.translate(s * r * 0.6, r * 0.52),
      cabeca.translate(s * r * (urso ? 1.2 : 1.6), r * 0.52),
      Paint()
        ..color = const Color(0xFF7A1F1F)
        ..strokeWidth = max(1.2, k * 0.03),
    );
  }
  // Olho: amarelo e zangado no lobo, pequeno e escuro no urso.
  final olho = cabeca.translate(s * r * 0.4, -r * 0.2);
  canvas.drawCircle(olho, r * 0.2, Paint()..color = urso ? const Color(0xFF1A1008) : const Color(0xFFF2C94C));
  if (!urso) canvas.drawCircle(olho.translate(s * r * 0.04, 0), r * 0.09, Paint()..color = const Color(0xFF1A1008));
  canvas.drawLine(
    olho.translate(-r * 0.25, -r * 0.3),
    olho.translate(r * 0.25, -r * (atacando ? 0.05 : 0.2)),
    Paint()
      ..color = escuro.color
      ..strokeWidth = max(1, k * 0.03)
      ..strokeCap = StrokeCap.round,
  );
  // Cão do reino: lenço grande na cor do dono, com contorno branco, no pescoço (e coleira).
  if (!u.bicho) {
    final pescoco = p.translate(s * k * 0.22, -k * 0.34);
    final lenco = Path()
      ..moveTo(pescoco.dx - s * k * 0.1, pescoco.dy - k * 0.1)
      ..lineTo(pescoco.dx + s * k * 0.12, pescoco.dy - k * 0.12)
      ..lineTo(pescoco.dx + s * k * 0.02, pescoco.dy + k * 0.16)
      ..close();
    canvas.drawPath(
      lenco,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.5, k * 0.05)
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(lenco, Paint()..color = u.lado.cor);
  }
}

/// Cabecinhas de quem vai no barco e quantos são.
void _passageiros(Canvas canvas, Offset p, double t, Unidade b, int n, double agora) {
  if (n == 0) return;
  final k = t * 1.9;
  final base = p.translate(0, sin(agora * 2.5 + b.id) * k * 0.03);
  for (var i = 0; i < min(n, 4); i++) {
    final c = base.translate((i - 1.5) * k * 0.17, -k * 0.24);
    canvas.drawCircle(c.translate(0, k * 0.07), k * 0.08, Paint()..color = b.lado.cor);
    canvas.drawCircle(c, k * 0.065, Paint()..color = const Color(0xFFF2C49B));
  }
  final selo = base.translate(k * 0.42, -k * 0.62);
  canvas.drawCircle(selo, k * 0.15, Paint()..color = Colors.white);
  canvas.drawCircle(
    selo,
    k * 0.15,
    Paint()
      ..color = b.lado.corEscura
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1, k * 0.03),
  );
  final texto = TextPainter(
    text: TextSpan(
      text: '$n',
      style: estilo(k * 0.2, cor: b.lado.corEscura),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  texto.paint(canvas, selo - Offset(texto.width / 2, texto.height / 2));
}

/// Barco: casco de madeira, vela na cor do reino, balançando na água.
/// Navio de guerra: casco escuro com escudos na cor do reino, vela inteira colorida e uma balista na proa.
void _pintarNavio(Canvas canvas, Offset p, double t, Unidade u, double agora, Paint contorno) {
  final k = t * 2.1;
  final balanco = sin(agora * 2.2 + u.id) * k * 0.025;
  final s = u.direcao;
  final base = p.translate(0, balanco);
  canvas.drawOval(
    Rect.fromCenter(center: base.translate(0, k * 0.05), width: k * 1.0, height: k * 0.22),
    Paint()..color = const Color(0x33FFFFFF),
  );
  final casco = Path()
    ..moveTo(base.dx - k * 0.48, base.dy - k * 0.22)
    ..lineTo(base.dx + k * 0.48, base.dy - k * 0.22)
    ..lineTo(base.dx + s * k * 0.36, base.dy + k * 0.03)
    ..lineTo(base.dx - s * k * 0.3, base.dy + k * 0.03)
    ..close();
  canvas.drawPath(casco, Paint()..color = const Color(0xFF4A2E16));
  canvas.drawPath(casco, contorno);
  // Escudos na amurada.
  for (var i = -2; i <= 2; i++) {
    final c = base.translate(i * k * 0.16, -k * 0.13);
    canvas.drawCircle(c, k * 0.055, Paint()..color = u.lado.cor);
    canvas.drawCircle(
      c,
      k * 0.055,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1, k * 0.015),
    );
  }
  final mastro = Paint()
    ..color = const Color(0xFF3A2410)
    ..strokeWidth = max(1.2, k * 0.05);
  canvas.drawLine(base.translate(-s * k * 0.05, -k * 0.22), base.translate(-s * k * 0.05, -k * 0.9), mastro);
  final vela = Rect.fromLTRB(
    base.dx - s * k * 0.05 - k * 0.24,
    base.dy - k * 0.84,
    base.dx - s * k * 0.05 + k * 0.24,
    base.dy - k * 0.36,
  );
  final rv = RRect.fromRectAndRadius(vela, Radius.circular(k * 0.05));
  canvas.drawRRect(rv, Paint()..color = u.lado.cor);
  canvas.drawRRect(rv, contorno);
  canvas.drawLine(
    Offset(vela.left, vela.center.dy),
    Offset(vela.right, vela.center.dy),
    Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = max(1, k * 0.03),
  );
  // Balista na proa.
  final proa = base.translate(s * k * 0.3, -k * 0.28);
  final arma = Paint()
    ..color = const Color(0xFF2A1A0A)
    ..strokeWidth = max(1.2, k * 0.045)
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(proa, proa.translate(s * k * 0.2, -k * 0.08), arma);
  canvas.drawLine(proa.translate(0, -k * 0.09), proa.translate(0, k * 0.07), arma);
}

void _pintarBarco(Canvas canvas, Offset p, double t, Unidade u, double agora, Paint contorno) {
  if (u.tipo == TipoUnidade.navio) return _pintarNavio(canvas, p, t, u, agora, contorno);
  final k = t * 1.9;
  final balanco = sin(agora * 2.5 + u.id) * k * 0.03;
  final s = u.direcao;
  final base = p.translate(0, balanco);
  canvas.drawOval(
    Rect.fromCenter(center: base.translate(0, k * 0.05), width: k * 0.95, height: k * 0.22),
    Paint()..color = const Color(0x33FFFFFF),
  );
  final casco = Path()
    ..moveTo(base.dx - k * 0.45, base.dy - k * 0.18)
    ..lineTo(base.dx + k * 0.45, base.dy - k * 0.18)
    ..lineTo(base.dx + k * 0.3, base.dy + k * 0.02)
    ..lineTo(base.dx - k * 0.3, base.dy + k * 0.02)
    ..close();
  canvas.drawPath(casco, Paint()..color = const Color(0xFF8B5A2B));
  canvas.drawPath(casco, contorno);
  canvas.drawLine(
    base.translate(-k * 0.4, -k * 0.13),
    base.translate(k * 0.4, -k * 0.13),
    Paint()
      ..color = const Color(0xFF5C3A1A)
      ..strokeWidth = max(1, k * 0.03),
  );
  final mastro = Paint()
    ..color = const Color(0xFF5C3A1A)
    ..strokeWidth = max(1.2, k * 0.05);
  canvas.drawLine(base.translate(0, -k * 0.18), base.translate(0, -k * 0.85), mastro);
  final vela = Path()
    ..moveTo(base.dx + s * k * 0.03, base.dy - k * 0.8)
    ..quadraticBezierTo(base.dx + s * k * 0.42, base.dy - k * 0.55, base.dx + s * k * 0.03, base.dy - k * 0.26)
    ..close();
  canvas.drawPath(vela, Paint()..color = const Color(0xFFFFF8EC));
  canvas.save();
  canvas.clipPath(vela);
  canvas.drawRect(
    Rect.fromLTRB(base.dx - k * 0.5, base.dy - k * 0.6, base.dx + k * 0.5, base.dy - k * 0.46),
    Paint()..color = u.lado.cor,
  );
  canvas.restore();
  canvas.drawPath(vela, contorno);
  canvas.drawPath(
    Path()
      ..moveTo(base.dx, base.dy - k * 0.85)
      ..lineTo(base.dx - s * k * 0.16, base.dy - k * 0.8)
      ..lineTo(base.dx, base.dy - k * 0.75)
      ..close(),
    Paint()..color = Colors.white,
  );
}

/// 0 = cesta (comida), 1 = machado (madeira), 2 = picareta (ouro), 3 = martelo (obra).
void _ferramenta(Canvas canvas, Offset mao, double k, double s, double balanco, int qual) {
  if (qual < 0) return;
  final cabo = Paint()
    ..color = const Color(0xFF8B5A2B)
    ..strokeWidth = max(1.2, k * 0.06)
    ..strokeCap = StrokeCap.round;
  if (qual == 0) {
    final cesta = Rect.fromCenter(center: mao.translate(0, k * 0.05), width: k * 0.24, height: k * 0.16);
    canvas.drawRRect(
      RRect.fromRectAndRadius(cesta, Radius.circular(k * 0.05)),
      Paint()..color = const Color(0xFFD9A35B),
    );
    canvas.drawCircle(cesta.topCenter, k * 0.06, Paint()..color = const Color(0xFFE5304F));
    return;
  }
  final ang = -1.2 + balanco * 1.1;
  final ponta = mao + Offset(s * cos(ang) * k * 0.4, sin(ang) * k * 0.4);
  canvas.drawLine(mao, ponta, cabo);
  final metal = Paint()..color = const Color(0xFFB8BEC9);
  switch (qual) {
    case 1:
      canvas.drawOval(Rect.fromCenter(center: ponta, width: k * 0.18, height: k * 0.12), metal);
    case 2:
      canvas.drawLine(
        ponta.translate(-k * 0.12, k * 0.04),
        ponta.translate(k * 0.12, -k * 0.04),
        Paint()
          ..color = const Color(0xFFB8BEC9)
          ..strokeWidth = max(1.2, k * 0.06)
          ..strokeCap = StrokeCap.round,
      );
    default:
      canvas.drawRect(Rect.fromCenter(center: ponta, width: k * 0.16, height: k * 0.1), metal);
  }
}

/// Mãozinha que aponta (tutorial).
void pintarDedo(Canvas canvas, Offset alvo, double t, double agora) {
  final pulo = sin(agora * 6).abs() * t * 0.35;
  final ponta = alvo.translate(t * 0.15, t * 0.1 - pulo);
  canvas.drawCircle(
    alvo,
    t * 0.4 + sin(agora * 6).abs() * t * 0.2,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white.withValues(alpha: 0.8),
  );
  final icone = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(Icons.touch_app_rounded.codePoint),
      style: TextStyle(
        fontFamily: Icons.touch_app_rounded.fontFamily,
        package: Icons.touch_app_rounded.fontPackage,
        fontSize: max(34, t * 1.9),
        color: Colors.white,
        shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  icone.paint(canvas, ponta.translate(-icone.width * 0.32, 0));
}

/// Mapinha do canto (mapa grande): mostra tudo de longe e o pedaço que está na tela. Tocar ou arrastar nele leva a
/// câmera até lá.
class MapaPequeno extends StatelessWidget {
  const MapaPequeno({
    super.key,
    required this.mundo,
    required this.era,
    required this.relogio,
    required this.vista,
    required this.irPara,
    this.largura = 84,
  });

  final Mundo mundo;
  final Era era;
  final ValueNotifier<double> relogio;
  final Rect vista;
  final void Function(Offset casa) irPara;
  final double largura;

  @override
  Widget build(BuildContext context) {
    final altura = largura * mundo.altura / mundo.largura;
    void tocar(Offset p) => irPara(Offset(p.dx / largura * mundo.largura, p.dy / altura * mundo.altura));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (d) => tocar(d.localPosition),
      onPanStart: (d) => tocar(d.localPosition),
      onPanUpdate: (d) => tocar(d.localPosition),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: CustomPaint(size: Size(largura, altura), painter: _PintorPequeno(mundo, era, relogio, vista)),
        ),
      ),
    );
  }
}

/// Plaquinha redonda com um número (soldados guardados no QG).
void _placa(Canvas canvas, Offset c, double t, int n) {
  final r = max(8.0, t * 0.3);
  canvas.drawCircle(c, r, Paint()..color = Cores.ouro);
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.2, t * 0.05)
      ..color = const Color(0xFF3B2414),
  );
  final tp = TextPainter(
    text: TextSpan(
      text: '$n',
      style: estilo(r * 1.1, cor: const Color(0xFF3B2414)),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
}

class _PintorPequeno extends CustomPainter {
  _PintorPequeno(this.m, this.era, this.relogio, this.vista) : super(repaint: relogio);
  final Mundo m;
  final Era era;
  final ValueNotifier<double> relogio;
  final Rect vista;

  @override
  void paint(Canvas canvas, Size size) {
    final t = size.width / m.largura;
    Rect r(num x, num y, num w, num h) => Rect.fromLTWH(x * t, y * t, w * t, h * t);
    canvas.drawRect(Offset.zero & size, Paint()..color = era.chaoNo(m.cenario)[1]);
    final agua = Paint()..color = era.aguaNo(m.cenario);
    for (final a in m.agua) {
      canvas.drawRect(r(a.x, a.y, 1, 1).inflate(0.3), agua);
    }
    if (m.temTerras) {
      final nevoa = Paint()..color = const Color(0xFF241B45);
      final b = Mundo.blocoDeTerra;
      for (var j = 0; j < m.altura; j += b) {
        for (var i = 0; i < m.largura; i += b) {
          if (m.fechado(i, j)) canvas.drawRect(r(i, j, b, b).inflate(0.3), nevoa);
        }
      }
    }
    final arvore = Paint()..color = const Color(0x55145A2A);
    final ouro = Paint()..color = Cores.ouro;
    for (final f in m.fontes.values) {
      canvas.drawRect(r(f.x, f.y, 1, 1), f.recurso == Recurso.ouro ? ouro : arvore);
    }
    for (final p in m.predios.values) {
      canvas.drawRect(r(p.x, p.y, p.tamanho, p.tamanho), Paint()..color = p.queimando ? Cores.laranja : p.lado.cor);
    }
    for (final u in m.unidades.values.where((u) => !m.escondido(u))) {
      canvas.drawCircle(Offset(u.x * t, u.y * t), max(1.6, t * 0.45), Paint()..color = u.lado.corEscura);
      canvas.drawCircle(Offset(u.x * t, u.y * t), max(1.1, t * 0.32), Paint()..color = u.lado.cor);
    }
    canvas.drawRect(
      Rect.fromLTRB(vista.left * t, vista.top * t, vista.right * t, vista.bottom * t),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_PintorPequeno velho) => true;
}

/// Muro de pedra e torre forte aparecem desenhados diferente depois da tecnologia.
bool _melhorado(Mundo m, Predio p) => switch (p.tipo) {
  TipoPredio.muro => m.tem(p.lado, Tecnologia.muros),
  TipoPredio.torre || TipoPredio.balista => m.tem(p.lado, Tecnologia.torres),
  _ => false,
};

void _estrela(Canvas canvas, Offset c, double r, bool heroi) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final a = -pi / 2 + i * pi / 5;
    final rr = i.isEven ? r : r * 0.45;
    final pt = c + Offset(cos(a), sin(a)) * rr;
    i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
  }
  path.close();
  canvas.drawPath(path, Paint()..color = heroi ? const Color(0xFFFF7AD9) : const Color(0xFFFFC233));
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(0.8, r * 0.25)
      ..color = const Color(0xFF3A2414),
  );
}

void _saque(Canvas canvas, Offset onde, double t, Saque sq, double idade) {
  final k = (idade / 2.5).clamp(0.0, 1.0);
  final alfa = k < 0.7 ? 1.0 : (1 - k) / 0.3;
  final tamanho = max(12.0, t * 0.55);
  final itens = <(IconData, Color, String)>[
    for (final e in sq.ganho.entries) (e.key.icone, e.key.cor, '+${e.value}'),
    if (sq.aldeoes > 0) (Icons.person_add_alt_1_rounded, Colors.white, '+${sq.aldeoes}'),
  ];
  final sombra = [
    Shadow(
      color: Colors.black.withValues(alpha: 0.8 * alfa),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];
  var y = onde.dy - t * 0.6 - k * t * 1.6 - (itens.length - 1) * tamanho * 1.1;
  for (final (icone, cor, texto) in itens) {
    final pintor = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: String.fromCharCode(icone.codePoint),
            style: TextStyle(
              fontFamily: icone.fontFamily,
              package: icone.fontPackage,
              fontSize: tamanho,
              color: cor.withValues(alpha: alfa),
              shadows: sombra,
            ),
          ),
          TextSpan(
            text: ' $texto',
            style: estilo(tamanho, cor: Colors.white.withValues(alpha: alfa)).copyWith(shadows: sombra),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    pintor.paint(canvas, Offset(onde.dx - pintor.width / 2, y));
    y += tamanho * 1.15;
  }
}

/// Prédio pegando fogo: chamas por cima (crescem com o fogo) e fumaça subindo.
void _incendio(Canvas canvas, Rect r, double t, double agora, double fogo, int semente) {
  final n = (3 + fogo * 5 * r.width / t).round();
  for (var i = 0; i < 4; i++) {
    final k = ((agora * 0.5 + i / 4 + semente * 0.37) % 1);
    final p = Offset(r.center.dx + sin(semente + i * 2.1 + agora) * r.width * 0.2, r.top - k * t * 1.6);
    canvas.drawCircle(
      p,
      t * (0.18 + k * 0.35) * (0.6 + fogo * 0.6),
      Paint()..color = const Color(0xFF5B5B6B).withValues(alpha: 0.45 * (1 - k)),
    );
  }
  for (var i = 0; i < n; i++) {
    final a = i * 0.9 + agora * 4 + semente;
    final x = r.left + r.width * ((i * 0.618 + semente * 0.13) % 1);
    final base = Offset(x, r.top + r.height * (0.35 + 0.4 * ((i * 0.37) % 1)));
    final h = t * (0.35 + 0.35 * sin(a).abs()) * (0.6 + fogo * 0.8);
    final w = t * 0.16 * (0.7 + fogo * 0.5);
    final chama = Path()
      ..moveTo(base.dx - w, base.dy)
      ..quadraticBezierTo(base.dx - w * 0.9, base.dy - h * 0.6, base.dx, base.dy - h)
      ..quadraticBezierTo(base.dx + w * 0.9, base.dy - h * 0.6, base.dx + w, base.dy)
      ..close();
    canvas.drawPath(chama, Paint()..color = const Color(0xFFFF6A1C));
    canvas.drawCircle(base.translate(0, -h * 0.28), w * 0.45, Paint()..color = const Color(0xFFFFE066));
  }
}

/// Água saindo do balde do aldeão até o fogo.
void _agua(Canvas canvas, Offset de, Offset ate, double t, double agora) {
  final gota = Paint()..color = const Color(0xFF5BC8FF);
  for (var i = 0; i < 4; i++) {
    final k = (agora * 1.6 + i / 4) % 1;
    final p = Offset.lerp(de.translate(0, -t * 0.4), ate, k)!.translate(0, -sin(k * pi) * t * 0.5);
    canvas.drawCircle(p, max(1.5, t * 0.07), gota);
  }
}

/// Chamas da armadilha de fogo (somem quando o fogo vai acabando).
void _chamas(Canvas canvas, Offset c, double t, double agora, double resta) {
  final forca = resta.clamp(0.2, 1.0);
  canvas.drawCircle(c, t * raioDoFogo * 0.9, Paint()..color = const Color(0x33FF7A1C));
  for (var i = 0; i < 7; i++) {
    final a = i * 0.9 + agora * 3;
    final p = c + Offset(cos(i * 2.4) * t * 0.7, sin(i * 2.4) * t * 0.45);
    final h = t * (0.45 + 0.25 * sin(a).abs()) * forca;
    final chama = Path()
      ..moveTo(p.dx - t * 0.16, p.dy)
      ..quadraticBezierTo(p.dx - t * 0.14, p.dy - h * 0.6, p.dx, p.dy - h)
      ..quadraticBezierTo(p.dx + t * 0.14, p.dy - h * 0.6, p.dx + t * 0.16, p.dy)
      ..close();
    canvas.drawPath(chama, Paint()..color = const Color(0xFFFF7A1C));
    canvas.drawCircle(p.translate(0, -h * 0.25), t * 0.07, Paint()..color = const Color(0xFFFFE066));
  }
}

/// Armadilha disparando: estacas saltando ou poeira do buraco.
void _estalo(Canvas canvas, Offset c, double t, TipoPredio tipo, double k) {
  if (k < 0 || k > 1) return;
  final alfa = 1 - k;
  if (tipo == TipoPredio.armadilha) {
    final estaca = Paint()..color = const Color(0xFFE8D2A6).withValues(alpha: alfa);
    for (var i = 0; i < 6; i++) {
      final a = -pi / 2 + (i - 2.5) * 0.35;
      final base = c + Offset(cos(a + pi / 2) * t * 0.2, 0);
      final ponta = base + Offset(cos(a), sin(a)) * t * (0.4 + k * 0.5);
      final n = Offset(-(ponta - base).dy, (ponta - base).dx) / (ponta - base).distance * t * 0.06;
      canvas.drawPath(
        Path()
          ..moveTo(base.dx + n.dx, base.dy + n.dy)
          ..lineTo(ponta.dx, ponta.dy)
          ..lineTo(base.dx - n.dx, base.dy - n.dy)
          ..close(),
        estaca,
      );
    }
  } else {
    final cor = tipo == TipoPredio.fogo ? const Color(0xFFFFB347) : const Color(0xFFB89470);
    for (var i = 0; i < 6; i++) {
      final a = i * pi / 3;
      canvas.drawCircle(
        c + Offset(cos(a), sin(a) * 0.6) * t * (0.2 + k * 0.6),
        t * (0.12 + k * 0.1),
        Paint()..color = cor.withValues(alpha: alfa * 0.8),
      );
    }
  }
}
