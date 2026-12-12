// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class TextosEs extends Textos {
  TextosEs([String locale = 'es']) : super(locale);

  @override
  String get nomeDoJogo => 'Reinos Max';

  @override
  String get logoReinos => 'REINOS';

  @override
  String get jogar => 'JUGAR';

  @override
  String get fases => 'Niveles';

  @override
  String get tesouro => 'Tesoro';

  @override
  String get tesouroSub => 'Poderes, cofre y monedas';

  @override
  String get comoJogar => 'Cómo jugar';

  @override
  String get ajustes => 'Ajustes';

  @override
  String get voltar => 'Volver';

  @override
  String get fechar => 'Cerrar';

  @override
  String get entendi => '¡Entendido!';

  @override
  String get anuncio => 'Anuncio';

  @override
  String get anuncioFalhou => 'El anuncio no cargó. Inténtalo de nuevo en un rato.';

  @override
  String faseN(int n) {
    return 'Nivel $n';
  }

  @override
  String get todasVencidas => '¡Todos los niveles ganados!';

  @override
  String estrelasDe(int n, int total) {
    return '$n de $total estrellas';
  }

  @override
  String get idioma => 'Idioma';

  @override
  String get idiomaAutomatico => 'Del dispositivo';

  @override
  String get vibracao => 'Vibración';

  @override
  String get sons => 'Sonidos';

  @override
  String get fatoColheita => '¡Gran cosecha! Llegó comida al reino.';

  @override
  String get fatoLenhadores => 'Leñadores amigos dejaron madera en tu aldea.';

  @override
  String get fatoMercador => 'Un mercader viajero pagó su paso en oro.';

  @override
  String get fatoRefugiados => '¡Llegaron refugiados y ahora son tus aldeanos!';

  @override
  String get musica => 'Música';

  @override
  String get reverTutorial => 'Ver el tutorial otra vez';

  @override
  String get tutorialVolta => 'Leo te explicará todo otra vez.';

  @override
  String get eraPedra => 'Edad de Piedra';

  @override
  String get eraBronze => 'Edad de Bronce';

  @override
  String get eraMedieval => 'Edad Media';

  @override
  String get eraImperial => 'Era Imperial';

  @override
  String get eraPedraTexto => 'Chozas, lanzas y mucho valor. Aquí aprendes lo básico: aldeanos, casas y guerreros.';

  @override
  String get eraBronzeTexto => '¡Bienvenido al desierto! Llegaron los caballeros: rápidos y fuertes contra arqueros.';

  @override
  String get eraMedievalTexto => 'Castillos, catapultas y dos reinos enemigos a la vez. ¡Cuida bien tu aldea!';

  @override
  String get eraImperialTexto =>
      'Llegó la nieve y los enemigos están más listos que nunca. ¡Demuestra que eres el mejor emperador!';

  @override
  String get pausa => 'Pausa';

  @override
  String get continuar => 'Continuar';

  @override
  String get recomecar => 'Reiniciar nivel';

  @override
  String get sairDaFase => 'Volver a los niveles';

  @override
  String get comida => 'Comida';

  @override
  String get madeira => 'Madera';

  @override
  String get ouro => 'Oro';

  @override
  String get populacao => 'Población';

  @override
  String get aldeoes => 'Aldeanos (toca + para enviar más)';

  @override
  String parados(int n) {
    return '¡$n parados!';
  }

  @override
  String get aldeao => 'Aldeano';

  @override
  String get guerreiro => 'Guerrero';

  @override
  String get arqueiro => 'Arquero';

  @override
  String get cavaleiro => 'Caballero';

  @override
  String get catapulta => 'Catapulta';

  @override
  String get descAldeao => 'Recolecta recursos y construye.';

  @override
  String get descGuerreiro => 'Lucha de cerca. Fuerte contra caballeros.';

  @override
  String get descArqueiro => 'Dispara de lejos. Fuerte contra guerreros.';

  @override
  String get descCavaleiro => 'Rápido. Fuerte contra arqueros y catapultas.';

  @override
  String get descCatapulta => 'Derriba edificios de lejos.';

  @override
  String get centro => 'Centro del pueblo';

  @override
  String get casa => 'Casa';

  @override
  String get fazenda => 'Granja';

  @override
  String get quartel => 'Cuartel';

  @override
  String get torre => 'Torre';

  @override
  String get descCentro => 'Crea aldeanos y guarda los recursos. Dispara flechas a los enemigos.';

  @override
  String get descCasa => '+5 de población.';

  @override
  String get descFazenda => 'Comida que nunca se acaba (1 aldeano trabaja en ella).';

  @override
  String get descQuartel => 'Entrena soldados.';

  @override
  String get descTorre => 'Dispara flechas a los enemigos que se acercan.';

  @override
  String get doInimigo => 'Del enemigo. Toca Atacar para enviar tu ejército.';

  @override
  String construindo(int p) {
    return 'Construyendo… $p%';
  }

  @override
  String get construir => 'Construir';

  @override
  String get atacar => '¡Atacar!';

  @override
  String get defender => 'Volver a casa';

  @override
  String get exercito => 'Ejército';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get escolhaPredio => 'Elige qué construir.';

  @override
  String get colocarOnde => 'Toca el mapa donde quieres construir o usa el lugar que brilla.';

  @override
  String get lugarSugerido => 'Usar el lugar que brilla';

  @override
  String get aquiNao => 'Aquí no: elige un lugar libre cerca de tu aldea.';

  @override
  String get faltaRecurso => 'Faltan recursos. ¡Envía más aldeanos a recolectar!';

  @override
  String get populacaoCheia => 'Población llena: ¡construye una casa!';

  @override
  String liberaNaFase(int n) {
    return 'Se desbloquea en el nivel $n.';
  }

  @override
  String get semSoldados => 'Aún no tienes soldados. ¡Construye un cuartel y entrena!';

  @override
  String get semAldeao => 'Ningún aldeano libre.';

  @override
  String semFonte(String recurso) {
    return 'No hay $recurso cerca.';
  }

  @override
  String selecionados(int n) {
    return '$n elegidos';
  }

  @override
  String get dicaAldeaoSelecionado => 'Toca un árbol, frutas, mina u obra para enviarlos.';

  @override
  String get dicaSoldadoSelecionado => 'Toca el mapa para ir o un enemigo para atacar.';

  @override
  String get velocidade => 'Velocidad';

  @override
  String get fazer => 'Hacer';

  @override
  String get reforco => 'Refuerzo';

  @override
  String get carroca => 'Carreta';

  @override
  String get objDestruir => 'Derriba el Centro del pueblo enemigo';

  @override
  String objSobreviver(int atual, int total, int seg) {
    return 'Oleadas $atual/$total · próxima en ${seg}s';
  }

  @override
  String get objUltimaOnda => '¡Derrota la última oleada!';

  @override
  String objJuntar(String lista) {
    return 'Recolecta: $lista';
  }

  @override
  String get cDefender => '¡Enemigos en tu aldea! Toca aquí para defender.';

  @override
  String get cObraParada => 'Una obra quedó sin nadie. Envía un aldeano.';

  @override
  String get cAldeoesParados => '¡Hay un aldeano parado! Ponlo a trabajar.';

  @override
  String get cCasa => 'Población casi llena: construye una casa.';

  @override
  String get cAldeao => 'Crea más aldeanos: más aldeanos, más recursos.';

  @override
  String get cQuartel => 'Construye un cuartel para entrenar soldados.';

  @override
  String get cFazenda => 'Se acabó la comida cerca: construye una granja.';

  @override
  String get cOuro => 'Envía aldeanos a la mina de oro.';

  @override
  String get cTreinar => 'Entrena soldados en el cuartel.';

  @override
  String get cAtacar => 'Tu ejército es fuerte: ¡hora de atacar!';

  @override
  String get cJuntar => 'Envía más aldeanos a recolectar lo que falta.';

  @override
  String get cTudoCerto => '¡Todo bien! Sigue así.';

  @override
  String get vitoria => '¡VICTORIA!';

  @override
  String get derrota => '¡Tu aldea cayó!';

  @override
  String get derrotaTexto => 'No te rindas: entrena soldados antes y protege el Centro del pueblo.';

  @override
  String venceuEm(String tempo, String meta) {
    return 'Ganaste en $tempo (3 estrellas hasta $meta)';
  }

  @override
  String get dobrarMoedas => 'Duplicar monedas';

  @override
  String get proximaFase => 'Siguiente nivel';

  @override
  String get zerouOJogo => '¡Conquistaste todas las eras!';

  @override
  String get segundaChance => 'Segunda oportunidad';

  @override
  String get segundaChanceTexto => 'tu aldea vuelve entera, con 3 soldados';

  @override
  String get tentarDeNovo => 'Intentar de nuevo';

  @override
  String get mapaDeFases => 'Mapa de niveles';

  @override
  String get tutOlaTitulo => '¡Hola, Majestad!';

  @override
  String get tutOlaTexto =>
      'Soy Leo, tu consejero. Te enseñaré a armar una aldea, crear un ejército y derribar el castillo enemigo. ¡Es fácil!';

  @override
  String get tut1 => 'Este es tu Centro del pueblo. ¡Tócalo!';

  @override
  String get tut2 => 'Toca Aldeano para crear uno más (cuesta comida).';

  @override
  String get tut3 => 'Ahora toca un árbol: un aldeano cortará madera.';

  @override
  String get tut4 => 'Toca las frutas rojas: un aldeano buscará comida.';

  @override
  String get tut5 => 'Las casas hacen crecer la aldea. Toca Construir y elige Casa.';

  @override
  String get tut6 => 'Ahora un Cuartel, para entrenar soldados: Construir y luego Cuartel.';

  @override
  String get tut7 => 'Cuando el cuartel esté listo, tócalo.';

  @override
  String get tut8 => 'Entrena 4 guerreros (toca 4 veces Guerrero).';

  @override
  String get tut9 => '¡Ejército listo! ¡Toca Atacar!';

  @override
  String get tut10 => 'Tus guerreros derribarán el castillo rojo. ¡Vamos!';

  @override
  String get novFazendaTitulo => 'Granjas';

  @override
  String get novFazendaTexto => 'Las frutas se acaban. Construye granjas: ¡dan comida para siempre!';

  @override
  String get novJuntarTitulo => 'Misión: recolectar';

  @override
  String get novJuntarTexto =>
      'En este nivel ganas recolectando los recursos que aparecen arriba. ¡Pon muchos aldeanos a trabajar!';

  @override
  String get novTorreTitulo => 'Torres';

  @override
  String get novTorreTexto => 'Las torres disparan flechas solas a los enemigos. Constrúyelas cerca de tu aldea.';

  @override
  String get novSobreviverTitulo => 'Misión: resistir';

  @override
  String get novSobreviverTexto =>
      'Oleadas de enemigos llegarán por arriba del mapa. ¡Entrena soldados y resiste todas!';

  @override
  String get novArqueiroTitulo => 'Arqueros';

  @override
  String get novArqueiroTexto => 'Los arqueros disparan de lejos y vencen a los guerreros. Necesitan madera y oro.';

  @override
  String get novCavaleiroTitulo => 'Caballeros';

  @override
  String get novCavaleiroTexto =>
      'Los caballeros son rápidos y fuertes contra arqueros. Los guerreros son buenos contra ellos.';

  @override
  String get novCatapultaTitulo => 'Catapultas';

  @override
  String get novCatapultaTexto => 'Las catapultas derriban edificios de lejos. ¡Protégelas de los caballeros!';

  @override
  String get novDoisInimigosTitulo => '¡Dos enemigos!';

  @override
  String get novDoisInimigosTexto =>
      'El Reino Naranja también quiere tu aldea. El mapa es más grande: arrastra el dedo para moverte por él. ¡Derriba los dos Centros del pueblo!';

  @override
  String get novImperadorTitulo => 'El Emperador';

  @override
  String get novImperadorTexto => 'Inteligencia máxima: ataca temprano con ejércitos mezclados. ¡Defiéndete bien!';

  @override
  String get novPoderesTitulo => '¡Poderes!';

  @override
  String get novPoderesTexto =>
      'Refuerzo: aparecen 3 soldados en tu aldea. Carreta: +100 de cada recurso. ¡Ganaste 1 de cada uno!';

  @override
  String get ajuda1Titulo => 'Aldeanos';

  @override
  String get ajuda1Texto =>
      'Los aldeanos recolectan comida (frutas y granjas), madera (árboles) y oro (minas). Toca un recurso y un aldeano va por él.';

  @override
  String get ajuda2Titulo => 'Construir';

  @override
  String get ajuda2Texto =>
      'Toca Construir, elige el edificio y toca el mapa. Las casas suben la población; el cuartel entrena soldados.';

  @override
  String get ajuda3Titulo => 'Ejército';

  @override
  String get ajuda3Texto =>
      'Toca el cuartel para entrenar. Guerrero vence a caballero, caballero a arquero, arquero a guerrero.';

  @override
  String get ajuda4Titulo => 'Atacar';

  @override
  String get ajuda4Texto =>
      'Toca ¡Atacar! y todo el ejército va hacia el enemigo. O toca un soldado y luego un enemigo. Mantén el dedo y arrastra para elegir varios.';

  @override
  String get ajuda5Titulo => 'Ganar';

  @override
  String get ajuda5Texto =>
      'Cumple la misión de arriba; rápido vale 3 estrellas. ¿Mapa grande? Arrastra el dedo para moverte. ¿Dudas? ¡Toca a Leo!';

  @override
  String get proximo => 'Siguiente';

  @override
  String get vamosJogar => '¡Vamos!';

  @override
  String get bauDoDia => 'Cofre del día';

  @override
  String bauTexto(int n) {
    return 'Gratis una vez al día: $n monedas y 1 Refuerzo.';
  }

  @override
  String get abrir => 'Abrir';

  @override
  String get volteAmanha => 'Vuelve mañana';

  @override
  String get bauAberto => '¡Cofre abierto! Vuelve mañana por otro.';

  @override
  String get reforcoTexto => 'Aparecen 3 soldados en tu aldea, al instante.';

  @override
  String get carrocaTexto => '+100 de comida, madera y oro.';

  @override
  String get moedasGratis => 'Monedas gratis';

  @override
  String moedasGratisTexto(int n) {
    return 'Mira un anuncio y gana $n monedas.';
  }

  @override
  String get assistir => 'Ver';

  @override
  String get gratis => 'Gratis';

  @override
  String get faltamMoedas => 'Faltan monedas. ¡Gana niveles o abre el cofre del día!';

  @override
  String get comprado => '¡Comprado!';

  @override
  String get auto => 'Auto';

  @override
  String get autoLigado => 'Auto activo';

  @override
  String get autoTitulo => 'Modo automático';

  @override
  String get autoTexto => 'Enciende lo que tu pueblo hace solo. Atacar sigue siendo cosa tuya.';

  @override
  String get autoAldeoes => 'Aldeanos';

  @override
  String get autoAldeoesTexto => 'Crea aldeanos y pone a trabajar a los parados';

  @override
  String get autoConstrucoes => 'Construcciones';

  @override
  String get autoConstrucoesTexto => 'Casas, granjas y cuartel cuando haga falta';

  @override
  String get autoSoldados => 'Soldados';

  @override
  String get autoSoldadosTexto => 'Entrena soldados en el cuartel';

  @override
  String get eraOuro => 'Edad de Oro';

  @override
  String get eraLendaria => 'Era Legendaria';

  @override
  String get eraOuroTexto =>
      'El otoño pintó el reino de dorado. Ahora hay ríos en el camino: ¡los ejércitos solo cruzan por los puentes!';

  @override
  String get eraLendariaTexto =>
      'La tierra mágica de los reinos legendarios. Dos emperadores contra ti y ríos por todas partes. ¡Solo los más grandes llegan al final!';

  @override
  String get novRioTitulo => 'Río con puentes';

  @override
  String get novRioTexto =>
      'Nadie cruza el agua: todos pasan por los puentes. ¡Una torre cerca del puente frena a muchos enemigos!';

  @override
  String get novTresInimigosTitulo => '¡Tres reinos!';

  @override
  String get novTresInimigosTexto =>
      'El Reino Morado entró en la guerra. Arrastra el dedo para moverte por el mapa y toca el mapita de la esquina para ir lejos. ¡Derriba los tres Centros del pueblo!';

  @override
  String get continuarGrande => 'CONTINUAR';

  @override
  String get partidaRetomada => 'Partida guardada: ¡sigues donde la dejaste!';

  @override
  String get salvaSozinha => 'La partida se guarda sola: puedes salir y seguir después.';

  @override
  String get viveiro => 'Vivero';

  @override
  String get mina => 'Mina de oro';

  @override
  String get mercado => 'Mercado';

  @override
  String get muro => 'Muralla';

  @override
  String get ferraria => 'Forja';

  @override
  String get madeireira => 'Aserradero';

  @override
  String get descViveiro => 'Plantación de árboles: un aldeano saca madera y nunca se acaba.';

  @override
  String get descMina => 'Constrúyela sobre el oro: saca oro sola y guarda el oro de los aldeanos.';

  @override
  String get descMercado => 'Cambia lo que sobra por oro y compra lo que falta.';

  @override
  String get descMuro => 'Frena al enemigo. Tus aldeanos y soldados pasan por la puerta.';

  @override
  String get descFerraria => 'Investiga tecnologías: armas, armaduras, torres, murallas y herramientas.';

  @override
  String get descMadeireira => 'Constrúyelo cerca del bosque: los leñadores dejan la madera aquí y caminan menos.';

  @override
  String get tecArmas => 'Armas';

  @override
  String get tecArmaduras => 'Armaduras';

  @override
  String get tecTorres => 'Torres fuertes';

  @override
  String get tecMuros => 'Murallas de piedra';

  @override
  String get tecFerramentas => 'Herramientas';

  @override
  String get descTecArmas => 'Los soldados golpean un 20% más fuerte.';

  @override
  String get descTecArmaduras => 'Los soldados aguantan un 20% más.';

  @override
  String get descTecTorres => 'Torres y Centro disparan más fuerte, más lejos y aguantan más.';

  @override
  String get descTecMuros => 'Las murallas se vuelven de piedra: el doble de vida.';

  @override
  String get descTecFerramentas => 'Los aldeanos recogen un 20% más rápido.';

  @override
  String get pesquisada => 'Lista';

  @override
  String get rankRecruta => 'Recluta';

  @override
  String get rankVeterano => 'Veterano';

  @override
  String get rankElite => 'Élite';

  @override
  String get rankHeroi => 'Héroe';

  @override
  String get descRank => 'Cuanto más pelea, más fuerte y listo se vuelve.';

  @override
  String get vender => 'Vender 100';

  @override
  String get comprar => 'Comprar 100';

  @override
  String get cMadeireira => '¡El bosque está lejos! Construye un Aserradero cerca de los árboles.';

  @override
  String get cViveiro => '¡Se acabaron los árboles cerca! Construye un Vivero y manda un aldeano.';

  @override
  String get cVender => '¡Te sobra mucho! Vende en el Mercado para ganar oro.';

  @override
  String get cFerraria => 'Construye una Forja para mejorar tus tropas.';

  @override
  String get cPesquisar => '¡Ejército listo! Investiga una tecnología en la Forja.';

  @override
  String get novMadeireiraTitulo => 'Aserradero';

  @override
  String get novMadeireiraTexto =>
      'Construye el Aserradero cerca del bosque: los leñadores dejan la madera allí y trabajan mucho más rápido.';

  @override
  String get novMuroTitulo => 'Murallas y veteranos';

  @override
  String get novMuroTexto =>
      'Ahora hay Murallas para frenar al enemigo. Y tus tropas ganan estrellas peleando: Veterano, Élite y Héroe son más fuertes y listos.';

  @override
  String get novMercadoTitulo => 'Mercado';

  @override
  String get novMercadoTexto =>
      'En el Mercado vendes lo que sobra y compras lo que falta. Cuanto más vendes, más baja el precio: vende un poco de cada cosa.';

  @override
  String get novFerrariaTitulo => 'Forja';

  @override
  String get novFerrariaTexto =>
      'En la Forja investigas tecnologías: armas y armaduras para los soldados, torres y murallas más fuertes, herramientas para los aldeanos.';

  @override
  String get novMinaTitulo => 'Mina de oro';

  @override
  String get novMinaTexto =>
      'Construye la Mina sobre una roca de oro, incluso lejos del pueblo: saca oro sola. ¡Cuidado, el enemigo puede tomarla!';

  @override
  String get novViveiroTitulo => 'Vivero';

  @override
  String get novViveiroTexto =>
      '¡Los árboles se acaban! El Vivero es una plantación de árboles: manda un aldeano y sacará madera para siempre, como en una granja.';

  @override
  String pesquisando(int p) {
    return 'Investigando… $p%';
  }

  @override
  String get centroPesquisa => 'Centro de investigación';

  @override
  String get centroBatalha => 'Centro de batalla';

  @override
  String get armadilha => 'Estacas';

  @override
  String get buraco => 'Pozo';

  @override
  String get fogoArmadilha => 'Fuego';

  @override
  String get areia => 'Arenas movedizas';

  @override
  String get descCentroPesquisa => 'Tecnologías de la economía: agricultura, minería, comercio e ingeniería.';

  @override
  String get descCentroBatalha =>
      'Evoluciona el ejército: los soldados nacen veteranos, marchan más rápido y disparan más lejos.';

  @override
  String get descArmadilha => 'Escondidas en el suelo: hieren a quien las pise y a los de alrededor.';

  @override
  String get descBuraco => 'Cubierto de hojas: el enemigo cae y queda atrapado unos segundos.';

  @override
  String get descFogo => 'Se prende fuego cuando el enemigo la pisa y quema a quien esté cerca.';

  @override
  String get descAreia => 'Nunca se acaba: el enemigo cruza muy despacio y se va hundiendo.';

  @override
  String get tecAgricultura => 'Agricultura';

  @override
  String get tecMineracao => 'Minería';

  @override
  String get tecComercio => 'Comercio';

  @override
  String get tecEngenharia => 'Ingeniería';

  @override
  String get tecTreinamento => 'Entrenamiento';

  @override
  String get tecDisciplina => 'Disciplina';

  @override
  String get tecMarcha => 'Marcha';

  @override
  String get tecBalistica => 'Balística';

  @override
  String get descTecAgricultura => 'Granjas y viveros rinden un 25% más.';

  @override
  String get descTecMineracao => 'Las minas sacan un 50% más de oro; los aldeanos cavan más rápido.';

  @override
  String get descTecComercio => 'El mercado paga más al vender y el comercio da el doble de oro.';

  @override
  String get descTecEngenharia => 'Las obras terminan un 50% más rápido.';

  @override
  String get descTecTreinamento => 'Los soldados salen del cuartel como Veteranos.';

  @override
  String get descTecDisciplina => 'Los soldados salen como Élite.';

  @override
  String get descTecMarcha => 'Los soldados se mueven un 15% más rápido.';

  @override
  String get descTecBalistica => 'Arqueros y catapultas llegan más lejos.';

  @override
  String get novCentroPesquisaTitulo => 'Centro de investigación';

  @override
  String get novCentroPesquisaTexto =>
      'Aquí tu reino avanza su tecnología: granjas más ricas, minas más hondas, mejor comercio y obras más rápidas.';

  @override
  String get novCentroBatalhaTitulo => 'Centro de batalla';

  @override
  String get novCentroBatalhaTexto =>
      'Evoluciona el ejército: con Entrenamiento los soldados nacen Veteranos, con Disciplina nacen Élite. Marcha y Balística hacen la tropa más rápida y certera.';

  @override
  String get novArmadilhasTitulo => 'Trampas';

  @override
  String get novArmadilhasTexto =>
      'Pon trampas en el camino del enemigo: las estacas hieren, el pozo atrapa y el fuego quema. ¡El enemigo no las ve y pasa por encima!';

  @override
  String get novAreiaTitulo => 'Arenas movedizas';

  @override
  String get novAreiaTexto =>
      'Las arenas movedizas nunca se acaban: el enemigo cruza muy despacio y se va hundiendo. ¡Combínalas con torres y arqueros!';

  @override
  String get modoLivre => 'Modo libre';

  @override
  String get modoLivreGrande => 'MODO LIBRE';

  @override
  String get modoLivreSub => 'Vive en tu reino, sin fin';

  @override
  String get objLivreSozinho => 'Haz crecer tu reino';

  @override
  String get livreTexto =>
      'Un mapa grande, todo desbloqueado y sin límite de tiempo. Construye donde quieras, crece, comercia, investiga y defiende tu reino.';

  @override
  String get livreVizinhos => 'Reinos vecinos';

  @override
  String get livreAtitude => 'Los vecinos están';

  @override
  String get livrePaz => 'En paz';

  @override
  String get livreGuerra => 'En guerra';

  @override
  String get livrePazTexto => 'No te atacan (salvo si te acercas a su aldea). Entre ellos, nadie es amigo.';

  @override
  String get livreGuerraTexto => 'Atacan de vez en cuando. ¡Defiéndete!';

  @override
  String get livreEra => 'Era';

  @override
  String get lobo => 'Lobo';

  @override
  String get descLobo =>
      'Anda en manada y ataca a quien se acerca. Cazado, da comida. Tócalo con un aldeano para domesticarlo.';

  @override
  String get urso => 'Oso';

  @override
  String get descUrso => 'Fuerte y bravo. Cazado, da mucha comida.';

  @override
  String get reinoNovo => '¡Un reino nuevo llegó al mapa! Búscalo en el minimapa.';

  @override
  String get precisaBarco => 'Para cruzar el mar, construye un Puerto en la orilla y haz un barco.';

  @override
  String get barco => 'Barco';

  @override
  String get descBarco => 'Lleva hasta 10 personas por el mar. Manda el ejército al otro lado: embarca solo.';

  @override
  String get porto => 'Puerto';

  @override
  String get descPorto => 'Junto al agua. Hace barcos para cruzar el mar y barcos de guerra.';

  @override
  String get livreTamanho => 'Tamaño del mapa';

  @override
  String get tamanhoGrande => 'Grande';

  @override
  String get tamanhoEnorme => 'Enorme';

  @override
  String get tamanhoGigante => 'Gigante';

  @override
  String get livreCenario => 'Paisaje';

  @override
  String get cenarioCampo => 'Pradera';

  @override
  String get cenarioDeserto => 'Desierto';

  @override
  String get cenarioGelo => 'Hielo';

  @override
  String get descCampo => 'Bosques y frutas';

  @override
  String get descDeserto => 'Mucho oro, poca madera';

  @override
  String get descGelo => 'Lagos helados, poca comida';

  @override
  String get livreMar => 'Mar entre los reinos';

  @override
  String get semMar => 'Sin mar';

  @override
  String get comMar => 'Con mar';

  @override
  String get descSemMar => 'Todo por tierra';

  @override
  String get descComMar => 'Cruza en barco';

  @override
  String get livreRiqueza => 'Recursos al empezar';

  @override
  String get riquezaPoucos => 'Pocos';

  @override
  String get riquezaNormal => 'Normal';

  @override
  String get riquezaMuitos => 'Muchos';

  @override
  String get livreComecar => 'EMPEZAR';

  @override
  String get livreNovo => 'Nuevo reino';

  @override
  String get livreApagaAviso => 'Empezar un nuevo reino borra el guardado.';

  @override
  String get livreDicaTitulo => 'Tu reino, tus reglas';

  @override
  String get livreDicaTexto =>
      'Aquí no hay victoria ni reloj: construye de todo, vende en el mercado, investiga y, si quieres, conquista a los vecinos y saquea sus recursos. La partida se guarda sola.';

  @override
  String get livreCaiuTexto => 'Tu reino cayó. Empieza otro y protege mejor el Centro del pueblo.';

  @override
  String get sair => 'Salir';

  @override
  String precisaDe(String nome) {
    return 'Necesita $nome';
  }

  @override
  String objLivrePaz(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n vecinos en paz', one: '1 vecino en paz');
    return '$_temp0';
  }

  @override
  String objLivreGuerra(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vecinos en guerra',
      one: '1 vecino en guerra',
    );
    return '$_temp0';
  }

  @override
  String get conquista => '¡Reino conquistado! Ahora la aldea trabaja y paga impuestos para ti.';

  @override
  String get quartelGeneral => 'Cuartel General';

  @override
  String get descQuartelGeneral =>
      'Guarda el ejército escondido: la ciudad queda ordenada y el enemigo no ve cuántos tienes.';

  @override
  String get qgVazio => 'Los soldados nuevos y los quietos en la ciudad entran solos.';

  @override
  String get qgSoltar => 'Soltar';

  @override
  String get qgGuardar => 'Guardar';

  @override
  String get novQgTitulo => 'Cuartel General';

  @override
  String get novQgTexto =>
      'Construye el Cuartel General: los soldados entran y desaparecen del mapa. La aldea queda ordenada, el enemigo no sabe tu fuerza y, si se acerca, todos salen a luchar.';

  @override
  String qgGuardados(int n, int max) {
    return '$n de $max guardados';
  }

  @override
  String get estrategiaTitulo => '¿Cómo atacar?';

  @override
  String get estrategiaFrente => 'De frente';

  @override
  String get estrategiaAldeoes => 'Aldeanos';

  @override
  String get estrategiaPredios => 'Casas y edificios';

  @override
  String get estrategiaCentro => 'Directo al Centro';

  @override
  String get recuar => 'Retirada';

  @override
  String get estrategiaCatapulta => 'Las catapultas derriban muros y torres primero.';

  @override
  String get balista => 'Balista';

  @override
  String get descBalista => 'Torre de flecha gigante: largo alcance y mucho daño a catapultas y barcos.';

  @override
  String get novBalistaTitulo => 'Balista';

  @override
  String get novBalistaTexto =>
      'La balista dispara lejos y destroza catapultas (y hiere a caballeros). ¡Pon una cerca de los muros y torres!';

  @override
  String get novEstrategiasTitulo => 'Estrategias de ataque';

  @override
  String get novEstrategiasTexto =>
      'Al tocar ¡Atacar!, elige: de frente, cazar a los aldeanos, derribar las casas o ir directo al Centro. Retirada trae a todos de vuelta.';

  @override
  String estrategiaSub(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n soldados', one: '1 soldado');
    return '$_temp0. Elige el plan:';
  }

  @override
  String get estrategiaFogo => 'Prender fuego';

  @override
  String get atearFogo => 'Quemar';

  @override
  String get apagarFogo => 'Apagar el fuego';

  @override
  String get semAldeoes => 'No tienes aldeanos libres para apagarlo.';

  @override
  String get cIncendio => '¡Fuego en la aldea! Manda a los aldeanos a apagarlo.';

  @override
  String get poco => 'Pozo';

  @override
  String get descPoco => 'Agua cerca: los aldeanos apagan incendios mucho más rápido a su alrededor.';

  @override
  String get novFogoTitulo => '¡Fuego!';

  @override
  String get novFogoTexto =>
      'Ahora puedes prender fuego a los edificios enemigos (toca uno de sus edificios o elige Prender fuego en ¡Atacar!). El fuego crece y salta a los vecinos. Si llega a tu aldea, toca el edificio y manda apagarlo; un pozo cerca ayuda mucho.';

  @override
  String get formacaoLinha => 'Línea';

  @override
  String get formacaoBloco => 'Bloque';

  @override
  String get formacaoCunha => 'Cuña';

  @override
  String get formacaoEspalhada => 'Dispersa';

  @override
  String get loboDomesticado => '¡Lobo domesticado! Ahora es tu perro guardián.';

  @override
  String semComidaParaDomar(int n) {
    return 'Falta comida: domesticar cuesta $n.';
  }

  @override
  String caesDemais(int n) {
    return 'Ya tienes $n perros.';
  }

  @override
  String get cDomar => '¡Lobo cerca de la aldea! Toca Hacer para domesticarlo (30 de comida).';

  @override
  String get navio => 'Barco de guerra';

  @override
  String get descNavio => 'Dispara de lejos a barcos, la orilla y las armas de la costa.';

  @override
  String get reinoCavaleiros => 'Llegó el Reino de los Caballeros: ataca pronto y a caballo. Búscalo en el minimapa.';

  @override
  String get reinoArqueiros => 'Llegó el Reino de los Arqueros: flechas y torres. Búscalo en el minimapa.';

  @override
  String get reinoFortaleza => 'Llegó el Reino Fortaleza: torres y catapultas, tarda pero llega fuerte.';

  @override
  String get reinoMercador => 'Llegó el Reino Mercader: rico en oro, forma ejércitos grandes.';

  @override
  String get reinoHorda => '¡Una Horda Bárbara llegó al mapa y ya viene atacando!';

  @override
  String get vilaTomada => '¡Un reino enemigo tomó una de tus aldeas! Recupérala derribando su Centro.';

  @override
  String get catEconomia => 'Economía';

  @override
  String get catExercito => 'Ejército';

  @override
  String get catDefesa => 'Defensa';

  @override
  String get livreSalvoTitulo => 'Reino guardado';

  @override
  String get livreSalvoTexto => 'Tienes un reino en curso. ¿Quieres continuar donde lo dejaste o empezar uno nuevo?';

  @override
  String get comecarDeNovo => 'Empezar de nuevo';

  @override
  String get eraModerna => 'Era Moderna';

  @override
  String get eraModernaTexto =>
      'La civilización evolucionó: energía del viento y del sol, agua potable y tanques. Con energía el cuartel entrena más rápido; con agua la aldea crece y se cura mejor.';

  @override
  String get tanque => 'Tanque';

  @override
  String get descTanque =>
      'Cañón fuerte contra soldados y edificios. Lento. Necesita energía en la aldea. La balista es el arma antitanque.';

  @override
  String get eolica => 'Torre eólica';

  @override
  String get descEolica =>
      'Energía del viento (+1). La energía acelera el entrenamiento y la investigación y desbloquea el tanque.';

  @override
  String get estacaoAgua => 'Estación de agua';

  @override
  String get descEstacaoAgua =>
      'Agua potable: +10 de población (hasta 2 estaciones) y quien está en la base se cura 2 veces más rápido.';

  @override
  String get usinaSolar => 'Planta solar';

  @override
  String get descUsinaSolar => 'Energía del sol (+2). Más energía, entrenamiento e investigación más rápidos.';

  @override
  String get cEnergia => 'Haz energía: una torre eólica (o planta solar) acelera el cuartel y desbloquea el tanque.';

  @override
  String get cAgua => 'La aldea está llena. Una estación de agua da lugar a 10 personas más.';

  @override
  String get cAntitanque => '¡Tanque enemigo llegando! Pon una balista frente a la aldea: es el arma antitanque.';

  @override
  String get novEnergiaTitulo => '¡Energía!';

  @override
  String get novEnergiaTexto =>
      'Llegó la torre eólica: el viento se vuelve energía. Cada punto de energía hace el entrenamiento y la investigación 10% más rápidos.';

  @override
  String get novAguaTitulo => 'Agua potable';

  @override
  String get novAguaTexto =>
      'La estación de agua deja crecer la aldea más allá de las casas (+10 de población) y cura a los heridos en la base 2 veces más rápido.';

  @override
  String get novTanqueTitulo => '¡Tanque!';

  @override
  String get novTanqueTexto =>
      'El tanque derriba soldados y edificios con su cañón, pero solo sale de una aldea con energía. ¡Cuidado con las balistas: son el arma antitanque!';

  @override
  String get novSolarTitulo => 'Planta solar';

  @override
  String get novSolarTexto =>
      'La planta solar genera el doble de energía que la torre eólica. Cuentan hasta 6 de energía.';

  @override
  String exercitoCheio(int n) {
    return 'Ejército en el límite ($n soldados): el resto de la población es para los aldeanos. Construye casas o conquista aldeas para tener más.';
  }

  @override
  String get ouroNovo => '¡Apareció una veta de oro nueva en el mapa! Búscala en el minimapa y pon una mina.';

  @override
  String get terraNova =>
      '¡Tierras nuevas! La niebla se abrió y el mapa creció. Explora: hay bosques, minas y animales.';

  @override
  String limiteDeObras(int n) {
    return 'Tu reino ya tiene todos los edificios que aguanta el móvil (máximo $n). Derriba uno para construir otro.';
  }

  @override
  String get mundoCheio => '¡El mundo está lleno de gente! Espera a que caiga alguien para entrenar más.';
}
