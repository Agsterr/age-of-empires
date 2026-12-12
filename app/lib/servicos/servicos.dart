import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'anuncios.dart';
import 'progresso.dart';
import 'som.dart';

/// O que as telas precisam do "mundo lá fora". Passado pelo construtor.
class Servicos {
  Servicos({
    required this.progresso,
    required this.anuncios,
    Random? sorte,
    this.hoje = _agora,
    this.mostrarDicas = true,
    this.ritmo = const Duration(milliseconds: 520),
    this.som = const SomMudo(),
  }) : sorte = sorte ?? Random(),
       idioma = ValueNotifier(progresso.idioma == null ? null : Locale(progresso.idioma!));

  final Progresso progresso;
  final Anuncios anuncios;

  /// Sorteios da inteligência inimiga (fixo nos testes).
  final Random sorte;

  /// Relógio injetável (baú do dia).
  final DateTime Function() hoje;

  /// Tutorial e dicas de primeira vez (desligados na maioria dos testes de tela).
  final bool mostrarDicas;

  /// Duração de cada marcha dos inimigos, para o jogador acompanhar. Zero nos testes.
  final Duration ritmo;

  /// Efeitos e música (mudo nos testes).
  final Som som;

  /// Idioma do jogo (`null` = o do aparelho). O app se redesenha quando muda.
  final ValueNotifier<Locale?> idioma;

  Future<void> trocarIdioma(String? codigo) async {
    await progresso.setIdioma(codigo);
    idioma.value = codigo == null ? null : Locale(codigo);
  }

  int get diaDeHoje {
    final d = hoje();
    return d.year * 10000 + d.month * 100 + d.day;
  }

  static DateTime _agora() => DateTime.now();
}
