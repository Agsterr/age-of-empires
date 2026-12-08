import 'package:material_ui/material_ui.dart';

import '../jogo/fases.dart';
import '../jogo/mapa.dart';
import '../l10n/l10n.dart';

/// Nomes que dependem do idioma (reinos, eras, tipos de território).
Map<Dono, String> nomesDosReinos(BuildContext context) {
  final t = context.t;
  return {
    Dono.jogador: t.reinoAzul,
    Dono.vermelho: t.reinoVermelho,
    Dono.laranja: t.reinoLaranja,
    Dono.neutro: t.neutro,
  };
}

String nomeDaEra(BuildContext context, Era era) {
  final t = context.t;
  return switch (era) {
    Era.pedra => t.eraPedra,
    Era.bronze => t.eraBronze,
    Era.medieval => t.eraMedieval,
    Era.imperial => t.eraImperial,
  };
}

String textoDaEra(BuildContext context, Era era) {
  final t = context.t;
  return switch (era) {
    Era.pedra => t.eraPedraTexto,
    Era.bronze => t.eraBronzeTexto,
    Era.medieval => t.eraMedievalTexto,
    Era.imperial => t.eraImperialTexto,
  };
}

String nomeDoTipo(BuildContext context, Tipo tipo) {
  final t = context.t;
  return switch (tipo) {
    Tipo.aldeia => t.aldeia,
    Tipo.fazenda => t.fazenda,
    Tipo.castelo => t.castelo,
  };
}

IconData iconeDoTipo(Tipo tipo) => switch (tipo) {
  Tipo.aldeia => Icons.cottage_rounded,
  Tipo.fazenda => Icons.agriculture_rounded,
  Tipo.castelo => Icons.castle_rounded,
};
