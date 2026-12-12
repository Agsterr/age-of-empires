import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mundo.dart';
import 'package:reinos_max/servicos/servicos.dart';
import 'package:reinos_max/telas/ajuda_tela.dart';
import 'package:reinos_max/telas/livre_tela.dart';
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

/// Vila com a economia toda: mercado, forja pesquisando, mina no ouro, madeireira, viveiro, muro de pedra,
/// torre forte e soldados veteranos.
Jogo vilaCompleta() {
  final f = faseNumero(24);
  final j = jogoDeExemplo(f, segundos: 150);
  final m = j.mundo;
  for (final r in Recurso.values) {
    m.estoque[Lado.jogador]![r] = 900;
  }
  Predio por(TipoPredio t) {
    final l = m.lugarPara(Lado.jogador, t)!;
    return m.porPredio(Lado.jogador, t, l.x, l.y);
  }

  for (final t in [TipoPredio.mercado, TipoPredio.ferraria, TipoPredio.madeireira, TipoPredio.viveiro]) {
    por(t);
  }
  for (var i = 0; i < 5; i++) {
    por(TipoPredio.muro);
  }
  por(TipoPredio.torre);
  final mina = m.lugarPara(Lado.jogador, TipoPredio.mina);
  if (mina != null) m.porPredio(Lado.jogador, TipoPredio.mina, mina.x, mina.y);
  m.tecnologias[Lado.jogador]!.addAll([Tecnologia.muros, Tecnologia.torres, Tecnologia.armas]);
  for (final p in m.prediosDe(Lado.jogador)) {
    p.vida = p.vidaMaxima;
  }
  final forja = m.prediosDe(Lado.jogador).firstWhere((p) => p.tipo == TipoPredio.ferraria);
  m.pesquisar(forja.id, Tecnologia.armaduras);
  forja.progressoPesquisa = 0.4;
  final c = m.centroDe(Lado.jogador)!;
  final xps = [25.0, 12.0, 5.0, 5.0, 0.0];
  for (final (i, xp) in xps.indexed) {
    m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, c.cx - 2.4 + i * 1.2, c.cy - 5.5).xp = xp;
  }
  m.vender(Lado.jogador, Recurso.comida);
  m.vender(Lado.jogador, Recurso.comida);
  return j;
}

/// Vila com centro de pesquisa, centro de batalha e as quatro armadilhas na frente, com inimigos caindo nelas.
Jogo vilaComArmadilhas() {
  final j = vilaCompleta();
  final m = j.mundo;
  Predio por(TipoPredio t) {
    final l = m.lugarPara(Lado.jogador, t)!;
    return m.porPredio(Lado.jogador, t, l.x, l.y);
  }

  final pesquisa = por(TipoPredio.centroPesquisa);
  por(TipoPredio.centroBatalha);
  final c = m.centroDe(Lado.jogador)!;
  final armadilhas = {
    for (final t in [TipoPredio.armadilha, TipoPredio.buraco, TipoPredio.fogo, TipoPredio.areia]) t: por(t),
  };
  for (final p in m.prediosDe(Lado.jogador)) {
    p.vida = p.vidaMaxima;
  }
  m.pesquisar(pesquisa.id, Tecnologia.agricultura);
  pesquisa.progressoPesquisa = 0.6;
  final fogo = armadilhas[TipoPredio.fogo]!, estacas = armadilhas[TipoPredio.armadilha]!;
  m.fogos.add(Fogo(fogo.cx, fogo.cy, Lado.jogador, m.tempo + 5));
  m.disparos.add(Disparo(estacas.cx, estacas.cy, TipoPredio.armadilha, m.tempo));
  final areia = armadilhas[TipoPredio.areia]!;
  m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, areia.cx, areia.cy);
  m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, fogo.cx + 0.3, fogo.cy);
  m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, c.cx, c.cy - 10);
  m.saques.add(Saque(c.cx - 5, c.cy - 9, {Recurso.ouro: 24, Recurso.madeira: 40}, m.tempo));
  return j;
}

Predio meuPredio(Jogo j, TipoPredio t) => j.mundo.prediosDe(Lado.jogador).firstWhere((p) => p.tipo == t);

/// Vila da Era Moderna: torres eólicas, usina solar, estação de água, balista, tanques e um tanque inimigo chegando.
Jogo vilaModerna() {
  final f = faseNumero(66);
  final j = jogoDeExemplo(f, segundos: 150);
  final m = j.mundo;
  for (final r in Recurso.values) {
    m.estoque[Lado.jogador]![r] = 900;
  }
  for (final t in [
    TipoPredio.eolica,
    TipoPredio.eolica,
    TipoPredio.usinaSolar,
    TipoPredio.estacaoAgua,
    TipoPredio.balista,
  ]) {
    final l = m.lugarPara(Lado.jogador, t);
    if (l != null) m.porPredio(Lado.jogador, t, l.x, l.y);
  }
  for (final p in m.prediosDe(Lado.jogador)) {
    p.vida = p.vidaMaxima;
  }
  final c = m.centroDe(Lado.jogador)!;
  for (var i = 0; i < 3; i++) {
    m.porUnidade(Lado.jogador, TipoUnidade.tanque, c.cx - 2 + i * 1.6, c.cy - 5);
  }
  m.porUnidade(Lado.vermelho, TipoUnidade.tanque, c.cx + 1, c.cy - 9.5);
  return j;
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
      await capturar(tester, '05-construir');
      // Aba Exército: quartel e o que treina soldados.
      await tester.tap(find.byKey(const Key('aba-exercito')));
      await esperar(tester, 300);
      expect(find.text('Quartel'), findsWidgets);
      await capturar(tester, '05-construir-exercito');
    });

    testWidgets('civilização: vila com mercado, forja, mina, madeireira, viveiro e muro', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      final c = j.mundo.centroDe(Lado.jogador)!;
      estado.olharPara(c.cx, c.cy - 2);
      await esperar(tester, 500);
      await capturar(tester, '43-vila');
    });

    testWidgets('civilização: mercado vende e compra', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      final p = meuPredio(j, TipoPredio.mercado);
      estado.tocarEm(p.cx, p.cy);
      await esperar(tester, 500);
      await capturar(tester, '44-mercado');
      final ouro = j.mundo.recurso(Lado.jogador, Recurso.ouro);
      await tester.tap(find.byKey(const Key('vender_madeira')));
      await esperar(tester, 300);
      expect(j.mundo.recurso(Lado.jogador, Recurso.ouro), greaterThan(ouro));
    });

    testWidgets('civilização: forja pesquisando', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      final p = meuPredio(j, TipoPredio.ferraria);
      estado.tocarEm(p.cx, p.cy);
      await esperar(tester, 500);
      expect(find.text('Muros de pedra'), findsWidgets);
      await capturar(tester, '45-forja');
    });

    testWidgets('civilização: construir mostra todos os prédios liberados', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      await tester.tap(find.text('Construir'));
      await esperar(tester, 500);
      await capturar(tester, '46-construir-tudo');
      await tester.drag(find.byKey(const Key('listaConstruir')), const Offset(-600, 0));
      await esperar(tester, 500);
      expect(find.text('Madeireira'), findsWidgets);
      await capturar(tester, '46-construir-tudo-rolado');
    });

    testWidgets('civilização: herói com estrelas', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      final heroi = j.mundo.unidadesDe(Lado.jogador).firstWhere((u) => u.nivel == 3);
      estado.olharPara(heroi.x, heroi.y);
      estado.tocarEm(heroi.x, heroi.y);
      await esperar(tester, 500);
      expect(find.textContaining('Herói'), findsWidgets);
      await capturar(tester, '47-heroi');
    });

    testWidgets('armadilhas na frente da vila', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaComArmadilhas();
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      final c = j.mundo.centroDe(Lado.jogador)!;
      estado.olharPara(c.cx, c.cy - 6);
      await esperar(tester, 400);
      await capturar(tester, '52-armadilhas');
    });

    testWidgets('centro de pesquisa e centro de batalha', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaComArmadilhas();
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      final p = meuPredio(j, TipoPredio.centroPesquisa);
      estado.olharPara(p.cx, p.cy);
      estado.tocarEm(p.cx, p.cy);
      await esperar(tester, 500);
      await capturar(tester, '53-centro-pesquisa');
      final b = meuPredio(j, TipoPredio.centroBatalha);
      estado.olharPara(b.cx, b.cy);
      estado.tocarEm(b.cx, b.cy);
      await esperar(tester, 500);
      await capturar(tester, '54-centro-batalha');
    });

    testWidgets('construir: armadilhas no fim da lista', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaComArmadilhas();
      await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      await tester.tap(find.text('Construir'));
      await esperar(tester, 500);
      await tester.tap(find.byKey(const Key('aba-defesa')));
      await esperar(tester, 300);
      await tester.drag(find.byKey(const Key('listaConstruir')), const Offset(-3000, 0));
      await esperar(tester, 500);
      await capturar(tester, '55-construir-armadilhas');
    });

    testWidgets('quartel general guardando o exército', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      final m = j.mundo;
      final l = m.lugarPara(Lado.jogador, TipoPredio.quartelGeneral)!;
      final qg = m.porPredio(Lado.jogador, TipoPredio.quartelGeneral, l.x, l.y);
      for (var i = 0; i < 40; i++) {
        j.passo(0.1);
      }
      m.guardarNoQuartelGeneral(m.soldadosDe(Lado.jogador).map((u) => u.id).toList());
      for (var i = 0; i < 150; i++) {
        j.passo(0.1);
      }
      expect(m.guardadosEm(qg), isNotEmpty);
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '60-qg-cidade-arrumada', ms: 300);
      estado.tocarEm(qg.cx, qg.cy);
      await esperar(tester, 500);
      expect(find.byKey(const Key('soltarQG')), findsOneWidget);
      await capturar(tester, '61-qg-painel');
    });

    testWidgets('estratégias de ataque e balista', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      final m = j.mundo;
      final l = m.lugarPara(Lado.jogador, TipoPredio.balista)!;
      m.porPredio(Lado.jogador, TipoPredio.balista, l.x, l.y);
      final c = m.centroDe(Lado.jogador)!;
      m.porUnidade(Lado.jogador, TipoUnidade.catapulta, c.cx + 3, c.cy - 4);
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      estado.atacar();
      await esperar(tester, 500);
      expect(find.byKey(const Key('estrategia_aldeoes')), findsOneWidget);
      await capturar(tester, '63-estrategias');
      await tester.tap(find.byKey(const Key('estrategia_predios')));
      await esperar(tester, 300);
      estado.avancar(4);
      await esperar(tester, 300);
      await capturar(tester, '64-ataque-predios');
    });

    testWidgets('fogo: atear na vila inimiga e apagar na sua', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      final m = j.mundo;
      for (final p in m.prediosDe(Lado.vermelho).where((p) => p.tipo == TipoPredio.casa).take(2)) {
        m.atearFogo(p, Lado.jogador);
        p.fogo = 0.9;
      }
      final l = m.lugarPara(Lado.jogador, TipoPredio.poco)!;
      m.porPredio(Lado.jogador, TipoPredio.poco, l.x, l.y);
      final minha = m.prediosDe(Lado.jogador).firstWhere((p) => p.tipo == TipoPredio.casa);
      m.atearFogo(minha, Lado.vermelho);
      minha.fogo = 0.9;
      m.mandarApagar(minha);
      for (var i = 0; i < 15; i++) {
        j.passo(0.1);
      }
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '66-fogo', ms: 300);
      estado.abrirPredio(minha.id);
      await esperar(tester, 400);
      expect(find.byKey(const Key('apagar')), findsOneWidget);
      await capturar(tester, '67-apagar');
      await tester.tap(find.byKey(const Key('apagar')));
      await esperar(tester, 300);
      estado.atacar();
      await esperar(tester, 400);
      expect(find.byKey(const Key('estrategia_incendiar')), findsOneWidget);
      await capturar(tester, '68-estrategias-fogo');
    });

    testWidgets('formação em cunha marchando', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: {...progressoDeExemplo, 'formacao': 'cunha'});
      final j = vilaCompleta();
      final m = j.mundo;
      final c = m.centroDe(Lado.jogador)!;
      for (var i = 0; i < 6; i++) {
        m.porUnidade(Lado.jogador, TipoUnidade.arqueiro, c.cx - 3 + i, c.cy - 3);
      }
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      expect(m.formacao, Formacao.cunha);
      estado.atacar();
      await esperar(tester, 400);
      await capturar(tester, '69-formacao-escolha');
      await tester.tap(find.byKey(const Key('estrategia_frente')));
      await esperar(tester, 300);
      estado.avancar(2.5);
      await esperar(tester, 300);
      await capturar(tester, '70-formacao-cunha');
    });

    testWidgets('conquistar um reino', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      const modo = ModoLivre(vizinhos: 1, guerra: true, era: Era.medieval, semente: 4);
      final f = modo.fase;
      final j = jogoDeExemplo(f, segundos: 200);
      final m = j.mundo;
      final c = m.centroDe(Lado.vermelho)!..vida = 1;
      for (var i = 0; i < 4; i++) {
        m.porUnidade(Lado.jogador, TipoUnidade.cavaleiro, c.cx - 1.5 + i, c.cy + 2.6);
      }
      final estado = await abrirPartida(tester, s, f, j, '', ms: 300);
      estado.olharPara(c.cx, c.cy + 2);
      m.mandar(m.soldadosDe(Lado.jogador).map((u) => u.id).toList(), c.id);
      estado.avancar(2);
      await esperar(tester, 500);
      expect(c.lado, Lado.jogador);
      await capturar(tester, '71-conquista');
    });

    testWidgets('cenário: deserto', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = const ModoLivre(vizinhos: 2, era: Era.medieval, semente: 12, tamanho: 1, cenario: Cenario.deserto).fase;
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 150), '72-deserto');
    });

    testWidgets('cenário: gelo', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = const ModoLivre(vizinhos: 2, era: Era.medieval, semente: 12, tamanho: 1, cenario: Cenario.gelo).fase;
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 150), '73-gelo');
    });

    testWidgets('terras novas: névoa em volta e terra aberta depois de conquistar', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = const ModoLivre(vizinhos: 1, era: Era.medieval, semente: 12, tamanho: 1, terras: true).fase;
      final j = jogoDeExemplo(f, segundos: 150);
      final m = j.mundo;
      final casa = m.centroDe(Lado.jogador)!;
      final estado = await abrirPartida(tester, s, f, j, '89-terras-nevoa');
      expect(m.temTerras, isTrue);
      // Conquista simulada: a vila do vizinho abre a terra em volta dela.
      final c = m.centroDe(Lado.vermelho)!;
      m.abrirTerras(c.cx, c.cy, Mundo.raioDaConquista);
      m.abrirTerras(casa.cx, casa.cy + 12, 6);
      estado.avancar(0.05);
      await esperar(tester, 900);
      expect(find.textContaining('Terras novas'), findsWidgets);
      await capturar(tester, '90-terras-abertas');
    });

    testWidgets('Leo sugere domesticar o lobo que chegou perto', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = const ModoLivre(vizinhos: 1, era: Era.medieval, semente: 31, tamanho: 1, cenario: Cenario.campo).fase;
      final j = jogoDeExemplo(f, segundos: 60);
      final m = j.mundo;
      final casa = m.centroDe(Lado.jogador)!;
      for (final u in m.unidadesDe(Lado.natureza).toList()) {
        m.unidades.remove(u.id);
      }
      m.porUnidade(Lado.natureza, TipoUnidade.lobo, casa.cx + 3.5, casa.cy - 4);
      m.estoque[Lado.jogador]![Recurso.comida] = 200;
      final estado = await abrirPartida(tester, s, f, j, '', ms: 300);
      estado.olharPara(casa.cx, casa.cy - 2);
      estado.avancar(1.2);
      await esperar(tester, 400);
      await capturar(tester, '79-leo-domar');
    });

    testWidgets('domesticar lobo: aldeão chegando e cães do reino', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = const ModoLivre(vizinhos: 1, era: Era.medieval, semente: 31, tamanho: 1, cenario: Cenario.campo).fase;
      final j = jogoDeExemplo(f, segundos: 60);
      final m = j.mundo;
      final casa = m.centroDe(Lado.jogador)!;
      for (final u in m.unidadesDe(Lado.natureza).toList()) {
        m.unidades.remove(u.id);
      }
      final lobo = m.porUnidade(Lado.natureza, TipoUnidade.lobo, casa.cx + 3.5, casa.cy - 3);
      final aldeao = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, casa.cx + 1.2, casa.cy - 3);
      for (var i = 0; i < 2; i++) {
        m.porUnidade(Lado.jogador, TipoUnidade.lobo, casa.cx - 2.5 + i, casa.cy - 2.6);
      }
      m.estoque[Lado.jogador]![Recurso.comida] = 200;
      final estado = await abrirPartida(tester, s, f, j, '', ms: 300);
      estado.zoom = 1.8;
      estado.olharPara(casa.cx, casa.cy - 2);
      estado.selecionadas.add(aldeao.id);
      estado.tocarEm(lobo.x, lobo.y - 0.3);
      expect(aldeao.tarefa, Tarefa.domesticar);
      estado.avancar(1.5);
      await esperar(tester, 300);
      await capturar(tester, '78-domesticar-lobo');
      for (var i = 0; i < 10 && lobo.bicho; i++) {
        estado.avancar(1);
      }
      await esperar(tester, 300);
      expect(lobo.lado, Lado.jogador);
    });

    testWidgets('canto do mapa: sai de baixo do mapinha, e o mapinha fecha', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = const ModoLivre(vizinhos: 3, era: Era.medieval, semente: 12, tamanho: 1).fase;
      final j = jogoDeExemplo(f, segundos: 150);
      final m = j.mundo;
      final estado = await abrirPartida(tester, s, f, j, '', ms: 300);
      // Arrasta até o canto de cima à direita: o mapa passa da borda e o canto aparece ao lado do mapinha.
      estado.olharPara(m.largura.toDouble(), 0);
      await esperar(tester, 300);
      await capturar(tester, '76-canto-do-mapa');
      await tester.tap(find.byKey(const ValueKey('abrirMapinha')));
      await esperar(tester, 300);
      expect(find.byKey(const ValueKey('mapinha')), findsNothing);
      await capturar(tester, '77-mapinha-fechado');
      await tester.tap(find.byKey(const ValueKey('abrirMapinha')));
      await esperar(tester, 300);
      expect(find.byKey(const ValueKey('mapinha')), findsOneWidget);
    });

    testWidgets('bichos: lobos e urso na floresta', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = const ModoLivre(vizinhos: 1, era: Era.medieval, semente: 31, tamanho: 1, cenario: Cenario.campo).fase;
      final j = jogoDeExemplo(f, segundos: 60);
      final m = j.mundo;
      final casa = m.centroDe(Lado.jogador)!;
      // Um bando de lobos e um urso chegando na beira da vila, e um caçador indo atrás.
      m.porBando(TipoUnidade.lobo, 3, casa.cx + 4, casa.cy - 5);
      m.porBando(TipoUnidade.urso, 1, casa.cx - 4, casa.cy - 4);
      final estado = await abrirPartida(tester, s, f, j, '', ms: 300);
      estado.olharPara(casa.cx, casa.cy - 3);
      estado.avancar(1.5);
      await esperar(tester, 400);
      await capturar(tester, '75-bichos');
    });

    testWidgets('mar: exército atravessando de barco', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = const ModoLivre(vizinhos: 1, era: Era.medieval, semente: 8, tamanho: 1, mar: true).fase;
      final j = jogoDeExemplo(f, segundos: 120);
      final m = j.mundo;
      final lugar = m.lugarPara(Lado.jogador, TipoPredio.porto)!;
      final porto = m.porPredio(Lado.jogador, TipoPredio.porto, lugar.x, lugar.y);
      final agua = m.aguaPerto(porto)!;
      m.porUnidade(Lado.jogador, TipoUnidade.barco, agua.x + 0.5, agua.y + 0.5);
      final ids = [
        for (var i = 0; i < 6; i++)
          m.porUnidade(Lado.jogador, TipoUnidade.values[1 + i % 3], porto.cx - 1 + i * 0.5, porto.cy + 2).id,
      ];
      final alvo = m.centroDe(Lado.vermelho)!;
      m.moverPara(ids, alvo.cx, alvo.cy + 8);
      final estado = await abrirPartida(tester, s, f, j, '', ms: 300);
      for (var i = 0; i < 80 && !m.unidades.values.any((u) => u.barco && u.tarefa == Tarefa.levar); i++) {
        estado.avancar(0.5);
      }
      estado.avancar(2);
      final b = m.unidades.values.firstWhere((u) => u.barco && u.lado == Lado.jogador);
      estado.olharPara(b.x, b.y);
      await esperar(tester, 500);
      await capturar(tester, '74-mar-barco');
    });

    testWidgets('mar: navios de guerra brigando e o porto fazendo navio', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = const ModoLivre(vizinhos: 1, era: Era.medieval, semente: 8, tamanho: 1, mar: true).fase;
      final j = jogoDeExemplo(f, segundos: 120);
      final m = j.mundo;
      final lugar = m.lugarPara(Lado.jogador, TipoPredio.porto)!;
      final porto = m.porPredio(Lado.jogador, TipoPredio.porto, lugar.x, lugar.y);
      final agua = m.aguaPerto(porto)!;
      m.estoque[Lado.jogador]![Recurso.madeira] = 600;
      m.estoque[Lado.jogador]![Recurso.ouro] = 300;
      m.emPaz.clear();
      for (var i = 0; i < 2; i++) {
        m.porUnidade(Lado.jogador, TipoUnidade.navio, agua.x + 0.5 + i * 1.2, agua.y + 0.5);
      }
      final barcoInimigo = m.porUnidade(Lado.vermelho, TipoUnidade.navio, agua.x + 6.5, agua.y - 1.5);
      final estado = await abrirPartida(tester, s, f, j, '', ms: 300);
      estado.zoom = 1.4;
      estado.olharPara(agua.x + 3.0, agua.y.toDouble());
      estado.avancar(3);
      await esperar(tester, 300);
      expect(barcoInimigo.vida, lessThan(barcoInimigo.vidaMaxima));
      estado.tocarEm(porto.cx, porto.cy);
      await esperar(tester, 5000); // os avisos de baixo somem e aparecem os botões do porto
      await capturar(tester, '80-navios');
    });

    testWidgets('reino novo chega com o seu jeito (aviso)', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = const ModoLivre(vizinhos: 1, guerra: true, era: Era.medieval, semente: 12, tamanho: 1).fase;
      final j = jogoDeExemplo(f, segundos: 60);
      final m = j.mundo;
      m.predios.remove(m.centroDe(Lado.vermelho)!.id);
      for (var t = 0.0; t < Jogo.esperaPorReinoNovo + 1 && m.geracao == 0; t += 0.1) {
        j.passo(0.1);
      }
      expect(m.geracao, 1);
      final novo = m.centroDe(Lado.vermelho)!;
      // Um batedor seu chega perto: o exército da cidade (que fica escondido) aparece.
      m.porUnidade(Lado.jogador, TipoUnidade.cavaleiro, novo.cx + 3.5, novo.cy + 6);
      m
        ..semComidaParaDomar =
            null // só o aviso do reino novo
        ..domouEm = null
        ..caesDemais = null;
      final estado = await abrirPartida(tester, s, f, j, '', ms: 300);
      estado.olharPara(novo.cx, novo.cy + 1);
      await esperar(tester, 600);
      await capturar(tester, '81-reino-novo');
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

    testWidgets('era moderna: energia, água e tanques', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: {...progressoDeExemplo, 'faseLiberada': 66});
      final j = vilaModerna();
      final f = faseNumero(66);
      final estado = await abrirPartida(tester, s, f, j, '82-moderna');
      final eolica = meuPredio(j, TipoPredio.eolica);
      estado.tocarEm(eolica.cx, eolica.cy);
      await esperar(tester, 500);
      expect(find.textContaining('Torre eólica'), findsWidgets);
      await capturar(tester, '83-moderna-eolica');
      final q = meuPredio(j, TipoPredio.quartel);
      estado.tocarEm(q.cx, q.cy);
      await esperar(tester, 500);
      // O tanque é o último da fila de treino: rola a lista para o lado.
      await tester.drag(find.text('Guerreiro').first, const Offset(-700, 0));
      await esperar(tester, 500);
      expect(find.textContaining('Tanque'), findsWidgets);
      await capturar(tester, '84-moderna-quartel');
    });

    testWidgets('era moderna: construir mostra energia e água', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: {...progressoDeExemplo, 'faseLiberada': 66});
      await abrirPartida(tester, s, faseNumero(66), vilaModerna(), '', ms: 300);
      await tester.tap(find.text('Construir'));
      await esperar(tester, 500);
      await capturar(tester, '85-moderna-construir');
      await tester.drag(find.byKey(const Key('listaConstruir')), const Offset(-900, 0));
      await esperar(tester, 500);
      await capturar(tester, '85-moderna-construir-rolado');
    });

    testWidgets('mapa de fases com a Era Moderna', (tester) async {
      telaDeCelular(tester);
      final s = await servicosDeTeste(valores: {...progressoDeExemplo, 'faseLiberada': 66});
      await abrir(tester, s, MapaTela(servicos: s), '86-fases-moderna');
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

    testWidgets('modo livre: escolher o reino', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: {...progressoDeExemplo, 'faseLiberada': 40});
      await abrir(tester, s, LivreTela(servicos: s), '56-pequena-livre');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await esperar(tester, 400);
      await tester.tap(find.byKey(const ValueKey('cenario_gelo')));
      await tester.tap(find.byKey(const ValueKey('comMar')));
      await esperar(tester, 300);
      await capturar(tester, '56-pequena-livre-cenario');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -1500));
      await esperar(tester, 400);
      await tester.tap(find.byKey(const ValueKey('riqueza2')));
      await tester.tap(find.byKey(const ValueKey('tamanho2')));
      await esperar(tester, 300);
      await capturar(tester, '56-pequena-livre-rolada');
    });

    testWidgets('estratégias de ataque', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      estado.atacar();
      await esperar(tester, 500);
      await capturar(tester, '65-pequena-estrategias');
    });

    testWidgets('centro de batalha', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaComArmadilhas();
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      final b = meuPredio(j, TipoPredio.centroBatalha);
      estado.tocarEm(b.cx, b.cy);
      await esperar(tester, 500);
      await capturar(tester, '57-pequena-centro-batalha');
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

    testWidgets('era moderna: estação de água e quartel com tanque', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: {...progressoDeExemplo, 'faseLiberada': 66});
      final j = vilaModerna();
      final estado = await abrirPartida(tester, s, faseNumero(66), j, '', ms: 300);
      for (final (t, nome) in [
        (TipoPredio.estacaoAgua, '87-pequena-agua'),
        (TipoPredio.quartel, '87-pequena-tanque'),
      ]) {
        final p = meuPredio(j, t);
        estado.tocarEm(p.cx, p.cy);
        await esperar(tester, 500);
        await capturar(tester, nome);
      }
    });

    testWidgets('mercado e forja', (tester) async {
      telaDeCelular(tester, tamanho: pequena, fonte: 1.3);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      for (final (t, nome) in [(TipoPredio.mercado, '48-pequena-mercado'), (TipoPredio.ferraria, '48-pequena-forja')]) {
        final p = meuPredio(j, t);
        estado.tocarEm(p.cx, p.cy);
        await esperar(tester, 500);
        await capturar(tester, nome);
      }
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

    testWidgets('vila completa com mercado aberto', (tester) async {
      telaDeCelular(tester, tamanho: const Size(800, 1280), dpr: 2);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final j = vilaCompleta();
      final estado = await abrirPartida(tester, s, faseNumero(24), j, '', ms: 300);
      final p = meuPredio(j, TipoPredio.mercado);
      estado.tocarEm(p.cx, p.cy);
      await esperar(tester, 500);
      await capturar(tester, '49-tablet-vila');
    });

    testWidgets('partida lendária', (tester) async {
      telaDeCelular(tester, tamanho: const Size(800, 1280), dpr: 2);
      final s = await servicosDeTeste(valores: progressoDeExemplo);
      final f = faseNumero(58);
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 180), '32-tablet-lendaria');
    });

    testWidgets('era moderna', (tester) async {
      telaDeCelular(tester, tamanho: const Size(800, 1280), dpr: 2);
      final s = await servicosDeTeste(valores: {...progressoDeExemplo, 'faseLiberada': 66});
      final j = vilaModerna();
      final estado = await abrirPartida(tester, s, faseNumero(66), j, '', ms: 300);
      final q = meuPredio(j, TipoPredio.quartel);
      estado.tocarEm(q.cx, q.cy);
      await esperar(tester, 500);
      await capturar(tester, '88-tablet-moderna');
    });

    testWidgets('modo livre: escolher e jogar', (tester) async {
      telaDeCelular(tester, tamanho: const Size(800, 1280), dpr: 2);
      final s = await servicosDeTeste(valores: {...progressoDeExemplo, 'faseLiberada': 40});
      await abrir(tester, s, LivreTela(servicos: s), '58-tablet-livre');
      const modo = ModoLivre(vizinhos: 3, guerra: true, era: Era.medieval, semente: 7);
      final f = modo.fase;
      await abrirPartida(tester, s, f, jogoDeExemplo(f, segundos: 240), '59-tablet-livre-partida');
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
