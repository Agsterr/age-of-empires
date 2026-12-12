import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:reinos_max/jogo/comandante.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mundo.dart';

/// Mapa pequeno: o jogador embaixo, o vermelho em cima, uma árvore, frutas e uma mina perto do jogador.
Mundo mundoSimples({Objetivo objetivo = Objetivo.destruir, Map<Recurso, int> meta = const {}}) {
  final m = Mundo(largura: 20, altura: 22, objetivo: objetivo, meta: meta);
  m.porPredio(Lado.jogador, TipoPredio.centro, 8, 16);
  m.porPredio(Lado.vermelho, TipoPredio.centro, 8, 1);
  m.lados.add(Lado.vermelho);
  m.porFonte(TipoFonte.arvore, 3, 17);
  m.porFonte(TipoFonte.frutas, 14, 17);
  m.porFonte(TipoFonte.mina, 14, 14);
  for (final r in Recurso.values) {
    m.estoque[Lado.jogador]![r] = 200;
  }
  return m;
}

void rodar(Mundo m, double segundos) {
  for (var t = 0.0; t < segundos && m.fim == Fim.emAndamento; t += 0.1) {
    m.passo(0.1);
  }
}

Fonte fonte(Mundo m, TipoFonte tipo) => m.fontes.values.firstWhere((f) => f.tipo == tipo);

void main() {
  group('aldeões', () {
    test('cortam madeira e levam para o Centro da Vila', () {
      final m = mundoSimples();
      final u = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 9, 15);
      final arvore = fonte(m, TipoFonte.arvore);
      m.mandar([u.id], arvore.id);
      expect(u.tarefa, Tarefa.coletar);
      rodar(m, 60);
      expect(m.recurso(Lado.jogador, Recurso.madeira), greaterThan(210));
      expect(arvore.quantidade, lessThan(TipoFonte.arvore.quantidade));
      expect(m.coletado[Lado.jogador]![Recurso.madeira], greaterThan(10));
    });

    test('tocar numa fonte sem escolher ninguém chama o aldeão mais perto', () {
      final m = mundoSimples();
      final perto = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 13, 16);
      m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 2, 10);
      final frutas = fonte(m, TipoFonte.frutas);
      expect(m.aldeaoMaisPerto(Lado.jogador, frutas.cx, frutas.cy)?.id, perto.id);
    });

    test('"+" de um recurso manda um aldeão parado (ou tira de outro trabalho)', () {
      final m = mundoSimples();
      final u = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 9, 15);
      expect(m.oficios(Lado.jogador)[null], 1);
      expect(m.aldeaoPara(Lado.jogador, Recurso.ouro), isTrue);
      expect(u.oficio, Recurso.ouro);
      expect(m.aldeaoPara(Lado.jogador, Recurso.comida), isTrue);
      expect(u.oficio, Recurso.comida);
    });

    test('constroem a casa, que aumenta o limite de gente', () {
      final m = mundoSimples();
      m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 9, 15);
      final antes = m.limitePopulacao(Lado.jogador);
      final madeira = m.recurso(Lado.jogador, Recurso.madeira);
      final lugar = m.lugarPara(Lado.jogador, TipoPredio.casa)!;
      final casa = m.construir(Lado.jogador, TipoPredio.casa, lugar.x, lugar.y)!;
      expect(m.recurso(Lado.jogador, Recurso.madeira), madeira - 30);
      expect(casa.pronto, isFalse);
      expect(m.limitePopulacao(Lado.jogador), antes);
      rodar(m, 40);
      expect(casa.pronto, isTrue);
      expect(m.limitePopulacao(Lado.jogador), antes + 5);
    });

    test('não dá para construir longe da vila nem em cima de árvore', () {
      final m = mundoSimples();
      expect(m.podeConstruirEm(Lado.jogador, TipoPredio.casa, 8, 4), isFalse);
      expect(m.podeConstruirEm(Lado.jogador, TipoPredio.casa, 3, 17), isFalse);
      final lugar = m.lugarPara(Lado.jogador, TipoPredio.quartel)!;
      expect(m.podeConstruirEm(Lado.jogador, TipoPredio.quartel, lugar.x, lugar.y), isTrue);
    });
  });

  group('treino', () {
    test('custa na hora e a unidade sai quando a barra enche', () {
      final m = mundoSimples();
      final c = m.centroDe(Lado.jogador)!;
      expect(m.treinar(c.id, TipoUnidade.aldeao), isTrue);
      expect(m.recurso(Lado.jogador, Recurso.comida), 150);
      expect(m.populacao(Lado.jogador), 1, reason: 'quem está na fila já conta');
      rodar(m, dadosDaUnidade[TipoUnidade.aldeao]!.tempo + 0.5);
      expect(m.aldeoesDe(Lado.jogador), hasLength(1));
    });

    test('o Centro só faz aldeão; soldado sai do quartel', () {
      final m = mundoSimples();
      final c = m.centroDe(Lado.jogador)!;
      expect(m.treinar(c.id, TipoUnidade.guerreiro), isFalse);
      final q = m.porPredio(Lado.jogador, TipoPredio.quartel, 3, 13);
      expect(m.treinar(q.id, TipoUnidade.guerreiro), isTrue);
    });

    test('sem casa não passa do limite de gente; cancelar devolve o custo', () {
      final m = mundoSimples();
      final c = m.centroDe(Lado.jogador)!;
      m.estoque[Lado.jogador]![Recurso.comida] = 1000;
      for (var i = 0; i < 5; i++) {
        expect(m.treinar(c.id, TipoUnidade.aldeao), isTrue);
      }
      expect(m.treinar(c.id, TipoUnidade.aldeao), isFalse, reason: 'limite de 5 só com o Centro');
      m.cancelar(c.id);
      expect(m.recurso(Lado.jogador, Recurso.comida), 1000 - 4 * 50);
    });

    test('sem recurso não treina', () {
      final m = mundoSimples();
      m.estoque[Lado.jogador]![Recurso.comida] = 10;
      expect(m.treinar(m.centroDe(Lado.jogador)!.id, TipoUnidade.aldeao), isFalse);
    });
  });

  group('batalha', () {
    test('o cavaleiro vence o arqueiro (forte contra)', () {
      final m = Mundo(largura: 30, altura: 22, objetivo: Objetivo.destruir);
      m.porPredio(Lado.jogador, TipoPredio.centro, 0, 19);
      m.porPredio(Lado.vermelho, TipoPredio.centro, 27, 0);
      final cav = m.porUnidade(Lado.jogador, TipoUnidade.cavaleiro, 15, 13);
      final arq = m.porUnidade(Lado.vermelho, TipoUnidade.arqueiro, 15, 9);
      m.mandar([cav.id], arq.id);
      rodar(m, 30);
      expect(m.unidades.containsKey(arq.id), isFalse);
      expect(m.unidades.containsKey(cav.id), isTrue);
    });

    test('derrubar o Centro inimigo é vitória', () {
      final m = mundoSimples();
      final ids = [for (var i = 0; i < 6; i++) m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 7.0 + i * 0.5, 6).id];
      m.atacarBase(Lado.jogador);
      rodar(m, 240);
      expect(m.fim, Fim.vitoria);
      expect(ids.any(m.unidades.containsKey), isTrue);
    });

    test('perder o Centro é derrota; a segunda chance devolve o Centro e 3 soldados', () {
      final m = mundoSimples();
      final c = m.centroDe(Lado.jogador)!;
      m.predios.remove(c.id);
      m.passo(0.1);
      expect(m.fim, Fim.derrota);
      m.segundaChance(Lado.jogador);
      expect(m.fim, Fim.emAndamento);
      expect(m.centroDe(Lado.jogador), isNotNull);
      expect(m.soldadosDe(Lado.jogador), hasLength(3));
    });

    test('o Centro da Vila atira em quem chega perto', () {
      final m = mundoSimples();
      final u = m.porUnidade(Lado.vermelho, TipoUnidade.aldeao, 9, 14.5);
      rodar(m, 30);
      expect(m.unidades.containsKey(u.id), isFalse);
    });
  });

  group('objetivos e poderes', () {
    test('juntar conta tudo que foi coletado', () {
      final m = mundoSimples(objetivo: Objetivo.juntar, meta: {Recurso.madeira: 30});
      final u = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 9, 15);
      m.mandar([u.id], fonte(m, TipoFonte.arvore).id);
      rodar(m, 200);
      expect(m.fim, Fim.vitoria);
    });

    test('sobreviver: ondas chegam pela borda de cima e vencer todas é vitória', () {
      final m = Mundo(
        largura: 20,
        altura: 22,
        objetivo: Objetivo.sobreviver,
        ondas: const [
          Onda(5, {TipoUnidade.guerreiro: 1}),
        ],
      );
      m.porPredio(Lado.jogador, TipoPredio.centro, 8, 16);
      for (var i = 0; i < 4; i++) {
        m.porUnidade(Lado.jogador, TipoUnidade.arqueiro, 8.0 + i, 14);
      }
      rodar(m, 8);
      expect(m.ondasEnviadas, 1);
      rodar(m, 200);
      expect(m.fim, Fim.vitoria);
    });

    test('reforço e carroça', () {
      final m = mundoSimples();
      expect(m.reforco(Lado.jogador), isTrue);
      expect(m.soldadosDe(Lado.jogador), hasLength(3));
      m.carroca(Lado.jogador);
      expect(m.recurso(Lado.jogador, Recurso.ouro), 300);
    });
  });

  group('fases', () {
    test('70 fases, 10 por era, com o que cada uma libera', () {
      expect(todasAsFases, hasLength(70));
      for (final e in Era.values) {
        expect(todasAsFases.where((f) => f.era == e), hasLength(fasesPorEra));
      }
      expect(faseNumero(1).tutorial, isTrue);
      expect(faseNumero(1).unidades, isNot(contains(TipoUnidade.arqueiro)));
      expect(faseNumero(6).unidades, contains(TipoUnidade.arqueiro));
      expect(faseNumero(21).unidades, contains(TipoUnidade.catapulta));
      expect(faseNumero(10).chefe, isTrue);
    });

    test('o mesmo número sempre gera o mesmo mapa', () {
      String foto(Jogo j) => [
        for (final f in j.mundo.fontes.values) '${f.tipo.name}${f.x},${f.y}',
        for (final p in j.mundo.predios.values) '${p.tipo.name}${p.x},${p.y}',
      ].join(';');
      for (final n in [1, 14, 33]) {
        expect(foto(faseNumero(n).nova()), foto(faseNumero(n).nova()));
      }
    });

    test('estrelas pela rapidez', () {
      final f = faseNumero(5);
      expect(f.estrelas(f.metaSegundos.toDouble()), 3);
      expect(f.estrelas(f.metaSegundos * 1.4), 2);
      expect(f.estrelas(f.metaSegundos * 3.0), 1);
    });

    test('a dificuldade cresce', () {
      expect(faseNumero(60).nivelIa, greaterThan(faseNumero(2).nivelIa));
      expect(todasAsFases.any((f) => f.inimigos == 2), isTrue);
      expect(faseNumero(60).inimigos, 3);
    });

    test('rio: só se atravessa pelas pontes', () {
      final f = faseNumero(41);
      expect(f.rio, isTrue);
      final m = f.nova().mundo;
      expect(m.agua, isNotEmpty);
      expect(m.pontes, isNotEmpty);
      for (final a in m.agua) {
        expect(m.livre(a.x, a.y), isFalse, reason: 'água em $a');
      }
      // Nenhuma fonte nem prédio em cima da água.
      expect(m.fontes.values.where((x) => m.agua.contains(Point(x.x, x.y))), isEmpty);
      expect(m.fontes.values.where((x) => m.pontes.contains(Point(x.x, x.y))), isEmpty);
      final p = m.pontes.first;
      expect(m.lugarLivre(TipoPredio.torre, p.x, p.y), isFalse);
    });

    test('com 2 ou 3 reinos o mapa é grande; com 1, cabe na tela', () {
      for (final f in todasAsFases) {
        expect(f.mapaGrande, f.inimigos >= 2, reason: 'fase ${f.numero}');
      }
      final j = faseNumero(48).nova();
      expect(j.mundo.largura, larguraGrande);
      expect(j.inimigos.map((c) => c.lado), containsAll([Lado.vermelho, Lado.laranja, Lado.roxo]));
      final centros = j.mundo.predios.values.where((p) => p.tipo == TipoPredio.centro);
      expect(centros, hasLength(4));
      // Cada centro dentro do mapa e longe dos outros.
      for (final a in centros) {
        for (final b in centros.where((b) => b != a)) {
          expect(Mundo.distancia(a.cx, a.cy, b.cx, b.cy), greaterThan(10));
        }
      }
    });
  });

  group('salvar e continuar', () {
    test('o que volta do aparelho é igual ao que foi salvo, e a partida segue até o fim', () {
      final f = faseNumero(48);
      final j = f.nova();
      final piloto = PilotoAutomatico();
      while (j.mundo.tempo < 200) {
        piloto.passo(j.mundo, 0.1);
        j.passo(0.1);
      }
      // Passa pelo JSON como no aparelho.
      final texto = jsonEncode(j.salvar());
      final volta = Jogo.continuar(f, jsonDecode(texto) as Map<String, Object?>)!;
      expect(jsonEncode(volta.salvar()), texto);
      expect(volta.mundo.tempo, closeTo(200, 0.2));
      expect(volta.mundo.unidades.length, j.mundo.unidades.length);
      // Casas ocupadas por prédios e fontes continuam bloqueadas.
      for (final p in volta.mundo.predios.values) {
        expect(volta.mundo.livre(p.x, p.y), isFalse);
      }
      final piloto2 = PilotoAutomatico();
      while (volta.mundo.fim == Fim.emAndamento && volta.mundo.tempo < 1500) {
        piloto2.passo(volta.mundo, 0.1);
        volta.passo(0.1);
      }
      expect(volta.mundo.fim, Fim.vitoria);
    });

    test('salvo estragado não quebra: começa do zero', () {
      expect(Jogo.continuar(faseNumero(5), {'mundo': 'lixo'}), isNull);
    });
  });

  group('civilização', () {
    test('mercado: vender dá ouro e baixa o preço; comprar custa ouro e sobe o preço', () {
      final m = mundoSimples();
      m.porPredio(Lado.jogador, TipoPredio.mercado, 3, 13);
      final antes = m.precoDeVenda(Recurso.comida);
      expect(m.vender(Lado.jogador, Recurso.comida), isTrue);
      expect(m.recurso(Lado.jogador, Recurso.comida), 100);
      expect(m.recurso(Lado.jogador, Recurso.ouro), 200 + antes);
      expect(m.precoDeVenda(Recurso.comida), lessThan(antes));
      expect(m.vender(Lado.jogador, Recurso.ouro), isFalse);
      final custo = m.precoDeCompra(Recurso.madeira);
      final ouro = m.recurso(Lado.jogador, Recurso.ouro);
      expect(m.comprar(Lado.jogador, Recurso.madeira), isTrue);
      expect(m.recurso(Lado.jogador, Recurso.madeira), 300);
      expect(m.recurso(Lado.jogador, Recurso.ouro), ouro - custo);
      expect(m.precoDeCompra(Recurso.madeira), greaterThan(custo));
    });

    test('sem mercado não vende', () {
      expect(mundoSimples().vender(Lado.jogador, Recurso.comida), isFalse);
    });

    test('forja: a tecnologia custa, demora e depois vale para todos', () {
      final m = mundoSimples();
      for (final r in Recurso.values) {
        m.estoque[Lado.jogador]![r] = 500;
      }
      final f = m.porPredio(Lado.jogador, TipoPredio.ferraria, 3, 13);
      final g = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 9, 14);
      final vida = g.vidaMaxima;
      expect(m.pesquisar(f.id, Tecnologia.armaduras), isTrue);
      expect(m.pesquisar(f.id, Tecnologia.armas), isFalse, reason: 'uma por vez');
      expect(m.recurso(Lado.jogador, Recurso.comida), 400);
      rodar(m, Tecnologia.armaduras.tempo + 1);
      expect(m.tem(Lado.jogador, Tecnologia.armaduras), isTrue);
      expect(g.vidaMaxima, greaterThan(vida));
      expect(m.pesquisar(f.id, Tecnologia.armaduras), isFalse, reason: 'já tem');
    });

    test('muro de pedra aguenta mais que a paliçada', () {
      final m = mundoSimples();
      for (final r in Recurso.values) {
        m.estoque[Lado.jogador]![r] = 500;
      }
      final muro = m.porPredio(Lado.jogador, TipoPredio.muro, 8, 12);
      final f = m.porPredio(Lado.jogador, TipoPredio.ferraria, 3, 13);
      final antes = muro.vidaMaxima;
      m.pesquisar(f.id, Tecnologia.muros);
      rodar(m, Tecnologia.muros.tempo + 1);
      expect(muro.vidaMaxima, closeTo(antes * 2, 0.1));
    });

    test('o muro barra o inimigo, que tem de derrubá-lo para passar', () {
      final m = Mundo(largura: 12, altura: 26, objetivo: Objetivo.destruir);
      m.porPredio(Lado.jogador, TipoPredio.centro, 5, 23);
      m.porPredio(Lado.vermelho, TipoPredio.centro, 5, 0);
      m.lados.add(Lado.vermelho);
      final muros = [for (var x = 0; x < 12; x++) m.porPredio(Lado.jogador, TipoPredio.muro, x, 7)];
      final gs = [for (var i = 0; i < 3; i++) m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, 5.0 + i, 4)];
      m.mandar([for (final g in gs) g.id], m.centroDe(Lado.jogador)!.id);
      rodar(m, 8);
      expect(gs.every((g) => g.y < 7), isTrue, reason: 'ainda do lado de cima do muro');
      expect(muros.any((p) => p.vida < p.vidaMaxima), isTrue, reason: 'estão batendo no muro');
      rodar(m, 90);
      expect(muros.any((p) => !m.predios.containsKey(p.id)), isTrue, reason: 'derrubou um pedaço');
      expect(gs.any((g) => g.y > 8), isTrue, reason: 'passou pelo buraco');
    });

    test('mina em cima do ouro tira ouro sozinha', () {
      final m = mundoSimples();
      final veio = fonte(m, TipoFonte.mina);
      expect(m.podeConstruirEm(Lado.jogador, TipoPredio.mina, 3, 3), isFalse, reason: 'sem ouro embaixo');
      expect(m.podeConstruirEm(Lado.jogador, TipoPredio.mina, veio.x, veio.y + 1), isTrue);
      m.porPredio(Lado.jogador, TipoPredio.mina, veio.x, veio.y + 1);
      final ouro = m.recurso(Lado.jogador, Recurso.ouro);
      rodar(m, 20);
      expect(m.recurso(Lado.jogador, Recurso.ouro), greaterThan(ouro + 5));
    });

    test('viveiro: um aldeão tira madeira dele, como de uma fazenda', () {
      final m = mundoSimples();
      final antes = m.recurso(Lado.jogador, Recurso.madeira);
      final v = m.porPredio(Lado.jogador, TipoPredio.viveiro, 11, 13);
      final u = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 10, 15);
      m.mandar([u.id], v.id);
      rodar(m, 60);
      expect(m.recurso(Lado.jogador, Recurso.madeira), greaterThan(antes + 5));
    });

    test('a madeireira perto da floresta encurta o caminho do lenhador', () {
      double madeiraEm(bool comMadeireira) {
        final m = Mundo(largura: 24, altura: 24, objetivo: Objetivo.destruir);
        m.porPredio(Lado.jogador, TipoPredio.centro, 2, 20);
        m.porPredio(Lado.vermelho, TipoPredio.centro, 20, 0);
        m.lados.add(Lado.vermelho);
        for (var y = 2; y < 6; y++) {
          m.porFonte(TipoFonte.arvore, 3, y);
        }
        if (comMadeireira) m.porPredio(Lado.jogador, TipoPredio.madeireira, 5, 3);
        final u = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 3, 18);
        m.mandar([u.id], m.fontes.values.first.id);
        rodar(m, 120);
        return m.recurso(Lado.jogador, Recurso.madeira);
      }

      expect(madeiraEm(true), greaterThan(madeiraEm(false) * 1.5));
    });

    test('lutando o soldado vira Veterano, Elite e Herói, e fica mais forte', () {
      final m = mundoSimples();
      final g = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 9, 14);
      expect(g.nivel, 0);
      final vida = g.vidaMaxima;
      for (var i = 0; i < 4; i++) {
        final alvo = m.porUnidade(Lado.vermelho, TipoUnidade.aldeao, 9.5, 14);
        m.mandar([g.id], alvo.id);
        rodar(m, 15);
        g.vida = g.vidaMaxima;
      }
      expect(g.nivel, greaterThanOrEqualTo(1));
      expect(g.vidaMaxima, greaterThan(vida));
      g.xp = 25;
      expect(g.nivel, 3);
    });

    test('tecnologias, preços e experiência voltam do salvo', () {
      final m = mundoSimples();
      for (final r in Recurso.values) {
        m.estoque[Lado.jogador]![r] = 500;
      }
      m.porPredio(Lado.jogador, TipoPredio.mercado, 3, 13);
      final f = m.porPredio(Lado.jogador, TipoPredio.ferraria, 14, 10);
      m.vender(Lado.jogador, Recurso.comida);
      m.pesquisar(f.id, Tecnologia.armas);
      rodar(m, Tecnologia.armas.tempo + 1);
      m.pesquisar(f.id, Tecnologia.armaduras);
      rodar(m, 5);
      final g = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 9, 14)..xp = 11;
      final de = mundoSimples()..restaurar(jsonDecode(jsonEncode(m.salvar())) as Map<String, Object?>);
      expect(de.tem(Lado.jogador, Tecnologia.armas), isTrue);
      expect(de.precoDeVenda(Recurso.comida), m.precoDeVenda(Recurso.comida));
      final f2 = de.predios[f.id]!;
      expect(f2.pesquisa, Tecnologia.armaduras);
      expect(f2.progressoPesquisa, closeTo(f.progressoPesquisa, 0.01));
      expect(de.unidades[g.id]!.nivel, 2);
    });
  });

  group('armadilhas', () {
    /// Mapa comprido: inimigo em cima andando até o Centro do jogador embaixo, passando por (6, 8).
    (Mundo, Unidade) corredor(TipoPredio armadilha) {
      final m = Mundo(largura: 12, altura: 30, objetivo: Objetivo.destruir);
      m.porPredio(Lado.jogador, TipoPredio.centro, 5, 26);
      m.porPredio(Lado.vermelho, TipoPredio.centro, 5, 0);
      m.lados.add(Lado.vermelho);
      for (var x = 0; x < 12; x++) {
        if (x != 6) m.porFonte(TipoFonte.arvore, x, 9);
      }
      m.porPredio(Lado.jogador, armadilha, 6, 9);
      final g = m.porUnidade(Lado.vermelho, TipoUnidade.cavaleiro, 6.5, 5.5);
      m.mandar([g.id], m.centroDe(Lado.jogador)!.id);
      return (m, g);
    }

    test('estacas machucam quem pisa e somem; não bloqueiam o caminho', () {
      final (m, g) = corredor(TipoPredio.armadilha);
      expect(m.livre(6, 9), isTrue);
      expect(m.lugarLivre(TipoPredio.casa, 6, 9), isFalse, reason: 'não se constrói em cima');
      rodar(m, 6);
      expect(g.vida, lessThanOrEqualTo(g.vidaMaxima - danoDaArmadilha + 0.01));
      expect(m.predios.values.where((p) => p.tipo == TipoPredio.armadilha), isEmpty);
    });

    test('buraco: o inimigo cai e fica preso', () {
      final (m, g) = corredor(TipoPredio.buraco);
      for (var i = 0; i < 80 && g.presoAte == 0; i++) {
        m.passo(0.1);
      }
      expect(g.presoAte, greaterThan(m.tempo));
      final (x, y) = (g.x, g.y);
      rodar(m, presoNoBuraco - 1);
      expect(g.x, x);
      expect(g.y, y);
      rodar(m, 2);
      expect(g.y, greaterThan(y), reason: 'saiu e seguiu');
    });

    test('fogo queima quem está perto por alguns segundos', () {
      final (m, g) = corredor(TipoPredio.fogo);
      final outro = m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, 6.5, 6.5);
      m.mandar([outro.id], m.centroDe(Lado.jogador)!.id);
      for (var i = 0; i < 80 && m.fogos.isEmpty; i++) {
        m.passo(0.1);
      }
      expect(m.fogos, hasLength(1));
      rodar(m, duracaoDoFogo + 0.5);
      expect(m.fogos, isEmpty);
      expect(g.vida + outro.vida, lessThan(g.vidaMaxima + outro.vidaMaxima - 20));
    });

    test('areia movediça deixa o inimigo lento e não se desfaz', () {
      double andou(bool comAreia) {
        final m = Mundo(largura: 12, altura: 30, objetivo: Objetivo.destruir);
        m.porPredio(Lado.jogador, TipoPredio.centro, 5, 26);
        m.porPredio(Lado.vermelho, TipoPredio.centro, 5, 0);
        m.lados.add(Lado.vermelho);
        if (comAreia) {
          for (var y = 8; y < 20; y += 2) {
            for (var x = 0; x < 12; x += 2) {
              m.porPredio(Lado.jogador, TipoPredio.areia, x, y);
            }
          }
        }
        final g = m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, 6.5, 6.5);
        m.moverPara([g.id], 6.5, 21.5);
        rodar(m, 8);
        if (comAreia) expect(m.predios.values.where((p) => p.tipo == TipoPredio.areia).length, 36);
        return g.y - 6.5;
      }

      expect(andou(true), lessThan(andou(false) * 0.6));
    });

    test('o inimigo não escolhe armadilha como alvo', () {
      final m = mundoSimples();
      final a = m.porPredio(Lado.jogador, TipoPredio.armadilha, 3, 3);
      final g = m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, 3.5, 4.5);
      rodar(m, 3);
      expect(g.alvo, isNot(a.id));
    });
  });

  group('centros de pesquisa e de batalha', () {
    Mundo rico() {
      final m = mundoSimples();
      for (final r in Recurso.values) {
        m.estoque[Lado.jogador]![r] = 2000;
      }
      return m;
    }

    test('cada tecnologia só se pesquisa no seu prédio', () {
      final m = rico();
      final forja = m.porPredio(Lado.jogador, TipoPredio.ferraria, 3, 13);
      final pesquisa = m.porPredio(Lado.jogador, TipoPredio.centroPesquisa, 14, 10);
      expect(m.pesquisar(forja.id, Tecnologia.agricultura), isFalse);
      expect(m.pesquisar(pesquisa.id, Tecnologia.agricultura), isTrue);
    });

    test('disciplina precisa do treinamento; com eles o soldado já sai Veterano e depois Elite', () {
      final m = rico();
      final batalha = m.porPredio(Lado.jogador, TipoPredio.centroBatalha, 3, 13);
      final quartel = m.porPredio(Lado.jogador, TipoPredio.quartel, 14, 10);
      m.porPredio(Lado.jogador, TipoPredio.casa, 3, 10);
      expect(m.pesquisar(batalha.id, Tecnologia.disciplina), isFalse);
      expect(m.pesquisar(batalha.id, Tecnologia.treinamento), isTrue);
      rodar(m, Tecnologia.treinamento.tempo + 1);
      m.treinar(quartel.id, TipoUnidade.guerreiro);
      rodar(m, 20);
      expect(m.soldadosDe(Lado.jogador).single.nivel, 1);
      expect(m.pesquisar(batalha.id, Tecnologia.disciplina), isTrue);
      rodar(m, Tecnologia.disciplina.tempo + 1);
      m.treinar(quartel.id, TipoUnidade.guerreiro);
      rodar(m, 20);
      expect(m.soldadosDe(Lado.jogador).map((u) => u.nivel), containsAll([1, 2]));
    });

    test('balística aumenta o alcance do arqueiro; marcha deixa o soldado mais rápido', () {
      final m = rico();
      final a = m.porUnidade(Lado.jogador, TipoUnidade.arqueiro, 9, 14);
      final antes = m.alcanceDe(a);
      m.tecnologias[Lado.jogador]!.add(Tecnologia.balistica);
      expect(m.alcanceDe(a), antes + 1);
      final g = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 2.5, 12.5);
      m.moverPara([g.id], 2.5, 3.5);
      rodar(m, 2);
      final semMarcha = 12.5 - g.y;
      m.tecnologias[Lado.jogador]!.add(Tecnologia.marcha);
      final y0 = g.y;
      rodar(m, 2);
      expect(y0 - g.y, greaterThan(semMarcha * 1.1));
    });

    test('comércio melhora o preço de venda', () {
      final m = rico();
      final antes = m.precoDeVenda(Recurso.comida);
      m.tecnologias[Lado.jogador]!.add(Tecnologia.comercio);
      expect(m.precoDeVenda(Recurso.comida), greaterThan(antes));
    });
  });

  group('saque', () {
    test('prédio inimigo derrubado dá parte do custo', () {
      final m = mundoSimples();
      final casa = m.porPredio(Lado.vermelho, TipoPredio.casa, 3, 3);
      final madeira = m.recurso(Lado.jogador, Recurso.madeira);
      final g = m.porUnidade(Lado.jogador, TipoUnidade.catapulta, 3.5, 6.5);
      m.mandar([g.id], casa.id);
      rodar(m, 40);
      expect(m.predios.containsKey(casa.id), isFalse);
      final ganho = (dadosDoPredio[TipoPredio.casa]!.custo.madeira * parteDoSaque).floor();
      expect(m.recurso(Lado.jogador, Recurso.madeira), greaterThanOrEqualTo(madeira + ganho));
      expect(m.saqueado[Recurso.madeira], ganho);
    });

    test('aldeão inimigo carregando: a carga fica com quem o derrubou', () {
      final m = mundoSimples();
      final a = m.porUnidade(Lado.vermelho, TipoUnidade.aldeao, 9.5, 13.5)
        ..carga = Recurso.ouro
        ..cargaQtd = 9;
      final g = m.porUnidade(Lado.jogador, TipoUnidade.cavaleiro, 9.5, 14.5);
      final ouro = m.recurso(Lado.jogador, Recurso.ouro);
      m.mandar([g.id], a.id);
      rodar(m, 10);
      expect(m.unidades.containsKey(a.id), isFalse);
      expect(m.recurso(Lado.jogador, Recurso.ouro), ouro + 9);
    });

    test('derrubar o último Centro conquista o reino: a vila, os aldeões e o exército passam para você', () {
      final m = mundoSimples(objetivo: Objetivo.livre);
      m.porPredio(Lado.jogador, TipoPredio.casa, 3, 12);
      m.estoque[Lado.vermelho]![Recurso.comida] = 400;
      final aldeoes = [for (var i = 0; i < 3; i++) m.porUnidade(Lado.vermelho, TipoUnidade.aldeao, 2.5 + i, 4.5)];
      final casa = m.porPredio(Lado.vermelho, TipoPredio.casa, 14, 2);
      final arqueiro = m.porUnidade(Lado.vermelho, TipoUnidade.arqueiro, 17.5, 4.5);
      final comida = m.recurso(Lado.jogador, Recurso.comida);
      final centro = m.centroDe(Lado.vermelho)!;
      m.predios.remove(centro.id);
      final alvo = m.porPredio(Lado.vermelho, TipoPredio.centro, centro.x, centro.y)..vida = 1;
      final g = m.porUnidade(Lado.jogador, TipoUnidade.catapulta, centro.cx, centro.cy + 4);
      m.mandar([g.id], alvo.id);
      rodar(m, 10);
      expect(m.centroDe(Lado.vermelho), isNull);
      expect(alvo.lado, Lado.jogador, reason: 'o Centro fica de pé, agora seu');
      expect(m.predios[alvo.id]!.vida, greaterThan(0));
      expect(casa.lado, Lado.jogador);
      // Metade da comida deles (menos o que a vila já gastou treinando aldeão).
      expect(m.recurso(Lado.jogador, Recurso.comida), greaterThanOrEqualTo(comida + 200 - 50));
      expect(m.recurso(Lado.vermelho, Recurso.comida), lessThanOrEqualTo(200));
      expect(aldeoes.every((a) => m.unidades[a.id]?.lado == Lado.jogador), isTrue);
      expect(m.unidades[arqueiro.id]?.lado, Lado.jogador);
      expect(m.fim, Fim.emAndamento, reason: 'modo livre não acaba');
      // Com dois Centros, pode construir perto de qualquer um.
      expect(m.podeConstruirEm(Lado.jogador, TipoPredio.casa, alvo.x + 4, alvo.y + 1), isTrue);
      final copia = mundoSimples(objetivo: Objetivo.livre)
        ..restaurar(jsonDecode(jsonEncode(m.salvar())) as Map<String, Object?>);
      expect(copia.predios[casa.id]!.lado, Lado.jogador);
    });

    test('a vila conquistada trabalha para você: moradores, aldeões novos e impostos', () {
      final m = mundoSimples(objetivo: Objetivo.livre);
      // Os aldeões vermelhos morreram na briga: só sobrou o Centro.
      for (final u in m.unidadesDe(Lado.vermelho).toList()) {
        m.unidades.remove(u.id);
      }
      final c = m.centroDe(Lado.vermelho)!..vida = 1;
      final g = m.porUnidade(Lado.jogador, TipoUnidade.catapulta, c.cx, c.cy + 4);
      m.mandar([g.id], c.id);
      for (var t = 0.0; t < 15 && c.lado != Lado.jogador; t += 0.1) {
        m.passo(0.1);
      }
      expect(c.lado, Lado.jogador);
      expect(c.conquistado, isTrue);
      int perto() => m.aldeoesDe(Lado.jogador).where((u) => u.vila == c.id).length;
      expect(perto(), greaterThanOrEqualTo(Mundo.moradoresDaConquista), reason: 'os moradores ficam');
      m.estoque[Lado.jogador]![Recurso.comida] = 500;
      final ouro = m.recurso(Lado.jogador, Recurso.ouro);
      rodar(m, 60);
      expect(perto(), greaterThan(Mundo.moradoresDaConquista), reason: 'treinou aldeões sozinha');
      expect(m.recurso(Lado.jogador, Recurso.ouro), greaterThan(ouro + 10), reason: 'impostos');
      final copia = mundoSimples(objetivo: Objetivo.livre)
        ..restaurar(jsonDecode(jsonEncode(m.salvar())) as Map<String, Object?>);
      expect(copia.predios[c.id]!.conquistado, isTrue);
    });

    test('depois de conquistar, os soldados se espalham em volta e ninguém bate no que agora é seu', () {
      final m = mundoSimples(objetivo: Objetivo.livre);
      final c = m.centroDe(Lado.vermelho)!..vida = 30;
      final ids = [
        for (var i = 0; i < 10; i++) m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 6.5 + i * 0.6, 8.5).id,
      ];
      m.atacarCom(Lado.jogador, Estrategia.centro, ids: ids);
      for (var t = 0.0; t < 40 && c.lado != Lado.jogador; t += 0.1) {
        m.passo(0.1);
      }
      expect(c.lado, Lado.jogador);
      rodar(m, 12);
      expect(m.predios[c.id]!.vida, greaterThan(0), reason: 'ninguém derruba o Centro conquistado');
      final us = [for (final id in ids) m.unidades[id]!];
      expect(us.every((u) => u.tarefa != Tarefa.atacar), isTrue);
      var juntos = 0;
      for (var i = 0; i < us.length; i++) {
        for (var j = i + 1; j < us.length; j++) {
          if (sqrt(pow(us[i].x - us[j].x, 2) + pow(us[i].y - us[j].y, 2)) < 0.45) juntos++;
        }
      }
      expect(juntos, lessThanOrEqualTo(2), reason: 'espalhados, não embolados');
    });

    test('na campanha, conquistar o Centro inimigo também vence a fase', () {
      final m = mundoSimples();
      final c = m.centroDe(Lado.vermelho)!..vida = 1;
      final g = m.porUnidade(Lado.jogador, TipoUnidade.catapulta, c.cx, c.cy + 4);
      m.mandar([g.id], c.id);
      rodar(m, 10);
      expect(m.fim, Fim.vitoria);
    });
  });

  group('quartel general', () {
    test('soldado novo entra no QG e some do mapa, mas conta na população', () {
      final m = mundoSimples();
      m.estoque[Lado.jogador]![Recurso.comida] = 500;
      m.porPredio(Lado.jogador, TipoPredio.casa, 2, 19);
      final qg = m.porPredio(Lado.jogador, TipoPredio.quartelGeneral, 12, 18);
      final q = m.porPredio(Lado.jogador, TipoPredio.quartel, 4, 13);
      expect(m.treinar(q.id, TipoUnidade.guerreiro), isTrue);
      rodar(m, 40);
      expect(m.soldadosDe(Lado.jogador), isEmpty);
      expect(m.guardadosEm(qg), hasLength(1));
      expect(m.exercitoDe(Lado.jogador), hasLength(1));
      expect(m.populacao(Lado.jogador), 1);
    });

    test('soldado parado na cidade volta sozinho para o QG; longe da cidade fica', () {
      final m = mundoSimples();
      final qg = m.porPredio(Lado.jogador, TipoPredio.quartelGeneral, 12, 18);
      final perto = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 6.5, 14.5);
      final longe = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 2.5, 3.5);
      rodar(m, recolherDepoisDe + 12);
      expect(m.guardadosEm(qg).map((u) => u.id), [perto.id]);
      expect(m.unidades.containsKey(longe.id), isTrue);
    });

    test('inimigo chegando: os guardados saem para lutar', () {
      final m = mundoSimples();
      final qg = m.porPredio(Lado.jogador, TipoPredio.quartelGeneral, 12, 18);
      final g = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 12.5, 17.5);
      m.guardarNoQuartelGeneral([g.id]);
      rodar(m, 3);
      expect(m.guarnicao.containsKey(g.id), isTrue);
      m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, 13.5, 12.5);
      rodar(m, 1);
      expect(m.guarnicao, isEmpty);
      expect(m.unidades[g.id]?.tarefa, anyOf(Tarefa.atacarMovendo, Tarefa.atacar));
      expect(m.guardadosEm(qg), isEmpty);
    });

    test('atacar solta todo mundo; salvar guarda quem está dentro', () {
      final m = mundoSimples();
      final qg = m.porPredio(Lado.jogador, TipoPredio.quartelGeneral, 12, 18);
      final ids = [for (var i = 0; i < 3; i++) m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 12.5, 17.5).id];
      m.guardarNoQuartelGeneral(ids);
      rodar(m, 3);
      expect(m.guardadosEm(qg), hasLength(3));

      final copia = mundoSimples()..restaurar(jsonDecode(jsonEncode(m.salvar())) as Map<String, Object?>);
      expect(copia.guarnicao.keys, unorderedEquals(ids));
      expect(copia.soldadosDe(Lado.jogador), isEmpty);

      m.atacarBase(Lado.jogador);
      expect(m.guarnicao, isEmpty);
      expect(m.soldadosDe(Lado.jogador).every((u) => u.tarefa == Tarefa.atacarMovendo), isTrue);
    });
  });

  test('soldado inimigo parado na vila dele só aparece quando um dos seus chega perto', () {
    final m = mundoSimples();
    final guarda = m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, 9.5, 5.5);
    final aldeao = m.porUnidade(Lado.vermelho, TipoUnidade.aldeao, 7.5, 4.5);
    expect(m.escondido(guarda), isTrue);
    expect(m.escondido(aldeao), isFalse, reason: 'só o exército fica escondido');
    final batedor = m.porUnidade(Lado.jogador, TipoUnidade.cavaleiro, 9.5, 5.5 + distanciaParaVer - 1);
    expect(m.escondido(guarda), isFalse);
    m.unidades.remove(batedor.id);
    guarda.tarefa = Tarefa.atacarMovendo;
    expect(m.escondido(guarda), isFalse, reason: 'saiu para brigar: aparece');
  });

  group('estratégias de ataque', () {
    /// Vila vermelha com aldeões, casa, muro e torre; o exército do jogador perto do meio.
    (Mundo, List<int>) campo() {
      final m = mundoSimples();
      m.porPredio(Lado.vermelho, TipoPredio.casa, 3, 2);
      m.porPredio(Lado.vermelho, TipoPredio.torre, 14, 3);
      for (var x = 6; x < 14; x++) {
        m.porPredio(Lado.vermelho, TipoPredio.muro, x, 6);
      }
      m.porUnidade(Lado.vermelho, TipoUnidade.aldeao, 4.5, 4.5);
      m.porUnidade(Lado.vermelho, TipoUnidade.aldeao, 16.5, 2.5);
      final ids = [for (var i = 0; i < 4; i++) m.porUnidade(Lado.jogador, TipoUnidade.cavaleiro, 8.5 + i, 11.5).id];
      return (m, ids);
    }

    test('aldeões: os soldados caçam os trabalhadores primeiro', () {
      final (m, ids) = campo();
      m.atacarCom(Lado.jogador, Estrategia.aldeoes);
      final alvo = m.unidades[ids.first]!.alvo;
      expect(m.unidades[alvo]?.aldeao, isTrue);
      rodar(m, 60);
      expect(m.aldeoesDe(Lado.vermelho), isEmpty);
    });

    test('casas e prédios: a casa é a primeira', () {
      final (m, ids) = campo();
      m.atacarCom(Lado.jogador, Estrategia.predios);
      expect((m.coisa(m.unidades[ids.first]!.alvo!) as Predio).tipo, TipoPredio.casa);
      rodar(m, 90);
      expect(m.predios.values.where((p) => p.tipo == TipoPredio.casa && p.lado == Lado.vermelho), isEmpty);
    });

    test('direto ao Centro e catapulta mirando o muro', () {
      final (m, ids) = campo();
      final cat = m.porUnidade(Lado.jogador, TipoUnidade.catapulta, 9.5, 12.5);
      m.atacarCom(Lado.jogador, Estrategia.centro);
      expect(m.unidades[ids.first]!.alvo, m.centroDe(Lado.vermelho)!.id);
      final alvoDaCatapulta = m.coisa(cat.alvo!) as Predio;
      expect([TipoPredio.muro, TipoPredio.torre], contains(alvoDaCatapulta.tipo));
    });

    test('recuar: voltam para casa sem brigar e entram no QG', () {
      final (m, ids) = campo();
      final qg = m.porPredio(Lado.jogador, TipoPredio.quartelGeneral, 12, 18);
      m.atacarCom(Lado.jogador, Estrategia.frente);
      rodar(m, 2);
      m.recuar(Lado.jogador);
      for (final id in ids) {
        expect(m.unidades[id]!.tarefa, Tarefa.mover);
        expect(m.unidades[id]!.foco, isNull);
      }
      rodar(m, 30);
      expect(m.guardadosEm(qg).length, ids.length);
    });
  });

  test('balista acaba com catapultas', () {
    final m = mundoSimples();
    m.porPredio(Lado.jogador, TipoPredio.balista, 9, 12);
    final cat = m.porUnidade(Lado.vermelho, TipoUnidade.catapulta, 9.5, 6.5);
    final cav = m.porUnidade(Lado.vermelho, TipoUnidade.cavaleiro, 4.5, 6.5);
    expect(dadosDoPredio[TipoPredio.balista]!.alcance, greaterThan(dadosDoPredio[TipoPredio.torre]!.alcance));
    rodar(m, 0.2);
    expect(cat.vida, lessThan(cat.vidaMaxima - 30), reason: 'prefere a catapulta e bate forte');
    expect(cav.vida, cav.vidaMaxima);
  });

  group('fogo', () {
    test('prédio em chamas perde vida, o fogo cresce e pula para o vizinho encostado', () {
      final m = mundoSimples();
      final casa = m.porPredio(Lado.vermelho, TipoPredio.casa, 3, 3);
      final vizinha = m.porPredio(Lado.vermelho, TipoPredio.casa, 4, 3);
      final longe = m.porPredio(Lado.vermelho, TipoPredio.casa, 15, 4);
      expect(m.atearFogo(casa, Lado.jogador), isTrue);
      rodar(m, 30);
      expect(casa.fogo, greaterThan(fogoInicial));
      expect(casa.vida, lessThan(casa.vidaMaxima));
      expect(vizinha.queimando || !m.predios.containsKey(vizinha.id), isTrue);
      expect(longe.queimando, isFalse);
      rodar(m, 60);
      expect(m.predios.containsKey(casa.id), isFalse, reason: 'queimou até cair');
    });

    test('muro de pedra, mina e poço não pegam fogo', () {
      final m = mundoSimples();
      final poco = m.porPredio(Lado.jogador, TipoPredio.poco, 3, 12);
      expect(m.atearFogo(poco, Lado.vermelho), isFalse);
      m.tecnologias[Lado.jogador]!.add(Tecnologia.muros);
      expect(m.atearFogo(m.porPredio(Lado.jogador, TipoPredio.muro, 5, 12), Lado.vermelho), isFalse);
    });

    test('aldeões apagam; com poço perto apagam mais rápido', () {
      double tempoParaApagar({required bool poco}) {
        final m = mundoSimples();
        final casa = m.porPredio(Lado.jogador, TipoPredio.casa, 11, 18);
        if (poco) m.porPredio(Lado.jogador, TipoPredio.poco, 13, 19);
        m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 12.5, 17.5);
        m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 10.5, 17.5);
        m.atearFogo(casa, Lado.vermelho);
        expect(m.mandarApagar(casa), 2);
        final inicio = m.tempo;
        while (casa.queimando && m.tempo - inicio < 60) {
          m.passo(0.1);
        }
        expect(casa.queimando, isFalse);
        expect(m.predios.containsKey(casa.id), isTrue);
        return m.tempo - inicio;
      }

      expect(tempoParaApagar(poco: true), lessThan(tempoParaApagar(poco: false)));
    });

    test('o reino inimigo apaga o fogo da vila dele', () {
      final m = mundoSimples();
      final casa = m.porPredio(Lado.vermelho, TipoPredio.casa, 11, 2);
      for (var i = 0; i < 3; i++) {
        m.porUnidade(Lado.vermelho, TipoUnidade.aldeao, 8.5 + i, 5.5);
      }
      final ia = Comandante(Lado.vermelho);
      m.atearFogo(casa, Lado.jogador);
      for (var i = 0; i < 400 && casa.queimando; i++) {
        ia.passo(m, 0.1);
        m.passo(0.1);
      }
      expect(casa.queimando, isFalse);
    });

    test('estratégia atear fogo: soldados acendem um prédio atrás do outro; o fogo vai no salvo', () {
      final m = mundoSimples();
      m.porPredio(Lado.vermelho, TipoPredio.casa, 3, 3);
      m.porPredio(Lado.vermelho, TipoPredio.casa, 15, 3);
      for (var i = 0; i < 3; i++) {
        m.porUnidade(Lado.jogador, TipoUnidade.cavaleiro, 8.5 + i, 10.5);
      }
      m.atacarCom(Lado.jogador, Estrategia.incendiar);
      rodar(m, 25);
      final queimando = m.predios.values.where((p) => p.lado == Lado.vermelho && p.queimando).length;
      expect(queimando, greaterThanOrEqualTo(2));
      final copia = mundoSimples()..restaurar(jsonDecode(jsonEncode(m.salvar())) as Map<String, Object?>);
      expect(copia.predios.values.where((p) => p.queimando).length, queimando);
    });
  });

  group('formação', () {
    test('cada formação tem uma vaga para cada um, sem repetir', () {
      for (final f in Formacao.values) {
        final v = Mundo.vagasDaFormacao(f, 13);
        expect(v.toSet(), hasLength(13), reason: f.name);
      }
      expect(Mundo.vagasDaFormacao(Formacao.cunha, 4).first, const Point(0.0, 0.0), reason: 'ponta na frente');
    });

    test('luta de perto na frente, arqueiros atrás, catapulta no fundo, todos no passo do mais lento', () {
      final m = mundoSimples()..formacao = Formacao.bloco;
      final cat = m.porUnidade(Lado.jogador, TipoUnidade.catapulta, 6.5, 18.5);
      final arq = [for (var i = 0; i < 3; i++) m.porUnidade(Lado.jogador, TipoUnidade.arqueiro, 5.5 + i, 17.5)];
      final gue = [for (var i = 0; i < 3; i++) m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 5.5 + i, 16.5)];
      m.moverPara([cat.id, ...arq.map((u) => u.id), ...gue.map((u) => u.id)], 9, 8);
      // Indo para cima: menor y = mais à frente.
      final frente = gue.map((u) => u.destinoY).reduce(max);
      final meio = arq.map((u) => u.destinoY);
      expect(meio.every((y) => y >= frente), isTrue);
      expect(cat.destinoY, greaterThanOrEqualTo(meio.reduce(max)));
      expect(
        {
          for (final u in [cat, ...arq, ...gue]) u.ritmo,
        },
        {dadosDaUnidade[TipoUnidade.catapulta]!.velocidade},
      );
      rodar(m, 4);
      final ys = [
        for (final u in [...arq, ...gue]) u.y,
      ];
      expect(ys.reduce(max) - ys.reduce(min), lessThan(3), reason: 'andam juntos');
    });

    test('sem formação escolhida o jeito antigo continua (e o salvo guarda a escolha)', () {
      final m = mundoSimples();
      final a = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 5.5, 16.5);
      m.porUnidade(Lado.jogador, TipoUnidade.cavaleiro, 6.5, 16.5);
      m.moverPara(m.soldadosDe(Lado.jogador).map((u) => u.id), 9, 8);
      expect(a.ritmo, 0);
      m.formacao = Formacao.cunha;
      final copia = mundoSimples()..restaurar(jsonDecode(jsonEncode(m.salvar())) as Map<String, Object?>);
      expect(copia.formacao, Formacao.cunha);
    });
  });

  test('ferido se cura perto da base (Centro, quartel, QG), longe não', () {
    final m = mundoSimples(objetivo: Objetivo.livre);
    final casa = m.centroDe(Lado.jogador)!;
    final perto = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, casa.cx, casa.y + casa.tamanho + 0.8)..vida = 10;
    final longe = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, casa.cx + 9, casa.cy - 9)..vida = 10;
    for (final u in [perto, longe]) {
      u
        ..guardaX = u.x
        ..guardaY = u.y;
    }
    rodar(m, 10);
    expect(perto.vida, greaterThan(30));
    expect(longe.vida, 10);
  });

  group('mar e barcos', () {
    /// Mapa pequeno com um mar de ponta a ponta no meio (linhas 9 a 11) e um porto do jogador na margem de baixo.
    (Mundo, Predio) mundoComMar() {
      final m = mundoSimples(objetivo: Objetivo.livre);
      for (var x = 0; x < m.largura; x++) {
        for (var y = 9; y <= 11; y++) {
          m.porAgua(x, y);
        }
      }
      final porto = m.porPredio(Lado.jogador, TipoPredio.porto, 3, 12);
      return (m, porto);
    }

    test('navio de guerra sai do porto e afunda o barco inimigo', () {
      final (m, porto) = mundoComMar();
      m.estoque[Lado.jogador]![Recurso.madeira] = 500;
      m.estoque[Lado.jogador]![Recurso.ouro] = 500;
      expect(m.treinar(porto.id, TipoUnidade.navio), isTrue);
      rodar(m, 18);
      final navio = m.unidades.values.singleWhere((u) => u.tipo == TipoUnidade.navio);
      expect(m.ehAgua(navio.x.floor(), navio.y.floor()), isTrue);
      expect(navio.soldado, isFalse, reason: 'não entra no exército de terra');
      final inimigo = m.porUnidade(Lado.vermelho, TipoUnidade.barco, navio.x + 6, 10.5);
      for (var t = 0.0; t < 40 && m.unidades.containsKey(inimigo.id); t += 0.1) {
        m.passo(0.1);
      }
      expect(m.unidades.containsKey(inimigo.id), isFalse, reason: 'o navio vigiando afundou o barco');
      expect(m.ehAgua(navio.x.floor(), navio.y.floor()), isTrue);
    });

    test('da terra: arqueiro vai até a margem e acerta o navio; guerreiro não entra no mar', () {
      final (m, _) = mundoComMar();
      final navio = m.porUnidade(Lado.vermelho, TipoUnidade.navio, 15.5, 10.5);
      final arqueiro = m.porUnidade(Lado.jogador, TipoUnidade.arqueiro, 15.5, 17.5);
      final guerreiro = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 4.5, 17.5);
      m.mandar([arqueiro.id, guerreiro.id], navio.id);
      final vida = navio.vida;
      for (var t = 0.0; t < 8; t += 0.1) {
        m.passo(0.1);
      }
      expect(navio.vida, lessThan(vida), reason: 'o arqueiro acertou');
      expect(guerreiro.tarefa, isNot(Tarefa.embarcar));
      expect(m.ehAgua(guerreiro.x.floor(), guerreiro.y.floor()), isFalse);
      expect(m.ehAgua(arqueiro.x.floor(), arqueiro.y.floor()), isFalse);
    });

    test('navio derruba a torre da costa de longe (a torre não alcança)', () {
      final (m, _) = mundoComMar();
      final torre = m.porPredio(Lado.vermelho, TipoPredio.torre, 14, 7);
      final navio = m.porUnidade(Lado.jogador, TipoUnidade.navio, 4.5, 10.5);
      m.mandar([navio.id], torre.id);
      for (var t = 0.0; t < 90 && m.predios.containsKey(torre.id); t += 0.1) {
        m.passo(0.1);
      }
      expect(m.predios.containsKey(torre.id), isFalse);
      expect(navio.vida, navio.vidaMaxima, reason: 'ficou fora do alcance da torre');
    });

    test('balista na costa afunda o navio que chega perto', () {
      final (m, _) = mundoComMar();
      m.porPredio(Lado.jogador, TipoPredio.balista, 14, 12);
      final navio = m.porUnidade(Lado.vermelho, TipoUnidade.navio, 14.5, 9.5);
      for (var t = 0.0; t < 60 && m.unidades.containsKey(navio.id); t += 0.1) {
        m.passo(0.1);
      }
      expect(m.unidades.containsKey(navio.id), isFalse);
    });

    test('sem caminho, ninguém anda por cima do mar (para na margem)', () {
      final (m, _) = mundoComMar();
      final g = m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, 15.5, 6.5);
      // Como quando o caminho não é achado: vai reto para o outro lado.
      g
        ..tarefa = Tarefa.atacarMovendo
        ..destinoX = 15.5
        ..destinoY = 15.5
        ..caminho = [];
      for (var t = 0.0; t < 10; t += 0.1) {
        m.passo(0.1);
        expect(m.ehAgua(g.x.floor(), g.y.floor()), isFalse, reason: 'em t=$t está na água');
      }
      expect(g.y, lessThan(9.2));
    });

    test('mar separa as terras; porto só encostado na água', () {
      final (m, _) = mundoComMar();
      expect(m.separados(9.5, 17.5, 9.5, 3.5), isTrue);
      expect(m.separados(9.5, 17.5, 2.5, 18.5), isFalse);
      expect(m.podeConstruirEm(Lado.jogador, TipoPredio.porto, 14, 12), isTrue);
      expect(m.podeConstruirEm(Lado.jogador, TipoPredio.porto, 14, 15), isFalse);
    });

    test('porto faz barco na água e o exército atravessa sozinho', () {
      final (m, porto) = mundoComMar();
      m.estoque[Lado.jogador]![Recurso.madeira] = 500;
      expect(m.treinar(porto.id, TipoUnidade.barco), isTrue);
      rodar(m, 16);
      final barco = m.unidades.values.singleWhere((u) => u.barco);
      expect(m.ehAgua(barco.x.floor(), barco.y.floor()), isTrue);
      final soldados = [
        for (var i = 0; i < 4; i++) m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 12.5 + i * 0.6, 15.5),
      ];
      m.moverPara(soldados.map((u) => u.id), 14.5, 6.5);
      expect(soldados.every((u) => u.tarefa == Tarefa.embarcar), isTrue);
      var viuAbordo = false;
      for (var t = 0.0; t < 90; t += 0.1) {
        m.passo(0.1);
        if (m.abordo.length == 4) viuAbordo = true;
        if (soldados.every((u) => m.unidades.containsKey(u.id) && m.ilhaEm(u.x, u.y) == m.ilhaEm(9.5, 3.5))) break;
      }
      expect(viuAbordo, isTrue, reason: 'os quatro subiram juntos');
      expect(soldados.every((u) => m.ilhaEm(u.x, u.y) == m.ilhaEm(9.5, 3.5)), isTrue, reason: 'chegaram do outro lado');
      expect(m.abordo, isEmpty);
    });

    test('sem barco ninguém atravessa (e nada quebra)', () {
      final (m, _) = mundoComMar();
      final g = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 12.5, 15.5);
      m.moverPara([g.id], 14.5, 6.5);
      rodar(m, 20);
      expect(m.ilhaEm(g.x, g.y), m.ilhaEm(12.5, 15.5));
    });

    test('salva com gente no barco; barco afundado leva quem está dentro', () {
      final (m, _) = mundoComMar();
      final barco = m.porUnidade(Lado.jogador, TipoUnidade.barco, 6.5, 10.5);
      final soldados = [for (var i = 0; i < 2; i++) m.porUnidade(Lado.jogador, TipoUnidade.arqueiro, 6.5 + i, 13.5)];
      m.moverPara(soldados.map((u) => u.id), 6.5, 4.5);
      for (var t = 0.0; t < 30 && m.abordo.length < 2; t += 0.1) {
        m.passo(0.1);
      }
      expect(m.abordo, hasLength(2));
      final copia = mundoSimples(objetivo: Objetivo.livre);
      for (var x = 0; x < copia.largura; x++) {
        for (var y = 9; y <= 11; y++) {
          copia.porAgua(x, y);
        }
      }
      copia.restaurar(jsonDecode(jsonEncode(m.salvar())) as Map<String, Object?>);
      expect(copia.abordo, hasLength(2));
      expect(jsonEncode(copia.salvar()), jsonEncode(m.salvar()));
      expect(m.populacao(Lado.jogador), greaterThanOrEqualTo(3));
      final inimigo = m.porUnidade(Lado.vermelho, TipoUnidade.arqueiro, barco.x, 8.5);
      m.emPaz.clear();
      for (var t = 0.0; t < 60 && m.unidades.containsKey(barco.id); t += 0.1) {
        barco.vida = min(barco.vida, 5);
        m.passo(0.1);
      }
      expect(m.unidades.containsKey(barco.id), isFalse);
      expect(m.abordo, isEmpty);
      expect(inimigo.vida, greaterThan(0));
    });
    test('na guerra com mar o vizinho faz porto e barco e atravessa para atacar', () {
      final j = const ModoLivre(vizinhos: 1, guerra: true, era: Era.medieval, semente: 5, mar: true).fase.nova();
      final m = j.mundo;
      final casa = m.centroDe(Lado.jogador)!;
      expect(m.separados(casa.cx, casa.cy, m.centroDe(Lado.vermelho)!.cx, m.centroDe(Lado.vermelho)!.cy), isTrue);
      var chegou = false;
      for (var t = 0.0; t < 1200 && !chegou; t += 0.1) {
        j.passo(0.1);
        chegou = m.soldadosDe(Lado.vermelho).any((u) => m.ilhaEm(u.x, u.y) == m.ilhaEm(casa.cx, casa.cy));
      }
      expect(m.prediosDe(Lado.vermelho).any((p) => p.tipo == TipoPredio.porto), isTrue);
      expect(chegou, isTrue, reason: 'soldados vermelhos desembarcaram na terra do jogador');
      expect(m.unidades.values.where((u) => !u.barco).every((u) => !m.ehAgua(u.x.floor(), u.y.floor())), isTrue);
    });
  });

  group('modo livre', () {
    test('mapa grande, tudo liberado e sem vitória', () {
      final f = const ModoLivre(vizinhos: 1, semente: 7).fase;
      final j = f.nova();
      expect(f.modoLivre, isTrue);
      expect(f.chefe, isFalse);
      expect(j.mundo.largura, larguraGrande);
      expect(j.mundo.prediosLiberados, containsAll(TipoPredio.values));
      expect(j.mundo.unidadesLiberadas, containsAll(TipoUnidade.values));
      j.mundo.predios.remove(j.mundo.centroDe(Lado.vermelho)!.id);
      j.passo(0.1);
      expect(j.mundo.fim, Fim.emAndamento);
    });

    test('modo livre: o exército fica com no máximo 60% da população; o resto é dos aldeões', () {
      final j = const ModoLivre(vizinhos: 0, semente: 3).fase.nova();
      final m = j.mundo;
      final casa = m.centroDe(Lado.jogador)!;
      for (var i = 0; i < 20; i++) {
        m.porPredio(Lado.jogador, TipoPredio.casa, casa.x, casa.y);
      }
      final quartel = m.porPredio(Lado.jogador, TipoPredio.quartel, casa.x - 5, casa.y);
      m.estoque[Lado.jogador] = {for (final r in Recurso.values) r: 100000};
      final limite = m.limiteDoExercito(Lado.jogador);
      expect(limite, (populacaoMaximaDoLivre * 0.6).floor());
      for (var i = m.exercito(Lado.jogador); i < limite; i++) {
        m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, casa.cx + i % 8 * 0.5, casa.cy + 4 + i ~/ 8 * 0.5);
      }
      expect(m.treinar(quartel.id, TipoUnidade.guerreiro), isFalse, reason: 'exército no limite');
      expect(m.exercitoCheio, isNotNull);
      expect(m.treinar(casa.id, TipoUnidade.aldeao), isTrue, reason: 'aldeão ainda cabe');
      expect(Conselheiro().todos(m), isNot(contains(Conselho.treinar)));
    });

    test('modo livre: sem ouro no mapa, aparece um veio novo', () {
      final j = const ModoLivre(vizinhos: 1, semente: 3).fase.nova();
      final m = j.mundo;
      m.fontes.removeWhere((_, f) => f.recurso == Recurso.ouro);
      for (var t = 0.0; t < Jogo.voltaDoOuro + 1; t += 0.1) {
        j.passo(0.1);
      }
      final ouro = m.fontes.values.where((f) => f.recurso == Recurso.ouro).toList();
      expect(ouro.length, greaterThanOrEqualTo(3));
      expect(m.ouroNovoEm, isNotNull);
      expect(
        ouro.any(
          (f) =>
              m.podeConstruirEm(Lado.jogador, TipoPredio.mina, f.x - 1, f.y - 1) ||
              m.podeConstruirEm(Lado.jogador, TipoPredio.mina, f.x + 1, f.y) ||
              m.podeConstruirEm(Lado.jogador, TipoPredio.mina, f.x, f.y + 1) ||
              m.podeConstruirEm(Lado.jogador, TipoPredio.mina, f.x - 1, f.y),
        ),
        isTrue,
        reason: 'dá para pôr mina',
      );
    });

    test('aldeão que vê soldado inimigo corre para o Centro e volta ao serviço quando o perigo passa', () {
      final j = const ModoLivre(vizinhos: 0, semente: 3).fase.nova();
      final m = j.mundo;
      for (final u in m.unidadesDe(Lado.natureza).toList()) {
        m.unidades.remove(u.id);
      }
      final casa = m.centroDe(Lado.jogador)!;
      final a = m.aldeoesDe(Lado.jogador).first;
      final fonte = m.fonteMaisPerto(Lado.jogador, Recurso.madeira, x: casa.cx, y: casa.cy)!;
      m.mandar([a.id], fonte);
      for (var t = 0.0; t < 20 && a.tarefa == Tarefa.coletar && !a.trabalhando; t += 0.1) {
        j.passo(0.1);
      }
      final f = m.coisa(fonte)! as Fonte;
      final inimigo = m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, f.cx + 2, f.cy + 2)..tarefa = Tarefa.parado;
      m.lados.add(Lado.vermelho);
      for (var t = 0.0; t < 6; t += 0.1) {
        inimigo
          ..x = a.x + 2
          ..y = a.y + 2
          ..presoAte = m.tempo + 1; // fica parado ali, sem bater
        j.passo(0.1);
      }
      expect(a.tarefaAntes, Tarefa.coletar, reason: 'largou o serviço para fugir');
      expect(casa.distancia(a.x, a.y), lessThan(3), reason: 'correu para o Centro');
      m.unidades.remove(inimigo.id);
      for (var t = 0.0; t < 3; t += 0.1) {
        j.passo(0.1);
      }
      expect(a.tarefa, Tarefa.coletar, reason: 'o perigo passou: voltou ao serviço');
      expect(a.tarefaAntes, isNull);
    });

    test('soldado que acaba com o inimigo clicado continua a briga com os outros que estão perto', () {
      final j = const ModoLivre(vizinhos: 1, guerra: true, semente: 5).fase.nova();
      final m = j.mundo;
      final casa = m.centroDe(Lado.jogador)!;
      final meu = m.porUnidade(Lado.jogador, TipoUnidade.cavaleiro, casa.cx, casa.cy + 4);
      final x = casa.cx + 3, y = casa.cy + 5;
      final alvo = m.porUnidade(Lado.vermelho, TipoUnidade.aldeao, x, y)..vida = 1;
      final outro = m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, x + 2, y)..vida = 1000;
      m.mandar([meu.id], alvo.id);
      for (var t = 0.0; t < 10 && m.unidades.containsKey(alvo.id); t += 0.1) {
        outro.presoAte = m.tempo + 1;
        j.passo(0.1);
      }
      expect(m.unidades.containsKey(alvo.id), isFalse);
      j.passo(0.1);
      expect(meu.tarefa, Tarefa.atacar);
      expect(meu.alvo, outro.id, reason: 'não volta deixando o outro inimigo ali');
    });

    test('ninguém é amigo: os reinos vizinhos brigam entre si', () {
      final j = const ModoLivre(vizinhos: 2, semente: 5).fase.nova();
      final m = j.mundo;
      expect(m.hostis(Lado.vermelho, Lado.laranja), isTrue);
      expect(m.hostis(Lado.jogador, Lado.vermelho), isFalse, reason: 'em paz com o jogador');
    });

    test('torre inimiga acerta soldado de guarda: ele sai do alcance', () {
      final j = const ModoLivre(vizinhos: 1, guerra: true, semente: 5).fase.nova();
      final m = j.mundo;
      final c = m.centroDe(Lado.vermelho)!;
      final torre = m.porPredio(Lado.vermelho, TipoPredio.torre, c.x - 4, c.y);
      final s = m.porUnidade(Lado.jogador, TipoUnidade.catapulta, torre.cx - 3, torre.cy)
        ..guardaX = torre.cx - 3
        ..guardaY = torre.cy;
      for (var t = 0.0; t < 8 && m.unidades.containsKey(s.id); t += 0.1) {
        j.passo(0.1);
        if (s.tarefa == Tarefa.atacar) s.tarefa = Tarefa.parado; // só de guarda: não foi mandado atacar
      }
      final alcance = torre.dados.alcance + torre.tamanho / 2;
      expect(_dist(s.x, s.y, torre.cx, torre.cy), greaterThan(alcance));
    });

    test('modo livre: casas aumentam a população até 80 por reino (para todos os reinos)', () {
      final j = const ModoLivre(vizinhos: 1, semente: 7).fase.nova();
      final m = j.mundo;
      final casa = m.centroDe(Lado.jogador)!;
      final antes = m.limitePopulacao(Lado.jogador);
      expect(antes, lessThan(populacaoMaximaDoLivre), reason: 'começa pequeno: precisa de casas');
      m.porPredio(Lado.jogador, TipoPredio.casa, casa.x, casa.y);
      expect(m.limitePopulacao(Lado.jogador), antes + 5);
      for (var i = 0; i < 30; i++) {
        m.porPredio(Lado.jogador, TipoPredio.casa, casa.x, casa.y);
      }
      expect(m.limitePopulacao(Lado.jogador), populacaoMaximaDoLivre);
      for (var i = 0; i < 30; i++) {
        m.porPredio(Lado.vermelho, TipoPredio.casa, casa.x, casa.y);
      }
      expect(m.limitePopulacao(Lado.vermelho), populacaoMaximaDoLivre);
      // Cada reino (Centro) a mais soma outros 40, até 4 reinos (200).
      m.porPredio(Lado.jogador, TipoPredio.centro, casa.x, casa.y);
      expect(m.limitePopulacao(Lado.jogador), populacaoMaximaDoLivre + Mundo.populacaoPorReino);
      for (var i = 0; i < 4; i++) {
        m.porPredio(Lado.jogador, TipoPredio.centro, casa.x, casa.y);
      }
      expect(m.tetoDasCasas(Lado.jogador), 200);
      // Cheio: não treina mais.
      for (var i = m.populacao(Lado.jogador); i < m.limitePopulacao(Lado.jogador); i++) {
        m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, casa.cx + i % 10 * 0.5, casa.cy + 4 + i ~/ 10 * 0.5);
      }
      m.estoque[Lado.jogador]![Recurso.comida] = 1000;
      expect(m.treinar(casa.id, TipoUnidade.aldeao), isFalse);
    });

    test('sozinho: só o reino do jogador', () {
      final j = const ModoLivre(vizinhos: 0, semente: 3).fase.nova();
      expect(j.inimigos, isEmpty);
      expect(j.mundo.lados, {Lado.jogador});
      for (var i = 0; i < 600; i++) {
        j.passo(0.1);
      }
      expect(j.mundo.fim, Fim.emAndamento);
    });

    test('em paz os vizinhos não atacam; em guerra, atacam; e eles fazem a própria economia', () {
      int ataques(bool guerra) {
        final j = ModoLivre(vizinhos: 2, guerra: guerra, era: Era.medieval, semente: 11).fase.nova();
        final piloto = PilotoAutomatico();
        while (j.mundo.tempo < 700 && j.mundo.fim == Fim.emAndamento) {
          piloto.passo(j.mundo, 0.1);
          j.passo(0.1);
        }
        // Em paz cada um cuida da sua economia; em guerra eles também brigam entre si (um pode acabar com o outro).
        expect(j.inimigos.any((c) => j.mundo.prediosDe(c.lado).any((p) => p.tipo == TipoPredio.madeireira)), isTrue);
        return j.inimigos.fold(0, (n, c) => n + c.ataques);
      }

      expect(ataques(false), 0);
      expect(ataques(true), greaterThan(0));
    });

    test('vizinho em paz entra em guerra se o exército chega perto da vila dele', () {
      final j = const ModoLivre(vizinhos: 1, semente: 5).fase.nova();
      final c = j.mundo.centroDe(Lado.vermelho)!;
      final ids = [
        for (var i = 0; i < 3; i++) j.mundo.porUnidade(Lado.jogador, TipoUnidade.guerreiro, c.cx + i, c.cy + 5).id,
      ];
      j.mundo.moverPara(ids, c.cx, c.cy + 4);
      for (var i = 0; i < 30; i++) {
        j.passo(0.1);
      }
      expect(j.inimigos.single.emGuerra, isTrue);
    });

    test('modo livre nunca acaba: sem vizinhos de pé, chegam reinos novos (e isso fica salvo)', () {
      const modo = ModoLivre(vizinhos: 2, semente: 9, tamanho: 1);
      final j = modo.fase.nova();
      final m = j.mundo;
      for (final l in [Lado.vermelho, Lado.laranja]) {
        final c = m.centroDe(l)!..vida = 1;
        final g = m.porUnidade(Lado.jogador, TipoUnidade.catapulta, c.cx, c.cy + 4);
        m.mandar([g.id], c.id);
      }
      for (var t = 0.0; t < 30; t += 0.1) {
        j.passo(0.1);
      }
      expect(m.centroDe(Lado.vermelho), isNull);
      expect(m.centroDe(Lado.laranja), isNull);
      expect(m.reinoNovoEm.keys, containsAll([Lado.vermelho, Lado.laranja]));
      final salvo = jsonDecode(jsonEncode(j.salvar())) as Map<String, Object?>;
      expect(Jogo.continuar(modo.fase, salvo)!.mundo.reinoNovoEm, m.reinoNovoEm);
      for (var t = 0.0; t < Jogo.esperaPorReinoNovo + 5; t += 0.1) {
        j.passo(0.1);
      }
      final novos = [m.centroDe(Lado.vermelho), m.centroDe(Lado.laranja)];
      expect(novos.every((c) => c != null), isTrue);
      final casa = m.centroDe(Lado.jogador)!;
      expect(novos.every((c) => c!.distancia(casa.cx, casa.cy) >= 12), isTrue);
      expect(m.aldeoesDe(Lado.vermelho), isNotEmpty);
      expect(m.emPaz, containsAll([Lado.vermelho, Lado.laranja]));
      for (var t = 0.0; t < 60; t += 0.1) {
        j.passo(0.1);
      }
      expect(m.aldeoesDe(Lado.vermelho).length, greaterThanOrEqualTo(3), reason: 'o reino novo vive e cresce');
    });

    test('cada reino que cai é trocado por outro de outro jeito, mais forte, e chegam vizinhos a mais', () {
      const modo = ModoLivre(vizinhos: 2, semente: 9, tamanho: 1);
      final j = modo.fase.nova();
      final m = j.mundo;
      void derrubar() {
        m.predios.remove(m.centroDe(Lado.vermelho)!.id);
        for (var t = 0.0; t < Jogo.esperaPorReinoNovo + 5 && m.centroDe(Lado.vermelho) == null; t += 0.1) {
          j.passo(0.1);
        }
      }

      derrubar();
      expect(m.centroDe(Lado.vermelho), isNotNull, reason: 'não espera o laranja cair para chegar outro');
      expect(m.centroDe(Lado.laranja), isNotNull);
      expect(m.geracao, 1);
      final primeiro = m.jeitoQueChegou!;
      expect(primeiro, isNot(Jeito.horda), reason: 'em paz não chega horda');
      expect(j.inimigos.first.origem, (primeiro, 1));
      // Nasce como um reino de verdade (vila, aldeões e exército), longe do jogador e do outro reino.
      final novo = m.centroDe(Lado.vermelho)!;
      expect(
        m.prediosDe(Lado.vermelho).where((p) => p.tipo == TipoPredio.quartel && p.distancia(novo.cx, novo.cy) < 12),
        isNotEmpty,
      );
      expect(m.prediosDe(Lado.vermelho).where((p) => p.tipo == TipoPredio.casa).length, greaterThanOrEqualTo(2));
      expect(m.aldeoesDe(Lado.vermelho).length, greaterThanOrEqualTo(6));
      expect(m.soldadosDe(Lado.vermelho).length, greaterThanOrEqualTo(4));
      final casaDoJogador = m.centroDe(Lado.jogador)!;
      expect(novo.distancia(casaDoJogador.cx, casaDoJogador.cy), greaterThanOrEqualTo(10));
      final laranja = m.centroDe(Lado.laranja)!;
      expect(
        novo.distancia(laranja.cx, laranja.cy),
        greaterThanOrEqualTo(8),
        reason: 'não nasce colado em outro reino',
      );
      expect(j.inimigos.length, 2);

      derrubar();
      expect(m.geracao, 2);
      final segundo = m.jeitoQueChegou;
      expect(segundo, isNot(primeiro), reason: 'o jeito muda de um reino para o outro');
      expect(j.inimigos.map((c) => c.lado), contains(Lado.roxo), reason: 'a cada dois reinos chega um vizinho a mais');
      for (var t = 0.0; t < Jogo.esperaPorReinoNovo + 5; t += 0.1) {
        j.passo(0.1);
      }
      expect(m.centroDe(Lado.roxo), isNotNull);
      expect(m.emPaz, contains(Lado.roxo));

      final salvo = jsonDecode(jsonEncode(j.salvar())) as Map<String, Object?>;
      final outro = Jogo.continuar(modo.fase, salvo)!;
      expect(outro.inimigos.map((c) => c.lado), containsAll([Lado.vermelho, Lado.laranja, Lado.roxo]));
      expect(outro.inimigos.firstWhere((c) => c.lado == Lado.vermelho).origem, (segundo, 2));
      expect(outro.mundo.geracao, 3);
    });

    test('vizinhos do modo livre evoluem: mais aldeões, prédios novos, defesas e pesquisas', () {
      final j = const ModoLivre(vizinhos: 1, era: Era.bronze, semente: 7, tamanho: 1).fase.nova();
      final m = j.mundo;
      final piloto = PilotoAutomatico();
      for (var t = 0.0; t < 1500; t += 0.1) {
        piloto.passo(m, 0.1);
        j.passo(0.1);
      }
      final l = Lado.vermelho;
      final tem = m.prediosDe(l).map((p) => p.tipo).toSet();
      expect(m.aldeoesDe(l).length, greaterThanOrEqualTo(15), reason: 'o reino cresce além de 6 aldeões');
      expect(tem, containsAll([TipoPredio.ferraria, TipoPredio.balista, TipoPredio.armadilha]));
      expect(m.tecnologias[l], isNotEmpty, reason: 'pesquisa melhorias');
      expect(m.soldadosDe(l).length, greaterThanOrEqualTo(8), reason: 'o exército cresce mesmo em paz');
    });

    test('reino inimigo que derruba o Centro de uma vila conquistada toma a vila', () {
      final j = const ModoLivre(vizinhos: 1, guerra: true, semente: 5).fase.nova();
      final m = j.mundo;
      final casa = m.centroDe(Lado.jogador)!;
      final vila = m.porPredio(Lado.jogador, TipoPredio.centro, casa.x - 9, casa.y - 8)..conquistado = true;
      final casinha = m.porPredio(Lado.jogador, TipoPredio.casa, vila.x + 4, vila.y);
      final morador = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, vila.cx, vila.cy + 2.5)..vila = vila.id;
      vila.vida = 1;
      final g = m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, vila.cx + 2.5, vila.cy);
      m.mandar([g.id], vila.id);
      for (var t = 0.0; t < 20 && vila.lado == Lado.jogador; t += 0.1) {
        j.passo(0.1);
      }
      expect(vila.lado, Lado.vermelho);
      expect(m.predios.containsKey(vila.id), isTrue, reason: 'o Centro não some: muda de dono');
      expect(casinha.lado, Lado.vermelho);
      expect(morador.lado, Lado.vermelho);
      expect(casa.lado, Lado.jogador, reason: 'a vila principal continua sua');
      expect(m.perdeuVila, isNotNull);
    });

    test('reinos novos ficam mais fortes a cada geração e a horda chega atacando', () {
      const modo = ModoLivre(vizinhos: 1, guerra: true, semente: 3);
      expect(exercitoDoJeito(Jeito.horda, 0, 4).$2, greaterThan(exercitoDoJeito(Jeito.horda, 0, 1).$2));
      expect(exercitoDoJeito(Jeito.cavaleiros, 0, 1).$1, contains(TipoUnidade.cavaleiro));
      expect(eraDoReinoNovo(modo, 4).index, greaterThan(modo.era.index));
      final h = comandanteDoLivre(modo, Lado.vermelho, 0, jeito: Jeito.horda, geracao: 1, agora: 1000);
      final f = comandanteDoLivre(modo, Lado.vermelho, 0, jeito: Jeito.fortaleza, geracao: 1, agora: 1000);
      expect(h.emGuerra && f.emGuerra, isTrue);
      expect(h.onda, lessThanOrEqualTo(f.onda), reason: 'a fortaleza demora, mas manda grupos maiores');
      expect(f.torres, greaterThan(h.torres));
    });

    test('bichos: atacam quem chega perto, caçados dão comida, e voltam com o tempo', () {
      const modo = ModoLivre(vizinhos: 0, semente: 31, tamanho: 1, cenario: Cenario.gelo);
      final j = modo.fase.nova();
      final m = j.mundo;
      expect(m.unidadesDe(Lado.natureza).any((u) => u.tipo == TipoUnidade.urso), isTrue);
      expect(m.unidadesDe(Lado.natureza).any((u) => u.tipo == TipoUnidade.lobo), isTrue);
      expect(m.fontes.values.where((f) => f.tipo == TipoFonte.arvore).length, greaterThan(250), reason: 'muita árvore');
      final lobo = m.unidadesDe(Lado.natureza).firstWhere((u) => u.tipo == TipoUnidade.lobo);
      final aldeao = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, lobo.x + 1.5, lobo.y);
      final vida = aldeao.vida;
      for (var t = 0.0; t < 3; t += 0.1) {
        j.passo(0.1);
      }
      expect(aldeao.vida, lessThan(vida), reason: 'o lobo atacou');
      final comida = m.recurso(Lado.jogador, Recurso.comida);
      final caca = [
        for (var i = 0; i < 4; i++) m.porUnidade(Lado.jogador, TipoUnidade.cavaleiro, lobo.x - 1, lobo.y + i * 0.5),
      ];
      m.mandar(caca.map((u) => u.id), lobo.id);
      for (var t = 0.0; t < 20 && m.unidades.containsKey(lobo.id); t += 0.1) {
        j.passo(0.1);
      }
      expect(m.unidades.containsKey(lobo.id), isFalse);
      expect(m.recurso(Lado.jogador, Recurso.comida), greaterThanOrEqualTo(comida + carneDo[TipoUnidade.lobo]!));
      // Sem bicho nenhum, um bando volta.
      for (final u in m.unidadesDe(Lado.natureza).toList()) {
        m.unidades.remove(u.id);
      }
      for (var t = 0.0; t < Jogo.voltaDosBichos + 1; t += 0.1) {
        j.passo(0.1);
      }
      expect(m.unidadesDe(Lado.natureza), isNotEmpty);
    });

    test('lobo: enquanto um é domesticado o bando fica manso; soldado, cão e torre não matam (só mandando)', () {
      final j = const ModoLivre(vizinhos: 0, semente: 31, tamanho: 1, cenario: Cenario.gelo).fase.nova();
      final m = j.mundo;
      for (final u in m.unidadesDe(Lado.natureza).toList()) {
        m.unidades.remove(u.id);
      }
      final casa = m.centroDe(Lado.jogador)!;
      m.estoque[Lado.jogador]![Recurso.comida] = 500;
      final lobos = [
        for (var i = 0; i < 3; i++) m.porUnidade(Lado.natureza, TipoUnidade.lobo, casa.cx + 4 + i * 0.4, casa.cy - 4),
      ];
      final aldeao = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, casa.cx + 1, casa.cy - 4);
      final guarda = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, casa.cx + 1, casa.cy - 3);
      guarda
        ..guardaX = guarda.x
        ..guardaY = guarda.y;
      m.porPredio(Lado.jogador, TipoPredio.torre, (casa.cx + 2).floor(), (casa.cy - 6).floor());
      m.mandar([guarda.id, aldeao.id], lobos[0].id);
      for (var t = 0.0; t < 40; t += 0.1) {
        j.passo(0.1);
        if (aldeao.tarefa != Tarefa.domesticar) {
          final selvagens = lobos.where((l) => l.bicho).toList();
          if (selvagens.isNotEmpty) m.mandar([aldeao.id], selvagens.first.id);
        }
      }
      expect(
        lobos.every((l) => m.unidades.containsKey(l.id) && l.lado == Lado.jogador),
        isTrue,
        reason: 'os 3 viraram cães',
      );
      expect(m.unidades.containsKey(aldeao.id), isTrue);
      // Mandar atacar um lobo manso ainda funciona.
      final outro = m.porUnidade(Lado.natureza, TipoUnidade.lobo, casa.cx - 4, casa.cy + 5);
      outro.mansoAte = m.tempo + 30;
      m.mandar([guarda.id], outro.id);
      for (var t = 0.0; t < 30 && m.unidades.containsKey(outro.id); t += 0.1) {
        j.passo(0.1);
      }
      expect(m.unidades.containsKey(outro.id), isFalse);
    });

    test('lobo: aldeão com 30 de comida domestica, vira cão do reino; no máximo 5', () {
      const modo = ModoLivre(vizinhos: 0, semente: 31, tamanho: 1, cenario: Cenario.gelo);
      final j = modo.fase.nova();
      final m = j.mundo;
      for (final u in m.unidadesDe(Lado.natureza).toList()) {
        m.unidades.remove(u.id);
      }
      final casa = m.centroDe(Lado.jogador)!;
      final lobo = m.porUnidade(Lado.natureza, TipoUnidade.lobo, casa.cx + 4, casa.cy - 4);
      final aldeao = m.porUnidade(Lado.jogador, TipoUnidade.aldeao, casa.cx + 1, casa.cy - 4);
      final pop = m.populacao(Lado.jogador);
      final comida = m.recurso(Lado.jogador, Recurso.comida);
      final vida = aldeao.vida;
      m.mandar([aldeao.id], lobo.id);
      expect(aldeao.tarefa, Tarefa.domesticar);
      for (var t = 0.0; t < 15 && lobo.bicho; t += 0.1) {
        j.passo(0.1);
      }
      expect(lobo.lado, Lado.jogador, reason: 'virou cão');
      expect(lobo.soldado, isTrue);
      expect(aldeao.vida, vida, reason: 'o lobo sendo domesticado não morde');
      expect(m.recurso(Lado.jogador, Recurso.comida), lessThan(comida - Mundo.comidaParaDomar + 15));
      expect(m.populacao(Lado.jogador), pop, reason: 'cão não ocupa vaga');
      expect(m.domouEm, isNotNull);
      // O cão briga do lado do reino: um lobo selvagem que chega é atacado.
      final outro = m.porUnidade(Lado.natureza, TipoUnidade.lobo, lobo.x + 2, lobo.y);
      for (var t = 0.0; t < 20 && m.unidades.containsKey(outro.id); t += 0.1) {
        j.passo(0.1);
      }
      expect(m.unidades.containsKey(outro.id), isFalse);
      // Salva e volta como cão.
      final volta = modo.fase.nova().mundo..restaurar(jsonDecode(jsonEncode(m.salvar())) as Map<String, Object?>);
      expect(volta.unidades[lobo.id]?.lado, Lado.jogador);
      // Limite de cães.
      for (var i = 0; i < Mundo.maximoDeCaes - 1; i++) {
        m.porUnidade(Lado.jogador, TipoUnidade.lobo, casa.cx - 3, casa.cy - 3 - i * 0.5);
      }
      final mais = m.porUnidade(Lado.natureza, TipoUnidade.lobo, aldeao.x + 0.5, aldeao.y);
      m.mandar([aldeao.id], mais.id);
      expect(aldeao.tarefa, isNot(Tarefa.domesticar));
      expect(m.caesDemais, isNotNull);
      expect(mais.bicho, isTrue);
    });

    test('o Leo sugere domesticar o lobo perto da vila, e o Fazer manda o aldeão mais perto', () {
      const modo = ModoLivre(vizinhos: 0, semente: 31, tamanho: 1);
      final j = modo.fase.nova();
      final m = j.mundo;
      for (final u in m.unidadesDe(Lado.natureza).toList()) {
        m.unidades.remove(u.id);
      }
      final casa = m.centroDe(Lado.jogador)!;
      final lobo = m.porUnidade(Lado.natureza, TipoUnidade.lobo, casa.cx + 4, casa.cy - 4);
      m.estoque[Lado.jogador]![Recurso.comida] = 100;
      final leo = Conselheiro();
      expect(leo.olhar(m), Conselho.domar);
      leo.fazer(m, Conselho.domar);
      expect(m.aldeoesDe(Lado.jogador).where((u) => u.tarefa == Tarefa.domesticar && u.alvo == lobo.id), hasLength(1));
      expect(leo.todos(m), isNot(contains(Conselho.domar)), reason: 'já tem alguém indo');
    });

    test('aldeão mandado para a Mina (prédio) vai tirar ouro do veio do lado', () {
      const modo = ModoLivre(vizinhos: 0, semente: 31, tamanho: 1);
      final j = modo.fase.nova();
      final m = j.mundo;
      final casa = m.centroDe(Lado.jogador)!;
      final veio = m.fontes[m.fonteMaisPerto(Lado.jogador, Recurso.ouro, x: casa.cx, y: casa.cy)!]!;
      Predio? mina;
      for (var r = 1; r <= 2 && mina == null; r++) {
        for (var dx = -r; dx <= r && mina == null; dx++) {
          for (var dy = -r; dy <= r && mina == null; dy++) {
            if (m.podeConstruirEm(Lado.jogador, TipoPredio.mina, veio.x + dx, veio.y + dy)) {
              mina = m.porPredio(Lado.jogador, TipoPredio.mina, veio.x + dx, veio.y + dy);
            }
          }
        }
      }
      expect(mina, isNotNull);
      final a = m.aldeoesDe(Lado.jogador).first;
      m.mandar([a.id], mina!.id);
      expect(a.tarefa, Tarefa.coletar);
      expect(a.oficio, Recurso.ouro);
      var tirou = false;
      for (var t = 0.0; t < 40; t += 0.1) {
        j.passo(0.1);
        if (a.trabalhando && a.oficio == Recurso.ouro) tirou = true;
      }
      expect(tirou, isTrue, reason: 'o aldeão trabalhou no veio');
    });

    test('no modo livre o Auto cresce o reino além de 16 aldeões e põe gente no ouro', () {
      final j = const ModoLivre(vizinhos: 1, era: Era.medieval, semente: 12, tamanho: 1).fase.nova();
      final m = j.mundo;
      final auto = Automatico()
        ..aldeoes = true
        ..construcoes = true
        ..soldados = true;
      for (var t = 0.0; t < 300; t += 0.1) {
        j.passo(0.1);
        auto.passo(m, 0.1);
      }
      expect(m.aldeoesDe(Lado.jogador).length, greaterThan(16));
      expect(m.oficios(Lado.jogador)[Recurso.ouro], greaterThanOrEqualTo(5));
      expect(Conselheiro().metaDeAldeoes(m), 24);
    });

    test('salva e continua com o mesmo mapa', () {
      const modo = ModoLivre(vizinhos: 2, guerra: true, era: Era.ouro, semente: 99);
      final j = modo.fase.nova();
      for (var i = 0; i < 300; i++) {
        j.passo(0.1);
      }
      final texto = jsonEncode({'modo': modo.salvar(), 'jogo': j.salvar()});
      final volta = jsonDecode(texto) as Map<String, Object?>;
      final modo2 = ModoLivre.restaurar(volta['modo'])!;
      final j2 = Jogo.continuar(modo2.fase, volta['jogo']! as Map<String, Object?>)!;
      expect(jsonEncode(j2.salvar()), jsonEncode(j.salvar()));
      expect(ModoLivre.restaurar('lixo'), isNull);
    });

    test('sem nada engessado: constrói longe da vila (não colado no inimigo) e escolhe a riqueza', () {
      const modo = ModoLivre(vizinhos: 1, semente: 21, riqueza: 2);
      final m = modo.fase.nova().mundo;
      final c = m.centroDe(Lado.jogador)!;
      final ini = m.centroDe(Lado.vermelho)!;
      bool longe(Point<int> p) => c.distancia(p.x + 1.0, p.y + 1.0) > Mundo.alcanceDeObra + 4;
      bool pertoDoInimigo(Point<int> p) => ini.distancia(p.x + 1.0, p.y + 1.0) < Mundo.distanciaDoInimigo;
      final casas = [
        for (var y = 0; y < m.altura - 1; y++)
          for (var x = 0; x < m.largura - 1; x++)
            if (m.lugarLivre(TipoPredio.casa, x, y)) Point(x, y),
      ];
      expect(
        casas.where(longe).any((p) => !pertoDoInimigo(p) && m.podeConstruirEm(Lado.jogador, TipoPredio.casa, p.x, p.y)),
        isTrue,
      );
      expect(
        casas.where(pertoDoInimigo).any((p) => m.podeConstruirEm(Lado.jogador, TipoPredio.casa, p.x, p.y)),
        isFalse,
      );
      // O inimigo continua com a regra de sempre.
      expect(
        casas
            .where((p) => ini.distancia(p.x + 1.0, p.y + 1.0) > 20)
            .any((p) => m.podeConstruirEm(Lado.vermelho, TipoPredio.casa, p.x, p.y)),
        isFalse,
      );
      final pouco = const ModoLivre(vizinhos: 1, semente: 21, riqueza: 0).fase.nova().mundo;
      final normal = const ModoLivre(vizinhos: 1, semente: 21).fase.nova().mundo;
      expect(pouco.recurso(Lado.jogador, Recurso.madeira), lessThan(normal.recurso(Lado.jogador, Recurso.madeira)));
      expect(m.recurso(Lado.jogador, Recurso.madeira), greaterThan(normal.recurso(Lado.jogador, Recurso.madeira) * 4));
      expect(ModoLivre.restaurar(jsonDecode(jsonEncode(modo.salvar())))!.riqueza, 2);
      expect(ModoLivre.restaurar({'vizinhos': 1, 'guerra': false, 'era': 'pedra', 'semente': 3})!.riqueza, 1);
    });
  });

  group('inteligência', () {
    test('o reino inimigo trabalha: mais aldeões e prédios com o tempo', () {
      final j = faseNumero(14).nova();
      final m = j.mundo;
      final aldeoes = m.aldeoesDe(Lado.vermelho).length;
      final predios = m.prediosDe(Lado.vermelho).length;
      for (var i = 0; i < 1500; i++) {
        j.passo(0.1);
      }
      expect(m.aldeoesDe(Lado.vermelho).length, greaterThan(aldeoes));
      expect(m.prediosDe(Lado.vermelho).length, greaterThan(predios));
    });

    test('no tutorial o inimigo nunca ataca', () {
      final j = faseNumero(1).nova();
      for (var i = 0; i < 3000; i++) {
        j.passo(0.1);
      }
      expect(j.mundo.soldadosDe(Lado.vermelho), isEmpty);
      expect(j.mundo.fim, Fim.emAndamento);
    });

    test('o conselho do Leo sempre leva a uma ação', () {
      final m = faseNumero(2).nova().mundo;
      final leo = Conselheiro();
      final c = leo.olhar(m);
      expect(c, isNot(Conselho.tudoCerto));
      expect(leo.fazer(m, c), isNotNull);
    });

    test('o Leo manda defender quando o inimigo chega', () {
      final m = mundoSimples();
      m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 4, 12);
      for (var i = 0; i < 3; i++) {
        m.porUnidade(Lado.vermelho, TipoUnidade.guerreiro, 8.0 + i, 13);
      }
      expect(Conselheiro().olhar(m), Conselho.defender);
    });
  });

  group('modo automático', () {
    (int, int, bool, int) jogarSo(Automatico auto, {double segundos = 300}) {
      final j = faseNumero(4).nova();
      final m = j.mundo;
      while (m.tempo < segundos && m.fim == Fim.emAndamento) {
        auto.passo(m, 0.1);
        j.passo(0.1);
      }
      final casas = m.prediosDe(Lado.jogador).where((p) => p.tipo == TipoPredio.casa).length;
      final quartel = m.prediosDe(Lado.jogador).any((p) => p.tipo == TipoPredio.quartel);
      return (m.aldeoesDe(Lado.jogador).length, casas, quartel, m.soldadosDe(Lado.jogador).length);
    }

    test('desligado não faz nada', () {
      final j = faseNumero(4).nova();
      final antes = j.mundo.aldeoesDe(Lado.jogador).length;
      final (aldeoes, casas, quartel, soldados) = jogarSo(Automatico(), segundos: 120);
      expect(aldeoes, antes);
      expect(casas, 0);
      expect(quartel, isFalse);
      expect(soldados, 0);
    });

    test('só aldeões: cria e põe para trabalhar, mas não constrói', () {
      final antes = faseNumero(4).nova().mundo.aldeoesDe(Lado.jogador).length;
      final (aldeoes, casas, quartel, _) = jogarSo(Automatico()..aldeoes = true, segundos: 200);
      expect(aldeoes, greaterThan(antes));
      expect(casas, 0);
      expect(quartel, isFalse);
    });

    test('tudo ligado: a vila cresce sozinha, com casas, quartel e soldados (mas não ataca)', () {
      final auto = Automatico()
        ..aldeoes = true
        ..construcoes = true
        ..soldados = true;
      final (aldeoes, casas, quartel, soldados) = jogarSo(auto);
      expect(aldeoes, greaterThanOrEqualTo(10));
      expect(casas, greaterThan(0));
      expect(quartel, isTrue);
      expect(soldados, greaterThan(0));
    });
  });

  group('era moderna', () {
    void rico(Mundo m, Lado l) {
      for (final r in Recurso.values) {
        m.estoque[l]![r] = 2000;
      }
    }

    test('energia: eólica +1, usina solar +2 (conta até 6); sem energia o quartel não faz tanque', () {
      final m = mundoSimples();
      rico(m, Lado.jogador);
      final q = m.porPredio(Lado.jogador, TipoPredio.quartel, 3, 13);
      expect(m.energia(Lado.jogador), 0);
      expect(m.treinar(q.id, TipoUnidade.tanque), isFalse);
      m.porPredio(Lado.jogador, TipoPredio.eolica, 12, 12);
      expect(m.energia(Lado.jogador), 1);
      expect(m.treinar(q.id, TipoUnidade.tanque), isTrue);
      m.porPredio(Lado.jogador, TipoPredio.usinaSolar, 1, 9);
      expect(m.energia(Lado.jogador), 3);
      m.porPredio(Lado.jogador, TipoPredio.usinaSolar, 5, 9);
      m.porPredio(Lado.jogador, TipoPredio.usinaSolar, 15, 9);
      expect(m.energia(Lado.jogador), energiaMaxima, reason: '7 de energia, mas só 6 contam');
      expect(m.ritmoDaEnergia(Lado.jogador), closeTo(1 + energiaMaxima * bonusPorEnergia, 1e-9));
      // Obra que ainda não terminou não gera energia.
      final m2 = mundoSimples();
      m2.porPredio(Lado.jogador, TipoPredio.eolica, 12, 12, pronto: false);
      expect(m2.energia(Lado.jogador), 0);
    });

    test('energia acelera o treino no quartel', () {
      Mundo vila({required bool energia}) {
        final m = mundoSimples();
        rico(m, Lado.jogador);
        final q = m.porPredio(Lado.jogador, TipoPredio.quartel, 3, 13);
        if (energia) {
          m.porPredio(Lado.jogador, TipoPredio.eolica, 12, 12);
          m.porPredio(Lado.jogador, TipoPredio.usinaSolar, 1, 9);
        }
        m.treinar(q.id, TipoUnidade.guerreiro);
        return m;
      }

      // Guerreiro leva 7 s; com 3 de energia, 7 / 1,3 = 5,4 s.
      final com = vila(energia: true), sem = vila(energia: false);
      rodar(com, 6);
      rodar(sem, 6);
      expect(com.exercitoDe(Lado.jogador), hasLength(1));
      expect(sem.exercitoDe(Lado.jogador), isEmpty);
    });

    test('água potável: +10 de população por estação (até 2) e cura 2 vezes mais rápido na base', () {
      final m = mundoSimples();
      expect(m.tetoDe(Lado.jogador), populacaoMaxima);
      expect(m.limitePopulacao(Lado.jogador), 5);
      m.porPredio(Lado.jogador, TipoPredio.estacaoAgua, 12, 12);
      expect(m.tetoDe(Lado.jogador), populacaoMaxima + populacaoDaAgua);
      expect(m.limitePopulacao(Lado.jogador), 15);
      m.porPredio(Lado.jogador, TipoPredio.estacaoAgua, 1, 9);
      m.porPredio(Lado.jogador, TipoPredio.estacaoAgua, 5, 9);
      expect(m.tetoDe(Lado.jogador), populacaoMaxima + populacaoDaAgua * estacoesQueContam, reason: 'só 2 contam');

      double curou({required bool agua}) {
        final m = mundoSimples();
        if (agua) m.porPredio(Lado.jogador, TipoPredio.estacaoAgua, 12, 12);
        final u = m.porUnidade(Lado.jogador, TipoUnidade.guerreiro, 9.5, 15.2)..vida = 10;
        rodar(m, 2);
        return u.vida - 10;
      }

      expect(curou(agua: true), closeTo(curou(agua: false) * curaComAgua, 0.5));
    });

    test('tanque: forte contra soldados a pé; balista e catapulta são as armas antitanque', () {
      final tanque = dadosDaUnidade[TipoUnidade.tanque]!;
      expect(tanque.contra[TipoUnidade.guerreiro], greaterThan(1));
      expect(tanque.contraPredio, greaterThan(1));
      expect(dadosDoPredio[TipoPredio.balista]!.contra[TipoUnidade.tanque], greaterThanOrEqualTo(3));
      expect(dadosDaUnidade[TipoUnidade.catapulta]!.contra[TipoUnidade.tanque], greaterThan(1));
    });

    test('o reino inimigo que usa tanque faz a torre eólica e depois treina tanques', () {
      final m = mundoSimples();
      rico(m, Lado.vermelho);
      m.porPredio(Lado.vermelho, TipoPredio.quartel, 3, 3);
      for (var i = 0; i < 6; i++) {
        m.porUnidade(Lado.vermelho, TipoUnidade.aldeao, 8.5 + i * 0.5, 4.5);
      }
      final ia = Comandante(Lado.vermelho, nivel: 3, tipos: const [TipoUnidade.tanque, TipoUnidade.guerreiro]);
      for (var i = 0; i < 1800; i++) {
        ia.passo(m, 0.1);
        m.passo(0.1);
      }
      expect(m.temPronto(Lado.vermelho, TipoPredio.eolica), isTrue);
      expect(m.unidadesDe(Lado.vermelho).any((u) => u.tipo == TipoUnidade.tanque), isTrue);
    });

    test('o Leo pede energia para o tanque, água com a vila cheia e balista quando vem tanque', () {
      final leo = Conselheiro();
      // Energia: quartel pronto, tanque liberado e nenhuma energia.
      final m = mundoSimples();
      m.porPredio(Lado.jogador, TipoPredio.quartel, 3, 13);
      m.porUnidade(Lado.jogador, TipoUnidade.aldeao, 9, 15);
      expect(leo.todos(m), contains(Conselho.energia));
      leo.fazer(m, Conselho.energia);
      expect(m.prediosDe(Lado.jogador).any((p) => p.tipo == TipoPredio.eolica), isTrue);

      // Água: casas já no teto (50) e a vila lotada.
      final a = mundoSimples();
      rico(a, Lado.jogador);
      for (var i = 0; i < 9; i++) {
        a.porPredio(Lado.jogador, TipoPredio.casa, 1 + (i % 3) * 2, 1 + (i ~/ 3) * 2 + 6);
      }
      for (var i = 0; i < 49; i++) {
        a.porUnidade(Lado.jogador, TipoUnidade.aldeao, 9 + (i % 7) * 0.2, 15 - (i ~/ 7) * 0.2);
      }
      expect(a.limitePopulacao(Lado.jogador), populacaoMaxima);
      expect(leo.todos(a), contains(Conselho.agua));
      expect(leo.todos(a), isNot(contains(Conselho.casa)), reason: 'casa não passa do teto');

      // Antitanque: tanque inimigo perto da vila.
      final t = mundoSimples();
      t.porUnidade(Lado.jogador, TipoUnidade.aldeao, 9, 15);
      t.porUnidade(Lado.vermelho, TipoUnidade.tanque, 9.5, 9.5);
      expect(leo.olhar(t), Conselho.antitanque);
      leo.fazer(t, Conselho.antitanque);
      expect(t.prediosDe(Lado.jogador).any((p) => p.tipo == TipoPredio.balista), isTrue);
    });

    test('Era Moderna: 10 fases com energia, água e tanque liberados aos poucos', () {
      final moderna = todasAsFases.where((f) => f.era == Era.moderna).toList();
      expect(moderna, hasLength(fasesPorEra));
      expect(faseNumero(faseDaEnergia - 1).predios, isNot(contains(TipoPredio.eolica)));
      expect(faseNumero(faseDaEnergia).predios, contains(TipoPredio.eolica));
      expect(faseNumero(faseDaAgua).predios, contains(TipoPredio.estacaoAgua));
      expect(faseNumero(faseDoTanque).unidades, contains(TipoUnidade.tanque));
      expect(faseNumero(faseDoSolar).predios, contains(TipoPredio.usinaSolar));
      // Na última onda das fases de sobreviver vem um tanque.
      final sobreviver = moderna.where((f) => f.objetivo == Objetivo.sobreviver && f.numero >= faseDoTanque);
      for (final f in sobreviver) {
        expect(f.ondas.last.unidades[TipoUnidade.tanque], 1, reason: 'fase ${f.numero}');
      }
    });
  });

  group('terras novas', () {
    const modo = ModoLivre(vizinhos: 1, guerra: true, semente: 21, tamanho: 1, terras: true);

    test('o mundo é maior que o miolo e o resto começa na névoa', () {
      final j = modo.fase.nova();
      final m = j.mundo;
      expect((m.largura, m.altura), (30 + 2 * modo.anel, 40 + 2 * modo.anel));
      expect(m.temTerras, isTrue);
      final casa = m.centroDe(Lado.jogador)!;
      expect(m.fechado(casa.x, casa.y), isFalse);
      expect(m.livre(casa.x - 2, casa.y), isTrue);
      expect(m.fechado(0, 0), isTrue);
      expect(m.livre(0, 0), isFalse, reason: 'ninguém anda nem constrói na névoa');
      expect(m.areaAberta, 30 * 40);
      // Sem terras (reino antigo) o mapa segue inteiro aberto e do mesmo tamanho de antes.
      final antigo = const ModoLivre(vizinhos: 1, semente: 21, tamanho: 1).fase.nova().mundo;
      expect((antigo.largura, antigo.altura), (46, 64));
      expect(antigo.temTerras, isFalse);
    });

    test('vila conquistada abre terra em volta, com bosques, minas e bichos novos', () {
      final j = modo.fase.nova();
      final m = j.mundo;
      final fontesAntes = m.fontes.length;
      final c = m.centroDe(Lado.vermelho)!;
      expect(m.abrirTerras(c.cx, c.cy, Mundo.raioDaConquista), greaterThan(0));
      expect(m.abriuTerraEm, isNotNull);
      expect(m.areaAberta, greaterThan(30 * 40));
      expect(m.fontes.length, greaterThan(fontesAntes), reason: 'a terra nova tem recursos');
      for (final f in m.fontes.values) {
        expect(m.fechado(f.x, f.y), isFalse, reason: 'nada fica escondido na névoa');
      }
    });

    test('conquistar um reino abre a terra sozinho, e soldado na borda explora', () {
      final j = modo.fase.nova();
      final m = j.mundo;
      final c = m.centroDe(Lado.vermelho)!..vida = 1;
      final g = m.porUnidade(Lado.jogador, TipoUnidade.catapulta, c.cx, c.cy + 4);
      m.mandar([g.id], c.id);
      for (var t = 0.0; t < 30; t += 0.1) {
        j.passo(0.1);
      }
      expect(c.lado, Lado.jogador, reason: 'vila conquistada');
      expect(m.areaAberta, greaterThan(30 * 40));
      // Explorador: soldado colado numa casa fechada abre aquele bloco.
      final j2 = modo.fase.nova();
      final m2 = j2.mundo;
      var bx = -1, by = -1;
      for (var y = 0; y < m2.altura && bx < 0; y++) {
        for (var x = 0; x < m2.largura; x++) {
          if (m2.fechado(x, y) && !m2.fechado(x + 1, y) && m2.livre(x + 1, y)) {
            bx = x + 1;
            by = y;
            break;
          }
        }
      }
      expect(bx, greaterThanOrEqualTo(0));
      final antes = m2.areaAberta;
      m2.porUnidade(Lado.jogador, TipoUnidade.guerreiro, bx + 0.5, by + 0.5);
      rodar(m2, 2);
      expect(m2.areaAberta, greaterThan(antes));
    });

    test('as terras abertas ficam salvas e voltam iguais', () {
      final j = modo.fase.nova();
      final m = j.mundo;
      final c = m.centroDe(Lado.vermelho)!;
      m.abrirTerras(c.cx, c.cy, Mundo.raioDaConquista);
      final salvo = jsonDecode(jsonEncode(j.salvar())) as Map<String, Object?>;
      final volta = Jogo.continuar(modo.fase, salvo)!.mundo;
      expect(volta.areaAberta, m.areaAberta);
      expect(volta.fontes.length, m.fontes.length);
      expect(volta.fechado(0, 0), isTrue);
    });

    test('o mundo cheio não treina mais e o reino tem limite de prédios', () {
      final j = modo.fase.nova();
      final m = j.mundo..populacaoLivre = true;
      for (final r in Recurso.values) {
        m.estoque[Lado.jogador]![r] = 99999;
      }
      final centro = m.centroDe(Lado.jogador)!;
      expect(m.obrasNoLimite(Lado.jogador), isFalse);
      expect(m.mundoCheio, isFalse);
      // Enche o mundo de bichos: ninguém treina até alguém cair.
      while (m.unidades.length < maximoDeGenteNoMundo) {
        m.porUnidade(Lado.natureza, TipoUnidade.lobo, 2.5, 2.5);
      }
      expect(m.mundoCheio, isTrue);
      expect(m.treinar(centro.id, TipoUnidade.aldeao), isFalse);
      m.unidades.remove(m.unidades.keys.last);
      expect(m.mundoCheio, isFalse);
      // Limite de prédios por reino.
      var i = 0;
      while (m.prediosDe(Lado.jogador).length < maximoDePrediosDoLivre) {
        m.porPredio(Lado.jogador, TipoPredio.muro, 3 + i % 20, 30 + i ~/ 20);
        i++;
      }
      expect(m.obrasNoLimite(Lado.jogador), isTrue);
      final p = m.lugarPara(Lado.jogador, TipoPredio.casa);
      expect(p == null || !m.podeConstruirEm(Lado.jogador, TipoPredio.casa, p.x, p.y), isTrue);
    });
  });
}

double _dist(double x0, double y0, double x1, double y1) => sqrt((x0 - x1) * (x0 - x1) + (y0 - y1) * (y0 - y1));
