import 'package:material_ui/material_ui.dart';

import '../jogo/fases.dart';
import '../jogo/mundo.dart';
import 'campo.dart';
import 'predios.dart';

/// Desenho pequeno de uma unidade, prédio ou recurso (botões do painel), igual ao do mapa.
class Miniatura extends StatelessWidget {
  const Miniatura.unidade(this.unidade, {super.key, this.tamanho = 40, this.lado = Lado.jogador})
    : predio = null,
      fonte = null,
      era = Era.pedra;
  const Miniatura.predio(this.predio, {super.key, this.tamanho = 40, this.lado = Lado.jogador, this.era = Era.pedra})
    : unidade = null,
      fonte = null;
  const Miniatura.fonte(this.fonte, {super.key, this.tamanho = 40, this.era = Era.pedra})
    : unidade = null,
      predio = null,
      lado = Lado.jogador;

  final TipoUnidade? unidade;
  final TipoPredio? predio;
  final TipoFonte? fonte;
  final double tamanho;
  final Lado lado;
  final Era era;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: tamanho,
      child: CustomPaint(painter: _Pintor(this)),
    ),
  );
}

class _Pintor extends CustomPainter {
  _Pintor(this.m);
  final Miniatura m;

  @override
  void paint(Canvas canvas, Size size) {
    final t = size.width;
    if (m.unidade case final tipo?) {
      final u = Unidade(0, m.lado, tipo, 0, 0)
        ..direcao = 1
        ..oficio = tipo == TipoUnidade.aldeao ? Recurso.madeira : null
        ..tarefa = tipo == TipoUnidade.aldeao ? Tarefa.coletar : Tarefa.parado;
      final escala = tipo == TipoUnidade.cavaleiro || tipo == TipoUnidade.catapulta ? 0.62 : 0.78;
      pintarUnidade(canvas, Offset(t * 0.5, t * 0.9), t * escala, u, 0);
    } else if (m.predio case final tipo?) {
      final lado = dadosDoPredio[tipo]!.tamanho;
      final caixa = lado == 1
          ? Rect.fromLTWH(t * 0.25, t * 0.45, t * 0.5, t * 0.5)
          : Rect.fromLTWH(t * 0.05, t * (lado == 3 ? 0.08 : 0.1), t * 0.9, t * 0.9);
      pintarPredio(canvas, caixa, tipo, m.lado, m.era);
    } else if (m.fonte case final tipo?) {
      if (tipo == TipoFonte.arvore) {
        pintarArvore(canvas, Offset(t * 0.5, t * 0.95), t * 0.8, m.era, 1);
      } else {
        final f = Fonte(0, tipo, 0, 0);
        _pintarFonte(canvas, f, t);
      }
    }
  }

  void _pintarFonte(Canvas canvas, Fonte f, double t) {
    final c = Offset(t * 0.5, t * 0.55);
    if (f.tipo == TipoFonte.frutas) {
      canvas.drawCircle(c.translate(-t * 0.16, t * 0.05), t * 0.26, Paint()..color = const Color(0xFF2E9E44));
      canvas.drawCircle(c.translate(t * 0.16, t * 0.05), t * 0.26, Paint()..color = const Color(0xFF2E9E44));
      canvas.drawCircle(c.translate(0, -t * 0.08), t * 0.28, Paint()..color = const Color(0xFF3DBB55));
      for (var i = 0; i < 6; i++) {
        final p = c.translate([-0.18, 0.0, 0.18, -0.1, 0.1, 0.0][i] * t, [-0.05, -0.18, -0.03, 0.1, 0.12, 0.02][i] * t);
        canvas.drawCircle(p, t * 0.07, Paint()..color = const Color(0xFFE5304F));
      }
    } else {
      canvas.drawOval(
        Rect.fromCenter(center: c.translate(0, t * 0.06), width: t * 0.85, height: t * 0.55),
        Paint()..color = const Color(0xFF6E7488),
      );
      canvas.drawOval(
        Rect.fromCenter(center: c, width: t * 0.78, height: t * 0.48),
        Paint()..color = const Color(0xFF9AA0B5),
      );
      for (var i = 0; i < 4; i++) {
        final p = c.translate([-0.18, 0.12, 0.0, 0.2][i] * t, [-0.04, -0.08, 0.08, 0.06][i] * t);
        canvas.drawCircle(p, t * 0.09, Paint()..color = const Color(0xFFFFC83D));
      }
    }
  }

  @override
  bool shouldRepaint(_Pintor velho) => velho.m.unidade != m.unidade || velho.m.predio != m.predio;
}
