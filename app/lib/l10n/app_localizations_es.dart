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
}
