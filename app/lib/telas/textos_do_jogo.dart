import 'package:material_ui/material_ui.dart';

import '../jogo/comandante.dart';
import '../jogo/fases.dart';
import '../jogo/mundo.dart';
import '../l10n/l10n.dart';

/// Nomes que dependem do idioma (eras, unidades, prédios, recursos, conselhos do Leo).
String nomeDaEra(BuildContext context, Era era) {
  final t = context.t;
  return switch (era) {
    Era.pedra => t.eraPedra,
    Era.bronze => t.eraBronze,
    Era.medieval => t.eraMedieval,
    Era.imperial => t.eraImperial,
    Era.ouro => t.eraOuro,
    Era.lendaria => t.eraLendaria,
  };
}

String textoDaEra(BuildContext context, Era era) {
  final t = context.t;
  return switch (era) {
    Era.pedra => t.eraPedraTexto,
    Era.bronze => t.eraBronzeTexto,
    Era.medieval => t.eraMedievalTexto,
    Era.imperial => t.eraImperialTexto,
    Era.ouro => t.eraOuroTexto,
    Era.lendaria => t.eraLendariaTexto,
  };
}

String nomeDaUnidade(Textos t, TipoUnidade u) => switch (u) {
  TipoUnidade.aldeao => t.aldeao,
  TipoUnidade.guerreiro => t.guerreiro,
  TipoUnidade.arqueiro => t.arqueiro,
  TipoUnidade.cavaleiro => t.cavaleiro,
  TipoUnidade.catapulta => t.catapulta,
};

String descricaoDaUnidade(Textos t, TipoUnidade u) => switch (u) {
  TipoUnidade.aldeao => t.descAldeao,
  TipoUnidade.guerreiro => t.descGuerreiro,
  TipoUnidade.arqueiro => t.descArqueiro,
  TipoUnidade.cavaleiro => t.descCavaleiro,
  TipoUnidade.catapulta => t.descCatapulta,
};

String nomeDoPredio(Textos t, TipoPredio p) => switch (p) {
  TipoPredio.centro => t.centro,
  TipoPredio.casa => t.casa,
  TipoPredio.fazenda => t.fazenda,
  TipoPredio.quartel => t.quartel,
  TipoPredio.torre => t.torre,
  TipoPredio.viveiro => t.viveiro,
  TipoPredio.mina => t.mina,
  TipoPredio.mercado => t.mercado,
  TipoPredio.muro => t.muro,
  TipoPredio.ferraria => t.ferraria,
  TipoPredio.madeireira => t.madeireira,
};

String descricaoDoPredio(Textos t, TipoPredio p) => switch (p) {
  TipoPredio.centro => t.descCentro,
  TipoPredio.casa => t.descCasa,
  TipoPredio.fazenda => t.descFazenda,
  TipoPredio.quartel => t.descQuartel,
  TipoPredio.torre => t.descTorre,
  TipoPredio.viveiro => t.descViveiro,
  TipoPredio.mina => t.descMina,
  TipoPredio.mercado => t.descMercado,
  TipoPredio.muro => t.descMuro,
  TipoPredio.ferraria => t.descFerraria,
  TipoPredio.madeireira => t.descMadeireira,
};

String nomeDaTecnologia(Textos t, Tecnologia x) => switch (x) {
  Tecnologia.armas => t.tecArmas,
  Tecnologia.armaduras => t.tecArmaduras,
  Tecnologia.torres => t.tecTorres,
  Tecnologia.muros => t.tecMuros,
  Tecnologia.ferramentas => t.tecFerramentas,
};

String descricaoDaTecnologia(Textos t, Tecnologia x) => switch (x) {
  Tecnologia.armas => t.descTecArmas,
  Tecnologia.armaduras => t.descTecArmaduras,
  Tecnologia.torres => t.descTecTorres,
  Tecnologia.muros => t.descTecMuros,
  Tecnologia.ferramentas => t.descTecFerramentas,
};

IconData iconeDaTecnologia(Tecnologia x) => switch (x) {
  Tecnologia.armas => Icons.gavel_rounded,
  Tecnologia.armaduras => Icons.shield_rounded,
  Tecnologia.torres => Icons.fort_rounded,
  Tecnologia.muros => Icons.fence_rounded,
  Tecnologia.ferramentas => Icons.handyman_rounded,
};

/// Posto da tropa pela experiência (0 a 3 estrelas).
String nomeDoNivel(Textos t, int nivel) => switch (nivel) {
  <= 0 => t.rankRecruta,
  1 => t.rankVeterano,
  2 => t.rankElite,
  _ => t.rankHeroi,
};

String nomeDoRecurso(Textos t, Recurso r) => switch (r) {
  Recurso.comida => t.comida,
  Recurso.madeira => t.madeira,
  Recurso.ouro => t.ouro,
};

String textoDoConselho(Textos t, Conselho c) => switch (c) {
  Conselho.defender => t.cDefender,
  Conselho.obraParada => t.cObraParada,
  Conselho.aldeoesParados => t.cAldeoesParados,
  Conselho.casa => t.cCasa,
  Conselho.aldeao => t.cAldeao,
  Conselho.quartel => t.cQuartel,
  Conselho.fazenda => t.cFazenda,
  Conselho.madeireira => t.cMadeireira,
  Conselho.viveiro => t.cViveiro,
  Conselho.vender => t.cVender,
  Conselho.ferraria => t.cFerraria,
  Conselho.pesquisar => t.cPesquisar,
  Conselho.ouro => t.cOuro,
  Conselho.treinar => t.cTreinar,
  Conselho.atacar => t.cAtacar,
  Conselho.juntar => t.cJuntar,
  Conselho.tudoCerto => t.cTudoCerto,
};

/// Primeira fase em que a unidade aparece (para o cadeado "libera na fase N").
int faseQueLibera(TipoUnidade u) =>
    todasAsFases.firstWhere((f) => f.unidades.contains(u), orElse: () => todasAsFases.last).numero;

int faseQueLiberaPredio(TipoPredio p) =>
    todasAsFases.firstWhere((f) => f.predios.contains(p), orElse: () => todasAsFases.last).numero;

String tempoEmTexto(double segundos) {
  final s = segundos.round();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}
