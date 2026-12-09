import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mundo.dart';
import 'package:reinos_max/servicos/servicos.dart';
import 'package:reinos_max/telas/ajuda_tela.dart';
import 'package:reinos_max/telas/loja_tela.dart';
import 'package:reinos_max/telas/mapa_tela.dart';
import 'package:reinos_max/telas/partida_tela.dart';
import 'package:reinos_max/widgets/campo.dart';

import 'suporte/capturas.dart';

/// Progresso de quem já jogou um pouco: 14 fases vencidas.
final progressoDeExemplo = <String, Object>{
  'faseLiberada': 15,
  'moedas': 345,
  'reforco': 3,
  'carroca': 2,
  for (var n = 1; n < 15; n++) 'estrelas_$n': [3, 2, 3, 1][n % 4],
};

/// Partida vencida pelo piloto automático (para a tela de vitória).
Jogo jogoVencido(Fase f) {
  final j = f.nova();
  jogarAteOFim(j);
  expect(j.mundo.fim, Fim.vitoria);
  return j;
}

/// Partida perdida: o centro do jogador cai.
Jogo jogoPerdido(Fase f) {
  final j = jogoDeExemplo(f, segundos: 60);
  final c = j.mundo.centroDe(Lado.jogador)!;
  j.mundo.predios.remove(c.id);
  j.passo(0.1);
  expect(j.mundo.fim, Fim.derrota);
  return j;
}

/// Abre a partida parada (o tempo só anda quando o teste manda).
Future<PartidaTelaState> abrirPartida(
  WidgetTester tester,
  Servicos s,
  Fase f,
  Jogo j,
  String nome, {
  int ms = 900,
}) async {
  await tester.pumpWidget(
    appDeTeste(
      s,
      tela: PartidaTela(servicos: s, fase: f, jogo: j, parado: true),
    ),
  );
  await esperar(tester, 300);
  final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
  estado.avancar(0.05);
  await esperar(tester, ms);
  if (nome.isNotEmpty) await capturar(tester, nome);
  return estado;
}

Future<void> abrir(WidgetTester tester, Servicos s, Widget tela, String nome, {int ms = 900}) async {
  await tester.pumpWidget(appDeTeste(s, tela: tela));
  await esperar(tester, ms);
  await capturar(tester, nome);
}

void main() {
  setUpAll(carregarFontes);

  group('celular 360x780', () {
    testWidgets('início de quem acabou de instalar', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste();
      await tester.pumpWidget(appDeTeste(s));
      await esperar(tester);
      expect(find.text('JOGAR'), findsOneWidget);
      await capturar(tester, '01-inicio');
    });

    testWidgets('mapa de fases', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await abrir(tester, s, MapaTela(servicos: s), '02-fases');
      expect(find.text('Idade do Bronze'), findsOneWidget);
    });

    testWidgets('partida no meio: aldeões trabalhando', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 150), '03-partida');
      expect(find.text('Construir'), findsOneWidget);
      expect(find.text('Fim do turno'), findsNothing);
    });

    testWidgets('partida: centro escolhido mostra o treino', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      final j = jogoDeExemplo(f, segundos: 150);
      final estado = await abrirPartida(tester, s, f, j, '04-centro', ms: 300);
      final c = j.mundo.centroDe(Lado.jogador)!;
      estado.tocarEm(c.cx, c.cy);
      await esperar(tester, 500);
      expect(estado.predioSelecionado, c.id);
      expect(find.text('Aldeão'), findsWidgets);
      await capturar(tester, '04-centro');
    });

    testWidgets('partida: menu de construir', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 150), '05-construir', ms: 300);
      await tester.tap(find.text('Construir'));
      await esperar(tester, 500);
      expect(find.text('Quartel'), findsWidgets);
      await capturar(tester, '05-construir');
    });

    testWidgets('partida: exército atacando', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(16);
      final j = jogoDeExemplo(f, segundos: 200);
      j.mundo.atacarBase(Lado.jogador);
      for (var i = 0; i < 120; i++) {
        j.passo(0.1);
      }
      await abrirPartida(tester, s, f, j, '06-ataque');
    });

    testWidgets('modo automático: ligar aldeões e construções', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      final estado = await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 150), '', ms: 300);
      await tester.tap(find.text('Auto'));
      await esperar(tester, 600);
      expect(find.text('Modo automático'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('auto_aldeoes')));
      await tester.tap(find.byKey(const ValueKey('auto_construcoes')));
      await esperar(tester, 400);
      await capturar(tester, '18-auto');
      expect(s.progresso.autoLigado('aldeoes'), isTrue);
      expect(s.progresso.autoLigado('construcoes'), isTrue);
      expect(s.progresso.autoLigado('soldados'), isFalse);
      expect(estado.auto.aldeoes && estado.auto.construcoes, isTrue);
      await tester.tapAt(const Offset(180, 100));
      await esperar(tester, 600);
      expect(find.text('Auto ligado'), findsOneWidget);
      await capturar(tester, '19-auto-ligado');
    });

    testWidgets('vitória', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(4);
      await abrirPartida(tester, s, f, jogoVencido(f), '07-vitoria', ms: 1500);
      expect(find.text('VITÓRIA!'), findsOneWidget);
    });

    testWidgets('derrota com segunda chance', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(12);
      await abrirPartida(tester, s, f, jogoPerdido(f), '08-derrota', ms: 1500);
      expect(find.text('Segunda chance'), findsOneWidget);
    });

    testWidgets('tesouro', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await abrir(tester, s, LojaTela(servicos: s), '09-tesouro');
      expect(find.text('Baú do dia'), findsOneWidget);
    });

    testWidgets('como jogar', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste();
      for (var i = 0; i < AjudaTela.paginas; i++) {
        await abrir(tester, s, AjudaTela(key: ValueKey(i), servicos: s, paginaInicial: i), '11-como-jogar-${i + 1}');
      }
    });

    testWidgets('era medieval com dois inimigos', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(26);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 180), '12-medieval');
    });

    testWidgets('era imperial', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(38);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 180), '13-imperial');
    });

    testWidgets('era do ouro com rio e pontes', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(41);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 160), '40-ouro-rio');
    });

    testWidgets('mapa grande: arrastar o dedo anda pelo mapa; o mapinha leva longe', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(56);
      final estado = await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 160), '41-lendaria-tres-reinos');
      expect(find.byKey(const ValueKey('mapinha')), findsOneWidget);
      final antes = estado.camera!;
      // Arrastar para baixo mostra o que está mais em cima do mapa.
      await tester.dragFrom(tester.getCenter(find.byType(Campo)), const Offset(0, 260));
      await esperar(tester, 300);
      expect(estado.camera!.dy, lessThan(antes.dy - 5));
      await capturar(tester, '42-lendaria-arrastado');
      // Tocar no alto do mapinha leva a câmera até os inimigos de cima.
      await tester.tapAt(tester.getTopLeft(find.byKey(const ValueKey('mapinha'))) + const Offset(36, 6));
      await esperar(tester, 300);
      expect(estado.camera!.dy, lessThan(15)); // meia tela de altura: já mostra o topo
      // O botão da casa volta para a vila.
      await tester.tap(find.byKey(const ValueKey('minhaVila')));
      await esperar(tester, 300);
      expect(estado.camera!.dy, greaterThan(25));
    });

    testWidgets('mapa pequeno: sem mapinha', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 60), '', ms: 300);
      expect(find.byKey(const ValueKey('mapinha')), findsNothing);
    });
  });

  group('outros idiomas', () {
    testWidgets('início em inglês', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(idioma: 'en');
      await tester.pumpWidget(appDeTeste(s));
      await esperar(tester);
      expect(find.text('PLAY'), findsOneWidget);
      await capturar(tester, '14-inicio-en');
    });

    testWidgets('partida em espanhol', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(idioma: 'es', valores: progressoDeExemplo);
      final f = faseNumero(14);
      final j = jogoDeExemplo(f, segundos: 150);
      final estado = await abrirPartida(tester, s, f, j, '15-partida-es', ms: 300);
      final q = j.mundo.prediosDe(Lado.jogador).firstWhere((p) => p.tipo == TipoPredio.quartel);
      estado.tocarEm(q.cx, q.cy);
      await esperar(tester, 500);
      expect(find.text('Construir'), findsNothing);
      await capturar(tester, '15-partida-es');
    });
  });

  group('tela pequena (320x600) com fonte grande (1,3x)', () {
    const pequena = Size(320, 600);

    testWidgets('início', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await tester.pumpWidget(appDeTeste(s));
      await esperar(tester);
      await capturar(tester, '20-pequena-inicio');
    });

    testWidgets('partida', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 150), '21-pequena-partida');
    });

    testWidgets('partida com três reinos', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(48);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 150), '28-pequena-tres-reinos');
    });

    testWidgets('partida: quartel escolhido', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      final j = jogoDeExemplo(f, segundos: 150);
      final estado = await abrirPartida(tester, s, f, j, '22-pequena-quartel', ms: 300);
      final q = j.mundo.prediosDe(Lado.jogador).firstWhere((p) => p.tipo == TipoPredio.quartel);
      estado.tocarEm(q.cx, q.cy);
      await esperar(tester, 500);
      await capturar(tester, '22-pequena-quartel');
    });

    testWidgets('partida: construir', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 150), '23-pequena-construir', ms: 300);
      await tester.tap(find.text('Construir'));
      await esperar(tester, 500);
      await capturar(tester, '23-pequena-construir');
    });

    testWidgets('vitória', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(4);
      await abrirPartida(tester, s, f, jogoVencido(f), '24-pequena-vitoria', ms: 1500);
    });

    testWidgets('fases', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await abrir(tester, s, MapaTela(servicos: s), '25-pequena-fases');
    });

    testWidgets('tesouro', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await abrir(tester, s, LojaTela(servicos: s), '26-pequena-tesouro');
    });

    testWidgets('como jogar', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste();
      await abrir(tester, s, AjudaTela(servicos: s, paginaInicial: 4), '27-pequena-como-jogar');
    });
  });

  group('tablet 800x1280', () {
    testWidgets('partida', (tester) async {
      telaDeCelular(tester, tamanho: const Size(800, 1280), dpr: 2);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(26);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 180), '30-tablet-partida');
    });

    testWidgets('partida lendária', (tester) async {
      telaDeCelular(tester, tamanho: const Size(800, 1280), dpr: 2);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(58);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 180), '32-tablet-lendaria');
    });

    testWidgets('início', (tester) async {
      telaDeCelular(tester, tamanho: const Size(800, 1280), dpr: 2);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await tester.pumpWidget(appDeTeste(s));
      await esperar(tester);
      await capturar(tester, '31-tablet-inicio');
    });
  });
}
