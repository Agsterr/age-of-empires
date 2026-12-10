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
    Era.moderna => t.eraModerna,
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
    Era.moderna => t.eraModernaTexto,
  };
}

String nomeDaUnidade(Textos t, TipoUnidade u) => switch (u) {
  TipoUnidade.aldeao => t.aldeao,
  TipoUnidade.guerreiro => t.guerreiro,
  TipoUnidade.arqueiro => t.arqueiro,
  TipoUnidade.cavaleiro => t.cavaleiro,
  TipoUnidade.catapulta => t.catapulta,
  TipoUnidade.barco => t.barco,
  TipoUnidade.lobo => t.lobo,
  TipoUnidade.urso => t.urso,
  TipoUnidade.navio => t.navio,
  TipoUnidade.tanque => t.tanque,
};

String descricaoDaUnidade(Textos t, TipoUnidade u) => switch (u) {
  TipoUnidade.aldeao => t.descAldeao,
  TipoUnidade.guerreiro => t.descGuerreiro,
  TipoUnidade.arqueiro => t.descArqueiro,
  TipoUnidade.cavaleiro => t.descCavaleiro,
  TipoUnidade.catapulta => t.descCatapulta,
  TipoUnidade.barco => t.descBarco,
  TipoUnidade.lobo => t.descLobo,
  TipoUnidade.urso => t.descUrso,
  TipoUnidade.navio => t.descNavio,
  TipoUnidade.tanque => t.descTanque,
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
  TipoPredio.centroPesquisa => t.centroPesquisa,
  TipoPredio.centroBatalha => t.centroBatalha,
  TipoPredio.armadilha => t.armadilha,
  TipoPredio.buraco => t.buraco,
  TipoPredio.fogo => t.fogoArmadilha,
  TipoPredio.areia => t.areia,
  TipoPredio.quartelGeneral => t.quartelGeneral,
  TipoPredio.balista => t.balista,
  TipoPredio.poco => t.poco,
  TipoPredio.porto => t.porto,
  TipoPredio.eolica => t.eolica,
  TipoPredio.estacaoAgua => t.estacaoAgua,
  TipoPredio.usinaSolar => t.usinaSolar,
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
  TipoPredio.centroPesquisa => t.descCentroPesquisa,
  TipoPredio.centroBatalha => t.descCentroBatalha,
  TipoPredio.armadilha => t.descArmadilha,
  TipoPredio.buraco => t.descBuraco,
  TipoPredio.fogo => t.descFogo,
  TipoPredio.areia => t.descAreia,
  TipoPredio.quartelGeneral => t.descQuartelGeneral,
  TipoPredio.balista => t.descBalista,
  TipoPredio.poco => t.descPoco,
  TipoPredio.porto => t.descPorto,
  TipoPredio.eolica => t.descEolica,
  TipoPredio.estacaoAgua => t.descEstacaoAgua,
  TipoPredio.usinaSolar => t.descUsinaSolar,
};

String nomeDaTecnologia(Textos t, Tecnologia x) => switch (x) {
  Tecnologia.armas => t.tecArmas,
  Tecnologia.armaduras => t.tecArmaduras,
  Tecnologia.torres => t.tecTorres,
  Tecnologia.muros => t.tecMuros,
  Tecnologia.ferramentas => t.tecFerramentas,
  Tecnologia.agricultura => t.tecAgricultura,
  Tecnologia.mineracao => t.tecMineracao,
  Tecnologia.comercio => t.tecComercio,
  Tecnologia.engenharia => t.tecEngenharia,
  Tecnologia.treinamento => t.tecTreinamento,
  Tecnologia.disciplina => t.tecDisciplina,
  Tecnologia.marcha => t.tecMarcha,
  Tecnologia.balistica => t.tecBalistica,
};

String descricaoDaTecnologia(Textos t, Tecnologia x) => switch (x) {
  Tecnologia.armas => t.descTecArmas,
  Tecnologia.armaduras => t.descTecArmaduras,
  Tecnologia.torres => t.descTecTorres,
  Tecnologia.muros => t.descTecMuros,
  Tecnologia.ferramentas => t.descTecFerramentas,
  Tecnologia.agricultura => t.descTecAgricultura,
  Tecnologia.mineracao => t.descTecMineracao,
  Tecnologia.comercio => t.descTecComercio,
  Tecnologia.engenharia => t.descTecEngenharia,
  Tecnologia.treinamento => t.descTecTreinamento,
  Tecnologia.disciplina => t.descTecDisciplina,
  Tecnologia.marcha => t.descTecMarcha,
  Tecnologia.balistica => t.descTecBalistica,
};

IconData iconeDaTecnologia(Tecnologia x) => switch (x) {
  Tecnologia.armas => Icons.gavel_rounded,
  Tecnologia.armaduras => Icons.shield_rounded,
  Tecnologia.torres => Icons.fort_rounded,
  Tecnologia.muros => Icons.fence_rounded,
  Tecnologia.ferramentas => Icons.handyman_rounded,
  Tecnologia.agricultura => Icons.agriculture_rounded,
  Tecnologia.mineracao => Icons.diamond_rounded,
  Tecnologia.comercio => Icons.storefront_rounded,
  Tecnologia.engenharia => Icons.architecture_rounded,
  Tecnologia.treinamento => Icons.military_tech_rounded,
  Tecnologia.disciplina => Icons.workspace_premium_rounded,
  Tecnologia.marcha => Icons.directions_run_rounded,
  Tecnologia.balistica => Icons.gps_fixed_rounded,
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
  Conselho.incendio => t.cIncendio,
  Conselho.obraParada => t.cObraParada,
  Conselho.aldeoesParados => t.cAldeoesParados,
  Conselho.domar => t.cDomar,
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
  Conselho.energia => t.cEnergia,
  Conselho.agua => t.cAgua,
  Conselho.antitanque => t.cAntitanque,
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
