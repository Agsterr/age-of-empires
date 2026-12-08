// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class TextosPt extends Textos {
  TextosPt([String locale = 'pt']) : super(locale);

  @override
  String get nomeDoJogo => 'Reinos Max';

  @override
  String get logoReinos => 'REINOS';

  @override
  String get jogar => 'JOGAR';

  @override
  String get fases => 'Fases';

  @override
  String get tesouro => 'Tesouro';

  @override
  String get tesouroSub => 'Poderes, baú e moedas';

  @override
  String get comoJogar => 'Como jogar';

  @override
  String get ajustes => 'Ajustes';

  @override
  String get voltar => 'Voltar';

  @override
  String get fechar => 'Fechar';

  @override
  String get entendi => 'Entendi!';

  @override
  String get anuncio => 'Anúncio';

  @override
  String get anuncioFalhou => 'O anúncio não carregou. Tente de novo daqui a pouco.';

  @override
  String faseN(int n) {
    return 'Fase $n';
  }

  @override
  String get todasVencidas => 'Todas as fases vencidas!';

  @override
  String estrelasDe(int n, int total) {
    return '$n de $total estrelas';
  }

  @override
  String get idioma => 'Idioma';

  @override
  String get idiomaAutomatico => 'Do aparelho';

  @override
  String get vibracao => 'Vibração';

  @override
  String get reverTutorial => 'Rever o tutorial';

  @override
  String get tutorialVolta => 'O Leo vai explicar tudo de novo.';

  @override
  String get eraPedra => 'Idade da Pedra';

  @override
  String get eraBronze => 'Idade do Bronze';

  @override
  String get eraMedieval => 'Idade Média';

  @override
  String get eraImperial => 'Era Imperial';

  @override
  String get eraPedraTexto => 'Cabanas, lanças e muita coragem. Aqui você aprende o básico.';

  @override
  String get eraBronzeTexto =>
      'Bem-vindo ao deserto! O Reino Vermelho ficou mais esperto: agora ele treina e protege o castelo.';

  @override
  String get eraMedievalTexto => 'Castelos com torres e muralhas! Logo um segundo reino vai entrar na guerra.';

  @override
  String get eraImperialTexto => 'A neve chegou e os mapas são enormes. Mostre que você é o maior imperador!';

  @override
  String get reinoAzul => 'Reino Azul';

  @override
  String get reinoVermelho => 'Reino Vermelho';

  @override
  String get reinoLaranja => 'Reino Laranja';

  @override
  String get neutro => 'Ninguém';

  @override
  String get aldeia => 'Aldeia';

  @override
  String get fazenda => 'Fazenda';

  @override
  String get castelo => 'Castelo';

  @override
  String get poder => 'Poder';

  @override
  String get pausa => 'Pausa';

  @override
  String get continuar => 'Continuar';

  @override
  String get recomecar => 'Recomeçar a fase';

  @override
  String get sairDaFase => 'Sair para as fases';

  @override
  String turnoMeta(int turno, int meta) {
    return 'Turno $turno · 3 estrelas até o $meta';
  }

  @override
  String vezDe(String reino) {
    return 'Vez do $reino…';
  }

  @override
  String reinoCaiu(String reino) {
    return 'O castelo do $reino caiu!';
  }

  @override
  String get toqueNoSeu => 'Toque num território seu (azul) para escolher.';

  @override
  String get toqueVizinho => 'Toque num vizinho. Selo verde: você vence. Vermelho: não vence.';

  @override
  String get descansando => 'Já agiu neste turno: descansa até o próximo.';

  @override
  String infoSeu(String tipo, int nivel) {
    return '$tipo · nível $nivel';
  }

  @override
  String get tropasPorTurno => 'tropas por turno';

  @override
  String get ouroPorTurno => 'ouro por turno';

  @override
  String get muralha => 'de muralha';

  @override
  String get defesa => 'de defesa';

  @override
  String get tropas => 'tropas';

  @override
  String enviarTodas(int n) {
    return 'Todas\n$n';
  }

  @override
  String enviarMetade(int n) {
    return 'Metade\n$n';
  }

  @override
  String treinar(int n) {
    return 'Treinar +$n';
  }

  @override
  String get evoluir => 'Evoluir';

  @override
  String get nivelMaximo => 'Nível máx.';

  @override
  String get conselho => 'Conselho';

  @override
  String get reforco => 'Reforço';

  @override
  String get catapulta => 'Catapulta';

  @override
  String get fimDoTurno => 'Fim do turno';

  @override
  String get reforcoOnde => 'Reforço: toque num território seu.';

  @override
  String get catapultaOnde => 'Catapulta: toque num território que não é seu.';

  @override
  String conselhoAtacar(String alvo) {
    return 'Conselho do Leo: ataque esta $alvo!';
  }

  @override
  String conselhoMarchar(String alvo) {
    return 'Conselho do Leo: leve tropas para esta $alvo.';
  }

  @override
  String get conselhoTreinar => 'Conselho do Leo: treine tropas aqui (botão Treinar).';

  @override
  String get conselhoEvoluir => 'Conselho do Leo: evolua este território (botão Evoluir).';

  @override
  String get conselhoPassar => 'Conselho do Leo: tudo pronto! Toque em Fim do turno.';

  @override
  String get vitoria => 'VITÓRIA!';

  @override
  String get derrota => 'O castelo caiu!';

  @override
  String get derrotaTexto => 'Não desanime: proteja melhor o seu castelo e tente de novo.';

  @override
  String venceuEmTurnos(int turnos, int meta) {
    return 'Venceu em $turnos turnos (3 estrelas até $meta)';
  }

  @override
  String get dobrarMoedas => 'Dobrar moedas';

  @override
  String get proximaFase => 'Próxima fase';

  @override
  String get zerouOJogo => 'Você conquistou todas as eras!';

  @override
  String get segundaChance => 'Segunda chance';

  @override
  String segundaChanceTexto(int n) {
    return 'volta ao começo do turno com +$n tropas';
  }

  @override
  String get tentarDeNovo => 'Tentar de novo';

  @override
  String get mapaDeFases => 'Mapa de fases';

  @override
  String get tutOlaTitulo => 'Olá, Majestade!';

  @override
  String get tutOlaTexto => 'Eu sou o Leo, seu conselheiro. Vou te ensinar a conquistar terras. É fácil!';

  @override
  String get tutCasteloTitulo => 'Este é o seu castelo';

  @override
  String get tutCasteloTexto => 'Azul é a sua cor. O número embaixo são as suas tropas: 10 soldados prontos!';

  @override
  String get tutPasso1 => 'Toque no seu castelo.';

  @override
  String get tutPasso2 => 'Agora toque na aldeia. O selo verde quer dizer que você vence!';

  @override
  String get tutPasso3 => 'Conquistou! Toque em Fim do turno para os outros jogarem.';

  @override
  String get tutTurnoTitulo => 'Novo turno!';

  @override
  String get tutTurnoTexto => 'Seus territórios ganharam tropas novas. Para vencer, conquiste o castelo vermelho!';

  @override
  String get tutPasso4 => 'Toque na sua aldeia…';

  @override
  String get tutPasso4b => '…e agora no castelo vermelho!';

  @override
  String get novTreinarTitulo => 'Ouro!';

  @override
  String novTreinarTexto(int tropas, int ouro) {
    return 'Todo turno você ganha ouro. Escolha um território seu e toque em Treinar: +$tropas tropas por $ouro de ouro.';
  }

  @override
  String get novConselhoTitulo => 'Na dúvida, me chame!';

  @override
  String get novConselhoTexto => 'Toque em Conselho e eu mostro a melhor jogada.';

  @override
  String get novFazendasTitulo => 'Fazendas';

  @override
  String get novFazendasTexto =>
      'Fazendas não fazem tropas, mas dão 3 de ouro por turno. Conquiste fazendas para treinar mais!';

  @override
  String get novEvoluirTitulo => 'Evoluir';

  @override
  String get novEvoluirTexto =>
      'Escolha um território seu e toque em Evoluir. Cada nível dá +1 tropa, +1 ouro por turno e +1 de muralha.';

  @override
  String get novPoderesTitulo => 'Poderes!';

  @override
  String novPoderesTexto(int n) {
    return 'Reforço: +$n tropas num território seu. Catapulta: derruba metade das tropas de um inimigo. Ganhe 1 de cada!';
  }

  @override
  String get novMetadeTitulo => 'Todas ou metade';

  @override
  String get novMetadeTexto =>
      'Com um território escolhido, toque em Metade para mandar só metade das tropas e deixar guarda em casa.';

  @override
  String get novEspertoTitulo => 'Inimigo mais esperto';

  @override
  String get novEspertoTexto =>
      'Agora o inimigo treina, protege o castelo e ataca o que estiver fraco. Deixe guarda no seu castelo!';

  @override
  String get novDoisTitulo => 'Dois inimigos!';

  @override
  String get novDoisTexto => 'O Reino Laranja também quer o mundo. Eles brigam entre si: aproveite!';

  @override
  String get novImperadorTitulo => 'O Imperador';

  @override
  String get novImperadorTexto => 'Inteligência máxima: ele junta vários ataques e caça o seu castelo. Proteja-o bem!';

  @override
  String get ajuda1Titulo => 'Seu reino';

  @override
  String get ajuda1Texto =>
      'Azul é você. O número embaixo de cada lugar são as tropas. Há castelos, aldeias e fazendas.';

  @override
  String get ajuda2Titulo => 'Atacar';

  @override
  String get ajuda2Texto =>
      'Toque num território seu e depois num vizinho. Vence quem tem mais tropas (o castelo tem +2 de muralha). Selo verde = vitória.';

  @override
  String get ajuda3Titulo => 'Ouro';

  @override
  String ajuda3Texto(int tropas, int ouro) {
    return 'Todo turno você ganha ouro. Treinar dá +$tropas tropas por $ouro de ouro. Evoluir deixa o lugar mais forte (as estrelinhas).';
  }

  @override
  String get ajuda4Titulo => 'Fim do turno';

  @override
  String get ajuda4Texto =>
      'Cada território age uma vez por turno (quem marchou descansa: zz). No fim do turno todos ganham tropas e os inimigos jogam.';

  @override
  String get ajuda5Titulo => 'Vencer';

  @override
  String get ajuda5Texto =>
      'Conquiste os castelos inimigos. Vença rápido para ganhar 3 estrelas. Na dúvida, toque em Conselho.';

  @override
  String get proximo => 'Próximo';

  @override
  String get vamosJogar => 'Vamos lá!';

  @override
  String get bauDoDia => 'Baú do dia';

  @override
  String bauTexto(int n) {
    return 'Grátis uma vez por dia: $n moedas e 1 Reforço.';
  }

  @override
  String get abrir => 'Abrir';

  @override
  String get volteAmanha => 'Volte amanhã';

  @override
  String get bauAberto => 'Baú aberto! Volte amanhã para outro.';

  @override
  String reforcoTexto(int n) {
    return '+$n tropas num território seu, na hora.';
  }

  @override
  String get catapultaTexto => 'Derruba metade das tropas de um inimigo.';

  @override
  String get moedasGratis => 'Moedas grátis';

  @override
  String moedasGratisTexto(int n) {
    return 'Assista a um anúncio e ganhe $n moedas.';
  }

  @override
  String get assistir => 'Assistir';

  @override
  String get gratis => 'Grátis';

  @override
  String get faltamMoedas => 'Faltam moedas. Vença fases ou abra o baú do dia!';

  @override
  String get comprado => 'Comprado!';
}
