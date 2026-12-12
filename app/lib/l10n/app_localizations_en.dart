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
  String get tesouro => 'Treasure';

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
  String get anuncioFalhou => 'The ad did not load. Try again in a moment.';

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
  String get sons => 'Sounds';

  @override
  String get fatoColheita => 'Bumper harvest! Food arrived for the kingdom.';

  @override
  String get fatoLenhadores => 'Friendly lumberjacks left wood in your village.';

  @override
  String get fatoMercador => 'A travelling merchant paid his toll in gold.';

  @override
  String get fatoRefugiados => 'Refugees arrived and became your villagers!';

  @override
  String get musica => 'Music';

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
  String get eraPedraTexto =>
      'Huts, spears and lots of courage. Here you learn the basics: villagers, houses and warriors.';

  @override
  String get eraBronzeTexto => 'Welcome to the desert! Knights have arrived: fast and strong against archers.';

  @override
  String get eraMedievalTexto => 'Castles, catapults and two enemy kingdoms at once. Take good care of your town!';

  @override
  String get eraImperialTexto =>
      'Snow has come and the enemies are smarter than ever. Show you are the greatest emperor!';

  @override
  String get pausa => 'Pause';

  @override
  String get continuar => 'Continue';

  @override
  String get recomecar => 'Restart level';

  @override
  String get sairDaFase => 'Back to levels';

  @override
  String get comida => 'Food';

  @override
  String get madeira => 'Wood';

  @override
  String get ouro => 'Gold';

  @override
  String get populacao => 'Population';

  @override
  String get aldeoes => 'Villagers (tap + to send more)';

  @override
  String parados(int n) {
    return '$n idle!';
  }

  @override
  String get aldeao => 'Villager';

  @override
  String get guerreiro => 'Warrior';

  @override
  String get arqueiro => 'Archer';

  @override
  String get cavaleiro => 'Knight';

  @override
  String get catapulta => 'Catapult';

  @override
  String get descAldeao => 'Gathers resources and builds.';

  @override
  String get descGuerreiro => 'Fights up close. Strong against knights.';

  @override
  String get descArqueiro => 'Shoots from afar. Strong against warriors.';

  @override
  String get descCavaleiro => 'Fast. Strong against archers and catapults.';

  @override
  String get descCatapulta => 'Knocks down buildings from afar.';

  @override
  String get centro => 'Town Center';

  @override
  String get casa => 'House';

  @override
  String get fazenda => 'Farm';

  @override
  String get quartel => 'Barracks';

  @override
  String get torre => 'Tower';

  @override
  String get descCentro => 'Makes villagers and stores resources. Shoots arrows at enemies.';

  @override
  String get descCasa => '+5 population.';

  @override
  String get descFazenda => 'Food that never runs out (1 villager works it).';

  @override
  String get descQuartel => 'Trains soldiers.';

  @override
  String get descTorre => 'Shoots arrows at enemies that come close.';

  @override
  String get doInimigo => 'Enemy. Tap Attack to send your army.';

  @override
  String construindo(int p) {
    return 'Building… $p%';
  }

  @override
  String get construir => 'Build';

  @override
  String get atacar => 'Attack!';

  @override
  String get defender => 'Go home';

  @override
  String get exercito => 'Army';

  @override
  String get cancelar => 'Cancel';

  @override
  String get escolhaPredio => 'Choose what to build.';

  @override
  String get colocarOnde => 'Tap the map where you want to build, or use the glowing spot.';

  @override
  String get lugarSugerido => 'Use the glowing spot';

  @override
  String get aquiNao => 'Not here: pick a free spot near your town.';

  @override
  String get faltaRecurso => 'Not enough resources. Send more villagers to gather!';

  @override
  String get populacaoCheia => 'Population full: build a house!';

  @override
  String liberaNaFase(int n) {
    return 'Unlocks at level $n.';
  }

  @override
  String get semSoldados => 'You have no soldiers yet. Build barracks and train!';

  @override
  String get semAldeao => 'No villager available.';

  @override
  String semFonte(String recurso) {
    return 'No $recurso nearby.';
  }

  @override
  String selecionados(int n) {
    return '$n selected';
  }

  @override
  String get dicaAldeaoSelecionado => 'Tap a tree, berries, mine or building site to send them.';

  @override
  String get dicaSoldadoSelecionado => 'Tap the map to move or an enemy to attack.';

  @override
  String get velocidade => 'Speed';

  @override
  String get fazer => 'Do it';

  @override
  String get reforco => 'Reinforce';

  @override
  String get carroca => 'Wagon';

  @override
  String get objDestruir => 'Destroy the enemy Town Center';

  @override
  String objSobreviver(int atual, int total, int seg) {
    return 'Waves $atual/$total · next in ${seg}s';
  }

  @override
  String get objUltimaOnda => 'Defeat the last wave!';

  @override
  String objJuntar(String lista) {
    return 'Gather: $lista';
  }

  @override
  String get cDefender => 'Enemies in your town! Tap here to defend.';

  @override
  String get cObraParada => 'A building site has nobody. Send a villager.';

  @override
  String get cAldeoesParados => 'A villager is idle! Put them to work.';

  @override
  String get cCasa => 'Population almost full: build a house.';

  @override
  String get cAldeao => 'Make more villagers: more villagers, more resources.';

  @override
  String get cQuartel => 'Build barracks to train soldiers.';

  @override
  String get cFazenda => 'Food ran out nearby: build a farm.';

  @override
  String get cOuro => 'Send villagers to the gold mine.';

  @override
  String get cTreinar => 'Train soldiers at the barracks.';

  @override
  String get cAtacar => 'Your army is strong: time to attack!';

  @override
  String get cJuntar => 'Send more villagers to gather what is missing.';

  @override
  String get cTudoCerto => 'All good! Keep it up.';

  @override
  String get vitoria => 'VICTORY!';

  @override
  String get derrota => 'Your town fell!';

  @override
  String get derrotaTexto => 'Don\'t give up: train soldiers earlier and protect your Town Center.';

  @override
  String venceuEm(String tempo, String meta) {
    return 'Won in $tempo (3 stars up to $meta)';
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
  String get segundaChanceTexto => 'your town comes back, with 3 soldiers';

  @override
  String get tentarDeNovo => 'Try again';

  @override
  String get mapaDeFases => 'Level map';

  @override
  String get tutOlaTitulo => 'Hello, Your Majesty!';

  @override
  String get tutOlaTexto =>
      'I am Leo, your advisor. I will teach you to build a town, raise an army and knock down the enemy castle. It\'s easy!';

  @override
  String get tut1 => 'This is your Town Center. Tap it!';

  @override
  String get tut2 => 'Tap Villager to make one more (costs food).';

  @override
  String get tut3 => 'Now tap a tree: a villager will chop wood.';

  @override
  String get tut4 => 'Tap the red berries: a villager will gather food.';

  @override
  String get tut5 => 'Houses let your town grow. Tap Build and choose House.';

  @override
  String get tut6 => 'Now Barracks, to train soldiers: Build, then Barracks.';

  @override
  String get tut7 => 'When the barracks are ready, tap them.';

  @override
  String get tut8 => 'Train 4 warriors (tap Warrior 4 times).';

  @override
  String get tut9 => 'Army ready! Tap Attack!';

  @override
  String get tut10 => 'Your warriors will knock down the red castle. Go!';

  @override
  String get novFazendaTitulo => 'Farms';

  @override
  String get novFazendaTexto => 'Berries run out. Build farms: they give food forever!';

  @override
  String get novJuntarTitulo => 'Mission: gather';

  @override
  String get novJuntarTexto =>
      'In this level you win by gathering the resources shown at the top. Put lots of villagers to work!';

  @override
  String get novTorreTitulo => 'Towers';

  @override
  String get novTorreTexto => 'Towers shoot arrows at enemies by themselves. Build them near your town.';

  @override
  String get novSobreviverTitulo => 'Mission: hold on';

  @override
  String get novSobreviverTexto =>
      'Waves of enemies will come from the top of the map. Train soldiers and hold them all off!';

  @override
  String get novArqueiroTitulo => 'Archers';

  @override
  String get novArqueiroTexto => 'Archers shoot from afar and beat warriors. They need wood and gold.';

  @override
  String get novCavaleiroTitulo => 'Knights';

  @override
  String get novCavaleiroTexto => 'Knights are fast and strong against archers. Warriors are good against them.';

  @override
  String get novCatapultaTitulo => 'Catapults';

  @override
  String get novCatapultaTexto => 'Catapults knock down buildings from afar. Protect them from knights!';

  @override
  String get novDoisInimigosTitulo => 'Two enemies!';

  @override
  String get novDoisInimigosTexto =>
      'The Orange Kingdom wants your town too. The map got bigger: drag your finger to move around it. Destroy both Town Centers!';

  @override
  String get novImperadorTitulo => 'The Emperor';

  @override
  String get novImperadorTexto => 'Maximum intelligence: he attacks early with mixed armies. Defend well!';

  @override
  String get novPoderesTitulo => 'Powers!';

  @override
  String get novPoderesTexto =>
      'Reinforce: 3 soldiers appear in your town. Wagon: +100 of each resource. You got 1 of each!';

  @override
  String get ajuda1Titulo => 'Villagers';

  @override
  String get ajuda1Texto =>
      'Villagers gather food (berries and farms), wood (trees) and gold (mines). Tap a resource and a villager goes for it.';

  @override
  String get ajuda2Titulo => 'Build';

  @override
  String get ajuda2Texto =>
      'Tap Build, choose a building and tap the map. Houses raise population; barracks train soldiers.';

  @override
  String get ajuda3Titulo => 'Army';

  @override
  String get ajuda3Texto =>
      'Tap the barracks to train. Warrior beats knight, knight beats archer, archer beats warrior.';

  @override
  String get ajuda4Titulo => 'Attack';

  @override
  String get ajuda4Texto =>
      'Tap Attack! and the whole army goes to the enemy. Or tap a soldier and then an enemy. Hold your finger and drag to pick several.';

  @override
  String get ajuda5Titulo => 'Win';

  @override
  String get ajuda5Texto =>
      'Complete the mission at the top; fast wins get 3 stars. Big map? Drag your finger to move. Not sure? Tap Leo!';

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
  String get reforcoTexto => '3 soldiers appear in your town, right away.';

  @override
  String get carrocaTexto => '+100 food, wood and gold.';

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

  @override
  String get auto => 'Auto';

  @override
  String get autoLigado => 'Auto on';

  @override
  String get autoTitulo => 'Auto mode';

  @override
  String get autoTexto => 'Turn on what your town does by itself. Attacking is still up to you.';

  @override
  String get autoAldeoes => 'Villagers';

  @override
  String get autoAldeoesTexto => 'Makes villagers and puts idle ones to work';

  @override
  String get autoConstrucoes => 'Buildings';

  @override
  String get autoConstrucoesTexto => 'Houses, farms and barracks when needed';

  @override
  String get autoSoldados => 'Soldiers';

  @override
  String get autoSoldadosTexto => 'Trains soldiers at the barracks';

  @override
  String get eraOuro => 'Golden Age';

  @override
  String get eraLendaria => 'Legendary Age';

  @override
  String get eraOuroTexto =>
      'Autumn painted the kingdom gold. Now there are rivers in the way: armies can only cross at the bridges!';

  @override
  String get eraLendariaTexto =>
      'The magic land of legendary kingdoms. Two emperors against you and rivers everywhere. Only the greatest reach the end!';

  @override
  String get novRioTitulo => 'River and bridges';

  @override
  String get novRioTexto =>
      'Nobody crosses the water: everyone goes over the bridges. A tower near a bridge stops many enemies!';

  @override
  String get novTresInimigosTitulo => 'Three kingdoms!';

  @override
  String get novTresInimigosTexto =>
      'The Purple Kingdom joined the war. Drag your finger to move around the map and tap the small map in the corner to go far. Destroy all three Town Centers!';

  @override
  String get continuarGrande => 'CONTINUE';

  @override
  String get partidaRetomada => 'Saved match: picking up where you left off!';

  @override
  String get salvaSozinha => 'The match saves itself: you can leave and continue later.';

  @override
  String get viveiro => 'Tree nursery';

  @override
  String get mina => 'Gold mine';

  @override
  String get mercado => 'Market';

  @override
  String get muro => 'Wall';

  @override
  String get ferraria => 'Forge';

  @override
  String get madeireira => 'Lumber camp';

  @override
  String get descViveiro => 'Tree plantation: a villager gets wood from it, and it never runs out.';

  @override
  String get descMina => 'Build it on gold: digs gold by itself and stores the villagers\' gold.';

  @override
  String get descMercado => 'Trade what you have extra for gold and buy what you lack.';

  @override
  String get descMuro => 'Blocks enemies. Your villagers and soldiers pass through the gate.';

  @override
  String get descFerraria => 'Research technologies: weapons, armor, towers, walls and tools.';

  @override
  String get descMadeireira => 'Build it near the forest: lumberjacks drop wood here and walk less.';

  @override
  String get tecArmas => 'Weapons';

  @override
  String get tecArmaduras => 'Armor';

  @override
  String get tecTorres => 'Strong towers';

  @override
  String get tecMuros => 'Stone walls';

  @override
  String get tecFerramentas => 'Tools';

  @override
  String get descTecArmas => 'Soldiers hit 20% harder.';

  @override
  String get descTecArmaduras => 'Soldiers take 20% more damage.';

  @override
  String get descTecTorres => 'Towers and Town Center shoot harder and farther and are tougher.';

  @override
  String get descTecMuros => 'Walls turn to stone: twice the health.';

  @override
  String get descTecFerramentas => 'Villagers gather 20% faster.';

  @override
  String get pesquisada => 'Done';

  @override
  String get rankRecruta => 'Recruit';

  @override
  String get rankVeterano => 'Veteran';

  @override
  String get rankElite => 'Elite';

  @override
  String get rankHeroi => 'Hero';

  @override
  String get descRank => 'The more it fights, the stronger and smarter it gets.';

  @override
  String get vender => 'Sell 100';

  @override
  String get comprar => 'Buy 100';

  @override
  String get cMadeireira => 'The forest is far! Build a Lumber camp near the trees.';

  @override
  String get cViveiro => 'The nearby trees are gone! Build a Tree nursery and send a villager.';

  @override
  String get cVender => 'You have plenty! Sell at the Market for gold.';

  @override
  String get cFerraria => 'Build a Forge to improve your troops.';

  @override
  String get cPesquisar => 'Army ready! Research a technology at the Forge.';

  @override
  String get novMadeireiraTitulo => 'Lumber camp';

  @override
  String get novMadeireiraTexto =>
      'Build the Lumber camp near the forest: lumberjacks drop the wood there and work much faster.';

  @override
  String get novMuroTitulo => 'Walls and veterans';

  @override
  String get novMuroTexto =>
      'Now you have Walls to block the enemy. And your troops earn stars by fighting: Veterans, Elites and Heroes get stronger and smarter.';

  @override
  String get novMercadoTitulo => 'Market';

  @override
  String get novMercadoTexto =>
      'At the Market you sell what you have extra and buy what you lack. The more you sell, the lower the price: sell a little of each.';

  @override
  String get novFerrariaTitulo => 'Forge';

  @override
  String get novFerrariaTexto =>
      'At the Forge you research technologies: weapons and armor for soldiers, stronger towers and walls, tools for villagers.';

  @override
  String get novMinaTitulo => 'Gold mine';

  @override
  String get novMinaTexto =>
      'Build the Mine on a gold rock, even far from the village: it digs gold by itself. Careful, the enemy can take it!';

  @override
  String get novViveiroTitulo => 'Tree nursery';

  @override
  String get novViveiroTexto =>
      'Trees run out! The Nursery is a tree plantation: send a villager and they get wood there forever, like on a farm.';

  @override
  String pesquisando(int p) {
    return 'Researching… $p%';
  }

  @override
  String get centroPesquisa => 'Research center';

  @override
  String get centroBatalha => 'Battle center';

  @override
  String get armadilha => 'Spikes';

  @override
  String get buraco => 'Pit';

  @override
  String get fogoArmadilha => 'Fire';

  @override
  String get areia => 'Quicksand';

  @override
  String get descCentroPesquisa => 'Economy technologies: farming, mining, trade and engineering.';

  @override
  String get descCentroBatalha => 'Evolve your army: soldiers come out as veterans, march faster and shoot farther.';

  @override
  String get descArmadilha => 'Hidden in the ground: hurt whoever steps on them and anyone nearby.';

  @override
  String get descBuraco => 'Covered with leaves: the enemy falls in and is stuck for a few seconds.';

  @override
  String get descFogo => 'Bursts into flames when an enemy steps on it and burns anyone nearby.';

  @override
  String get descAreia => 'Never runs out: enemies cross very slowly and keep sinking.';

  @override
  String get tecAgricultura => 'Farming';

  @override
  String get tecMineracao => 'Mining';

  @override
  String get tecComercio => 'Trade';

  @override
  String get tecEngenharia => 'Engineering';

  @override
  String get tecTreinamento => 'Training';

  @override
  String get tecDisciplina => 'Discipline';

  @override
  String get tecMarcha => 'March';

  @override
  String get tecBalistica => 'Ballistics';

  @override
  String get descTecAgricultura => 'Farms and nurseries yield 25% more.';

  @override
  String get descTecMineracao => 'Mines dig 50% more gold; villagers mine faster.';

  @override
  String get descTecComercio => 'The market pays more when selling and trade gives twice the gold.';

  @override
  String get descTecEngenharia => 'Buildings go up 50% faster.';

  @override
  String get descTecTreinamento => 'Soldiers leave the barracks as Veterans.';

  @override
  String get descTecDisciplina => 'Soldiers come out as Elite.';

  @override
  String get descTecMarcha => 'Soldiers move 15% faster.';

  @override
  String get descTecBalistica => 'Archers and catapults reach farther.';

  @override
  String get novCentroPesquisaTitulo => 'Research center';

  @override
  String get novCentroPesquisaTexto =>
      'Here your kingdom advances its technology: richer farms, deeper mines, better trade and faster building.';

  @override
  String get novCentroBatalhaTitulo => 'Battle center';

  @override
  String get novCentroBatalhaTexto =>
      'Evolve your army: with Training soldiers come out as Veterans, with Discipline as Elite. March and Ballistics make the troops faster and sharper.';

  @override
  String get novArmadilhasTitulo => 'Traps';

  @override
  String get novArmadilhasTexto =>
      'Put traps in the enemy\'s path: spikes hurt, the pit holds them and fire burns. The enemy can\'t see them and walks right over!';

  @override
  String get novAreiaTitulo => 'Quicksand';

  @override
  String get novAreiaTexto =>
      'Quicksand never runs out: enemies cross very slowly and keep sinking. Pair it with towers and archers!';

  @override
  String get modoLivre => 'Free mode';

  @override
  String get modoLivreGrande => 'FREE MODE';

  @override
  String get modoLivreSub => 'Live in your kingdom, no end';

  @override
  String get objLivreSozinho => 'Grow your kingdom';

  @override
  String get livreTexto =>
      'A big map, everything unlocked and no time limit. Build wherever you like, grow, trade, research and defend your kingdom.';

  @override
  String get livreVizinhos => 'Neighbor kingdoms';

  @override
  String get livreAtitude => 'The neighbors are';

  @override
  String get livrePaz => 'At peace';

  @override
  String get livreGuerra => 'At war';

  @override
  String get livrePazTexto =>
      'They won\'t attack you (unless you come near their village). Among themselves, nobody is a friend.';

  @override
  String get livreGuerraTexto => 'They attack every so often. Defend yourself!';

  @override
  String get livreEra => 'Age';

  @override
  String get lobo => 'Wolf';

  @override
  String get descLobo =>
      'Runs in packs and attacks anyone nearby. Hunt it for food. Tap it with a villager to tame it.';

  @override
  String get urso => 'Bear';

  @override
  String get descUrso => 'Strong and fierce. Hunt it for lots of food.';

  @override
  String get reinoNovo => 'A new kingdom has arrived! Look for it on the minimap.';

  @override
  String get precisaBarco => 'To cross the sea, build a Harbor on the shore and make a boat.';

  @override
  String get barco => 'Boat';

  @override
  String get descBarco =>
      'Carries up to 10 people across the sea. Send your army to the other side: it boards by itself.';

  @override
  String get porto => 'Harbor';

  @override
  String get descPorto => 'Built by the water. Makes boats to cross the sea and warships.';

  @override
  String get livreTamanho => 'Map size';

  @override
  String get tamanhoGrande => 'Large';

  @override
  String get tamanhoEnorme => 'Huge';

  @override
  String get tamanhoGigante => 'Giant';

  @override
  String get livreCenario => 'Landscape';

  @override
  String get cenarioCampo => 'Meadow';

  @override
  String get cenarioDeserto => 'Desert';

  @override
  String get cenarioGelo => 'Ice';

  @override
  String get descCampo => 'Woods and berries';

  @override
  String get descDeserto => 'Lots of gold, little wood';

  @override
  String get descGelo => 'Frozen lakes, little food';

  @override
  String get livreMar => 'Sea between kingdoms';

  @override
  String get semMar => 'No sea';

  @override
  String get comMar => 'With sea';

  @override
  String get descSemMar => 'Everything by land';

  @override
  String get descComMar => 'Cross by boat';

  @override
  String get livreRiqueza => 'Starting resources';

  @override
  String get riquezaPoucos => 'Few';

  @override
  String get riquezaNormal => 'Normal';

  @override
  String get riquezaMuitos => 'Plenty';

  @override
  String get livreComecar => 'START';

  @override
  String get livreNovo => 'New kingdom';

  @override
  String get livreApagaAviso => 'Starting a new kingdom erases the saved one.';

  @override
  String get livreDicaTitulo => 'Your kingdom, your rules';

  @override
  String get livreDicaTexto =>
      'There is no victory and no clock here: build everything, sell at the market, research and, if you like, conquer your neighbors and loot their resources. The game saves itself.';

  @override
  String get livreCaiuTexto => 'Your kingdom fell. Start another and guard the Town Center better.';

  @override
  String get sair => 'Exit';

  @override
  String precisaDe(String nome) {
    return 'Needs $nome';
  }

  @override
  String objLivrePaz(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n neighbors at peace',
      one: '1 neighbor at peace',
    );
    return '$_temp0';
  }

  @override
  String objLivreGuerra(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n neighbors at war',
      one: '1 neighbor at war',
    );
    return '$_temp0';
  }

  @override
  String get conquista => 'Kingdom conquered! Now the village works and pays taxes for you.';

  @override
  String get quartelGeneral => 'Headquarters';

  @override
  String get descQuartelGeneral =>
      'Keeps your army hidden: the town stays tidy and the enemy can\'t see how many you have.';

  @override
  String get qgVazio => 'New soldiers and idle ones in town go in by themselves.';

  @override
  String get qgSoltar => 'Release';

  @override
  String get qgGuardar => 'Store';

  @override
  String get novQgTitulo => 'Headquarters';

  @override
  String get novQgTexto =>
      'Build the Headquarters: soldiers go inside and vanish from the map. The town stays tidy, the enemy can\'t tell your strength and, if it comes close, everyone rushes out to fight.';

  @override
  String qgGuardados(int n, int max) {
    return '$n of $max inside';
  }

  @override
  String get estrategiaTitulo => 'How to attack?';

  @override
  String get estrategiaFrente => 'Head-on';

  @override
  String get estrategiaAldeoes => 'Villagers';

  @override
  String get estrategiaPredios => 'Buildings';

  @override
  String get estrategiaCentro => 'Straight to Center';

  @override
  String get recuar => 'Retreat';

  @override
  String get estrategiaCatapulta => 'Catapults knock down walls and towers first.';

  @override
  String get balista => 'Ballista';

  @override
  String get descBalista => 'Giant arrow tower: long range and huge damage to catapults and boats.';

  @override
  String get novBalistaTitulo => 'Ballista';

  @override
  String get novBalistaTexto =>
      'The ballista shoots far and wrecks catapults (and hurts knights). Put one near your walls and towers!';

  @override
  String get novEstrategiasTitulo => 'Attack strategies';

  @override
  String get novEstrategiasTexto =>
      'When you tap Attack!, choose: head-on, hunt the villagers, knock down the houses or go straight to the Center. Retreat brings everyone back.';

  @override
  String estrategiaSub(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n soldiers', one: '1 soldier');
    return '$_temp0. Pick a plan:';
  }

  @override
  String get estrategiaFogo => 'Set on fire';

  @override
  String get atearFogo => 'Burn it';

  @override
  String get apagarFogo => 'Put out the fire';

  @override
  String get semAldeoes => 'You have no villagers free to put it out.';

  @override
  String get cIncendio => 'Fire in the village! Send villagers to put it out.';

  @override
  String get poco => 'Well';

  @override
  String get descPoco => 'Water nearby: villagers put out fires much faster around it.';

  @override
  String get novFogoTitulo => 'Fire!';

  @override
  String get novFogoTexto =>
      'Now you can set enemy buildings on fire (tap one of their buildings or choose Set on fire under Attack!). Fire grows and jumps to neighbors. If it reaches your village, tap the building and send villagers to put it out; a well nearby helps a lot.';

  @override
  String get formacaoLinha => 'Line';

  @override
  String get formacaoBloco => 'Block';

  @override
  String get formacaoCunha => 'Wedge';

  @override
  String get formacaoEspalhada => 'Spread';

  @override
  String get loboDomesticado => 'Wolf tamed! It is now your guard dog.';

  @override
  String semComidaParaDomar(int n) {
    return 'Not enough food: taming costs $n.';
  }

  @override
  String caesDemais(int n) {
    return 'You already have $n dogs.';
  }

  @override
  String get cDomar => 'Wolf near the village! Tap Do it to tame it (30 food).';

  @override
  String get navio => 'Warship';

  @override
  String get descNavio => 'Shoots boats, the shore and coastal weapons from afar.';

  @override
  String get reinoCavaleiros => 'The Kingdom of Knights arrived: it attacks early, on horseback. Look on the minimap.';

  @override
  String get reinoArqueiros => 'The Kingdom of Archers arrived: arrows and towers. Look on the minimap.';

  @override
  String get reinoFortaleza => 'The Fortress Kingdom arrived: towers and catapults, slow but strong.';

  @override
  String get reinoMercador => 'The Merchant Kingdom arrived: rich in gold, it builds big armies.';

  @override
  String get reinoHorda => 'A Barbarian Horde reached the map and is already attacking!';

  @override
  String get vilaTomada => 'An enemy kingdom took one of your villages! Win it back by knocking down its Town Center.';

  @override
  String get catEconomia => 'Economy';

  @override
  String get catExercito => 'Army';

  @override
  String get catDefesa => 'Defense';

  @override
  String get livreSalvoTitulo => 'Saved kingdom';

  @override
  String get livreSalvoTexto => 'You have a kingdom in progress. Continue where you left off or start a new one?';

  @override
  String get comecarDeNovo => 'Start over';

  @override
  String get eraModerna => 'Modern Age';

  @override
  String get eraModernaTexto =>
      'Civilization has evolved: wind and solar power, clean water and tanks. With power the barracks train faster; with water the village grows and heals better.';

  @override
  String get tanque => 'Tank';

  @override
  String get descTanque =>
      'Strong cannon against soldiers and buildings. Slow. Needs power in the village. The ballista is the anti-tank weapon.';

  @override
  String get eolica => 'Wind turbine';

  @override
  String get descEolica => 'Wind power (+1). Power speeds up training and research and unlocks the tank.';

  @override
  String get estacaoAgua => 'Water station';

  @override
  String get descEstacaoAgua =>
      'Clean water: +10 population (up to 2 stations) and units at the base heal twice as fast.';

  @override
  String get usinaSolar => 'Solar plant';

  @override
  String get descUsinaSolar => 'Solar power (+2). More power, faster training and research.';

  @override
  String get cEnergia => 'Make power: a wind turbine (or solar plant) speeds up the barracks and unlocks the tank.';

  @override
  String get cAgua => 'The village is full. A water station makes room for 10 more people.';

  @override
  String get cAntitanque => 'Enemy tank coming! Put a ballista in front of the village: it is the anti-tank weapon.';

  @override
  String get novEnergiaTitulo => 'Power!';

  @override
  String get novEnergiaTexto =>
      'The wind turbine is here: wind becomes power. Each point of power makes training and research 10% faster.';

  @override
  String get novAguaTitulo => 'Clean water';

  @override
  String get novAguaTexto =>
      'The water station lets the village grow beyond the houses (+10 population) and heals the wounded at the base twice as fast.';

  @override
  String get novTanqueTitulo => 'Tank!';

  @override
  String get novTanqueTexto =>
      'The tank knocks down soldiers and buildings with its cannon, but it only comes from a village with power. Watch out for ballistas: they are the anti-tank weapon!';

  @override
  String get novSolarTitulo => 'Solar plant';

  @override
  String get novSolarTexto => 'The solar plant makes twice the power of a wind turbine. Up to 6 power counts.';

  @override
  String exercitoCheio(int n) {
    return 'Army at its limit ($n soldiers): the rest of the population is for villagers. Build houses or conquer villages to get more.';
  }

  @override
  String get ouroNovo => 'A new gold vein appeared on the map! Find it on the minimap and build a mine.';

  @override
  String get terraNova => 'New lands! The fog lifted and the map grew. Go explore: forests, mines and animals await.';

  @override
  String limiteDeObras(int n) {
    return 'Your kingdom has as many buildings as the phone can handle (max $n). Tear one down to build another.';
  }

  @override
  String get mundoCheio => 'The world is packed with people! Wait for someone to fall before training more.';
}
