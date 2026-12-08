// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TextosEn extends Textos {
  TextosEn([String locale = 'en']) : super(locale);

  @override
  String get nomeDoJogo => 'Reinos Max';

  @override
  String get logoReinos => 'REINOS';

  @override
  String get jogar => 'PLAY';

  @override
  String get fases => 'Levels';

  @override
  String get tesouro => 'Treasury';

  @override
  String get tesouroSub => 'Powers, chest and coins';

  @override
  String get comoJogar => 'How to play';

  @override
  String get ajustes => 'Settings';

  @override
  String get voltar => 'Back';

  @override
  String get fechar => 'Close';

  @override
  String get entendi => 'Got it!';

  @override
  String get anuncio => 'Ad';

  @override
  String get anuncioFalhou => 'The ad didn\'t load. Try again in a moment.';

  @override
  String faseN(int n) {
    return 'Level $n';
  }

  @override
  String get todasVencidas => 'All levels won!';

  @override
  String estrelasDe(int n, int total) {
    return '$n of $total stars';
  }

  @override
  String get idioma => 'Language';

  @override
  String get idiomaAutomatico => 'Device';

  @override
  String get vibracao => 'Vibration';

  @override
  String get reverTutorial => 'Replay the tutorial';

  @override
  String get tutorialVolta => 'Leo will explain everything again.';

  @override
  String get eraPedra => 'Stone Age';

  @override
  String get eraBronze => 'Bronze Age';

  @override
  String get eraMedieval => 'Middle Ages';

  @override
  String get eraImperial => 'Imperial Age';

  @override
  String get eraPedraTexto => 'Huts, spears and lots of courage. Here you learn the basics.';

  @override
  String get eraBronzeTexto =>
      'Welcome to the desert! The Red Kingdom got smarter: now it trains and guards its castle.';

  @override
  String get eraMedievalTexto => 'Castles with towers and walls! Soon a second kingdom will join the war.';

  @override
  String get eraImperialTexto => 'Snow has arrived and the maps are huge. Show you are the greatest emperor!';

  @override
  String get reinoAzul => 'Blue Kingdom';

  @override
  String get reinoVermelho => 'Red Kingdom';

  @override
  String get reinoLaranja => 'Orange Kingdom';

  @override
  String get neutro => 'Nobody';

  @override
  String get aldeia => 'Village';

  @override
  String get fazenda => 'Farm';

  @override
  String get castelo => 'Castle';

  @override
  String get poder => 'Power';

  @override
  String get pausa => 'Pause';

  @override
  String get continuar => 'Continue';

  @override
  String get recomecar => 'Restart level';

  @override
  String get sairDaFase => 'Back to levels';

  @override
  String turnoMeta(int turno, int meta) {
    return 'Turn $turno · 3 stars by turn $meta';
  }

  @override
  String vezDe(String reino) {
    return '$reino is playing…';
  }

  @override
  String reinoCaiu(String reino) {
    return 'The $reino castle has fallen!';
  }

  @override
  String get toqueNoSeu => 'Tap one of your (blue) lands to pick it.';

  @override
  String get toqueVizinho => 'Tap a neighbor. Green badge: you win. Red: you don\'t.';

  @override
  String get descansando => 'Already moved this turn: resting until next turn.';

  @override
  String infoSeu(String tipo, int nivel) {
    return '$tipo · level $nivel';
  }

  @override
  String get tropasPorTurno => 'troops per turn';

  @override
  String get ouroPorTurno => 'gold per turn';

  @override
  String get muralha => 'walls';

  @override
  String get defesa => 'defense';

  @override
  String get tropas => 'troops';

  @override
  String enviarTodas(int n) {
    return 'All\n$n';
  }

  @override
  String enviarMetade(int n) {
    return 'Half\n$n';
  }

  @override
  String treinar(int n) {
    return 'Train +$n';
  }

  @override
  String get evoluir => 'Upgrade';

  @override
  String get nivelMaximo => 'Max level';

  @override
  String get conselho => 'Advice';

  @override
  String get reforco => 'Reinforce';

  @override
  String get catapulta => 'Catapult';

  @override
  String get fimDoTurno => 'End turn';

  @override
  String get reforcoOnde => 'Reinforce: tap one of your lands.';

  @override
  String get catapultaOnde => 'Catapult: tap a land that isn\'t yours.';

  @override
  String conselhoAtacar(String alvo) {
    return 'Leo\'s advice: attack this $alvo!';
  }

  @override
  String conselhoMarchar(String alvo) {
    return 'Leo\'s advice: move troops to this $alvo.';
  }

  @override
  String get conselhoTreinar => 'Leo\'s advice: train troops here (Train button).';

  @override
  String get conselhoEvoluir => 'Leo\'s advice: upgrade this land (Upgrade button).';

  @override
  String get conselhoPassar => 'Leo\'s advice: all set! Tap End turn.';

  @override
  String get vitoria => 'VICTORY!';

  @override
  String get derrota => 'Your castle fell!';

  @override
  String get derrotaTexto => 'Don\'t give up: guard your castle better and try again.';

  @override
  String venceuEmTurnos(int turnos, int meta) {
    return 'Won in $turnos turns (3 stars by $meta)';
  }

  @override
  String get dobrarMoedas => 'Double coins';

  @override
  String get proximaFase => 'Next level';

  @override
  String get zerouOJogo => 'You conquered every age!';

  @override
  String get segundaChance => 'Second chance';

  @override
  String segundaChanceTexto(int n) {
    return 'back to the start of the turn with +$n troops';
  }

  @override
  String get tentarDeNovo => 'Try again';

  @override
  String get mapaDeFases => 'Level map';

  @override
  String get tutOlaTitulo => 'Hello, Your Majesty!';

  @override
  String get tutOlaTexto => 'I\'m Leo, your advisor. I\'ll teach you how to conquer lands. It\'s easy!';

  @override
  String get tutCasteloTitulo => 'This is your castle';

  @override
  String get tutCasteloTexto => 'Blue is your color. The number below is your troops: 10 soldiers ready!';

  @override
  String get tutPasso1 => 'Tap your castle.';

  @override
  String get tutPasso2 => 'Now tap the village. The green badge means you win!';

  @override
  String get tutPasso3 => 'Conquered! Tap End turn so the others can play.';

  @override
  String get tutTurnoTitulo => 'New turn!';

  @override
  String get tutTurnoTexto => 'Your lands got new troops. To win, conquer the red castle!';

  @override
  String get tutPasso4 => 'Tap your village…';

  @override
  String get tutPasso4b => '…and now the red castle!';

  @override
  String get novTreinarTitulo => 'Gold!';

  @override
  String novTreinarTexto(int tropas, int ouro) {
    return 'You earn gold every turn. Pick one of your lands and tap Train: +$tropas troops for $ouro gold.';
  }

  @override
  String get novConselhoTitulo => 'Not sure? Ask me!';

  @override
  String get novConselhoTexto => 'Tap Advice and I\'ll show you the best move.';

  @override
  String get novFazendasTitulo => 'Farms';

  @override
  String get novFazendasTexto => 'Farms don\'t make troops, but they give 3 gold per turn. Take farms to train more!';

  @override
  String get novEvoluirTitulo => 'Upgrade';

  @override
  String get novEvoluirTexto =>
      'Pick one of your lands and tap Upgrade. Each level gives +1 troop, +1 gold per turn and +1 wall.';

  @override
  String get novPoderesTitulo => 'Powers!';

  @override
  String novPoderesTexto(int n) {
    return 'Reinforce: +$n troops on one of your lands. Catapult: knocks out half of an enemy\'s troops. Here\'s 1 of each!';
  }

  @override
  String get novMetadeTitulo => 'All or half';

  @override
  String get novMetadeTexto => 'With a land picked, tap Half to send only half of the troops and keep guards at home.';

  @override
  String get novEspertoTitulo => 'Smarter enemy';

  @override
  String get novEspertoTexto =>
      'Now the enemy trains, guards its castle and attacks weak spots. Keep guards in your castle!';

  @override
  String get novDoisTitulo => 'Two enemies!';

  @override
  String get novDoisTexto => 'The Orange Kingdom wants the world too. They fight each other: take advantage!';

  @override
  String get novImperadorTitulo => 'The Emperor';

  @override
  String get novImperadorTexto => 'Top intelligence: he combines attacks and hunts your castle. Guard it well!';

  @override
  String get ajuda1Titulo => 'Your kingdom';

  @override
  String get ajuda1Texto =>
      'Blue is you. The number under each place is its troops. There are castles, villages and farms.';

  @override
  String get ajuda2Titulo => 'Attack';

  @override
  String get ajuda2Texto =>
      'Tap one of your lands, then a neighbor. More troops wins (castles get +2 walls). Green badge = victory.';

  @override
  String get ajuda3Titulo => 'Gold';

  @override
  String ajuda3Texto(int tropas, int ouro) {
    return 'You earn gold every turn. Train gives +$tropas troops for $ouro gold. Upgrade makes a place stronger (the little stars).';
  }

  @override
  String get ajuda4Titulo => 'End turn';

  @override
  String get ajuda4Texto =>
      'Each land acts once per turn (marched troops rest: zz). At the end of the turn everyone gets troops and the enemies play.';

  @override
  String get ajuda5Titulo => 'Winning';

  @override
  String get ajuda5Texto => 'Conquer the enemy castles. Win fast for 3 stars. Not sure? Tap Advice.';

  @override
  String get proximo => 'Next';

  @override
  String get vamosJogar => 'Let\'s go!';

  @override
  String get bauDoDia => 'Daily chest';

  @override
  String bauTexto(int n) {
    return 'Free once a day: $n coins and 1 Reinforce.';
  }

  @override
  String get abrir => 'Open';

  @override
  String get volteAmanha => 'Come back tomorrow';

  @override
  String get bauAberto => 'Chest opened! Come back tomorrow for another.';

  @override
  String reforcoTexto(int n) {
    return '+$n troops on one of your lands, right away.';
  }

  @override
  String get catapultaTexto => 'Knocks out half of an enemy\'s troops.';

  @override
  String get moedasGratis => 'Free coins';

  @override
  String moedasGratisTexto(int n) {
    return 'Watch an ad and get $n coins.';
  }

  @override
  String get assistir => 'Watch';

  @override
  String get gratis => 'Free';

  @override
  String get faltamMoedas => 'Not enough coins. Win levels or open the daily chest!';

  @override
  String get comprado => 'Bought!';
}
