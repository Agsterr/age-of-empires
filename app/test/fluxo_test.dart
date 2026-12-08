import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mundo.dart';
import 'package:reinos_max/servicos/anuncios.dart';
import 'package:reinos_max/telas/loja_tela.dart';
import 'package:reinos_max/telas/partida_tela.dart';

import 'suporte/capturas.dart';
import 'telas_test.dart' show abrirPartida, jogoPerdido, jogoVencido, progressoDeExemplo;

void main() {
  setUpAll(carregarFontes);

  group('anúncio grande entre fases (intersticial)', () {
    test('nunca nas 3 primeiras fases, depois de 3 em 3', () {
      final politica = PoliticaIntersticial(intervaloMinimo: Duration.zero);
      final agora = DateTime(2026, 12, 8);
      final mostrou = <int>[];
      for (var rodada = 1; rodada <= 12; rodada++) {
        if (politica.deveMostrar(rodadas: rodada, agora: agora)) {
          politica.mostrou(agora);
          mostrou.add(rodada);
        }
      }
      expect(mostrou, [4, 7, 10]);
    });

    test('espera o intervalo mínimo (quem perde rápido não vê anúncio atrás de anúncio)', () {
      final politica = PoliticaIntersticial(intervaloMinimo: const Duration(seconds: 90));
      var agora = DateTime(2026, 12, 8, 10);
      for (var r = 1; r <= 4; r++) {
        politica.deveMostrar(rodadas: r, agora: agora);
      }
      politica.mostrou(agora);
      agora = agora.add(const Duration(seconds: 30));
      for (var r = 5; r <= 7; r++) {
        expect(politica.deveMostrar(rodadas: r, agora: agora), isFalse);
      }
      agora = agora.add(const Duration(minutes: 2));
      expect(politica.deveMostrar(rodadas: 8, agora: agora), isTrue);
    });
  });

  group('partida de verdade', () {
    testWidgets('tocar no Centro e em Aldeão treina; tocar numa árvore manda cortar; tudo sem fim de turno', (
      tester,
    ) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(2);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, parado: true),
        ),
      );
      await esperar(tester, 300);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      final m = estado.m;
      final c = m.centroDe(Lado.jogador)!;
      estado.tocarEm(c.cx, c.cy);
      await esperar(tester, 300);
      final comida = m.recurso(Lado.jogador, Recurso.comida);
      await tester.tap(find.text('Aldeão').last);
      await tester.pump();
      expect(c.fila, [TipoUnidade.aldeao]);
      expect(m.recurso(Lado.jogador, Recurso.comida), comida - 50);
      final antes = m.aldeoesDe(Lado.jogador).length;
      estado.avancar(dadosDaUnidade[TipoUnidade.aldeao]!.tempo + 1);
      expect(m.aldeoesDe(Lado.jogador).length, antes + 1);
      expect(find.text('Fim do turno'), findsNothing);
    });

    testWidgets('o botão Fazer do Leo segue o conselho', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(2);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, parado: true),
        ),
      );
      await esperar(tester, 300);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      final parados = estado.m.oficios(Lado.jogador)[null]!;
      expect(find.text('Fazer'), findsOneWidget);
      await tester.tap(find.text('Fazer'));
      await esperar(tester, 300);
      final depois = estado.m.oficios(Lado.jogador)[null]!;
      final filas = estado.m.prediosDe(Lado.jogador).fold(0, (n, p) => n + p.fila.length);
      expect(depois < parados || filas > 0 || estado.m.prediosDe(Lado.jogador).any((p) => !p.pronto), isTrue);
    });

    testWidgets('vencer guarda estrelas, moedas e libera a próxima; dobrar moedas com anúncio', (tester) async {
      telaDeCelular(tester);
      final anuncios = AnunciosFalsos();
      final s = await servicosDeTeste(valores: {'faseLiberada': 4, 'moedas': 0}, anuncios: anuncios);
      final f = faseNumero(4);
      final j = jogoVencido(f);
      await abrirPartida(tester, s, f, j, '', ms: 1200);
      final estrelas = f.estrelas(j.mundo.tempo);
      final premio = f.premio + estrelas * 5;
      expect(s.progresso.faseLiberada, 5);
      expect(s.progresso.estrelas(4), estrelas);
      expect(s.progresso.moedas, premio);
      await tester.tap(find.text('Dobrar moedas'));
      await esperar(tester, 300);
      expect(anuncios.premiados, 1);
      expect(s.progresso.moedas, premio * 2);
      expect(find.text('Dobrar moedas'), findsNothing);
      await tester.tap(find.text('Próxima fase'));
      await esperar(tester, 900);
      expect(anuncios.intersticiais, [s.progresso.rodadas]);
      expect(find.textContaining('Fase 5'), findsOneWidget);
    });

    testWidgets('segunda chance: anúncio falhou = continua derrota', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo, anuncios: AnunciosFalsos(premiadoFunciona: false));
      final f = faseNumero(12);
      final j = jogoPerdido(f);
      await abrirPartida(tester, s, f, j, '', ms: 1200);
      await tester.tap(find.text('Segunda chance'));
      await esperar(tester, 300);
      expect(j.mundo.fim, Fim.derrota);
      expect(find.textContaining('não carregou'), findsOneWidget);
    });

    testWidgets('segunda chance com anúncio: o Centro volta com 3 soldados', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(12);
      final j = jogoPerdido(f);
      await abrirPartida(tester, s, f, j, '', ms: 1200);
      final soldados = j.mundo.soldadosDe(Lado.jogador).length;
      await tester.tap(find.text('Segunda chance'));
      await esperar(tester, 300);
      expect(j.mundo.fim, Fim.emAndamento);
      expect(j.mundo.centroDe(Lado.jogador), isNotNull);
      expect(j.mundo.soldadosDe(Lado.jogador).length, soldados + 3);
      expect(find.text('Segunda chance'), findsNothing);
    });

    testWidgets('poder sem estoque: o anúncio dá um e o reforço chega na hora', (tester) async {
      telaDeCelular(tester);
      final anuncios = AnunciosFalsos();
      final s = await servicosDeTeste(valores: {'reforco': 0, 'faseLiberada': 8}, anuncios: anuncios);
      final f = faseNumero(8);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, parado: true),
        ),
      );
      await esperar(tester, 300);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      final antes = estado.m.soldadosDe(Lado.jogador).length;
      await tester.tap(find.byIcon(Icons.add_moderator_rounded));
      await esperar(tester, 300);
      expect(anuncios.premiados, 1);
      expect(estado.m.soldadosDe(Lado.jogador).length, antes + 3);
      expect(s.progresso.reforcos, 0);
    });

    testWidgets('carroça do estoque: +100 de cada recurso', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: {'carroca': 2, 'faseLiberada': 8});
      final f = faseNumero(8);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, parado: true),
        ),
      );
      await esperar(tester, 300);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      final ouro = estado.m.recurso(Lado.jogador, Recurso.ouro);
      await tester.tap(find.byIcon(Icons.local_shipping_rounded));
      await esperar(tester, 300);
      expect(estado.m.recurso(Lado.jogador, Recurso.ouro), ouro + 100);
      expect(s.progresso.carrocas, 1);
    });
  });

  group('tesouro', () {
    testWidgets('comprar reforço com moedas e abrir o baú só uma vez por dia', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: {'moedas': 50, 'reforco': 0});
      await tester.pumpWidget(appDeTeste(s, tela: LojaTela(servicos: s)));
      await esperar(tester);
      await tester.tap(find.text('${LojaTela.precoReforco}'));
      await esperar(tester, 300);
      expect(s.progresso.reforcos, 1);
      expect(s.progresso.moedas, 10);
      await tester.tap(find.text('Abrir'));
      await esperar(tester, 300);
      expect(s.progresso.moedas, 10 + LojaTela.moedasDoBau);
      expect(find.text('Volte amanhã'), findsOneWidget);
    });
  });
}
