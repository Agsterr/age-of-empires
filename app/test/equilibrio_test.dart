import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mapa.dart';
import 'package:reinos_max/jogo/partida.dart';
import 'package:reinos_max/jogo/robo.dart';

/// Joga a fase inteira com o robô [nivelJogador] no lugar do jogador.
(Estado, int) simular(Fase f, int nivelJogador, int semente) {
  final p = f.nova();
  final sorte = Random(semente);
  final eu = Robo(nivelJogador, sorte: sorte);
  final ia = Robo(f.nivelIa, sorte: sorte);
  while (p.emAndamento && p.turno < 60) {
    final robo = p.vez == Dono.jogador ? eu : ia;
    for (var i = 0; i < 300; i++) {
      final a = robo.proxima(p, p.vez);
      if (a == null || p.aplicar(a) == null || !p.emAndamento) break;
    }
    p.passarVez();
  }
  return (p.estado, p.turno);
}

int vitorias(Fase f, int nivel) =>
    [for (var s = 0; s < 6; s++) simular(f, nivel, s)].where((r) => r.$1 == Estado.vitoria).length;

/// Fase justa: o Conselheiro (nível 3) vence quase sempre e um jogador simples (nível 1) vence às vezes.
bool justa(Fase f) => vitorias(f, 3) >= 5 && vitorias(f, 1) >= (f.era.index <= 1 ? 3 : 1);

void main() {
  test('toda fase é vencível pelo Conselheiro e por um jogador simples', () {
    for (final f in todasAsFases) {
      expect(justa(f), isTrue, reason: 'fase ${f.numero} desequilibrada');
    }
  });

  test('procurar ajustes de semente', () {
    final ajustes = <int>[];
    for (final f in todasAsFases) {
      var a = 0;
      if (f.numero > 2) {
        while (a < 60 && !justa(faseComAjuste(f.numero, a))) {
          a++;
        }
      }
      ajustes.add(a);
    }
    // ignore: avoid_print
    print('ajusteSemente = $ajustes');
    final metas = [
      for (final f in todasAsFases)
        () {
          final turnos = [
            for (var s = 0; s < 6; s++) simular(faseComAjuste(f.numero, ajustes[f.numero - 1]), 3, s),
          ].where((r) => r.$1 == Estado.vitoria).map((r) => r.$2).toList()..sort();
          return turnos[turnos.length ~/ 2];
        }(),
    ];
    // ignore: avoid_print
    print('metaTurnos = $metas');
  }, skip: !const bool.fromEnvironment('PROCURAR'));
}
