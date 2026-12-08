import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mundo.dart';

/// Joga a fase com o piloto automático (o conselho do Leo) reagindo a cada [cada] segundos.
(Fim, double) simular(Fase f, {double cada = 1.5, double limite = 1500}) {
  final j = f.nova();
  final piloto = PilotoAutomatico(cada: cada);
  while (j.mundo.fim == Fim.emAndamento && j.mundo.tempo < limite) {
    piloto.passo(j.mundo, 0.1);
    j.passo(0.1);
  }
  return (j.mundo.fim, j.mundo.tempo);
}

void main() {
  test('toda fase é vencível seguindo o conselho do Leo', () {
    for (final f in todasAsFases) {
      final (fim, tempo) = simular(f);
      expect(fim, Fim.vitoria, reason: 'fase ${f.numero} (${tempo.round()} s)');
    }
  }, timeout: const Timeout(Duration(minutes: 10)));

  test('as 3 estrelas pedem jogar bem, mas são alcançáveis', () {
    for (final f in todasAsFases) {
      final (_, tempo) = simular(f);
      expect(f.estrelas(tempo), 3, reason: 'fase ${f.numero}: ${tempo.round()} s, meta ${f.metaSegundos} s');
    }
  }, timeout: const Timeout(Duration(minutes: 10)));

  test(
    'procurar metas de tempo (3 estrelas)',
    () {
      // Meta = o maior tempo entre seguir o Leo devagar (a cada 4 s) e rápido, com folga de 15%, arredondado para 10 s.
      final metas = <int>[];
      for (final f in todasAsFases) {
        final (fimDevagar, devagar) = simular(f, cada: 4);
        final (_, rapido) = simular(f);
        final base = fimDevagar == Fim.vitoria ? max(devagar, rapido) : rapido * 1.6;
        metas.add(((base * 1.15) / 10).ceil() * 10);
      }
      // ignore: avoid_print
      print('const metaSimulada = <int>$metas;');
    },
    skip: !const bool.fromEnvironment('PROCURAR'),
    timeout: const Timeout(Duration(minutes: 20)),
  );
}
