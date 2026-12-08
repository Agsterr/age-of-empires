import 'package:flutter_test/flutter_test.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mundo.dart';
import 'package:reinos_max/telas/partida_tela.dart';

import 'suporte/capturas.dart';

void main() {
  setUpAll(carregarFontes);

  testWidgets('fase 1: o Leo guia cada passo até a vitória', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(dicas: true);
    await tester.pumpWidget(
      appDeTeste(
        s,
        tela: PartidaTela(servicos: s, fase: faseNumero(1)),
      ),
    );
    await esperar(tester);
    expect(find.text('Olá, Majestade!'), findsOneWidget);
    await capturar(tester, '10-tutorial-01-ola');
    await tester.tap(find.text('Entendi!'));
    await esperar(tester, 500);

    final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
    final m = estado.m;
    final c = m.centroDe(Lado.jogador)!;

    // 1: tocar no centro.
    expect(estado.passo, 1);
    expect(find.text('Este é o seu Centro da Vila. Toque nele!'), findsOneWidget);
    await capturar(tester, '10-tutorial-02-centro');
    estado.tocarEm(c.cx, c.cy);
    await esperar(tester, 300);

    // 2: criar um aldeão.
    expect(estado.passo, 2);
    await capturar(tester, '10-tutorial-03-aldeao');
    await tester.tap(find.text('Aldeão').last);
    await esperar(tester, 300);

    // 3: tocar numa árvore.
    expect(estado.passo, 3);
    await capturar(tester, '10-tutorial-04-arvore');
    final arvore = m.fontes.values
        .where((f) => f.tipo == TipoFonte.arvore)
        .reduce((a, b) => c.distancia(a.cx, a.cy) < c.distancia(b.cx, b.cy) ? a : b);
    estado.tocarEm(arvore.cx, arvore.cy);
    await esperar(tester, 300);

    // 4: tocar nas frutinhas.
    expect(estado.passo, 4);
    await capturar(tester, '10-tutorial-05-frutas');
    final frutas = m.fontes.values.firstWhere((f) => f.tipo == TipoFonte.frutas);
    estado.tocarEm(frutas.cx, frutas.cy);
    await esperar(tester, 300);

    // 5: construir uma casa (Construir → Casa → toque no lugar marcado).
    expect(estado.passo, 5);
    await capturar(tester, '10-tutorial-06-casa');
    await tester.tap(find.text('Construir'));
    await esperar(tester, 300);
    await tester.tap(find.text('Casa'));
    await esperar(tester, 300);
    await capturar(tester, '10-tutorial-07-lugar');
    estado.colocarNoSugerido();
    await esperar(tester, 300);

    // 6: construir o quartel (junta madeira se faltar).
    expect(estado.passo, 6);
    while (m.estoque[Lado.jogador]![Recurso.madeira]! < 100) {
      estado.avancar(2);
    }
    await esperar(tester, 300);
    await tester.tap(find.text('Construir'));
    await esperar(tester, 300);
    await tester.tap(find.text('Quartel'));
    await esperar(tester, 300);
    estado.colocarNoSugerido();
    await esperar(tester, 300);

    // 7: esperar o quartel ficar pronto e tocar nele.
    expect(estado.passo, 7);
    final q = m.prediosDe(Lado.jogador).firstWhere((p) => p.tipo == TipoPredio.quartel);
    while (!q.pronto) {
      estado.avancar(1);
    }
    await esperar(tester, 300);
    await capturar(tester, '10-tutorial-08-quartel');
    estado.tocarEm(q.cx, q.cy);
    await esperar(tester, 300);

    // 8: treinar 4 guerreiros.
    expect(estado.passo, 8);
    for (var i = 0; i < 4; i++) {
      while (!m.podePagar(Lado.jogador, dadosDaUnidade[TipoUnidade.guerreiro]!.custo)) {
        estado.avancar(2);
      }
      await tester.pump();
      await tester.tap(find.text('Guerreiro'));
      await tester.pump();
    }
    await esperar(tester, 300);
    await capturar(tester, '10-tutorial-09-treino');

    // 9: atacar quando o exército estiver pronto.
    expect(estado.passo, 9);
    while (m.soldadosDe(Lado.jogador).length < 4) {
      estado.avancar(1);
    }
    await esperar(tester, 300);
    await capturar(tester, '10-tutorial-10-atacar');
    await tester.tap(find.text('Atacar!'));
    await esperar(tester, 300);
    expect(estado.passo, 10);
    estado.avancar(8);
    await esperar(tester, 300);
    await capturar(tester, '10-tutorial-11-ataque');

    // Os guerreiros derrubam o castelo vermelho.
    for (var i = 0; i < 200 && m.fim == Fim.emAndamento; i++) {
      estado.avancar(1);
    }
    await esperar(tester, 1500);
    expect(m.fim, Fim.vitoria);
    expect(find.text('VITÓRIA!'), findsOneWidget);
    expect(s.progresso.faseLiberada, 2);
    expect(s.progresso.estrelas(1), greaterThan(0));
    await capturar(tester, '10-tutorial-12-vitoria');
  });

  testWidgets('novidade da fase 5: poderes', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(dicas: true, valores: {'faseLiberada': 5});
    await tester.pumpWidget(
      appDeTeste(
        s,
        tela: PartidaTela(servicos: s, fase: faseNumero(5)),
      ),
    );
    await esperar(tester);
    while (find.text('Poderes!').evaluate().isEmpty && find.text('Entendi!').evaluate().isNotEmpty) {
      await tester.tap(find.text('Entendi!'));
      await esperar(tester, 500);
    }
    expect(find.text('Poderes!'), findsOneWidget);
    expect(s.progresso.reforcos, greaterThan(0));
    expect(s.progresso.carrocas, greaterThan(0));
    await capturar(tester, '16-dica-poderes');
  });

  testWidgets('nova era: Idade do Bronze', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(dicas: true, valores: {'faseLiberada': 11});
    await tester.pumpWidget(
      appDeTeste(
        s,
        tela: PartidaTela(servicos: s, fase: faseNumero(11)),
      ),
    );
    await esperar(tester);
    expect(find.text('Idade do Bronze'), findsOneWidget);
    await capturar(tester, '17-dica-bronze');
    // O tempo fica parado enquanto o Leo fala.
    final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
    expect(estado.m.tempo, 0);
  });

  test('a fase 1 é curta e ensina o básico', () {
    final j = faseNumero(1).nova();
    final m = j.mundo;
    expect(m.aldeoesDe(Lado.jogador), hasLength(2));
    expect(m.soldadosDe(Lado.vermelho), isEmpty);
    expect(m.podePagar(Lado.jogador, dadosDaUnidade[TipoUnidade.aldeao]!.custo), isTrue);
    expect(m.fontes.values.any((f) => f.tipo == TipoFonte.frutas), isTrue);
  });
}
