import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mundo.dart';
import 'package:reinos_max/servicos/anuncios.dart';
import 'package:reinos_max/telas/inicio_tela.dart';
import 'package:reinos_max/telas/livre_tela.dart';
import 'package:reinos_max/telas/loja_tela.dart';
import 'package:reinos_max/telas/partida_tela.dart';

import 'suporte/capturas.dart';
import 'telas_test.dart' show abrir, abrirPartida, jogoPerdido, jogoVencido, progressoDeExemplo;

void main() {
  setUpAll(carregarFontes);

  group('modo livre', () {
    testWidgets('do início: escolher vizinhos, paz e era; jogar; sair; continuar', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo, dicas: true);
      await tester.pumpWidget(appDeTeste(s));
      await esperar(tester);
      expect(find.text('MODO LIVRE'), findsOneWidget);
      await tester.tap(find.text('MODO LIVRE'));
      await esperar(tester, 600);
      expect(find.byType(LivreTela), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('vizinhos3')));
      await tester.tap(find.byKey(const ValueKey('guerra')));
      await esperar(tester, 300);
      await capturar(tester, '50-livre-escolha');
      await tester.tap(find.byKey(const ValueKey('paz')));
      await tester.tap(find.byKey(const ValueKey('vizinhos1')));
      await esperar(tester, 300);
      await tester.ensureVisible(find.byKey(const ValueKey('comecarLivre')));
      await tester.tap(find.byKey(const ValueKey('comecarLivre')));
      await esperar(tester, 900);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      expect(estado.fase.modoLivre, isTrue);
      expect(estado.fase.livre!.vizinhos, 1);
      expect(estado.fase.livre!.guerra, isFalse);
      expect(estado.m.emPaz, {Lado.vermelho});
      // Dica de boas-vindas do modo livre.
      expect(find.text('Seu reino, suas regras'), findsOneWidget);
      await capturar(tester, '51-livre-dica');
      await tester.tap(find.text('Entendi!'));
      await esperar(tester, 500);
      expect(find.text('Modo livre'), findsOneWidget);
      for (var i = 0; i < 100; i++) {
        estado.avancar(0.1);
      }
      estado.salvarAgora();
      expect(s.progresso.partidaLivre?.modo.vizinhos, 1);
      expect(s.progresso.partidaSalva, isNull, reason: 'o salvo das fases não muda');
      await tester.pumpWidget(const SizedBox());
      await abrir(tester, s, LivreTela(servicos: s), '50-livre-continuar');
      // Tem reino salvo: pergunta logo se continua ou começa de novo.
      expect(find.byKey(const ValueKey('perguntaLivre')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('perguntaNovo')));
      await esperar(tester, 400);
      expect(find.byKey(const ValueKey('perguntaLivre')), findsNothing);
      expect(
        find.text('CONTINUAR'),
        findsOneWidget,
        reason: 'começar de novo só fecha a pergunta: o salvo continua lá',
      );
      await tester.pumpWidget(const SizedBox());
      await abrir(tester, s, LivreTela(servicos: s), '');
      await tester.tap(find.byKey(const ValueKey('perguntaContinuar')));
      await esperar(tester, 900);
      final volta = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      expect(volta.retomada, isTrue);
      expect(volta.m.tempo, greaterThanOrEqualTo(10));
    });

    testWidgets('reino caiu: apaga o salvo e oferece outro reino', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      const modo = ModoLivre(vizinhos: 1, guerra: true, semente: 4);
      final j = modo.fase.nova();
      await s.progresso.salvarPartidaLivre(modo, 30, j.salvar());
      j.mundo.predios.remove(j.mundo.centroDe(Lado.jogador)!.id);
      j.passo(0.1);
      await abrirPartida(tester, s, modo.fase, j, '', ms: 1200);
      expect(s.progresso.partidaLivre, isNull);
      expect(find.text('Seu reino caiu. Comece outro e proteja melhor o Centro da Vila.'), findsOneWidget);
      expect(find.text('Sair'), findsOneWidget);
    });
  });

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

  group('partida salva', () {
    testWidgets('sair no meio salva; voltar continua de onde parou; o início mostra Continuar', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, parado: true),
        ),
      );
      await esperar(tester, 300);
      var estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      expect(estado.retomada, isFalse);
      final piloto = PilotoAutomatico();
      for (var i = 0; i < 900; i++) {
        piloto.passo(estado.m, 0.1);
        estado.avancar(0.1);
      }
      final unidades = estado.m.unidades.length;
      estado.salvarAgora();
      expect(s.progresso.partidaSalva?.fase, 14);

      // Fecha a tela (como sair para as fases) e abre de novo.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, parado: true),
        ),
      );
      await esperar(tester, 600);
      estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      expect(estado.retomada, isTrue);
      expect(estado.m.tempo, closeTo(90, 0.5));
      expect(estado.m.unidades.length, unidades);
      expect(find.text('Partida salva: continuando de onde parou!'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.pause_rounded));
      await esperar(tester, 500);
      expect(find.text('A partida fica salva sozinha: pode sair e continuar depois.'), findsOneWidget);
      await capturar(tester, '29-pausa-salva');

      // O início oferece continuar.
      await tester.pumpWidget(const SizedBox());
      await abrir(tester, s, InicioTela(servicos: s), '29-continuar-inicio');
      expect(find.text('CONTINUAR'), findsOneWidget);
      expect(find.textContaining('Fase 14'), findsOneWidget);
    });

    testWidgets('vencer apaga a partida salva', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(4);
      await s.progresso.salvarPartida(4, 30, f.nova().salvar());
      await abrirPartida(tester, s, f, jogoVencido(f), '', ms: 600);
      expect(s.progresso.partidaSalva, isNull);
    });

    testWidgets('outra fase não usa o salvo', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await s.progresso.salvarPartida(14, 30, faseNumero(14).nova().salvar());
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: faseNumero(12), parado: true),
        ),
      );
      await esperar(tester, 300);
      expect(tester.state<PartidaTelaState>(find.byType(PartidaTela)).retomada, isFalse);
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
