import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reinos_max/servicos/som.dart';

void main() {
  test('todo efeito tem um WAV válido e a música existe', () {
    for (final nome in [...Efeito.values.map((e) => e.arquivo), 'musica']) {
      final f = File('assets/sons/$nome.wav');
      expect(f.existsSync(), isTrue, reason: nome);
      final b = f.readAsBytesSync();
      expect(String.fromCharCodes(b.sublist(0, 4)), 'RIFF', reason: nome);
      expect(String.fromCharCodes(b.sublist(8, 12)), 'WAVE', reason: nome);
      expect(b.length, greaterThan(1000), reason: nome);
      // Tem som de verdade (não é só silêncio).
      var pico = 0;
      for (var i = 44; i + 1 < b.length; i += 2) {
        final v = (b[i] | (b[i + 1] << 8)).toSigned(16).abs();
        if (v > pico) pico = v;
      }
      expect(pico, greaterThan(5000), reason: nome);
    }
  });

  test('o gravador de testes guarda o que foi tocado', () {
    final s = SomGravador()
      ..tocar(Efeito.moeda)
      ..musica(true);
    expect(s.tocados, [Efeito.moeda]);
    expect(s.musicaTocando, isTrue);
  });
}
