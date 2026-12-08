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
  String get anuncioFalhou => 'El anuncio no cargó. Inténtalo de nuevo en un momento.';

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
  String get reverTutorial => 'Repetir el tutorial';

  @override
  String get tutorialVolta => 'Leo explicará todo de nuevo.';

  @override
  String get eraPedra => 'Edad de Piedra';

  @override
  String get eraBronze => 'Edad del Bronce';

  @override
  String get eraMedieval => 'Edad Media';

  @override
  String get eraImperial => 'Era Imperial';

  @override
  String get eraPedraTexto => 'Chozas, lanzas y mucho valor. Aquí aprendes lo básico.';

  @override
  String get eraBronzeTexto =>
      '¡Bienvenido al desierto! El Reino Rojo es más listo: ahora entrena y protege su castillo.';

  @override
  String get eraMedievalTexto => '¡Castillos con torres y murallas! Pronto un segundo reino entrará en la guerra.';

  @override
  String get eraImperialTexto => 'Llegó la nieve y los mapas son enormes. ¡Demuestra que eres el mayor emperador!';

  @override
  String get reinoAzul => 'Reino Azul';

  @override
  String get reinoVermelho => 'Reino Rojo';

  @override
  String get reinoLaranja => 'Reino Naranja';

  @override
  String get neutro => 'Nadie';

  @override
  String get aldeia => 'Aldea';

  @override
  String get fazenda => 'Granja';

  @override
  String get castelo => 'Castillo';

  @override
  String get poder => 'Poder';

  @override
  String get pausa => 'Pausa';

  @override
  String get continuar => 'Continuar';

  @override
  String get recomecar => 'Reiniciar nivel';

  @override
  String get sairDaFase => 'Volver a los niveles';

  @override
  String turnoMeta(int turno, int meta) {
    return 'Turno $turno · 3 estrellas hasta el $meta';
  }

  @override
  String vezDe(String reino) {
    return 'Juega el $reino…';
  }

  @override
  String reinoCaiu(String reino) {
    return '¡Cayó el castillo del $reino!';
  }

  @override
  String get toqueNoSeu => 'Toca uno de tus territorios (azul) para elegirlo.';

  @override
  String get toqueVizinho => 'Toca un vecino. Sello verde: ganas. Rojo: no ganas.';

  @override
  String get descansando => 'Ya actuó este turno: descansa hasta el próximo.';

  @override
  String infoSeu(String tipo, int nivel) {
    return '$tipo · nivel $nivel';
  }

  @override
  String get tropasPorTurno => 'tropas por turno';

  @override
  String get ouroPorTurno => 'oro por turno';

  @override
  String get muralha => 'de muralla';

  @override
  String get defesa => 'de defensa';

  @override
  String get tropas => 'tropas';

  @override
  String enviarTodas(int n) {
    return 'Todas\n$n';
  }

  @override
  String enviarMetade(int n) {
    return 'Mitad\n$n';
  }

  @override
  String treinar(int n) {
    return 'Entrenar +$n';
  }

  @override
  String get evoluir => 'Mejorar';

  @override
  String get nivelMaximo => 'Nivel máx.';

  @override
  String get conselho => 'Consejo';

  @override
  String get reforco => 'Refuerzo';

  @override
  String get catapulta => 'Catapulta';

  @override
  String get fimDoTurno => 'Fin del turno';

  @override
  String get reforcoOnde => 'Refuerzo: toca uno de tus territorios.';

  @override
  String get catapultaOnde => 'Catapulta: toca un territorio que no es tuyo.';

  @override
  String conselhoAtacar(String alvo) {
    return 'Consejo de Leo: ¡ataca esta $alvo!';
  }

  @override
  String conselhoMarchar(String alvo) {
    return 'Consejo de Leo: lleva tropas a esta $alvo.';
  }

  @override
  String get conselhoTreinar => 'Consejo de Leo: entrena tropas aquí (botón Entrenar).';

  @override
  String get conselhoEvoluir => 'Consejo de Leo: mejora este territorio (botón Mejorar).';

  @override
  String get conselhoPassar => 'Consejo de Leo: ¡todo listo! Toca Fin del turno.';

  @override
  String get vitoria => '¡VICTORIA!';

  @override
  String get derrota => '¡Cayó tu castillo!';

  @override
  String get derrotaTexto => 'No te rindas: protege mejor tu castillo e inténtalo otra vez.';

  @override
  String venceuEmTurnos(int turnos, int meta) {
    return 'Ganaste en $turnos turnos (3 estrellas hasta $meta)';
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
  String segundaChanceTexto(int n) {
    return 'vuelve al inicio del turno con +$n tropas';
  }

  @override
  String get tentarDeNovo => 'Intentar de nuevo';

  @override
  String get mapaDeFases => 'Mapa de niveles';

  @override
  String get tutOlaTitulo => '¡Hola, Majestad!';

  @override
  String get tutOlaTexto => 'Soy Leo, tu consejero. Te enseñaré a conquistar tierras. ¡Es fácil!';

  @override
  String get tutCasteloTitulo => 'Este es tu castillo';

  @override
  String get tutCasteloTexto => 'El azul es tu color. El número de abajo son tus tropas: ¡10 soldados listos!';

  @override
  String get tutPasso1 => 'Toca tu castillo.';

  @override
  String get tutPasso2 => 'Ahora toca la aldea. ¡El sello verde significa que ganas!';

  @override
  String get tutPasso3 => '¡Conquistada! Toca Fin del turno para que jueguen los demás.';

  @override
  String get tutTurnoTitulo => '¡Nuevo turno!';

  @override
  String get tutTurnoTexto => 'Tus territorios ganaron tropas nuevas. Para ganar, ¡conquista el castillo rojo!';

  @override
  String get tutPasso4 => 'Toca tu aldea…';

  @override
  String get tutPasso4b => '…¡y ahora el castillo rojo!';

  @override
  String get novTreinarTitulo => '¡Oro!';

  @override
  String novTreinarTexto(int tropas, int ouro) {
    return 'Cada turno ganas oro. Elige un territorio tuyo y toca Entrenar: +$tropas tropas por $ouro de oro.';
  }

  @override
  String get novConselhoTitulo => '¿Dudas? ¡Llámame!';

  @override
  String get novConselhoTexto => 'Toca Consejo y te muestro la mejor jugada.';

  @override
  String get novFazendasTitulo => 'Granjas';

  @override
  String get novFazendasTexto =>
      'Las granjas no hacen tropas, pero dan 3 de oro por turno. ¡Conquista granjas para entrenar más!';

  @override
  String get novEvoluirTitulo => 'Mejorar';

  @override
  String get novEvoluirTexto =>
      'Elige un territorio tuyo y toca Mejorar. Cada nivel da +1 tropa, +1 oro por turno y +1 de muralla.';

  @override
  String get novPoderesTitulo => '¡Poderes!';

  @override
  String novPoderesTexto(int n) {
    return 'Refuerzo: +$n tropas en un territorio tuyo. Catapulta: derriba la mitad de las tropas de un enemigo. ¡Toma 1 de cada!';
  }

  @override
  String get novMetadeTitulo => 'Todas o la mitad';

  @override
  String get novMetadeTexto =>
      'Con un territorio elegido, toca Mitad para enviar solo la mitad de las tropas y dejar guardia en casa.';

  @override
  String get novEspertoTitulo => 'Enemigo más listo';

  @override
  String get novEspertoTexto =>
      'Ahora el enemigo entrena, protege su castillo y ataca lo débil. ¡Deja guardia en tu castillo!';

  @override
  String get novDoisTitulo => '¡Dos enemigos!';

  @override
  String get novDoisTexto => 'El Reino Naranja también quiere el mundo. Pelean entre ellos: ¡aprovecha!';

  @override
  String get novImperadorTitulo => 'El Emperador';

  @override
  String get novImperadorTexto => 'Inteligencia máxima: combina ataques y caza tu castillo. ¡Protégelo bien!';

  @override
  String get ajuda1Titulo => 'Tu reino';

  @override
  String get ajuda1Texto =>
      'El azul eres tú. El número bajo cada lugar son sus tropas. Hay castillos, aldeas y granjas.';

  @override
  String get ajuda2Titulo => 'Atacar';

  @override
  String get ajuda2Texto =>
      'Toca un territorio tuyo y luego un vecino. Gana quien tiene más tropas (el castillo tiene +2 de muralla). Sello verde = victoria.';

  @override
  String get ajuda3Titulo => 'Oro';

  @override
  String ajuda3Texto(int tropas, int ouro) {
    return 'Cada turno ganas oro. Entrenar da +$tropas tropas por $ouro de oro. Mejorar hace el lugar más fuerte (las estrellitas).';
  }

  @override
  String get ajuda4Titulo => 'Fin del turno';

  @override
  String get ajuda4Texto =>
      'Cada territorio actúa una vez por turno (quien marchó descansa: zz). Al final del turno todos ganan tropas y juegan los enemigos.';

  @override
  String get ajuda5Titulo => 'Ganar';

  @override
  String get ajuda5Texto => 'Conquista los castillos enemigos. Gana rápido para 3 estrellas. ¿Dudas? Toca Consejo.';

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
  String reforcoTexto(int n) {
    return '+$n tropas en un territorio tuyo, al instante.';
  }

  @override
  String get catapultaTexto => 'Derriba la mitad de las tropas de un enemigo.';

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
}
