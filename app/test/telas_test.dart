import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mapa.dart';
import 'package:reinos_max/jogo/partida.dart';
import 'package:reinos_max/servicos/servicos.dart';
import 'package:reinos_max/telas/ajuda_tela.dart';
import 'package:reinos_max/telas/loja_tela.dart';
import 'package:reinos_max/telas/mapa_tela.dart';
import 'package:reinos_max/telas/partida_tela.dart';

import 'suporte/capturas.dart';

/// Progresso de quem já jogou um pouco: 14 fases vencidas.
final progressoDeExemplo = <String, Object>{
  'faseLiberada': 15,
  'moedas': 345,
  'reforco': 3,
  'catapulta': 2,
  for (var n = 1; n < 15; n++) 'estrelas_$n': [3, 2, 3, 1][n % 4],
};

/// Partida vencida pelo robô (para a tela de vitória).
Partida partidaVencida(Fase f) {
  final p = f.nova();
  jogarAteOFim(p, f);
  expect(p.estado, Estado.vitoria);
  return p;
}

/// Partida perdida (o jogador não faz nada).
Partida partidaPerdida(Fase f) {
  final p = f.nova();
  jogarAteOFim(p, f, nivelJogador: 0);
  expect(p.estado, Estado.derrota);
  return p;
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
      expect(find.text('Fase 1 · Idade da Pedra'), findsOneWidget);
      await capturar(tester, '01-inicio');
    });

    testWidgets('mapa de fases', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await abrir(tester, s, MapaTela(servicos: s), '02-fases');
      expect(find.text('Idade do Bronze'), findsOneWidget);
    });

    testWidgets('partida no meio', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      final p = partidaDeExemplo(f);
      await abrir(tester, s, PartidaTela(servicos: s, fase: f, partida: p), '03-partida');
      expect(find.text('Fim do turno'), findsOneWidget);
    });

    testWidgets('partida: castelo escolhido mostra os alvos e as ações', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      final p = partidaDeExemplo(f);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, partida: p),
        ),
      );
      await esperar(tester);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      final pronto = p.mapa.doDono(Dono.jogador).firstWhere((t) => !t.cansada && t.podeEnviar > 0);
      await estado.tocar(pronto.id);
      await esperar(tester, 500);
      expect(find.textContaining('Treinar'), findsOneWidget);
      await capturar(tester, '04-escolhido');
    });

    testWidgets('conselho do Leo', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      final p = partidaDeExemplo(f);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, partida: p),
        ),
      );
      await esperar(tester);
      await tester.tap(find.text('Conselho'));
      await esperar(tester, 500);
      expect(find.textContaining('Conselho do Leo'), findsOneWidget);
      await capturar(tester, '05-conselho');
    });

    testWidgets('vitória', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(12);
      await abrir(tester, s, PartidaTela(servicos: s, fase: f, partida: partidaVencida(f)), '06-vitoria', ms: 1500);
      expect(find.text('VITÓRIA!'), findsOneWidget);
    });

    testWidgets('derrota com segunda chance', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(12);
      await abrir(tester, s, PartidaTela(servicos: s, fase: f, partida: partidaPerdida(f)), '07-derrota', ms: 1500);
      expect(find.text('Segunda chance'), findsOneWidget);
    });

    testWidgets('tesouro', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await abrir(tester, s, LojaTela(servicos: s), '08-tesouro');
      expect(find.text('Baú do dia'), findsOneWidget);
    });

    testWidgets('como jogar', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste();
      for (var i = 0; i < AjudaTela.paginas; i++) {
        await abrir(tester, s, AjudaTela(key: ValueKey(i), servicos: s, paginaInicial: i), '09-como-jogar-${i + 1}');
      }
    });

    testWidgets('era medieval com dois inimigos', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(26);
      await abrir(tester, s, PartidaTela(servicos: s, fase: f, partida: partidaDeExemplo(f, turnos: 4)), '12-medieval');
    });

    testWidgets('era imperial (mapa grande)', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(38);
      await abrir(tester, s, PartidaTela(servicos: s, fase: f, partida: partidaDeExemplo(f, turnos: 2)), '13-imperial');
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
      final p = partidaDeExemplo(f);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, partida: p),
        ),
      );
      await esperar(tester);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      await estado.tocar(p.mapa.castelo(Dono.jogador)!.id);
      await esperar(tester, 500);
      expect(find.text('Fin del turno'), findsOneWidget);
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

    testWidgets('partida com território escolhido', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(14);
      final p = partidaDeExemplo(f);
      await tester.pumpWidget(
        appDeTeste(
          s,
          tela: PartidaTela(servicos: s, fase: f, partida: p),
        ),
      );
      await esperar(tester);
      final estado = tester.state<PartidaTelaState>(find.byType(PartidaTela));
      await estado.tocar(p.mapa.castelo(Dono.jogador)!.id);
      await esperar(tester, 500);
      await capturar(tester, '21-pequena-partida');
    });

    testWidgets('vitória', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(12);
      await abrir(
        tester,
        s,
        PartidaTela(servicos: s, fase: f, partida: partidaVencida(f)),
        '22-pequena-vitoria',
        ms: 1500,
      );
    });

    testWidgets('fases', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await abrir(tester, s, MapaTela(servicos: s), '23-pequena-fases');
    });

    testWidgets('tesouro', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      await abrir(tester, s, LojaTela(servicos: s), '24-pequena-tesouro');
    });

    testWidgets('como jogar', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste();
      await abrir(tester, s, AjudaTela(servicos: s, paginaInicial: 1), '25-pequena-como-jogar');
    });
  });

  group('tablet 800x1280', () {
    testWidgets('partida', (tester) async {
      telaDeCelular(tester, tamanho: const Size(800, 1280), dpr: 2);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(26);
      await abrir(
        tester,
        s,
        PartidaTela(servicos: s, fase: f, partida: partidaDeExemplo(f, turnos: 4)),
        '30-tablet-partida',
      );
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
