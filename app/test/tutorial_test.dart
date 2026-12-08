import 'package:flutter_test/flutter_test.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mapa.dart';
import 'package:reinos_max/jogo/partida.dart';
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
    await capturar(tester, '10-tutorial-1-ola');
    await tester.tap(find.text('Entendi!'));
    await esperar(tester, 500);
    expect(find.text('Este é o seu castelo'), findsOneWidget);
    await capturar(tester, '10-tutorial-2-castelo');
    await tester.tap(find.text('Entendi!'));
    await esperar(tester, 500);
    expect(find.text('Toque no seu castelo.'), findsOneWidget);
    await capturar(tester, '10-tutorial-3-toque');

    final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
    final p = estado.partida;
    // Fora do passo, tocar em outro lugar não faz nada.
    await estado.tocar(3);
    await tester.pump();
    expect(estado.selecionada, isNull);
    await estado.tocar(0);
    await esperar(tester, 500);
    expect(find.textContaining('Agora toque na aldeia'), findsOneWidget);
    await capturar(tester, '10-tutorial-4-aldeia');
    await estado.tocar(1);
    await esperar(tester, 500);
    expect(p.mapa[1].dono, Dono.jogador);
    expect(find.textContaining('Fim do turno para os outros'), findsOneWidget);
    await capturar(tester, '10-tutorial-5-fim');

    await tester.tap(find.text('Fim do turno'));
    await esperar(tester, 600);
    expect(find.text('Novo turno!'), findsOneWidget);
    await capturar(tester, '10-tutorial-6-novo-turno');
    await tester.tap(find.text('Entendi!'));
    await esperar(tester, 500);
    await estado.tocar(1);
    await esperar(tester, 300);
    expect(find.textContaining('castelo vermelho!'), findsOneWidget);
    await capturar(tester, '10-tutorial-7-castelo-vermelho');
    await estado.tocar(3);
    await esperar(tester, 1500);
    expect(p.estado, Estado.vitoria);
    expect(find.text('VITÓRIA!'), findsOneWidget);
    expect(s.progresso.faseLiberada, 2);
    expect(s.progresso.estrelas(1), 3);
    await capturar(tester, '10-tutorial-8-vitoria');
  });

  testWidgets('novidade da fase 5: poderes de presente', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(
      dicas: true,
      valores: {
        'faseLiberada': 5,
        'reforco': 0,
        'catapulta': 0,
        'dicas': <String>['era_pedra'],
      },
    );
    await tester.pumpWidget(
      appDeTeste(
        s,
        tela: PartidaTela(servicos: s, fase: faseNumero(5)),
      ),
    );
    await esperar(tester);
    expect(find.text('Poderes!'), findsOneWidget);
    expect(s.progresso.reforcos, 1);
    expect(s.progresso.catapultas, 1);
    await capturar(tester, '11-dica-poderes');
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
    await capturar(tester, '11-dica-bronze');
    await tester.tap(find.text('Entendi!'));
    await esperar(tester, 500);
    expect(find.text('Inimigo mais esperto'), findsOneWidget);
  });

  test('a fase 1 tem os números que o tutorial conta', () {
    final p = faseNumero(1).nova();
    expect(p.mapa[0].tropas, 10);
    expect(p.previsao(0, 1).conquista, isTrue);
    expect(Partida.custoTreino, 5);
  });
}
