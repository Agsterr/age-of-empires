import 'dart:math';

import 'mapa.dart';
import 'partida.dart';

/// Inteligência dos reinos inimigos (e do botão "Conselho" do jogador).
///
/// Níveis:
/// - **0 Aprendiz**: só ocupa aldeias neutras com folga, uma jogada por vez; nunca ataca você nem treina.
/// - **1 Esperto**: ataca o que consegue vencer, treina e guarda o castelo.
/// - **2 Estrategista**: mede o perigo de cada jogada, leva tropas do interior para a fronteira, treina para
///   conquistar e evolui fazendas para ter mais ouro.
/// - **3 Imperador**: tudo isso, soma vários ataques contra o mesmo alvo e caça o seu castelo.
class Robo {
  Robo(this.nivel, {Random? sorte}) : _sorte = sorte ?? Random();

  final int nivel;
  final Random _sorte;

  /// A melhor jogada de [eu] agora, ou `null` para passar a vez.
  Acao? proxima(Partida p, Dono eu) {
    if (!p.emAndamento || p.vez != eu) return null;
    if (nivel == 0) return _aprendiz(p, eu);
    final opcoes = <(Acao, double)>[];
    final dist = p.mapa.distancias((t) => t.dono != eu);
    _ataques(p, eu, opcoes);
    _marchas(p, eu, dist, opcoes);
    _treinos(p, eu, opcoes);
    _evolucoes(p, eu, opcoes);
    Acao? melhor;
    var nota = 0.0;
    for (final (acao, valor) in opcoes) {
      // Um pouquinho de sorte só desempata: o robô não joga sempre igual.
      final v = valor + _sorte.nextDouble() * 0.3;
      if (v > nota && p.pode(acao)) {
        nota = v;
        melhor = acao;
      }
    }
    return melhor;
  }

  // ---------------------------------------------------------------------------------------------------------------

  Acao? _aprendiz(Partida p, Dono eu) {
    // Uma jogada por turno: se já tem alguém cansado, para.
    if (p.mapa.doDono(eu).any((t) => t.cansada)) return null;
    for (final a in p.mapa.doDono(eu)) {
      if (a.tipo == Tipo.castelo && _perigo(p, a, eu) > 0) continue;
      for (final b in p.mapa.vizinhos(a.id)) {
        if (b.dono == Dono.neutro && a.podeEnviar > b.defesa + 2) return Marchar(a.id, b.id);
      }
    }
    return null;
  }

  /// Quanto vale ter o território [t].
  double valor(Partida p, Terra t, Dono eu) {
    var v = switch (t.tipo) {
      Tipo.aldeia => 10.0,
      Tipo.fazenda => 13.0,
      Tipo.castelo => 25.0,
    };
    v += (t.nivel - 1) * 3;
    // Tomar o castelo de um reino vivo tira ele do jogo.
    if (t.tipo == Tipo.castelo && t.dono != eu && p.vivos.contains(t.dono)) v += 60;
    return v;
  }

  /// Tropas que os reinos hostis conseguem mandar contra [t] no próximo turno deles.
  ///
  /// Para o castelo, olha também quem está a duas estradas (pode chegar perto agora e atacar depois).
  int ameaca(Partida p, Terra t, Dono eu) {
    var maior = 0;
    var soma = 0;
    void contar(Terra v, int turnos) {
      if (v.dono == eu || v.dono == Dono.neutro) return;
      final forca = max(0, v.tropas + v.producao * turnos - 1);
      maior = max(maior, forca);
      soma += forca;
    }

    final vizinhos = p.mapa.vizinhos(t.id).toList();
    for (final v in vizinhos) {
      contar(v, 1);
    }
    if (t.tipo == Tipo.castelo) {
      final perto = {t.id, ...vizinhos.map((v) => v.id)};
      for (final v in vizinhos) {
        for (final w in p.mapa.vizinhos(v.id)) {
          if (perto.add(w.id)) contar(w, 2);
        }
      }
    }
    return nivel >= 3 ? soma : maior;
  }

  /// Quanto falta para [t] aguentar a ameaça (0 = seguro).
  int _perigo(Partida p, Terra t, Dono eu, {int? tropas}) {
    final defesa = (tropas ?? t.tropas) + t.bonusDefesa;
    return max(0, ameaca(p, t, eu) - defesa + 1);
  }

  void _ataques(Partida p, Dono eu, List<(Acao, double)> opcoes) {
    for (final a in p.mapa.doDono(eu)) {
      if (a.cansada || a.podeEnviar == 0) continue;
      for (final b in p.mapa.vizinhos(a.id)) {
        if (b.dono == eu) continue;
        // Tenta com todas e com a metade (a metade deixa guarda em casa).
        for (final metade in [false, true]) {
          final n = a.enviar(metade: metade);
          if (n > b.defesa) {
            opcoes.add((Marchar(a.id, b.id, metade: metade), _notaConquista(p, a, b, n, eu)));
          } else if (nivel >= 3 && !metade) {
            // Ataque combinado: este enfraquece, outro vizinho termina.
            final ajuda = p.mapa
                .vizinhos(b.id)
                .where((c) => c.dono == eu && c.id != a.id && !c.cansada)
                .fold(0, (s, c) => max(s, c.podeEnviar));
            final depois = min(b.tropas, b.defesa - n) + b.bonusDefesa;
            if (ajuda > depois && ajuda <= b.defesa) {
              final risco = _perigo(p, a, eu, tropas: 1) > 0 ? valor(p, a, eu) * (a.tipo == Tipo.castelo ? 3 : 0.5) : 0;
              opcoes.add((Marchar(a.id, b.id), valor(p, b, eu) * 0.8 - risco));
            }
          }
        }
      }
    }
  }

  double _notaConquista(Partida p, Terra a, Terra b, int n, Dono eu) {
    final fica = a.tropas - n;
    // Tomar o último castelo rival é vitória: não há risco que pese mais.
    final rivais = p.vivos.where((d) => d != eu).toList();
    if (b.tipo == Tipo.castelo && rivais.length == 1 && rivais.single == b.dono) return 1000.0 - n;
    var nota = valor(p, b, eu);
    if (b.dono != Dono.neutro) nota += 8; // enfraquece um rival
    if (b.dono == Dono.jogador && nivel >= 3) nota += 6;
    final sobra = n - b.defesa;
    // Perigo de perder o que acabou de conquistar.
    if (nivel >= 2 && _perigoDepois(p, b, eu, sobra) > 0) nota -= valor(p, b, eu) * 0.5;
    // Perigo de deixar a origem com pouca gente.
    if (_perigo(p, a, eu, tropas: fica) > 0) {
      if (a.tipo == Tipo.castelo) {
        nota -= nivel >= 2 ? 200 : 40;
      } else if (nivel >= 2) {
        nota -= valor(p, a, eu) * 0.6;
      }
    }
    // Gasta menos tropas quando dá: prefere alvos baratos; e guarda tropas em casa quando sobra.
    nota -= b.defesa * 0.15;
    if (fica > 1) nota += 0.5;
    return nota;
  }

  /// Perigo para [b] depois de conquistado (com [tropas]), contando os vizinhos hostis exceto [eu].
  int _perigoDepois(Partida p, Terra b, Dono eu, int tropas) {
    var maior = 0;
    var soma = 0;
    for (final v in p.mapa.vizinhos(b.id)) {
      if (v.dono == eu || v.dono == Dono.neutro || v.dono == b.dono) continue;
      final forca = max(0, v.tropas + v.producao - 1);
      maior = max(maior, forca);
      soma += forca;
    }
    final ataque = nivel >= 3 ? soma : maior;
    return max(0, ataque - (tropas + b.bonusDefesa) + 1);
  }

  void _marchas(Partida p, Dono eu, Map<int, int> dist, List<(Acao, double)> opcoes) {
    for (final a in p.mapa.doDono(eu)) {
      if (a.cansada || a.podeEnviar == 0) continue;
      final daA = dist[a.id] ?? 99;
      for (final b in p.mapa.vizinhos(a.id)) {
        if (b.dono != eu) continue;
        final perigoB = _perigo(p, b, eu);
        final daB = dist[b.id] ?? 99;
        for (final metade in [false, true]) {
          final n = a.enviar(metade: metade);
          // Quem sai não pode deixar a casa em perigo.
          if (n == 0 || _perigo(p, a, eu, tropas: a.tropas - n) > 0) continue;
          if (perigoB > 0) {
            // Socorro: leva tropas a quem está em perigo (principalmente o castelo).
            final peso = b.tipo == Tipo.castelo ? 3.0 : 1.0;
            opcoes.add((Marchar(a.id, b.id, metade: metade), (8 + min(perigoB, n)) * peso - (metade ? 1 : 0)));
          } else if (daB < daA && (nivel >= 2 || daA >= 2)) {
            // Do interior para a fronteira (nível 1 só tira de quem está bem longe).
            opcoes.add((Marchar(a.id, b.id, metade: metade), 2 + n * 0.6));
          }
        }
      }
    }
  }

  void _treinos(Partida p, Dono eu, List<(Acao, double)> opcoes) {
    if (p.ouroDe(eu) < Partida.custoTreino) return;
    for (final t in p.mapa.doDono(eu)) {
      final perigo = _perigo(p, t, eu);
      if (perigo > 0) {
        final peso = t.tipo == Tipo.castelo ? 3.0 : 1.0;
        opcoes.add((Treinar(t.id), (15 + perigo) * peso));
        continue;
      }
      if (t.cansada) continue;
      // Treinar para conseguir conquistar o vizinho no mesmo turno.
      for (final b in p.mapa.vizinhos(t.id)) {
        if (b.dono == eu || t.podeEnviar > b.defesa) continue;
        final falta = b.defesa - t.podeEnviar + 1;
        final treinos = (falta / Partida.tropasTreino).ceil();
        if (treinos * Partida.custoTreino <= p.ouroDe(eu)) {
          final nota = valor(p, b, eu) * (nivel >= 2 ? 0.9 : 0.6) - treinos * 2;
          opcoes.add((Treinar(t.id), nota));
        }
      }
    }
    // Sem nada melhor, guarda o ouro no castelo (nível 1 gasta sempre que sobra muito).
    final castelo = p.mapa.castelo(eu);
    if (castelo != null && p.ouroDe(eu) >= Partida.custoTreino * 3) opcoes.add((Treinar(castelo.id), 1.5));
  }

  void _evolucoes(Partida p, Dono eu, List<(Acao, double)> opcoes) {
    if (nivel < 2) return;
    for (final t in p.mapa.doDono(eu)) {
      if (t.nivel >= Terra.nivelMaximo || p.ouroDe(eu) < Partida.custoEvoluir(t.nivel)) continue;
      if (_perigo(p, t, eu) > 0) continue;
      final nota = switch (t.tipo) {
        Tipo.fazenda => 7.0,
        Tipo.castelo => 5.0,
        Tipo.aldeia => 3.0,
      };
      opcoes.add((Evoluir(t.id), nota - (t.nivel - 1) * 2));
    }
  }
}
