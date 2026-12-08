import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mapa.dart';
import 'package:reinos_max/jogo/partida.dart';
import 'package:reinos_max/jogo/robo.dart';

/// Mapa em linha: jogador (castelo) - aldeia - inimigo (castelo).
Partida linha({int meu = 10, int meio = 2, Dono donoMeio = Dono.neutro, int dele = 3}) => Partida(
  mapa: Mapa(
    [
      Terra(id: 0, x: 0.5, y: 0.9, tipo: Tipo.castelo, dono: Dono.jogador, tropas: meu),
      Terra(id: 1, x: 0.5, y: 0.5, tipo: Tipo.aldeia, dono: donoMeio, tropas: meio),
      Terra(id: 2, x: 0.5, y: 0.1, tipo: Tipo.castelo, dono: Dono.vermelho, tropas: dele),
    ],
    const [(0, 1), (1, 2)],
  ),
  inimigos: const [Dono.vermelho],
  ouroInicial: 0,
);

void main() {
  group('marchas e batalhas', () {
    test('ataque com mais tropas que a defesa conquista e sobra a diferença', () {
      final p = linha(meu: 10, meio: 2);
      final r = p.aplicar(const Marchar(0, 1));
      expect(r!.conquistou, isTrue);
      expect(p.mapa[0].tropas, 1, reason: 'sempre fica 1 tomando conta');
      expect(p.mapa[1].dono, Dono.jogador);
      expect(p.mapa[1].tropas, 7); // 9 - 2
    });

    test('empate não conquista: quem defende segura com zero', () {
      final p = linha(meu: 3, meio: 2);
      final r = p.aplicar(const Marchar(0, 1));
      expect(r!.conquistou, isFalse);
      expect(p.mapa[1].dono, Dono.neutro);
      expect(p.mapa[1].tropas, 0);
    });

    test('o castelo tem +2 de muralha e evoluir soma mais 1 por nível', () {
      final p = linha(meu: 6, meio: 1, donoMeio: Dono.jogador, dele: 3);
      p.mapa[1].tropas = 6;
      expect(p.mapa[2].defesa, 5);
      p.mapa[2].nivel = 2;
      expect(p.mapa[2].defesa, 6);
      // 5 tropas contra defesa 6: perde, e o castelo fica com 1 (a muralha não se gasta).
      p.aplicar(const Marchar(1, 2));
      expect(p.mapa[2].dono, Dono.vermelho);
      expect(p.mapa[2].tropas, 1);
    });

    test('metade deixa guarda em casa', () {
      final p = linha(meu: 10, meio: 2);
      expect(p.previsao(0, 1, metade: true).enviadas, 5);
      p.aplicar(const Marchar(0, 1, metade: true));
      expect(p.mapa[0].tropas, 5);
      expect(p.mapa[1].tropas, 3);
    });

    test('cada território age uma vez por turno; quem recebe marcha também descansa', () {
      final p = linha(meu: 10, meio: 2);
      p.aplicar(const Marchar(0, 1));
      expect(p.podeMarchar(1, 2), isFalse, reason: 'acabou de conquistar');
      expect(p.podeMarchar(0, 1), isFalse, reason: 'já agiu');
      p.passarVez(); // vermelho
      p.passarVez(); // jogador de novo
      expect(p.podeMarchar(1, 2), isTrue);
    });

    test('só marcha por estrada e na própria vez', () {
      final p = linha();
      expect(p.podeMarchar(0, 2), isFalse, reason: 'sem estrada');
      expect(p.podeMarchar(2, 1), isFalse, reason: 'não é a vez do vermelho');
    });

    test('tomar o castelo elimina o reino e os territórios dele ficam neutros; sem rivais é vitória', () {
      final p = linha(meu: 2, meio: 10, donoMeio: Dono.jogador, dele: 3);
      p.mapa.terras.add(Terra(id: 3, x: 0.9, y: 0.1, tipo: Tipo.aldeia, dono: Dono.vermelho, tropas: 4));
      final r = p.aplicar(const Marchar(1, 2));
      expect(r!.eliminou, Dono.vermelho);
      expect(p.mapa[3].dono, Dono.neutro);
      expect(p.estado, Estado.vitoria);
    });

    test('perder o castelo é derrota', () {
      final p = linha(meu: 2, meio: 10, donoMeio: Dono.vermelho, dele: 3);
      p.passarVez();
      p.aplicar(const Marchar(1, 0));
      expect(p.estado, Estado.derrota);
    });
  });

  group('ouro, turnos e poderes', () {
    test('quem começa a vez ganha tropas e ouro de cada território', () {
      final p = linha(meu: 5, meio: 2, donoMeio: Dono.jogador, dele: 3);
      p.mapa[1].nivel = 2;
      p.passarVez(); // vermelho: castelo +2 tropas, +2 ouro
      expect(p.mapa[2].tropas, 5);
      expect(p.ouroDe(Dono.vermelho), 2);
      p.passarVez(); // jogador: castelo +2, aldeia nível 2 +2
      expect(p.turno, 2);
      expect(p.mapa[0].tropas, 7);
      expect(p.mapa[1].tropas, 4);
      expect(p.ouroDe(Dono.jogador), 2 + 2);
    });

    test('treinar e evoluir custam ouro', () {
      final p = linha();
      p.ouro[Dono.jogador] = 20;
      p.aplicar(const Treinar(0));
      expect(p.mapa[0].tropas, 10 + Partida.tropasTreino);
      expect(p.ouroDe(Dono.jogador), 15);
      p.aplicar(const Evoluir(0));
      expect(p.mapa[0].nivel, 2);
      expect(p.ouroDe(Dono.jogador), 7);
      expect(p.pode(const Evoluir(0)), isFalse, reason: 'faltam 12 de ouro');
    });

    test('reforço só nos seus; catapulta só nos outros e derruba metade (arredonda a favor)', () {
      final p = linha(meio: 7);
      expect(p.reforcar(1), isFalse);
      expect(p.reforcar(0), isTrue);
      expect(p.mapa[0].tropas, 15);
      expect(p.catapultar(0), isFalse);
      expect(p.catapultar(1), isTrue);
      expect(p.mapa[1].tropas, 3);
    });

    test('a cópia não divide nada com o original (segunda chance)', () {
      final p = linha();
      final c = p.copia();
      c.aplicar(const Marchar(0, 1));
      expect(p.mapa[0].tropas, 10);
      expect(p.mapa[1].dono, Dono.neutro);
    });
  });

  group('inteligência', () {
    test('conquista o castelo inimigo quando dá (é vitória)', () {
      final p = linha(meu: 2, meio: 12, donoMeio: Dono.jogador, dele: 3);
      expect(Robo(1, sorte: Random(1)).proxima(p, Dono.jogador), isA<Marchar>().having((m) => m.para, 'para', 2));
    });

    test('nível 2 não deixa o castelo vazio com inimigo do lado', () {
      final p = Partida(
        mapa: Mapa(
          [
            Terra(id: 0, x: 0.5, y: 0.9, tipo: Tipo.castelo, dono: Dono.jogador, tropas: 9),
            Terra(id: 1, x: 0.2, y: 0.5, tipo: Tipo.aldeia, dono: Dono.neutro, tropas: 1),
            Terra(id: 2, x: 0.8, y: 0.5, tipo: Tipo.aldeia, dono: Dono.vermelho, tropas: 8),
            Terra(id: 3, x: 0.5, y: 0.1, tipo: Tipo.castelo, dono: Dono.vermelho, tropas: 5),
          ],
          const [(0, 1), (0, 2), (1, 3), (2, 3)],
        ),
        inimigos: const [Dono.vermelho],
        ouroInicial: 0,
      );
      final a = Robo(2, sorte: Random(1)).proxima(p, Dono.jogador);
      // Pode pegar a aldeia livre, mas só com a metade (o castelo fica protegido).
      expect(a, anyOf(isNull, const Marchar(0, 1, metade: true)));
    });

    test('o aprendiz (fases 1 a 6) nunca ataca o jogador', () {
      final p = linha(meu: 1, meio: 1, donoMeio: Dono.jogador, dele: 30);
      p.passarVez();
      expect(Robo(0).proxima(p, Dono.vermelho), isNull);
    });

    test('treina para socorrer o castelo ameaçado', () {
      final p = linha(meu: 3, meio: 12, donoMeio: Dono.vermelho, dele: 3);
      p.ouro[Dono.jogador] = 5;
      expect(Robo(2, sorte: Random(1)).proxima(p, Dono.jogador), const Treinar(0));
    });
  });

  group('fases', () {
    test('40 fases, 10 por era, mapas conexos e castelos separados', () {
      expect(todasAsFases, hasLength(40));
      for (final f in todasAsFases) {
        final m = f.nova().mapa;
        expect(m.conexo, isTrue, reason: 'fase ${f.numero}');
        expect(m.castelo(Dono.jogador), isNotNull);
        for (final d in f.inimigos) {
          expect(m.castelo(d), isNotNull, reason: 'fase ${f.numero}');
        }
        expect(f.era, Era.values[(f.numero - 1) ~/ 10]);
      }
    });

    test('o mesmo número sempre gera o mesmo mapa', () {
      final a = faseNumero(27).nova().mapa;
      final b = faseNumero(27).nova().mapa;
      expect(
        [for (final t in a.terras) '${t.x}${t.y}${t.tropas}${t.tipo}'],
        [for (final t in b.terras) '${t.x}${t.y}${t.tropas}${t.tipo}'],
      );
      expect(a.estradas, b.estradas);
    });

    test('a dificuldade cresce: inteligência e número de inimigos', () {
      expect(faseNumero(3).nivelIa, 0);
      expect(faseNumero(12).nivelIa, 1);
      expect(faseNumero(25).inimigos, hasLength(2));
      expect(faseNumero(40).nivelIa, 3);
    });

    test('estrelas pela rapidez', () {
      final f = faseNumero(10);
      expect(f.estrelas(f.metaTurnos), 3);
      expect(f.estrelas(f.metaTurnos + 1), 2);
      expect(f.estrelas(f.metaTurnos * 3), 1);
    });
  });
}
