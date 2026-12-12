import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'progresso.dart';

/// Efeitos sonoros (arquivos em `assets/sons`, gerados por `tool/gerar_sons.dart`).
enum Efeito {
  clique('clique'),
  construir('construir'),
  moeda('moeda'),
  treinar('treinar'),
  espada('espada'),
  flecha('flecha'),
  catapulta('catapulta'),
  canhao('canhao'),
  vitoria('vitoria'),
  derrota('derrota'),
  terraNova('terra_nova'),
  conquista('conquista'),
  alerta('alerta');

  const Efeito(this.arquivo);
  final String arquivo;
}

/// Sons do jogo. Nos testes e no que não tem áudio, vale a versão muda.
abstract class Som {
  const Som();

  /// Toca um efeito (respeita a opção "Sons" do jogador).
  void tocar(Efeito e);

  /// Liga ou desliga a música de fundo (respeita a opção "Música").
  void musica(bool tocando);

  /// Pausa/retoma tudo quando o app vai para o fundo.
  void pausar(bool pausado);
}

/// Som dos botões (que não têm acesso aos serviços). O `main` troca pelo som de verdade.
Som somDosBotoes = const SomMudo();

class SomMudo extends Som {
  const SomMudo();
  @override
  void tocar(Efeito e) {}
  @override
  void musica(bool tocando) {}
  @override
  void pausar(bool pausado) {}
}

/// Registra o que foi pedido (para os testes conferirem).
class SomGravador extends Som {
  final tocados = <Efeito>[];
  bool musicaTocando = false;
  @override
  void tocar(Efeito e) => tocados.add(e);
  @override
  void musica(bool tocando) => musicaTocando = tocando;
  @override
  void pausar(bool pausado) {}
}

/// Som de verdade, com `audioplayers`: vários tocadores de baixa latência em rodízio, para os
/// efeitos poderem se sobrepor sem travar, e um tocador à parte para a música em laço.
class SomReal extends Som {
  SomReal(this._progresso) {
    for (var i = 0; i < _vozes; i++) {
      _tocadores.add(AudioPlayer()..setPlayerMode(PlayerMode.lowLatency));
    }
    _fundo = AudioPlayer()
      ..setReleaseMode(ReleaseMode.loop)
      ..setVolume(0.35);
  }

  static const _vozes = 6;
  static const _intervalo = Duration(milliseconds: 90);

  final Progresso _progresso;
  final _tocadores = <AudioPlayer>[];
  late final AudioPlayer _fundo;
  final _ultimo = <Efeito, DateTime>{};
  var _proximo = 0;
  var _querMusica = false;
  var _pausado = false;

  @override
  void tocar(Efeito e) {
    if (!_progresso.som || _pausado) return;
    // Evita rajadas do mesmo som (uma batalha dispara dezenas por segundo).
    final agora = DateTime.now();
    final antes = _ultimo[e];
    if (antes != null && agora.difference(antes) < _intervalo) return;
    _ultimo[e] = agora;
    final t = _tocadores[_proximo];
    _proximo = (_proximo + 1) % _tocadores.length;
    _seguro(() => t.play(AssetSource('sons/${e.arquivo}.wav'), volume: 0.8));
  }

  @override
  void musica(bool tocando) {
    _querMusica = tocando;
    _aplicarMusica();
  }

  @override
  void pausar(bool pausado) {
    _pausado = pausado;
    _aplicarMusica();
  }

  Future<void> _aplicarMusica() async {
    final deve = _querMusica && _progresso.musica && !_pausado;
    await _seguro(() async {
      if (deve) {
        if (_fundo.state != PlayerState.playing) await _fundo.play(AssetSource('sons/musica.wav'));
      } else if (_fundo.state == PlayerState.playing) {
        await _fundo.pause();
      }
    });
  }

  /// Som nunca pode derrubar o jogo: falha de áudio é ignorada.
  Future<void> _seguro(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      debugPrint('Som indisponível: $e');
    }
  }
}
