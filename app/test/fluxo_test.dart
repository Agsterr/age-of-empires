import 'package:flutter_test/flutter_test.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mapa.dart';
import 'package:reinos_max/jogo/partida.dart';
import 'package:reinos_max/servicos/anuncios.dart';
import 'package:reinos_max/telas/loja_tela.dart';
import 'package:reinos_max/telas/partida_tela.dart';

import 'suporte/capturas.dart';
import 'telas_test.dart' show partidaPerdida, partidaVencida, progressoDeExemplo;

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
    testWidgets('tocar no seu território e no vizinho conquista; fim do turno: o inimigo joga e volta a vez', (
      tester,
    ) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste();
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: faseNumero(3)),
        ),
      );
      await esperar(tester);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      final p = estado.partida;
      final castelo = p.mapa.castelo(Dono.jogador)!;
      final alvo = p.mapa.vizinhos(castelo.id).firstWhere((v) => p.previsao(castelo.id, v.id).conquista);
      await estado.tocar(castelo.id);
      await estado.tocar(alvo.id);
      await esperar(tester, 300);
      expect(alvo.dono, Dono.jogador);
      await tester.tap(find.text('Fim do turno'));
      await esperar(tester, 600);
      expect(p.vez, Dono.jogador);
      expect(p.turno, 2);
    });

    testWidgets('conselho aponta uma jogada válida', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste();
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: faseNumero(7)),
        ),
      );
      await esperar(tester);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      estado.conselho();
      await esperar(tester, 300);
      final sel = estado.selecionada!;
      expect(estado.partida.mapa[sel].dono, Dono.jogador);
    });

    testWidgets('vencer guarda estrelas, moedas e libera a próxima; dobrar moedas com anúncio', (tester) async {
      telaDeCelular(tester);
      final anuncios = AnunciosFalsos();
      final s = await servicosDeTeste(valores: {'faseLiberada': 12, 'moedas': 0}, anuncios: anuncios);
      final f = faseNumero(12);
      final p = partidaVencida(f);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, partida: p),
        ),
      );
      await esperar(tester, 1200);
      final estrelas = f.estrelas(p.turno);
      final premio = f.premio + estrelas * 5;
      expect(s.progresso.faseLiberada, 13);
      expect(s.progresso.estrelas(12), estrelas);
      expect(s.progresso.moedas, premio);
      await tester.tap(find.text('Dobrar moedas'));
      await esperar(tester, 300);
      expect(anuncios.premiados, 1);
      expect(s.progresso.moedas, premio * 2);
      expect(find.text('Dobrar moedas'), findsNothing);
      await tester.tap(find.text('Próxima fase'));
      await esperar(tester, 900);
      expect(anuncios.intersticiais, [s.progresso.rodadas]);
      expect(find.text('Fase 13'), findsOneWidget);
    });

    testWidgets('segunda chance volta ao começo do turno com reforço; anúncio falhou = sem prêmio', (tester) async {
      telaDeCelular(tester);
      final falho = AnunciosFalsos(premiadoFunciona: false);
      final s = await servicosDeTeste(valores: progressoDeExemplo, anuncios: falho);
      final f = faseNumero(12);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, partida: partidaPerdida(f)),
        ),
      );
      await esperar(tester, 1200);
      await tester.tap(find.text('Segunda chance'));
      await esperar(tester, 300);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      expect(estado.partida.estado, Estado.derrota);
      expect(find.textContaining('não carregou'), findsOneWidget);
    });

    testWidgets('segunda chance com anúncio', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(12);
      // Um exército vermelho enorme do lado do castelo: no fim do turno o castelo cai.
      final p = f.nova();
      final castelo = p.mapa.castelo(Dono.jogador)!;
      p.mapa.vizinhos(castelo.id).first
        ..dono = Dono.vermelho
        ..tropas = 60;
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, partida: p),
        ),
      );
      await esperar(tester);
      final antes = castelo.tropas;
      await tester.tap(find.text('Fim do turno'));
      await esperar(tester, 1200);
      expect(p.estado, Estado.derrota);
      await tester.tap(find.text('Segunda chance'));
      await esperar(tester, 300);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      expect(estado.partida.estado, Estado.emAndamento);
      expect(estado.partida.mapa.castelo(Dono.jogador)!.tropas, antes + Partida.tropasReforco);
      expect(find.text('Segunda chance'), findsNothing);
    });

    testWidgets('poder sem estoque: anúncio dá um e o reforço é usado no seu território', (tester) async {
      telaDeCelular(tester);
      final anuncios = AnunciosFalsos();
      final s = await servicosDeTeste(valores: {'reforco': 0}, anuncios: anuncios);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: faseNumero(8)),
        ),
      );
      await esperar(tester);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      final castelo = estado.partida.mapa.castelo(Dono.jogador)!;
      final antes = castelo.tropas;
      await tester.tap(find.text('Reforço'));
      await esperar(tester, 300);
      expect(anuncios.premiados, 1);
      await estado.tocar(castelo.id);
      await esperar(tester, 300);
      expect(castelo.tropas, antes + Partida.tropasReforco);
      expect(s.progresso.reforcos, 0);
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
