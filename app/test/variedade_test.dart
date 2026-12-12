import 'package:flutter_test/flutter_test.dart';
import 'package:reinos_max/jogo/fases.dart';
import 'package:reinos_max/jogo/mundo.dart';

void main() {
  test('modo livre: acontecimentos aparecem e nunca repetem em seguida', () {
    final j = const ModoLivre(vizinhos: 0, semente: 3).fase.nova();
    final m = j.mundo;
    final vistos = <int>[];
    var ultimo = -1.0;
    while (m.tempo < 900) {
      j.passo(0.1);
      final em = m.acontecimentoEm;
      if (em != null && em > ultimo) {
        ultimo = em;
        vistos.add(m.acontecimento);
      }
    }
    expect(vistos.length, greaterThanOrEqualTo(5));
    for (var i = 1; i < vistos.length; i++) {
      expect(vistos[i], isNot(vistos[i - 1]));
    }
    expect(vistos.toSet().length, greaterThanOrEqualTo(3));
  });

  test('modo livre: os vizinhos não atacam sempre do mesmo jeito (saque de aldeões ou golpe nos prédios)', () {
    final j = const ModoLivre(vizinhos: 1, guerra: true, semente: 5).fase.nova();
    final m = j.mundo;
    final focos = <Estrategia>{};
    while (m.tempo < 1500 && m.fim == Fim.emAndamento) {
      j.passo(0.1);
      for (final u in m.unidades.values) {
        if (u.lado != Lado.jogador && u.foco != null) focos.add(u.foco!);
      }
    }
    expect(focos.intersection({Estrategia.aldeoes, Estrategia.predios}), isNotEmpty);
  });
}
