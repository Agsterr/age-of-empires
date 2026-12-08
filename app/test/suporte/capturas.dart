import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reinos_max/app.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mundo.dart';
import 'package:reinos_max/servicos/anuncios.dart';
import 'package:reinos_max/servicos/progresso.dart';
import 'package:reinos_max/servicos/servicos.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Salva PNG só com `--dart-define=CAPTURAS=true` (veja docs/TELAS.md).
const salvarCapturas = bool.fromEnvironment('CAPTURAS');

final chaveRaiz = GlobalKey();

/// Carrega a fonte do jogo e os ícones de verdade (sem isso o teste mostra caixinhas).
Future<void> carregarFontes() async {
  final fredoka = FontLoader('Fredoka')
    ..addFont(rootBundle.load('assets/fontes/Fredoka-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fontes/Fredoka-Bold.ttf'));
  await fredoka.load();
  final flutter = Platform.environment['FLUTTER_ROOT'];
  final icones = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icones.existsSync()) {
    final bytes = icones.readAsBytesSync();
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

/// Anúncios de mentira: registram o que foi pedido e mostram um banner cinza (para ver o espaço que ele ocupa).
class AnunciosFalsos implements Anuncios {
  AnunciosFalsos({this.premiadoFunciona = true, this.mostrarBanner = true});

  final bool premiadoFunciona;
  final bool mostrarBanner;
  int premiados = 0;
  final intersticiais = <int>[];

  @override
  Future<void> iniciar() async {}

  @override
  Future<bool> mostrarPremiado() async {
    premiados++;
    return premiadoFunciona;
  }

  @override
  Future<void> talvezIntersticial({required int rodadas}) async => intersticiais.add(rodadas);

  @override
  Widget banner() => mostrarBanner
      ? Container(
          height: 50,
          width: double.infinity,
          color: const Color(0xFFE5E7EB),
          alignment: Alignment.center,
          child: const Text('Anúncio (banner)', style: TextStyle(color: Color(0xFF6B7280), fontSize: 14)),
        )
      : const SizedBox.shrink();
}

Future<Servicos> servicosDeTeste({
  Map<String, Object> valores = const {},
  bool dicas = false,
  Anuncios? anuncios,
  int semente = 1,
  String idioma = 'pt',
}) async {
  SharedPreferences.setMockInitialValues({'idioma': idioma, ...valores});
  final progresso = await Progresso.carregar();
  return Servicos(
    progresso: progresso,
    anuncios: anuncios ?? AnunciosFalsos(),
    sorte: Random(semente),
    hoje: () => DateTime(2026, 12, 8, 10),
    mostrarDicas: dicas,
    ritmo: Duration.zero,
  );
}

/// Tela de celular comum (360 x 780 dp, 3x).
void telaDeCelular(WidgetTester tester, {Size tamanho = const Size(360, 780), double fonte = 1, double dpr = 3}) {
  tester.view
    ..devicePixelRatio = dpr
    ..physicalSize = tamanho * dpr;
  tester.platformDispatcher.textScaleFactorTestValue = fonte;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// O app inteiro (ou uma tela), envolto para poder virar imagem.
Widget appDeTeste(Servicos servicos, {Widget? tela}) => RepaintBoundary(
  key: chaveRaiz,
  child: ReinosApp(servicos: servicos, home: tela),
);

/// Avança as animações sem esperar elas pararem (as estrelas do céu e o brilho nunca param).
Future<void> esperar(WidgetTester tester, [int ms = 900]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> capturar(WidgetTester tester, String nome, {String pasta = '../docs/telas'}) async {
  if (!salvarCapturas) return;
  await tester.runAsync(() async {
    final caixa = chaveRaiz.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final imagem = await caixa.toImage(pixelRatio: tester.view.devicePixelRatio);
    final png = await imagem.toByteData(format: ui.ImageByteFormat.png);
    File('$pasta/$nome.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Uma partida já andando: o piloto automático joga [segundos] pelo jogador (sempre igual).
Jogo jogoDeExemplo(Fase fase, {double segundos = 120}) {
  final j = fase.nova();
  final piloto = PilotoAutomatico();
  while (j.mundo.tempo < segundos && j.mundo.fim == Fim.emAndamento) {
    piloto.passo(j.mundo, 0.1);
    j.passo(0.1);
  }
  return j;
}

/// Joga a fase até acabar (ou o limite de tempo).
void jogarAteOFim(Jogo j, {double limite = 1500}) {
  final piloto = PilotoAutomatico();
  while (j.mundo.tempo < limite && j.mundo.fim == Fim.emAndamento) {
    piloto.passo(j.mundo, 0.1);
    j.passo(0.1);
  }
}
