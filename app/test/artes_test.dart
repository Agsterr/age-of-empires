import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/regras.dart';
import 'package:reinos_max/servicos/servicos.dart';
import 'package:reinos_max/tema.dart';
import 'package:reinos_max/telas/inicio_tela.dart';
import 'package:reinos_max/telas/mapa_tela.dart';
import 'package:reinos_max/telas/partida_tela.dart';
import 'package:reinos_max/widgets/mascote.dart';
import 'package:reinos_max/widgets/campo.dart';

import 'suporte/capturas.dart';
import 'telas_test.dart' show jogoVencido, progressoDeExemplo;

/// Títulos das imagens de telefone em cada idioma da loja.
const _titulos = {
  'pt': [
    'Crie aldeões e construa sua vila!',
    'O Leo ensina e dá conselhos',
    '60 fases em 6 eras',
    'Treine o exército e ataque!',
    'Ganhe estrelas e moedas',
    'Cavaleiros, torres e catapultas',
  ],
  'en': [
    'Make villagers and build your town!',
    'Leo teaches and gives advice',
    '60 levels in 6 ages',
    'Train your army and attack!',
    'Earn stars and coins',
    'Knights, towers and catapults',
  ],
  'es': [
    '¡Crea aldeanos y construye tu pueblo!',
    'Leo enseña y da consejos',
    '60 niveles en 6 eras',
    '¡Entrena tu ejército y ataca!',
    'Gana estrellas y monedas',
    'Caballeros, torres y catapultas',
  ],
};

const _destaque = {
  'pt': 'Estratégia em tempo real · 60 fases',
  'en': 'Real-time strategy · 60 levels',
  'es': 'Estrategia en tiempo real · 60 niveles',
};

/// Ícone, imagem de destaque e as imagens de telefone da ficha da Play Store.
/// Gere com: flutter test test/artes_test.dart --dart-define=CAPTURAS=true
void main() {
  setUpAll(carregarFontes);

  Future<void> arte(
    WidgetTester tester,
    Size tamanho,
    Widget w,
    String nome,
    String pasta, {
    String idioma = 'pt',
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = tamanho;
    addTearDown(tester.view.reset);
    final s = await servicosDeTeste(
      valores: progressoDeExemplo,
      anuncios: AnunciosFalsos(mostrarBanner: false),
      idioma: idioma,
    );
    await tester.pumpWidget(appDeTeste(s, tela: w));
    await esperar(tester, 1200);
    await capturar(tester, nome, pasta: pasta);
  }

  testWidgets('ícone 512', (tester) async {
    await arte(tester, const Size(512, 512), const Icone(), 'icone-512', '../docs/artes');
  });

  testWidgets('ícone adaptativo (só a frente, fundo transparente)', (tester) async {
    await arte(tester, const Size(432, 432), const Icone(fundo: false), 'icone-adaptativo-frente', '../docs/artes');
  });

  for (final idioma in _titulos.keys) {
    testWidgets('destaque 1024x500 ($idioma)', (tester) async {
      await arte(
        tester,
        const Size(1024, 500),
        _Destaque(_destaque[idioma]!),
        'destaque-1024x500-$idioma',
        '../docs/artes',
        idioma: idioma,
      );
    });

    group('imagens de telefone 1080x1920 ($idioma)', () {
      final titulos = _titulos[idioma]!;
      final pasta = '../docs/play-store/$idioma';

      Future<void> vitrine(
        WidgetTester tester,
        String nome,
        String titulo,
        Widget Function(Servicos) tela, {
        void Function(PartidaTelaState)? antes,
      }) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(1080, 1920);
        addTearDown(tester.view.reset);
        final s = await servicosDeTeste(
          valores: progressoDeExemplo,
          anuncios: AnunciosFalsos(mostrarBanner: false),
          idioma: idioma,
        );
        await tester.pumpWidget(
          appDeTeste(
            s,
            tela: _Vitrine(titulo: titulo, tela: tela(s)),
          ),
        );
        await esperar(tester, 900);
        final partida = find.byType(PartidaTela);
        if (antes != null && partida.evaluate().isNotEmpty) {
          antes(tester.state<PartidaTelaState>(partida));
          await esperar(tester, 600);
        }
        await capturar(tester, nome, pasta: pasta);
      }

      testWidgets('1 partida', (tester) async {
        final f = faseNumero(14);
        final j = jogoDeExemplo(f, segundos: 150);
        await vitrine(tester, '1-partida', titulos[0], (s) => PartidaTela(servicos: s, fase: f, jogo: j, parado: true));
      });

      testWidgets('2 conselho', (tester) async {
        final f = faseNumero(16);
        final j = jogoDeExemplo(f, segundos: 200);
        await vitrine(
          tester,
          '2-conselho',
          titulos[1],
          (s) => PartidaTela(servicos: s, fase: f, jogo: j, parado: true),
        );
      });

      testWidgets('3 fases', (tester) async {
        await vitrine(tester, '3-fases', titulos[2], (s) => MapaTela(servicos: s));
      });

      testWidgets('4 ataque', (tester) async {
        final f = faseNumero(26);
        final j = jogoDeExemplo(f, segundos: 240);
        j.mundo.atacarBase(Lado.jogador);
        for (var i = 0; i < 150; i++) {
          j.passo(0.1);
        }
        await vitrine(tester, '4-ataque', titulos[3], (s) => PartidaTela(servicos: s, fase: f, jogo: j, parado: true));
      });

      testWidgets('5 vitória', (tester) async {
        final f = faseNumero(4);
        final j = jogoVencido(f);
        await vitrine(
          tester,
          '5-vitoria',
          titulos[4],
          (s) => PartidaTela(servicos: s, fase: f, jogo: j, parado: true),
          antes: (e) => e.avancar(0.05),
        );
      });

      testWidgets('6 imperial', (tester) async {
        final f = faseNumero(38);
        final j = jogoDeExemplo(f, segundos: 200);
        await vitrine(
          tester,
          '6-imperial',
          titulos[5],
          (s) => PartidaTela(servicos: s, fase: f, jogo: j, parado: true),
        );
      });
    });
  }
}

/// Ícone do app: o Leo de coroa sobre raios dourados.
class Icone extends StatelessWidget {
  const Icone({super.key, this.fundo = true});
  final bool fundo;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Raios(fundo),
    child: Center(
      child: FractionallySizedBox(
        // No adaptativo, o conteúdo fica no círculo central (o Android corta as bordas).
        widthFactor: fundo ? 0.92 : 0.62,
        heightFactor: fundo ? 0.92 : 0.62,
        child: Transform.translate(
          offset: const Offset(0, 6),
          child: CustomPaint(painter: PintorLeo(Humor.feliz), size: Size.infinite),
        ),
      ),
    ),
  );
}

class _Raios extends CustomPainter {
  _Raios(this.fundo);
  final bool fundo;

  @override
  void paint(Canvas canvas, Size size) {
    if (!fundo) return;
    final tudo = Offset.zero & size;
    canvas.drawRect(
      tudo,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.1),
          radius: 0.85,
          colors: [Color(0xFF9B6BFF), Color(0xFF4B23B8), Color(0xFF1A1446)],
          stops: [0, 0.6, 1],
        ).createShader(tudo),
    );
    final c = size.center(Offset.zero);
    for (var i = 0; i < 16; i++) {
      final a = i * pi / 8;
      final raio = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + cos(a - 0.09) * size.width, c.dy + sin(a - 0.09) * size.width)
        ..lineTo(c.dx + cos(a + 0.09) * size.width, c.dy + sin(a + 0.09) * size.width)
        ..close();
      canvas.drawPath(raio, Paint()..color = const Color(0x22FFC83D));
    }
  }

  @override
  bool shouldRepaint(_Raios old) => false;
}

class _Destaque extends StatelessWidget {
  const _Destaque(this.frase);
  final String frase;

  @override
  Widget build(BuildContext context) {
    final f = faseNumero(16);
    final j = jogoDeExemplo(f, segundos: 200);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Cores.fundoEscuro, Cores.fundoMeio, Color(0xFF8B4BE8)]),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          children: [
            const SizedBox(width: 30),
            const Mascote(tamanho: 230, humor: Humor.piscando),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 200, child: Logo(escala: 1.6)),
                  const SizedBox(height: 10),
                  Text(
                    frase,
                    textAlign: TextAlign.center,
                    style: estilo(26, cor: Cores.ouro).copyWith(shadows: sombraTexto),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: SizedBox(
                width: 260,
                height: 420,
                // Só a vila do jogador, ampliada (o mapa inteiro deixaria tudo pequeno).
                child: OverflowBox(
                  maxWidth: 520,
                  maxHeight: 728,
                  alignment: Alignment.bottomCenter,
                  child: Campo(mundo: j.mundo, era: f.era, relogio: ValueNotifier(1.0)),
                ),
              ),
            ),
            const SizedBox(width: 30),
          ],
        ),
      ),
    );
  }
}

/// Título grande em cima e a tela real do jogo num "celular".
class _Vitrine extends StatelessWidget {
  const _Vitrine({required this.titulo, required this.tela});
  final String titulo;
  final Widget tela;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFB02E), Color(0xFFFF4F8B), Color(0xFF6D3BE0)],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 70),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50),
            child: Text(
              titulo,
              textAlign: TextAlign.center,
              style: estilo(84, altura: 1.05).copyWith(shadows: sombraTexto),
            ),
          ),
          const SizedBox(height: 50),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 110),
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF111827),
                borderRadius: BorderRadius.vertical(top: Radius.circular(70)),
                boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 40)],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(56)),
                // A tela é desenhada como num celular de 390 dp e ampliada.
                child: FittedBox(
                  fit: BoxFit.fitWidth,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 390,
                    height: 390 * 1.95,
                    child: MediaQuery(
                      data: MediaQuery.of(context).copyWith(size: const Size(390, 390 * 1.95)),
                      child: tela,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
