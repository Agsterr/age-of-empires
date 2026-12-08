import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Textos
/// returned by `Textos.of(context)`.
///
/// Applications need to include `Textos.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Textos.localizationsDelegates,
///   supportedLocales: Textos.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Textos.supportedLocales
/// property.
abstract class Textos {
  Textos(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Textos of(BuildContext context) {
    return Localizations.of<Textos>(context, Textos)!;
  }

  static const LocalizationsDelegate<Textos> delegate = _TextosDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('es'), Locale('pt')];

  /// No description provided for @nomeDoJogo.
  ///
  /// In pt, this message translates to:
  /// **'Reinos Max'**
  String get nomeDoJogo;

  /// No description provided for @logoReinos.
  ///
  /// In pt, this message translates to:
  /// **'REINOS'**
  String get logoReinos;

  /// No description provided for @jogar.
  ///
  /// In pt, this message translates to:
  /// **'JOGAR'**
  String get jogar;

  /// No description provided for @fases.
  ///
  /// In pt, this message translates to:
  /// **'Fases'**
  String get fases;

  /// No description provided for @tesouro.
  ///
  /// In pt, this message translates to:
  /// **'Tesouro'**
  String get tesouro;

  /// No description provided for @tesouroSub.
  ///
  /// In pt, this message translates to:
  /// **'Poderes, baú e moedas'**
  String get tesouroSub;

  /// No description provided for @comoJogar.
  ///
  /// In pt, this message translates to:
  /// **'Como jogar'**
  String get comoJogar;

  /// No description provided for @ajustes.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes'**
  String get ajustes;

  /// No description provided for @voltar.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get voltar;

  /// No description provided for @fechar.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get fechar;

  /// No description provided for @entendi.
  ///
  /// In pt, this message translates to:
  /// **'Entendi!'**
  String get entendi;

  /// No description provided for @anuncio.
  ///
  /// In pt, this message translates to:
  /// **'Anúncio'**
  String get anuncio;

  /// No description provided for @anuncioFalhou.
  ///
  /// In pt, this message translates to:
  /// **'O anúncio não carregou. Tente de novo daqui a pouco.'**
  String get anuncioFalhou;

  /// No description provided for @faseN.
  ///
  /// In pt, this message translates to:
  /// **'Fase {n}'**
  String faseN(int n);

  /// No description provided for @todasVencidas.
  ///
  /// In pt, this message translates to:
  /// **'Todas as fases vencidas!'**
  String get todasVencidas;

  /// No description provided for @estrelasDe.
  ///
  /// In pt, this message translates to:
  /// **'{n} de {total} estrelas'**
  String estrelasDe(int n, int total);

  /// No description provided for @idioma.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get idioma;

  /// No description provided for @idiomaAutomatico.
  ///
  /// In pt, this message translates to:
  /// **'Do aparelho'**
  String get idiomaAutomatico;

  /// No description provided for @vibracao.
  ///
  /// In pt, this message translates to:
  /// **'Vibração'**
  String get vibracao;

  /// No description provided for @reverTutorial.
  ///
  /// In pt, this message translates to:
  /// **'Rever o tutorial'**
  String get reverTutorial;

  /// No description provided for @tutorialVolta.
  ///
  /// In pt, this message translates to:
  /// **'O Leo vai explicar tudo de novo.'**
  String get tutorialVolta;

  /// No description provided for @eraPedra.
  ///
  /// In pt, this message translates to:
  /// **'Idade da Pedra'**
  String get eraPedra;

  /// No description provided for @eraBronze.
  ///
  /// In pt, this message translates to:
  /// **'Idade do Bronze'**
  String get eraBronze;

  /// No description provided for @eraMedieval.
  ///
  /// In pt, this message translates to:
  /// **'Idade Média'**
  String get eraMedieval;

  /// No description provided for @eraImperial.
  ///
  /// In pt, this message translates to:
  /// **'Era Imperial'**
  String get eraImperial;

  /// No description provided for @eraPedraTexto.
  ///
  /// In pt, this message translates to:
  /// **'Cabanas, lanças e muita coragem. Aqui você aprende o básico.'**
  String get eraPedraTexto;

  /// No description provided for @eraBronzeTexto.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao deserto! O Reino Vermelho ficou mais esperto: agora ele treina e protege o castelo.'**
  String get eraBronzeTexto;

  /// No description provided for @eraMedievalTexto.
  ///
  /// In pt, this message translates to:
  /// **'Castelos com torres e muralhas! Logo um segundo reino vai entrar na guerra.'**
  String get eraMedievalTexto;

  /// No description provided for @eraImperialTexto.
  ///
  /// In pt, this message translates to:
  /// **'A neve chegou e os mapas são enormes. Mostre que você é o maior imperador!'**
  String get eraImperialTexto;

  /// No description provided for @reinoAzul.
  ///
  /// In pt, this message translates to:
  /// **'Reino Azul'**
  String get reinoAzul;

  /// No description provided for @reinoVermelho.
  ///
  /// In pt, this message translates to:
  /// **'Reino Vermelho'**
  String get reinoVermelho;

  /// No description provided for @reinoLaranja.
  ///
  /// In pt, this message translates to:
  /// **'Reino Laranja'**
  String get reinoLaranja;

  /// No description provided for @neutro.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém'**
  String get neutro;

  /// No description provided for @aldeia.
  ///
  /// In pt, this message translates to:
  /// **'Aldeia'**
  String get aldeia;

  /// No description provided for @fazenda.
  ///
  /// In pt, this message translates to:
  /// **'Fazenda'**
  String get fazenda;

  /// No description provided for @castelo.
  ///
  /// In pt, this message translates to:
  /// **'Castelo'**
  String get castelo;

  /// No description provided for @poder.
  ///
  /// In pt, this message translates to:
  /// **'Poder'**
  String get poder;

  /// No description provided for @pausa.
  ///
  /// In pt, this message translates to:
  /// **'Pausa'**
  String get pausa;

  /// No description provided for @continuar.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get continuar;

  /// No description provided for @recomecar.
  ///
  /// In pt, this message translates to:
  /// **'Recomeçar a fase'**
  String get recomecar;

  /// No description provided for @sairDaFase.
  ///
  /// In pt, this message translates to:
  /// **'Sair para as fases'**
  String get sairDaFase;

  /// No description provided for @turnoMeta.
  ///
  /// In pt, this message translates to:
  /// **'Turno {turno} · 3 estrelas até o {meta}'**
  String turnoMeta(int turno, int meta);

  /// No description provided for @vezDe.
  ///
  /// In pt, this message translates to:
  /// **'Vez do {reino}…'**
  String vezDe(String reino);

  /// No description provided for @reinoCaiu.
  ///
  /// In pt, this message translates to:
  /// **'O castelo do {reino} caiu!'**
  String reinoCaiu(String reino);

  /// No description provided for @toqueNoSeu.
  ///
  /// In pt, this message translates to:
  /// **'Toque num território seu (azul) para escolher.'**
  String get toqueNoSeu;

  /// No description provided for @toqueVizinho.
  ///
  /// In pt, this message translates to:
  /// **'Toque num vizinho. Selo verde: você vence. Vermelho: não vence.'**
  String get toqueVizinho;

  /// No description provided for @descansando.
  ///
  /// In pt, this message translates to:
  /// **'Já agiu neste turno: descansa até o próximo.'**
  String get descansando;

  /// No description provided for @infoSeu.
  ///
  /// In pt, this message translates to:
  /// **'{tipo} · nível {nivel}'**
  String infoSeu(String tipo, int nivel);

  /// No description provided for @tropasPorTurno.
  ///
  /// In pt, this message translates to:
  /// **'tropas por turno'**
  String get tropasPorTurno;

  /// No description provided for @ouroPorTurno.
  ///
  /// In pt, this message translates to:
  /// **'ouro por turno'**
  String get ouroPorTurno;

  /// No description provided for @muralha.
  ///
  /// In pt, this message translates to:
  /// **'de muralha'**
  String get muralha;

  /// No description provided for @defesa.
  ///
  /// In pt, this message translates to:
  /// **'de defesa'**
  String get defesa;

  /// No description provided for @tropas.
  ///
  /// In pt, this message translates to:
  /// **'tropas'**
  String get tropas;

  /// No description provided for @enviarTodas.
  ///
  /// In pt, this message translates to:
  /// **'Todas\n{n}'**
  String enviarTodas(int n);

  /// No description provided for @enviarMetade.
  ///
  /// In pt, this message translates to:
  /// **'Metade\n{n}'**
  String enviarMetade(int n);

  /// No description provided for @treinar.
  ///
  /// In pt, this message translates to:
  /// **'Treinar +{n}'**
  String treinar(int n);

  /// No description provided for @evoluir.
  ///
  /// In pt, this message translates to:
  /// **'Evoluir'**
  String get evoluir;

  /// No description provided for @nivelMaximo.
  ///
  /// In pt, this message translates to:
  /// **'Nível máx.'**
  String get nivelMaximo;

  /// No description provided for @conselho.
  ///
  /// In pt, this message translates to:
  /// **'Conselho'**
  String get conselho;

  /// No description provided for @reforco.
  ///
  /// In pt, this message translates to:
  /// **'Reforço'**
  String get reforco;

  /// No description provided for @catapulta.
  ///
  /// In pt, this message translates to:
  /// **'Catapulta'**
  String get catapulta;

  /// No description provided for @fimDoTurno.
  ///
  /// In pt, this message translates to:
  /// **'Fim do turno'**
  String get fimDoTurno;

  /// No description provided for @reforcoOnde.
  ///
  /// In pt, this message translates to:
  /// **'Reforço: toque num território seu.'**
  String get reforcoOnde;

  /// No description provided for @catapultaOnde.
  ///
  /// In pt, this message translates to:
  /// **'Catapulta: toque num território que não é seu.'**
  String get catapultaOnde;

  /// No description provided for @conselhoAtacar.
  ///
  /// In pt, this message translates to:
  /// **'Conselho do Leo: ataque esta {alvo}!'**
  String conselhoAtacar(String alvo);

  /// No description provided for @conselhoMarchar.
  ///
  /// In pt, this message translates to:
  /// **'Conselho do Leo: leve tropas para esta {alvo}.'**
  String conselhoMarchar(String alvo);

  /// No description provided for @conselhoTreinar.
  ///
  /// In pt, this message translates to:
  /// **'Conselho do Leo: treine tropas aqui (botão Treinar).'**
  String get conselhoTreinar;

  /// No description provided for @conselhoEvoluir.
  ///
  /// In pt, this message translates to:
  /// **'Conselho do Leo: evolua este território (botão Evoluir).'**
  String get conselhoEvoluir;

  /// No description provided for @conselhoPassar.
  ///
  /// In pt, this message translates to:
  /// **'Conselho do Leo: tudo pronto! Toque em Fim do turno.'**
  String get conselhoPassar;

  /// No description provided for @vitoria.
  ///
  /// In pt, this message translates to:
  /// **'VITÓRIA!'**
  String get vitoria;

  /// No description provided for @derrota.
  ///
  /// In pt, this message translates to:
  /// **'O castelo caiu!'**
  String get derrota;

  /// No description provided for @derrotaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Não desanime: proteja melhor o seu castelo e tente de novo.'**
  String get derrotaTexto;

  /// No description provided for @venceuEmTurnos.
  ///
  /// In pt, this message translates to:
  /// **'Venceu em {turnos} turnos (3 estrelas até {meta})'**
  String venceuEmTurnos(int turnos, int meta);

  /// No description provided for @dobrarMoedas.
  ///
  /// In pt, this message translates to:
  /// **'Dobrar moedas'**
  String get dobrarMoedas;

  /// No description provided for @proximaFase.
  ///
  /// In pt, this message translates to:
  /// **'Próxima fase'**
  String get proximaFase;

  /// No description provided for @zerouOJogo.
  ///
  /// In pt, this message translates to:
  /// **'Você conquistou todas as eras!'**
  String get zerouOJogo;

  /// No description provided for @segundaChance.
  ///
  /// In pt, this message translates to:
  /// **'Segunda chance'**
  String get segundaChance;

  /// No description provided for @segundaChanceTexto.
  ///
  /// In pt, this message translates to:
  /// **'volta ao começo do turno com +{n} tropas'**
  String segundaChanceTexto(int n);

  /// No description provided for @tentarDeNovo.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get tentarDeNovo;

  /// No description provided for @mapaDeFases.
  ///
  /// In pt, this message translates to:
  /// **'Mapa de fases'**
  String get mapaDeFases;

  /// No description provided for @tutOlaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Olá, Majestade!'**
  String get tutOlaTitulo;

  /// No description provided for @tutOlaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Eu sou o Leo, seu conselheiro. Vou te ensinar a conquistar terras. É fácil!'**
  String get tutOlaTexto;

  /// No description provided for @tutCasteloTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Este é o seu castelo'**
  String get tutCasteloTitulo;

  /// No description provided for @tutCasteloTexto.
  ///
  /// In pt, this message translates to:
  /// **'Azul é a sua cor. O número embaixo são as suas tropas: 10 soldados prontos!'**
  String get tutCasteloTexto;

  /// No description provided for @tutPasso1.
  ///
  /// In pt, this message translates to:
  /// **'Toque no seu castelo.'**
  String get tutPasso1;

  /// No description provided for @tutPasso2.
  ///
  /// In pt, this message translates to:
  /// **'Agora toque na aldeia. O selo verde quer dizer que você vence!'**
  String get tutPasso2;

  /// No description provided for @tutPasso3.
  ///
  /// In pt, this message translates to:
  /// **'Conquistou! Toque em Fim do turno para os outros jogarem.'**
  String get tutPasso3;

  /// No description provided for @tutTurnoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Novo turno!'**
  String get tutTurnoTitulo;

  /// No description provided for @tutTurnoTexto.
  ///
  /// In pt, this message translates to:
  /// **'Seus territórios ganharam tropas novas. Para vencer, conquiste o castelo vermelho!'**
  String get tutTurnoTexto;

  /// No description provided for @tutPasso4.
  ///
  /// In pt, this message translates to:
  /// **'Toque na sua aldeia…'**
  String get tutPasso4;

  /// No description provided for @tutPasso4b.
  ///
  /// In pt, this message translates to:
  /// **'…e agora no castelo vermelho!'**
  String get tutPasso4b;

  /// No description provided for @novTreinarTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Ouro!'**
  String get novTreinarTitulo;

  /// No description provided for @novTreinarTexto.
  ///
  /// In pt, this message translates to:
  /// **'Todo turno você ganha ouro. Escolha um território seu e toque em Treinar: +{tropas} tropas por {ouro} de ouro.'**
  String novTreinarTexto(int tropas, int ouro);

  /// No description provided for @novConselhoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Na dúvida, me chame!'**
  String get novConselhoTitulo;

  /// No description provided for @novConselhoTexto.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Conselho e eu mostro a melhor jogada.'**
  String get novConselhoTexto;

  /// No description provided for @novFazendasTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Fazendas'**
  String get novFazendasTitulo;

  /// No description provided for @novFazendasTexto.
  ///
  /// In pt, this message translates to:
  /// **'Fazendas não fazem tropas, mas dão 3 de ouro por turno. Conquiste fazendas para treinar mais!'**
  String get novFazendasTexto;

  /// No description provided for @novEvoluirTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Evoluir'**
  String get novEvoluirTitulo;

  /// No description provided for @novEvoluirTexto.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um território seu e toque em Evoluir. Cada nível dá +1 tropa, +1 ouro por turno e +1 de muralha.'**
  String get novEvoluirTexto;

  /// No description provided for @novPoderesTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Poderes!'**
  String get novPoderesTitulo;

  /// No description provided for @novPoderesTexto.
  ///
  /// In pt, this message translates to:
  /// **'Reforço: +{n} tropas num território seu. Catapulta: derruba metade das tropas de um inimigo. Ganhe 1 de cada!'**
  String novPoderesTexto(int n);

  /// No description provided for @novMetadeTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Todas ou metade'**
  String get novMetadeTitulo;

  /// No description provided for @novMetadeTexto.
  ///
  /// In pt, this message translates to:
  /// **'Com um território escolhido, toque em Metade para mandar só metade das tropas e deixar guarda em casa.'**
  String get novMetadeTexto;

  /// No description provided for @novEspertoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Inimigo mais esperto'**
  String get novEspertoTitulo;

  /// No description provided for @novEspertoTexto.
  ///
  /// In pt, this message translates to:
  /// **'Agora o inimigo treina, protege o castelo e ataca o que estiver fraco. Deixe guarda no seu castelo!'**
  String get novEspertoTexto;

  /// No description provided for @novDoisTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Dois inimigos!'**
  String get novDoisTitulo;

  /// No description provided for @novDoisTexto.
  ///
  /// In pt, this message translates to:
  /// **'O Reino Laranja também quer o mundo. Eles brigam entre si: aproveite!'**
  String get novDoisTexto;

  /// No description provided for @novImperadorTitulo.
  ///
  /// In pt, this message translates to:
  /// **'O Imperador'**
  String get novImperadorTitulo;

  /// No description provided for @novImperadorTexto.
  ///
  /// In pt, this message translates to:
  /// **'Inteligência máxima: ele junta vários ataques e caça o seu castelo. Proteja-o bem!'**
  String get novImperadorTexto;

  /// No description provided for @ajuda1Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Seu reino'**
  String get ajuda1Titulo;

  /// No description provided for @ajuda1Texto.
  ///
  /// In pt, this message translates to:
  /// **'Azul é você. O número embaixo de cada lugar são as tropas. Há castelos, aldeias e fazendas.'**
  String get ajuda1Texto;

  /// No description provided for @ajuda2Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Atacar'**
  String get ajuda2Titulo;

  /// No description provided for @ajuda2Texto.
  ///
  /// In pt, this message translates to:
  /// **'Toque num território seu e depois num vizinho. Vence quem tem mais tropas (o castelo tem +2 de muralha). Selo verde = vitória.'**
  String get ajuda2Texto;

  /// No description provided for @ajuda3Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Ouro'**
  String get ajuda3Titulo;

  /// No description provided for @ajuda3Texto.
  ///
  /// In pt, this message translates to:
  /// **'Todo turno você ganha ouro. Treinar dá +{tropas} tropas por {ouro} de ouro. Evoluir deixa o lugar mais forte (as estrelinhas).'**
  String ajuda3Texto(int tropas, int ouro);

  /// No description provided for @ajuda4Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Fim do turno'**
  String get ajuda4Titulo;

  /// No description provided for @ajuda4Texto.
  ///
  /// In pt, this message translates to:
  /// **'Cada território age uma vez por turno (quem marchou descansa: zz). No fim do turno todos ganham tropas e os inimigos jogam.'**
  String get ajuda4Texto;

  /// No description provided for @ajuda5Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Vencer'**
  String get ajuda5Titulo;

  /// No description provided for @ajuda5Texto.
  ///
  /// In pt, this message translates to:
  /// **'Conquiste os castelos inimigos. Vença rápido para ganhar 3 estrelas. Na dúvida, toque em Conselho.'**
  String get ajuda5Texto;

  /// No description provided for @proximo.
  ///
  /// In pt, this message translates to:
  /// **'Próximo'**
  String get proximo;

  /// No description provided for @vamosJogar.
  ///
  /// In pt, this message translates to:
  /// **'Vamos lá!'**
  String get vamosJogar;

  /// No description provided for @bauDoDia.
  ///
  /// In pt, this message translates to:
  /// **'Baú do dia'**
  String get bauDoDia;

  /// No description provided for @bauTexto.
  ///
  /// In pt, this message translates to:
  /// **'Grátis uma vez por dia: {n} moedas e 1 Reforço.'**
  String bauTexto(int n);

  /// No description provided for @abrir.
  ///
  /// In pt, this message translates to:
  /// **'Abrir'**
  String get abrir;

  /// No description provided for @volteAmanha.
  ///
  /// In pt, this message translates to:
  /// **'Volte amanhã'**
  String get volteAmanha;

  /// No description provided for @bauAberto.
  ///
  /// In pt, this message translates to:
  /// **'Baú aberto! Volte amanhã para outro.'**
  String get bauAberto;

  /// No description provided for @reforcoTexto.
  ///
  /// In pt, this message translates to:
  /// **'+{n} tropas num território seu, na hora.'**
  String reforcoTexto(int n);

  /// No description provided for @catapultaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Derruba metade das tropas de um inimigo.'**
  String get catapultaTexto;

  /// No description provided for @moedasGratis.
  ///
  /// In pt, this message translates to:
  /// **'Moedas grátis'**
  String get moedasGratis;

  /// No description provided for @moedasGratisTexto.
  ///
  /// In pt, this message translates to:
  /// **'Assista a um anúncio e ganhe {n} moedas.'**
  String moedasGratisTexto(int n);

  /// No description provided for @assistir.
  ///
  /// In pt, this message translates to:
  /// **'Assistir'**
  String get assistir;

  /// No description provided for @gratis.
  ///
  /// In pt, this message translates to:
  /// **'Grátis'**
  String get gratis;

  /// No description provided for @faltamMoedas.
  ///
  /// In pt, this message translates to:
  /// **'Faltam moedas. Vença fases ou abra o baú do dia!'**
  String get faltamMoedas;

  /// No description provided for @comprado.
  ///
  /// In pt, this message translates to:
  /// **'Comprado!'**
  String get comprado;
}

class _TextosDelegate extends LocalizationsDelegate<Textos> {
  const _TextosDelegate();

  @override
  Future<Textos> load(Locale locale) {
    return SynchronousFuture<Textos>(lookupTextos(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_TextosDelegate old) => false;
}

Textos lookupTextos(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return TextosEn();
    case 'es':
      return TextosEs();
    case 'pt':
      return TextosPt();
  }

  throw FlutterError(
    'Textos.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
