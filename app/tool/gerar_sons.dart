// Gera os sons do jogo (efeitos e música) como arquivos WAV, tudo por síntese em código:
// nada vem de banco de sons ou de serviço externo, então não há direitos de terceiros.
//
// Uso (na pasta app): dart run tool/gerar_sons.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const taxa = 22050;
final _sorte = Random(7);

/// Um som é uma lista de amostras entre -1 e 1.
typedef Som = List<double>;

Som _vazio(double segundos) => List<double>.filled((segundos * taxa).round(), 0);

double _freq(int nota) => 440 * pow(2, (nota - 69) / 12).toDouble();

/// Soma [fonte] em [alvo], começando em [inicio] segundos.
void _somar(Som alvo, Som fonte, double inicio, [double ganho = 1]) {
  final i0 = (inicio * taxa).round();
  for (var i = 0; i < fonte.length && i0 + i < alvo.length; i++) {
    if (i0 + i >= 0) alvo[i0 + i] += fonte[i] * ganho;
  }
}

enum Onda { seno, quadrada, triangulo, serra, ruido }

double _amostra(Onda o, double fase) {
  final f = fase - fase.floorToDouble();
  switch (o) {
    case Onda.seno:
      return sin(2 * pi * f);
    case Onda.quadrada:
      return f < 0.5 ? 0.6 : -0.6;
    case Onda.triangulo:
      return 4 * (f - 0.5).abs() - 1;
    case Onda.serra:
      return 2 * f - 1;
    case Onda.ruido:
      return _sorte.nextDouble() * 2 - 1;
  }
}

/// Nota com envelope de ataque/queda. [ate] faz a frequência deslizar (golpes, canhão, queda).
Som _tom(
  Onda onda,
  double freq,
  double dur, {
  double ate = 0,
  double ataque = 0.005,
  double queda = 3,
  double vibrato = 0,
}) {
  final n = (dur * taxa).round();
  final saida = List<double>.filled(n, 0);
  var fase = 0.0;
  for (var i = 0; i < n; i++) {
    final t = i / taxa;
    final p = i / n;
    var f = ate > 0 ? freq + (ate - freq) * p : freq;
    if (vibrato > 0) f *= 1 + 0.01 * sin(2 * pi * vibrato * t);
    fase += f / taxa;
    final env = (t < ataque ? t / ataque : 1.0) * exp(-queda * p);
    saida[i] = _amostra(onda, fase) * env;
  }
  return saida;
}

/// Ruído filtrado (passa-baixa simples) com queda: vento, explosão, pancada.
Som _ruido(double dur, {double corte = 0.3, double queda = 4, double ataque = 0.002}) {
  final n = (dur * taxa).round();
  final saida = List<double>.filled(n, 0);
  var y = 0.0;
  for (var i = 0; i < n; i++) {
    final t = i / taxa;
    y += (_sorte.nextDouble() * 2 - 1 - y) * corte;
    saida[i] = y * (t < ataque ? t / ataque : 1.0) * exp(-queda * i / n);
  }
  return saida;
}

Som _mistura(List<(Som, double, double)> partes, double dur) {
  final s = _vazio(dur);
  for (final (som, inicio, ganho) in partes) {
    _somar(s, som, inicio, ganho);
  }
  return s;
}

/// Sequência de notas curtas (MIDI), para fanfarras e avisos.
Som _melodia(List<(int, double)> notas, {Onda onda = Onda.quadrada, double queda = 2.2, double ganho = 0.5}) {
  final total = notas.fold<double>(0, (a, n) => a + n.$2) + 0.15;
  final s = _vazio(total);
  var t = 0.0;
  for (final (nota, dur) in notas) {
    if (nota > 0) _somar(s, _tom(onda, _freq(nota), dur + 0.12, queda: queda), t, ganho);
    t += dur;
  }
  return s;
}

// ------------------------------------------------------------------ efeitos

Som clique() => _tom(Onda.triangulo, 880, 0.07, ate: 1320, queda: 5);

Som construir() => _mistura([
  (_tom(Onda.seno, 180, 0.12, ate: 90, queda: 5), 0, 0.9),
  (_ruido(0.05, corte: 0.6, queda: 6), 0, 0.5),
  (_tom(Onda.seno, 200, 0.12, ate: 100, queda: 5), 0.14, 0.8),
  (_ruido(0.05, corte: 0.6, queda: 6), 0.14, 0.4),
  (_tom(Onda.triangulo, 660, 0.16, queda: 4), 0.3, 0.4),
], 0.5);

Som moeda() => _mistura([
  (_tom(Onda.quadrada, _freq(83), 0.08, queda: 2), 0, 0.28),
  (_tom(Onda.quadrada, _freq(88), 0.22, queda: 4), 0.07, 0.28),
], 0.34);

Som treinar() => _mistura([
  (_tom(Onda.triangulo, 300, 0.1, ate: 700, queda: 2), 0, 0.7),
  (_tom(Onda.triangulo, 700, 0.12, queda: 4), 0.1, 0.6),
], 0.26);

Som espada() => _mistura([
  (_ruido(0.12, corte: 0.7, queda: 6), 0, 0.55),
  (_tom(Onda.serra, 1400, 0.1, ate: 500, queda: 5), 0, 0.3),
  (_tom(Onda.triangulo, 140, 0.1, ate: 70, queda: 5), 0.02, 0.5),
], 0.2);

Som flecha() => _mistura([
  (_tom(Onda.serra, 300, 0.18, ate: 1800, queda: 3), 0, 0.22),
  (_ruido(0.18, corte: 0.8, queda: 3), 0, 0.12),
  (_tom(Onda.seno, 120, 0.08, ate: 60, queda: 6), 0.17, 0.45),
], 0.3);

Som catapulta() => _mistura([
  (_tom(Onda.seno, 110, 0.3, ate: 40, queda: 4), 0, 0.9),
  (_ruido(0.35, corte: 0.15, queda: 4), 0, 0.9),
  (_ruido(0.1, corte: 0.7, queda: 5), 0, 0.4),
], 0.45);

Som canhao() => _mistura([
  (_tom(Onda.seno, 160, 0.35, ate: 35, queda: 4), 0, 1.0),
  (_ruido(0.4, corte: 0.12, queda: 3.5), 0, 1.0),
  (_ruido(0.08, corte: 0.8, queda: 7), 0, 0.5),
], 0.5);

Som vitoria() => _melodia([(72, 0.14), (76, 0.14), (79, 0.14), (84, 0.3), (79, 0.12), (84, 0.55)], ganho: 0.45);

Som derrota() =>
    _melodia([(67, 0.25), (64, 0.25), (60, 0.25), (55, 0.7)], onda: Onda.triangulo, queda: 1.6, ganho: 0.7);

Som terraNova() => _mistura([
  (_melodia([(76, 0.12), (83, 0.12), (88, 0.3)], onda: Onda.seno, ganho: 0.5), 0, 1),
  (_melodia([(64, 0.12), (71, 0.12), (76, 0.3)], onda: Onda.triangulo, ganho: 0.35), 0, 1),
], 0.8);

Som conquista() => _melodia([(67, 0.1), (72, 0.1), (76, 0.1), (79, 0.1), (84, 0.4)], ganho: 0.4);

Som alerta() => _mistura([
  (_tom(Onda.quadrada, 440, 0.16, queda: 1.2), 0, 0.3),
  (_tom(Onda.quadrada, 330, 0.22, queda: 2), 0.18, 0.3),
], 0.45);

// ------------------------------------------------------------------ música

/// Trilha de aventura em lá menor, ~28 s, que emenda no início (laço sem estalo).
Som musica() {
  const bpm = 100.0;
  const batida = 60 / bpm;
  const compassos = 12;
  final total = compassos * 4 * batida;
  final s = _vazio(total + 0.5);

  // Progressão: Am F C G | Am F Dm E | Am F C G (raiz grave e acorde em MIDI).
  const raizes = [45, 41, 48, 43, 45, 41, 38, 40, 45, 41, 48, 43];
  const menor = [true, false, false, false, true, false, true, false, true, false, false, false];
  // Melodia por compasso: 4 notas (semínimas) em graus relativos à raiz (0 = pausa).
  const melodias = [
    [69, 72, 76, 72],
    [72, 69, 65, 69],
    [72, 76, 79, 76],
    [74, 71, 67, 71],
    [69, 72, 76, 81],
    [77, 76, 72, 69],
    [74, 77, 81, 77],
    [76, 75, 76, 71],
    [69, 76, 72, 69],
    [65, 69, 72, 69],
    [67, 72, 76, 79],
    [74, 71, 67, 62],
  ];

  for (var c = 0; c < compassos; c++) {
    final t0 = c * 4 * batida;
    final raiz = raizes[c];
    // Baixo: raiz e oitava, em colcheias.
    for (var i = 0; i < 8; i++) {
      final nota = i.isEven ? raiz : raiz + 7;
      _somar(s, _tom(Onda.triangulo, _freq(nota), batida * 0.55, queda: 3), t0 + i * batida / 2, 0.34);
    }
    // Arpejo do acorde (colcheias), mais suave.
    final acorde = [raiz + 12, raiz + 12 + (menor[c] ? 3 : 4), raiz + 12 + 7, raiz + 12 + (menor[c] ? 3 : 4)];
    for (var i = 0; i < 8; i++) {
      _somar(s, _tom(Onda.quadrada, _freq(acorde[i % 4] + 12), batida * 0.4, queda: 4), t0 + i * batida / 2, 0.07);
    }
    // Melodia.
    for (var i = 0; i < 4; i++) {
      final nota = melodias[c][i];
      _somar(s, _tom(Onda.quadrada, _freq(nota), batida * 0.9, queda: 2.4, vibrato: 5), t0 + i * batida, 0.12);
    }
    // Tambor leve: bumbo nos tempos 1 e 3, chiado no 2 e 4.
    for (var i = 0; i < 4; i++) {
      if (i.isEven) {
        _somar(s, _tom(Onda.seno, 120, 0.18, ate: 45, queda: 5), t0 + i * batida, 0.4);
      } else {
        _somar(s, _ruido(0.07, corte: 0.7, queda: 7), t0 + i * batida, 0.14);
      }
    }
  }

  // Cauda da música volta para o início: dobra o excedente sobre a abertura e corta no tamanho do laço.
  final n = (total * taxa).round();
  for (var i = n; i < s.length; i++) {
    s[i - n] += s[i];
  }
  return s.sublist(0, n);
}

// ------------------------------------------------------------------ arquivo WAV

Uint8List _wav(Som amostras, {double volume = 0.9}) {
  var pico = 0.0;
  for (final a in amostras) {
    pico = max(pico, a.abs());
  }
  final ganho = pico > 0 ? volume / pico : 1.0;
  final dados = ByteData(44 + amostras.length * 2);
  void texto(int pos, String t) {
    for (var i = 0; i < t.length; i++) {
      dados.setUint8(pos + i, t.codeUnitAt(i));
    }
  }

  texto(0, 'RIFF');
  dados.setUint32(4, 36 + amostras.length * 2, Endian.little);
  texto(8, 'WAVE');
  texto(12, 'fmt ');
  dados.setUint32(16, 16, Endian.little);
  dados.setUint16(20, 1, Endian.little);
  dados.setUint16(22, 1, Endian.little);
  dados.setUint32(24, taxa, Endian.little);
  dados.setUint32(28, taxa * 2, Endian.little);
  dados.setUint16(32, 2, Endian.little);
  dados.setUint16(34, 16, Endian.little);
  texto(36, 'data');
  dados.setUint32(40, amostras.length * 2, Endian.little);
  for (var i = 0; i < amostras.length; i++) {
    final v = (amostras[i] * ganho).clamp(-1.0, 1.0);
    dados.setInt16(44 + i * 2, (v * 32767).round(), Endian.little);
  }
  return dados.buffer.asUint8List();
}

void main() {
  final pasta = Directory('assets/sons')..createSync(recursive: true);
  final efeitos = <String, Som>{
    'clique': clique(),
    'construir': construir(),
    'moeda': moeda(),
    'treinar': treinar(),
    'espada': espada(),
    'flecha': flecha(),
    'catapulta': catapulta(),
    'canhao': canhao(),
    'vitoria': vitoria(),
    'derrota': derrota(),
    'terra_nova': terraNova(),
    'conquista': conquista(),
    'alerta': alerta(),
  };
  for (final e in efeitos.entries) {
    File('${pasta.path}/${e.key}.wav').writeAsBytesSync(_wav(e.value));
  }
  // A música fica mais baixa para não cobrir os efeitos.
  File('${pasta.path}/musica.wav').writeAsBytesSync(_wav(musica(), volume: 0.6));
  stdout.writeln('Sons gerados em ${pasta.path}');
}
