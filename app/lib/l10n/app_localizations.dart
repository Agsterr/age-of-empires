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

  /// No description provided for @sons.
  ///
  /// In pt, this message translates to:
  /// **'Sons'**
  String get sons;

  /// No description provided for @fatoColheita.
  ///
  /// In pt, this message translates to:
  /// **'Colheita farta! Chegou comida para o reino.'**
  String get fatoColheita;

  /// No description provided for @fatoLenhadores.
  ///
  /// In pt, this message translates to:
  /// **'Lenhadores amigos deixaram madeira na vila.'**
  String get fatoLenhadores;

  /// No description provided for @fatoMercador.
  ///
  /// In pt, this message translates to:
  /// **'Um mercador viajante pagou pela passagem em ouro.'**
  String get fatoMercador;

  /// No description provided for @fatoRefugiados.
  ///
  /// In pt, this message translates to:
  /// **'Refugiados chegaram e viraram aldeões seus!'**
  String get fatoRefugiados;

  /// No description provided for @musica.
  ///
  /// In pt, this message translates to:
  /// **'Música'**
  String get musica;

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
  /// **'Cabanas, lanças e muita coragem. Aqui você aprende o básico: aldeões, casas e guerreiros.'**
  String get eraPedraTexto;

  /// No description provided for @eraBronzeTexto.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao deserto! Chegaram os cavaleiros, rápidos e fortes contra arqueiros.'**
  String get eraBronzeTexto;

  /// No description provided for @eraMedievalTexto.
  ///
  /// In pt, this message translates to:
  /// **'Castelos, catapultas e dois reinos inimigos ao mesmo tempo. Cuide bem da sua vila!'**
  String get eraMedievalTexto;

  /// No description provided for @eraImperialTexto.
  ///
  /// In pt, this message translates to:
  /// **'A neve chegou e os inimigos estão mais espertos do que nunca. Mostre que você é o maior imperador!'**
  String get eraImperialTexto;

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

  /// No description provided for @comida.
  ///
  /// In pt, this message translates to:
  /// **'Comida'**
  String get comida;

  /// No description provided for @madeira.
  ///
  /// In pt, this message translates to:
  /// **'Madeira'**
  String get madeira;

  /// No description provided for @ouro.
  ///
  /// In pt, this message translates to:
  /// **'Ouro'**
  String get ouro;

  /// No description provided for @populacao.
  ///
  /// In pt, this message translates to:
  /// **'População'**
  String get populacao;

  /// No description provided for @aldeoes.
  ///
  /// In pt, this message translates to:
  /// **'Aldeões (toque + para mandar mais)'**
  String get aldeoes;

  /// No description provided for @parados.
  ///
  /// In pt, this message translates to:
  /// **'{n} parados!'**
  String parados(int n);

  /// No description provided for @aldeao.
  ///
  /// In pt, this message translates to:
  /// **'Aldeão'**
  String get aldeao;

  /// No description provided for @guerreiro.
  ///
  /// In pt, this message translates to:
  /// **'Guerreiro'**
  String get guerreiro;

  /// No description provided for @arqueiro.
  ///
  /// In pt, this message translates to:
  /// **'Arqueiro'**
  String get arqueiro;

  /// No description provided for @cavaleiro.
  ///
  /// In pt, this message translates to:
  /// **'Cavaleiro'**
  String get cavaleiro;

  /// No description provided for @catapulta.
  ///
  /// In pt, this message translates to:
  /// **'Catapulta'**
  String get catapulta;

  /// No description provided for @descAldeao.
  ///
  /// In pt, this message translates to:
  /// **'Coleta recursos e constrói.'**
  String get descAldeao;

  /// No description provided for @descGuerreiro.
  ///
  /// In pt, this message translates to:
  /// **'Luta de perto. Forte contra cavaleiros.'**
  String get descGuerreiro;

  /// No description provided for @descArqueiro.
  ///
  /// In pt, this message translates to:
  /// **'Atira de longe. Forte contra guerreiros.'**
  String get descArqueiro;

  /// No description provided for @descCavaleiro.
  ///
  /// In pt, this message translates to:
  /// **'Rápido. Forte contra arqueiros e catapultas.'**
  String get descCavaleiro;

  /// No description provided for @descCatapulta.
  ///
  /// In pt, this message translates to:
  /// **'Derruba prédios de longe.'**
  String get descCatapulta;

  /// No description provided for @centro.
  ///
  /// In pt, this message translates to:
  /// **'Centro da Vila'**
  String get centro;

  /// No description provided for @casa.
  ///
  /// In pt, this message translates to:
  /// **'Casa'**
  String get casa;

  /// No description provided for @fazenda.
  ///
  /// In pt, this message translates to:
  /// **'Fazenda'**
  String get fazenda;

  /// No description provided for @quartel.
  ///
  /// In pt, this message translates to:
  /// **'Quartel'**
  String get quartel;

  /// No description provided for @torre.
  ///
  /// In pt, this message translates to:
  /// **'Torre'**
  String get torre;

  /// No description provided for @descCentro.
  ///
  /// In pt, this message translates to:
  /// **'Cria aldeões e guarda os recursos. Atira flechas nos inimigos.'**
  String get descCentro;

  /// No description provided for @descCasa.
  ///
  /// In pt, this message translates to:
  /// **'+5 de população.'**
  String get descCasa;

  /// No description provided for @descFazenda.
  ///
  /// In pt, this message translates to:
  /// **'Comida que nunca acaba (1 aldeão trabalha nela).'**
  String get descFazenda;

  /// No description provided for @descQuartel.
  ///
  /// In pt, this message translates to:
  /// **'Treina soldados.'**
  String get descQuartel;

  /// No description provided for @descTorre.
  ///
  /// In pt, this message translates to:
  /// **'Atira flechas nos inimigos que chegam perto.'**
  String get descTorre;

  /// No description provided for @doInimigo.
  ///
  /// In pt, this message translates to:
  /// **'Do inimigo. Toque em Atacar para mandar seu exército.'**
  String get doInimigo;

  /// No description provided for @construindo.
  ///
  /// In pt, this message translates to:
  /// **'Construindo… {p}%'**
  String construindo(int p);

  /// No description provided for @construir.
  ///
  /// In pt, this message translates to:
  /// **'Construir'**
  String get construir;

  /// No description provided for @atacar.
  ///
  /// In pt, this message translates to:
  /// **'Atacar!'**
  String get atacar;

  /// No description provided for @defender.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para casa'**
  String get defender;

  /// No description provided for @exercito.
  ///
  /// In pt, this message translates to:
  /// **'Exército'**
  String get exercito;

  /// No description provided for @cancelar.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// No description provided for @escolhaPredio.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o que construir.'**
  String get escolhaPredio;

  /// No description provided for @colocarOnde.
  ///
  /// In pt, this message translates to:
  /// **'Toque no mapa onde quer construir, ou use o lugar que brilha.'**
  String get colocarOnde;

  /// No description provided for @lugarSugerido.
  ///
  /// In pt, this message translates to:
  /// **'Pôr no lugar que brilha'**
  String get lugarSugerido;

  /// No description provided for @aquiNao.
  ///
  /// In pt, this message translates to:
  /// **'Aqui não dá: escolha um lugar livre perto da sua vila.'**
  String get aquiNao;

  /// No description provided for @faltaRecurso.
  ///
  /// In pt, this message translates to:
  /// **'Faltam recursos. Mande mais aldeões coletar!'**
  String get faltaRecurso;

  /// No description provided for @populacaoCheia.
  ///
  /// In pt, this message translates to:
  /// **'População cheia: construa uma casa!'**
  String get populacaoCheia;

  /// No description provided for @liberaNaFase.
  ///
  /// In pt, this message translates to:
  /// **'Libera na fase {n}.'**
  String liberaNaFase(int n);

  /// No description provided for @semSoldados.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não tem soldados. Construa um quartel e treine!'**
  String get semSoldados;

  /// No description provided for @semAldeao.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum aldeão livre.'**
  String get semAldeao;

  /// No description provided for @semFonte.
  ///
  /// In pt, this message translates to:
  /// **'Não há {recurso} por perto.'**
  String semFonte(String recurso);

  /// No description provided for @selecionados.
  ///
  /// In pt, this message translates to:
  /// **'{n} escolhidos'**
  String selecionados(int n);

  /// No description provided for @dicaAldeaoSelecionado.
  ///
  /// In pt, this message translates to:
  /// **'Toque numa árvore, frutas, mina ou obra para mandar.'**
  String get dicaAldeaoSelecionado;

  /// No description provided for @dicaSoldadoSelecionado.
  ///
  /// In pt, this message translates to:
  /// **'Toque no mapa para ir ou num inimigo para atacar.'**
  String get dicaSoldadoSelecionado;

  /// No description provided for @velocidade.
  ///
  /// In pt, this message translates to:
  /// **'Velocidade'**
  String get velocidade;

  /// No description provided for @fazer.
  ///
  /// In pt, this message translates to:
  /// **'Fazer'**
  String get fazer;

  /// No description provided for @reforco.
  ///
  /// In pt, this message translates to:
  /// **'Reforço'**
  String get reforco;

  /// No description provided for @carroca.
  ///
  /// In pt, this message translates to:
  /// **'Carroça'**
  String get carroca;

  /// No description provided for @objDestruir.
  ///
  /// In pt, this message translates to:
  /// **'Derrube o Centro da Vila inimigo'**
  String get objDestruir;

  /// No description provided for @objSobreviver.
  ///
  /// In pt, this message translates to:
  /// **'Ondas {atual}/{total} · próxima em {seg}s'**
  String objSobreviver(int atual, int total, int seg);

  /// No description provided for @objUltimaOnda.
  ///
  /// In pt, this message translates to:
  /// **'Derrote a última onda!'**
  String get objUltimaOnda;

  /// No description provided for @objJuntar.
  ///
  /// In pt, this message translates to:
  /// **'Colete: {lista}'**
  String objJuntar(String lista);

  /// No description provided for @cDefender.
  ///
  /// In pt, this message translates to:
  /// **'Inimigos na sua vila! Toque aqui para defender.'**
  String get cDefender;

  /// No description provided for @cObraParada.
  ///
  /// In pt, this message translates to:
  /// **'Uma obra ficou sem ninguém. Mande um aldeão.'**
  String get cObraParada;

  /// No description provided for @cAldeoesParados.
  ///
  /// In pt, this message translates to:
  /// **'Tem aldeão parado! Mande trabalhar.'**
  String get cAldeoesParados;

  /// No description provided for @cCasa.
  ///
  /// In pt, this message translates to:
  /// **'População quase cheia: construa uma casa.'**
  String get cCasa;

  /// No description provided for @cAldeao.
  ///
  /// In pt, this message translates to:
  /// **'Crie mais aldeões: mais aldeões, mais recursos.'**
  String get cAldeao;

  /// No description provided for @cQuartel.
  ///
  /// In pt, this message translates to:
  /// **'Construa um quartel para treinar soldados.'**
  String get cQuartel;

  /// No description provided for @cFazenda.
  ///
  /// In pt, this message translates to:
  /// **'A comida acabou por perto: construa uma fazenda.'**
  String get cFazenda;

  /// No description provided for @cOuro.
  ///
  /// In pt, this message translates to:
  /// **'Mande aldeões para a mina de ouro.'**
  String get cOuro;

  /// No description provided for @cTreinar.
  ///
  /// In pt, this message translates to:
  /// **'Treine soldados no quartel.'**
  String get cTreinar;

  /// No description provided for @cAtacar.
  ///
  /// In pt, this message translates to:
  /// **'Seu exército está forte: hora de atacar!'**
  String get cAtacar;

  /// No description provided for @cJuntar.
  ///
  /// In pt, this message translates to:
  /// **'Mande mais aldeões coletar o que falta.'**
  String get cJuntar;

  /// No description provided for @cTudoCerto.
  ///
  /// In pt, this message translates to:
  /// **'Tudo certo! Continue assim.'**
  String get cTudoCerto;

  /// No description provided for @vitoria.
  ///
  /// In pt, this message translates to:
  /// **'VITÓRIA!'**
  String get vitoria;

  /// No description provided for @derrota.
  ///
  /// In pt, this message translates to:
  /// **'A vila caiu!'**
  String get derrota;

  /// No description provided for @derrotaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Não desanime: treine soldados antes e proteja o Centro da Vila.'**
  String get derrotaTexto;

  /// No description provided for @venceuEm.
  ///
  /// In pt, this message translates to:
  /// **'Venceu em {tempo} (3 estrelas até {meta})'**
  String venceuEm(String tempo, String meta);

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
  /// **'a vila volta inteira, com 3 soldados'**
  String get segundaChanceTexto;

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
  /// **'Eu sou o Leo, seu conselheiro. Vou te ensinar a montar uma vila, criar um exército e derrubar o castelo inimigo. É fácil!'**
  String get tutOlaTexto;

  /// No description provided for @tut1.
  ///
  /// In pt, this message translates to:
  /// **'Este é o seu Centro da Vila. Toque nele!'**
  String get tut1;

  /// No description provided for @tut2.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Aldeão para criar mais um (custa comida).'**
  String get tut2;

  /// No description provided for @tut3.
  ///
  /// In pt, this message translates to:
  /// **'Agora toque numa árvore: um aldeão vai cortar madeira.'**
  String get tut3;

  /// No description provided for @tut4.
  ///
  /// In pt, this message translates to:
  /// **'Toque nas frutinhas vermelhas: um aldeão vai buscar comida.'**
  String get tut4;

  /// No description provided for @tut5.
  ///
  /// In pt, this message translates to:
  /// **'Casas deixam a vila crescer. Toque em Construir e escolha a Casa.'**
  String get tut5;

  /// No description provided for @tut6.
  ///
  /// In pt, this message translates to:
  /// **'Agora um Quartel, para treinar soldados: Construir e depois Quartel.'**
  String get tut6;

  /// No description provided for @tut7.
  ///
  /// In pt, this message translates to:
  /// **'Quando o quartel ficar pronto, toque nele.'**
  String get tut7;

  /// No description provided for @tut8.
  ///
  /// In pt, this message translates to:
  /// **'Treine 4 guerreiros (toque 4 vezes em Guerreiro).'**
  String get tut8;

  /// No description provided for @tut9.
  ///
  /// In pt, this message translates to:
  /// **'Exército pronto! Toque em Atacar!'**
  String get tut9;

  /// No description provided for @tut10.
  ///
  /// In pt, this message translates to:
  /// **'Seus guerreiros vão derrubar o castelo vermelho. Vamos!'**
  String get tut10;

  /// No description provided for @novFazendaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Fazendas'**
  String get novFazendaTitulo;

  /// No description provided for @novFazendaTexto.
  ///
  /// In pt, this message translates to:
  /// **'As frutinhas acabam. Construa fazendas: elas dão comida para sempre!'**
  String get novFazendaTexto;

  /// No description provided for @novJuntarTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Missão: coletar'**
  String get novJuntarTitulo;

  /// No description provided for @novJuntarTexto.
  ///
  /// In pt, this message translates to:
  /// **'Nesta fase você vence coletando os recursos que aparecem lá em cima. Mande muitos aldeões trabalhar!'**
  String get novJuntarTexto;

  /// No description provided for @novTorreTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Torres'**
  String get novTorreTitulo;

  /// No description provided for @novTorreTexto.
  ///
  /// In pt, this message translates to:
  /// **'Torres atiram flechas sozinhas nos inimigos. Construa perto da sua vila.'**
  String get novTorreTexto;

  /// No description provided for @novSobreviverTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Missão: aguentar'**
  String get novSobreviverTitulo;

  /// No description provided for @novSobreviverTexto.
  ///
  /// In pt, this message translates to:
  /// **'Ondas de inimigos vão chegar por cima do mapa. Treine soldados e aguente todas!'**
  String get novSobreviverTexto;

  /// No description provided for @novArqueiroTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Arqueiros'**
  String get novArqueiroTitulo;

  /// No description provided for @novArqueiroTexto.
  ///
  /// In pt, this message translates to:
  /// **'Arqueiros atiram de longe e vencem guerreiros. Precisam de madeira e ouro.'**
  String get novArqueiroTexto;

  /// No description provided for @novCavaleiroTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Cavaleiros'**
  String get novCavaleiroTitulo;

  /// No description provided for @novCavaleiroTexto.
  ///
  /// In pt, this message translates to:
  /// **'Cavaleiros são rápidos e fortes contra arqueiros. Guerreiros são bons contra eles.'**
  String get novCavaleiroTexto;

  /// No description provided for @novCatapultaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Catapultas'**
  String get novCatapultaTitulo;

  /// No description provided for @novCatapultaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Catapultas derrubam prédios de longe. Proteja-as dos cavaleiros!'**
  String get novCatapultaTexto;

  /// No description provided for @novDoisInimigosTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Dois inimigos!'**
  String get novDoisInimigosTitulo;

  /// No description provided for @novDoisInimigosTexto.
  ///
  /// In pt, this message translates to:
  /// **'O Reino Laranja também quer a sua vila. O mapa ficou maior: arraste o dedo para andar por ele. Derrube os dois Centros da Vila!'**
  String get novDoisInimigosTexto;

  /// No description provided for @novImperadorTitulo.
  ///
  /// In pt, this message translates to:
  /// **'O Imperador'**
  String get novImperadorTitulo;

  /// No description provided for @novImperadorTexto.
  ///
  /// In pt, this message translates to:
  /// **'Inteligência máxima: ele ataca cedo e com exércitos misturados. Defenda-se bem!'**
  String get novImperadorTexto;

  /// No description provided for @novPoderesTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Poderes!'**
  String get novPoderesTitulo;

  /// No description provided for @novPoderesTexto.
  ///
  /// In pt, this message translates to:
  /// **'Reforço: 3 soldados aparecem na sua vila. Carroça: +100 de cada recurso. Você ganhou 1 de cada!'**
  String get novPoderesTexto;

  /// No description provided for @ajuda1Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Aldeões'**
  String get ajuda1Titulo;

  /// No description provided for @ajuda1Texto.
  ///
  /// In pt, this message translates to:
  /// **'Aldeões coletam comida (frutas e fazendas), madeira (árvores) e ouro (minas). Toque num recurso e um aldeão vai buscar.'**
  String get ajuda1Texto;

  /// No description provided for @ajuda2Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Construir'**
  String get ajuda2Titulo;

  /// No description provided for @ajuda2Texto.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Construir, escolha o prédio e toque no mapa. Casas aumentam a população; o quartel treina soldados.'**
  String get ajuda2Texto;

  /// No description provided for @ajuda3Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Exército'**
  String get ajuda3Titulo;

  /// No description provided for @ajuda3Texto.
  ///
  /// In pt, this message translates to:
  /// **'Toque no quartel para treinar. Guerreiro vence cavaleiro, cavaleiro vence arqueiro, arqueiro vence guerreiro.'**
  String get ajuda3Texto;

  /// No description provided for @ajuda4Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Atacar'**
  String get ajuda4Titulo;

  /// No description provided for @ajuda4Texto.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Atacar! e todo o exército vai até o inimigo. Ou toque num soldado e depois num inimigo. Segure o dedo e arraste para escolher vários.'**
  String get ajuda4Texto;

  /// No description provided for @ajuda5Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Vencer'**
  String get ajuda5Titulo;

  /// No description provided for @ajuda5Texto.
  ///
  /// In pt, this message translates to:
  /// **'Cumpra a missão lá em cima; rápido vale 3 estrelas. Mapa grande? Arraste o dedo para andar. Na dúvida, toque no Leo!'**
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
  /// **'3 soldados aparecem na sua vila, na hora.'**
  String get reforcoTexto;

  /// No description provided for @carrocaTexto.
  ///
  /// In pt, this message translates to:
  /// **'+100 de comida, madeira e ouro.'**
  String get carrocaTexto;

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

  /// No description provided for @auto.
  ///
  /// In pt, this message translates to:
  /// **'Auto'**
  String get auto;

  /// No description provided for @autoLigado.
  ///
  /// In pt, this message translates to:
  /// **'Auto ligado'**
  String get autoLigado;

  /// No description provided for @autoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Modo automático'**
  String get autoTitulo;

  /// No description provided for @autoTexto.
  ///
  /// In pt, this message translates to:
  /// **'Ligue o que a vila faz sozinha. Atacar continua com você.'**
  String get autoTexto;

  /// No description provided for @autoAldeoes.
  ///
  /// In pt, this message translates to:
  /// **'Aldeões'**
  String get autoAldeoes;

  /// No description provided for @autoAldeoesTexto.
  ///
  /// In pt, this message translates to:
  /// **'Cria aldeões e põe os parados para trabalhar'**
  String get autoAldeoesTexto;

  /// No description provided for @autoConstrucoes.
  ///
  /// In pt, this message translates to:
  /// **'Construções'**
  String get autoConstrucoes;

  /// No description provided for @autoConstrucoesTexto.
  ///
  /// In pt, this message translates to:
  /// **'Casas, fazendas e quartel quando precisar'**
  String get autoConstrucoesTexto;

  /// No description provided for @autoSoldados.
  ///
  /// In pt, this message translates to:
  /// **'Soldados'**
  String get autoSoldados;

  /// No description provided for @autoSoldadosTexto.
  ///
  /// In pt, this message translates to:
  /// **'Treina soldados no quartel'**
  String get autoSoldadosTexto;

  /// No description provided for @eraOuro.
  ///
  /// In pt, this message translates to:
  /// **'Era do Ouro'**
  String get eraOuro;

  /// No description provided for @eraLendaria.
  ///
  /// In pt, this message translates to:
  /// **'Era Lendária'**
  String get eraLendaria;

  /// No description provided for @eraOuroTexto.
  ///
  /// In pt, this message translates to:
  /// **'O outono pintou o reino de dourado. Agora há rios no caminho: os exércitos só passam pelas pontes!'**
  String get eraOuroTexto;

  /// No description provided for @eraLendariaTexto.
  ///
  /// In pt, this message translates to:
  /// **'A terra mágica dos reinos lendários. Dois imperadores contra você e rios por toda parte. Só os maiores chegam ao fim!'**
  String get eraLendariaTexto;

  /// No description provided for @novRioTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Rio com pontes'**
  String get novRioTitulo;

  /// No description provided for @novRioTexto.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém atravessa a água: todo mundo passa pelas pontes. Uma torre perto da ponte segura muitos inimigos!'**
  String get novRioTexto;

  /// No description provided for @novTresInimigosTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Três reinos!'**
  String get novTresInimigosTitulo;

  /// No description provided for @novTresInimigosTexto.
  ///
  /// In pt, this message translates to:
  /// **'O Reino Roxo entrou na guerra. Arraste o dedo para andar pelo mapa e toque no mapinha do canto para ir longe. Derrube os três Centros da Vila!'**
  String get novTresInimigosTexto;

  /// No description provided for @continuarGrande.
  ///
  /// In pt, this message translates to:
  /// **'CONTINUAR'**
  String get continuarGrande;

  /// No description provided for @partidaRetomada.
  ///
  /// In pt, this message translates to:
  /// **'Partida salva: continuando de onde parou!'**
  String get partidaRetomada;

  /// No description provided for @salvaSozinha.
  ///
  /// In pt, this message translates to:
  /// **'A partida fica salva sozinha: pode sair e continuar depois.'**
  String get salvaSozinha;

  /// No description provided for @viveiro.
  ///
  /// In pt, this message translates to:
  /// **'Viveiro'**
  String get viveiro;

  /// No description provided for @mina.
  ///
  /// In pt, this message translates to:
  /// **'Mina de ouro'**
  String get mina;

  /// No description provided for @mercado.
  ///
  /// In pt, this message translates to:
  /// **'Mercado'**
  String get mercado;

  /// No description provided for @muro.
  ///
  /// In pt, this message translates to:
  /// **'Muro'**
  String get muro;

  /// No description provided for @ferraria.
  ///
  /// In pt, this message translates to:
  /// **'Forja'**
  String get ferraria;

  /// No description provided for @madeireira.
  ///
  /// In pt, this message translates to:
  /// **'Madeireira'**
  String get madeireira;

  /// No description provided for @descViveiro.
  ///
  /// In pt, this message translates to:
  /// **'Plantação de árvores: um aldeão tira madeira dela e ela nunca acaba.'**
  String get descViveiro;

  /// No description provided for @descMina.
  ///
  /// In pt, this message translates to:
  /// **'Construa em cima do ouro: tira ouro sozinha e guarda o ouro dos aldeões.'**
  String get descMina;

  /// No description provided for @descMercado.
  ///
  /// In pt, this message translates to:
  /// **'Troque o que sobra por ouro e compre o que falta.'**
  String get descMercado;

  /// No description provided for @descMuro.
  ///
  /// In pt, this message translates to:
  /// **'Barra o inimigo. Seus aldeões e soldados passam pelo portão.'**
  String get descMuro;

  /// No description provided for @descFerraria.
  ///
  /// In pt, this message translates to:
  /// **'Pesquise tecnologias: armas, armaduras, torres, muros e ferramentas.'**
  String get descFerraria;

  /// No description provided for @descMadeireira.
  ///
  /// In pt, this message translates to:
  /// **'Construa perto da floresta: os lenhadores guardam a madeira aqui e andam menos.'**
  String get descMadeireira;

  /// No description provided for @tecArmas.
  ///
  /// In pt, this message translates to:
  /// **'Armas'**
  String get tecArmas;

  /// No description provided for @tecArmaduras.
  ///
  /// In pt, this message translates to:
  /// **'Armaduras'**
  String get tecArmaduras;

  /// No description provided for @tecTorres.
  ///
  /// In pt, this message translates to:
  /// **'Torres fortes'**
  String get tecTorres;

  /// No description provided for @tecMuros.
  ///
  /// In pt, this message translates to:
  /// **'Muros de pedra'**
  String get tecMuros;

  /// No description provided for @tecFerramentas.
  ///
  /// In pt, this message translates to:
  /// **'Ferramentas'**
  String get tecFerramentas;

  /// No description provided for @descTecArmas.
  ///
  /// In pt, this message translates to:
  /// **'Soldados batem 20% mais forte.'**
  String get descTecArmas;

  /// No description provided for @descTecArmaduras.
  ///
  /// In pt, this message translates to:
  /// **'Soldados aguentam 20% mais.'**
  String get descTecArmaduras;

  /// No description provided for @descTecTorres.
  ///
  /// In pt, this message translates to:
  /// **'Torres e Centro atiram mais forte, mais longe e aguentam mais.'**
  String get descTecTorres;

  /// No description provided for @descTecMuros.
  ///
  /// In pt, this message translates to:
  /// **'Muros viram pedra: o dobro de vida.'**
  String get descTecMuros;

  /// No description provided for @descTecFerramentas.
  ///
  /// In pt, this message translates to:
  /// **'Aldeões coletam 20% mais rápido.'**
  String get descTecFerramentas;

  /// No description provided for @pesquisada.
  ///
  /// In pt, this message translates to:
  /// **'Pronta'**
  String get pesquisada;

  /// No description provided for @rankRecruta.
  ///
  /// In pt, this message translates to:
  /// **'Recruta'**
  String get rankRecruta;

  /// No description provided for @rankVeterano.
  ///
  /// In pt, this message translates to:
  /// **'Veterano'**
  String get rankVeterano;

  /// No description provided for @rankElite.
  ///
  /// In pt, this message translates to:
  /// **'Elite'**
  String get rankElite;

  /// No description provided for @rankHeroi.
  ///
  /// In pt, this message translates to:
  /// **'Herói'**
  String get rankHeroi;

  /// No description provided for @descRank.
  ///
  /// In pt, this message translates to:
  /// **'Quanto mais luta, mais forte e esperto fica.'**
  String get descRank;

  /// No description provided for @vender.
  ///
  /// In pt, this message translates to:
  /// **'Vender 100'**
  String get vender;

  /// No description provided for @comprar.
  ///
  /// In pt, this message translates to:
  /// **'Comprar 100'**
  String get comprar;

  /// No description provided for @cMadeireira.
  ///
  /// In pt, this message translates to:
  /// **'A floresta está longe! Construa uma Madeireira perto das árvores.'**
  String get cMadeireira;

  /// No description provided for @cViveiro.
  ///
  /// In pt, this message translates to:
  /// **'Acabaram as árvores perto! Construa um Viveiro e mande um aldeão.'**
  String get cViveiro;

  /// No description provided for @cVender.
  ///
  /// In pt, this message translates to:
  /// **'Sobrou muito! Venda no Mercado para ganhar ouro.'**
  String get cVender;

  /// No description provided for @cFerraria.
  ///
  /// In pt, this message translates to:
  /// **'Construa uma Forja para melhorar suas tropas.'**
  String get cFerraria;

  /// No description provided for @cPesquisar.
  ///
  /// In pt, this message translates to:
  /// **'Exército pronto! Pesquise uma tecnologia na Forja.'**
  String get cPesquisar;

  /// No description provided for @novMadeireiraTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Madeireira'**
  String get novMadeireiraTitulo;

  /// No description provided for @novMadeireiraTexto.
  ///
  /// In pt, this message translates to:
  /// **'Construa a Madeireira perto da floresta: os lenhadores guardam a madeira ali e trabalham muito mais rápido.'**
  String get novMadeireiraTexto;

  /// No description provided for @novMuroTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Muros e veteranos'**
  String get novMuroTitulo;

  /// No description provided for @novMuroTexto.
  ///
  /// In pt, this message translates to:
  /// **'Agora há Muros para barrar o inimigo. E suas tropas ganham estrelas lutando: Veterano, Elite e Herói ficam mais fortes e espertos.'**
  String get novMuroTexto;

  /// No description provided for @novMercadoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Mercado'**
  String get novMercadoTitulo;

  /// No description provided for @novMercadoTexto.
  ///
  /// In pt, this message translates to:
  /// **'No Mercado você vende o que sobra e compra o que falta. Quanto mais vende, mais barato fica: venda um pouco de cada coisa.'**
  String get novMercadoTexto;

  /// No description provided for @novFerrariaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Forja'**
  String get novFerrariaTitulo;

  /// No description provided for @novFerrariaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Na Forja você pesquisa tecnologias: armas e armaduras para os soldados, torres e muros mais fortes, ferramentas para os aldeões.'**
  String get novFerrariaTexto;

  /// No description provided for @novMinaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Mina de ouro'**
  String get novMinaTitulo;

  /// No description provided for @novMinaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Construa a Mina em cima de uma pedra de ouro, até longe da vila: ela tira ouro sozinha. Cuidado, o inimigo pode tomar!'**
  String get novMinaTexto;

  /// No description provided for @novViveiroTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Viveiro'**
  String get novViveiroTitulo;

  /// No description provided for @novViveiroTexto.
  ///
  /// In pt, this message translates to:
  /// **'Árvores acabam! O Viveiro é uma plantação de árvores: mande um aldeão e ele tira madeira dali para sempre, como numa fazenda.'**
  String get novViveiroTexto;

  /// No description provided for @pesquisando.
  ///
  /// In pt, this message translates to:
  /// **'Pesquisando… {p}%'**
  String pesquisando(int p);

  /// No description provided for @centroPesquisa.
  ///
  /// In pt, this message translates to:
  /// **'Centro de pesquisa'**
  String get centroPesquisa;

  /// No description provided for @centroBatalha.
  ///
  /// In pt, this message translates to:
  /// **'Centro de batalha'**
  String get centroBatalha;

  /// No description provided for @armadilha.
  ///
  /// In pt, this message translates to:
  /// **'Estacas'**
  String get armadilha;

  /// No description provided for @buraco.
  ///
  /// In pt, this message translates to:
  /// **'Buraco'**
  String get buraco;

  /// No description provided for @fogoArmadilha.
  ///
  /// In pt, this message translates to:
  /// **'Fogo'**
  String get fogoArmadilha;

  /// No description provided for @areia.
  ///
  /// In pt, this message translates to:
  /// **'Areia movediça'**
  String get areia;

  /// No description provided for @descCentroPesquisa.
  ///
  /// In pt, this message translates to:
  /// **'Tecnologias da economia: agricultura, mineração, comércio e engenharia.'**
  String get descCentroPesquisa;

  /// No description provided for @descCentroBatalha.
  ///
  /// In pt, this message translates to:
  /// **'Evolua o exército: soldados já nascem veteranos, andam mais rápido e atiram mais longe.'**
  String get descCentroBatalha;

  /// No description provided for @descArmadilha.
  ///
  /// In pt, this message translates to:
  /// **'Escondidas no chão: machucam quem pisar e quem estiver em volta.'**
  String get descArmadilha;

  /// No description provided for @descBuraco.
  ///
  /// In pt, this message translates to:
  /// **'Coberto de folhas: o inimigo cai e fica preso uns segundos.'**
  String get descBuraco;

  /// No description provided for @descFogo.
  ///
  /// In pt, this message translates to:
  /// **'Pega fogo quando o inimigo pisa e queima quem estiver perto.'**
  String get descFogo;

  /// No description provided for @descAreia.
  ///
  /// In pt, this message translates to:
  /// **'Nunca acaba: o inimigo atravessa bem devagar e vai afundando.'**
  String get descAreia;

  /// No description provided for @tecAgricultura.
  ///
  /// In pt, this message translates to:
  /// **'Agricultura'**
  String get tecAgricultura;

  /// No description provided for @tecMineracao.
  ///
  /// In pt, this message translates to:
  /// **'Mineração'**
  String get tecMineracao;

  /// No description provided for @tecComercio.
  ///
  /// In pt, this message translates to:
  /// **'Comércio'**
  String get tecComercio;

  /// No description provided for @tecEngenharia.
  ///
  /// In pt, this message translates to:
  /// **'Engenharia'**
  String get tecEngenharia;

  /// No description provided for @tecTreinamento.
  ///
  /// In pt, this message translates to:
  /// **'Treinamento'**
  String get tecTreinamento;

  /// No description provided for @tecDisciplina.
  ///
  /// In pt, this message translates to:
  /// **'Disciplina'**
  String get tecDisciplina;

  /// No description provided for @tecMarcha.
  ///
  /// In pt, this message translates to:
  /// **'Marcha'**
  String get tecMarcha;

  /// No description provided for @tecBalistica.
  ///
  /// In pt, this message translates to:
  /// **'Balística'**
  String get tecBalistica;

  /// No description provided for @descTecAgricultura.
  ///
  /// In pt, this message translates to:
  /// **'Fazendas e viveiros rendem 25% mais.'**
  String get descTecAgricultura;

  /// No description provided for @descTecMineracao.
  ///
  /// In pt, this message translates to:
  /// **'Minas tiram 50% mais ouro; aldeões cavam mais rápido.'**
  String get descTecMineracao;

  /// No description provided for @descTecComercio.
  ///
  /// In pt, this message translates to:
  /// **'O mercado paga mais na venda e o comércio dá o dobro de ouro.'**
  String get descTecComercio;

  /// No description provided for @descTecEngenharia.
  ///
  /// In pt, this message translates to:
  /// **'Obras ficam prontas 50% mais rápido.'**
  String get descTecEngenharia;

  /// No description provided for @descTecTreinamento.
  ///
  /// In pt, this message translates to:
  /// **'Soldados já saem do quartel como Veteranos.'**
  String get descTecTreinamento;

  /// No description provided for @descTecDisciplina.
  ///
  /// In pt, this message translates to:
  /// **'Soldados já saem como Elite.'**
  String get descTecDisciplina;

  /// No description provided for @descTecMarcha.
  ///
  /// In pt, this message translates to:
  /// **'Soldados andam 15% mais rápido.'**
  String get descTecMarcha;

  /// No description provided for @descTecBalistica.
  ///
  /// In pt, this message translates to:
  /// **'Arqueiros e catapultas alcançam mais longe.'**
  String get descTecBalistica;

  /// No description provided for @novCentroPesquisaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Centro de pesquisa'**
  String get novCentroPesquisaTitulo;

  /// No description provided for @novCentroPesquisaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Aqui seu reino evolui a tecnologia: fazendas que rendem mais, minas mais fundas, comércio melhor e obras mais rápidas.'**
  String get novCentroPesquisaTexto;

  /// No description provided for @novCentroBatalhaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Centro de batalha'**
  String get novCentroBatalhaTitulo;

  /// No description provided for @novCentroBatalhaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Evolua o exército: com Treinamento os soldados já nascem Veteranos, com Disciplina nascem Elite. Marcha e Balística deixam a tropa mais rápida e certeira.'**
  String get novCentroBatalhaTexto;

  /// No description provided for @novArmadilhasTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Armadilhas'**
  String get novArmadilhasTitulo;

  /// No description provided for @novArmadilhasTexto.
  ///
  /// In pt, this message translates to:
  /// **'Ponha armadilhas no caminho do inimigo: estacas machucam, o buraco prende e o fogo queima. O inimigo não vê e passa por cima!'**
  String get novArmadilhasTexto;

  /// No description provided for @novAreiaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Areia movediça'**
  String get novAreiaTitulo;

  /// No description provided for @novAreiaTexto.
  ///
  /// In pt, this message translates to:
  /// **'A areia movediça nunca acaba: o inimigo atravessa bem devagar e vai afundando. Junte com torres e arqueiros!'**
  String get novAreiaTexto;

  /// No description provided for @modoLivre.
  ///
  /// In pt, this message translates to:
  /// **'Modo livre'**
  String get modoLivre;

  /// No description provided for @modoLivreGrande.
  ///
  /// In pt, this message translates to:
  /// **'MODO LIVRE'**
  String get modoLivreGrande;

  /// No description provided for @modoLivreSub.
  ///
  /// In pt, this message translates to:
  /// **'Viva no seu reino, sem fim'**
  String get modoLivreSub;

  /// No description provided for @objLivreSozinho.
  ///
  /// In pt, this message translates to:
  /// **'Cresça o seu reino'**
  String get objLivreSozinho;

  /// No description provided for @livreTexto.
  ///
  /// In pt, this message translates to:
  /// **'Um mapa grande, tudo liberado e sem hora para acabar. Construa onde quiser, cresça, comercie, pesquise e defenda o seu reino.'**
  String get livreTexto;

  /// No description provided for @livreVizinhos.
  ///
  /// In pt, this message translates to:
  /// **'Reinos vizinhos'**
  String get livreVizinhos;

  /// No description provided for @livreAtitude.
  ///
  /// In pt, this message translates to:
  /// **'Os vizinhos ficam'**
  String get livreAtitude;

  /// No description provided for @livrePaz.
  ///
  /// In pt, this message translates to:
  /// **'Em paz'**
  String get livrePaz;

  /// No description provided for @livreGuerra.
  ///
  /// In pt, this message translates to:
  /// **'Em guerra'**
  String get livreGuerra;

  /// No description provided for @livrePazTexto.
  ///
  /// In pt, this message translates to:
  /// **'Não atacam você (só se chegar perto da vila deles). Entre eles, ninguém é amigo.'**
  String get livrePazTexto;

  /// No description provided for @livreGuerraTexto.
  ///
  /// In pt, this message translates to:
  /// **'Atacam de tempos em tempos. Defenda-se!'**
  String get livreGuerraTexto;

  /// No description provided for @livreEra.
  ///
  /// In pt, this message translates to:
  /// **'Era'**
  String get livreEra;

  /// No description provided for @lobo.
  ///
  /// In pt, this message translates to:
  /// **'Lobo'**
  String get lobo;

  /// No description provided for @descLobo.
  ///
  /// In pt, this message translates to:
  /// **'Anda em bando e ataca quem chega perto. Caçado, dá comida. Toque nele com um aldeão para domesticar.'**
  String get descLobo;

  /// No description provided for @urso.
  ///
  /// In pt, this message translates to:
  /// **'Urso'**
  String get urso;

  /// No description provided for @descUrso.
  ///
  /// In pt, this message translates to:
  /// **'Forte e bravo. Caçado, dá bastante comida.'**
  String get descUrso;

  /// No description provided for @reinoNovo.
  ///
  /// In pt, this message translates to:
  /// **'Um reino novo chegou ao mapa! Procure no mapinha.'**
  String get reinoNovo;

  /// No description provided for @precisaBarco.
  ///
  /// In pt, this message translates to:
  /// **'Para atravessar o mar, construa um Porto na margem e faça um barco.'**
  String get precisaBarco;

  /// No description provided for @barco.
  ///
  /// In pt, this message translates to:
  /// **'Barco'**
  String get barco;

  /// No description provided for @descBarco.
  ///
  /// In pt, this message translates to:
  /// **'Leva até 10 pessoas pelo mar. Mande o exército para o outro lado: ele embarca sozinho.'**
  String get descBarco;

  /// No description provided for @porto.
  ///
  /// In pt, this message translates to:
  /// **'Porto'**
  String get porto;

  /// No description provided for @descPorto.
  ///
  /// In pt, this message translates to:
  /// **'Encostado na água. Faz barcos para atravessar o mar e navios de guerra.'**
  String get descPorto;

  /// No description provided for @livreTamanho.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho do mapa'**
  String get livreTamanho;

  /// No description provided for @tamanhoGrande.
  ///
  /// In pt, this message translates to:
  /// **'Grande'**
  String get tamanhoGrande;

  /// No description provided for @tamanhoEnorme.
  ///
  /// In pt, this message translates to:
  /// **'Enorme'**
  String get tamanhoEnorme;

  /// No description provided for @tamanhoGigante.
  ///
  /// In pt, this message translates to:
  /// **'Gigante'**
  String get tamanhoGigante;

  /// No description provided for @livreCenario.
  ///
  /// In pt, this message translates to:
  /// **'Cenário'**
  String get livreCenario;

  /// No description provided for @cenarioCampo.
  ///
  /// In pt, this message translates to:
  /// **'Campo'**
  String get cenarioCampo;

  /// No description provided for @cenarioDeserto.
  ///
  /// In pt, this message translates to:
  /// **'Deserto'**
  String get cenarioDeserto;

  /// No description provided for @cenarioGelo.
  ///
  /// In pt, this message translates to:
  /// **'Gelo'**
  String get cenarioGelo;

  /// No description provided for @descCampo.
  ///
  /// In pt, this message translates to:
  /// **'Bosques e frutas'**
  String get descCampo;

  /// No description provided for @descDeserto.
  ///
  /// In pt, this message translates to:
  /// **'Muito ouro, pouca madeira'**
  String get descDeserto;

  /// No description provided for @descGelo.
  ///
  /// In pt, this message translates to:
  /// **'Lagos gelados, pouca comida'**
  String get descGelo;

  /// No description provided for @livreMar.
  ///
  /// In pt, this message translates to:
  /// **'Mar entre os reinos'**
  String get livreMar;

  /// No description provided for @semMar.
  ///
  /// In pt, this message translates to:
  /// **'Sem mar'**
  String get semMar;

  /// No description provided for @comMar.
  ///
  /// In pt, this message translates to:
  /// **'Com mar'**
  String get comMar;

  /// No description provided for @descSemMar.
  ///
  /// In pt, this message translates to:
  /// **'Tudo por terra'**
  String get descSemMar;

  /// No description provided for @descComMar.
  ///
  /// In pt, this message translates to:
  /// **'Atravesse de barco'**
  String get descComMar;

  /// No description provided for @livreRiqueza.
  ///
  /// In pt, this message translates to:
  /// **'Recursos no começo'**
  String get livreRiqueza;

  /// No description provided for @riquezaPoucos.
  ///
  /// In pt, this message translates to:
  /// **'Poucos'**
  String get riquezaPoucos;

  /// No description provided for @riquezaNormal.
  ///
  /// In pt, this message translates to:
  /// **'Normal'**
  String get riquezaNormal;

  /// No description provided for @riquezaMuitos.
  ///
  /// In pt, this message translates to:
  /// **'Muitos'**
  String get riquezaMuitos;

  /// No description provided for @livreComecar.
  ///
  /// In pt, this message translates to:
  /// **'COMEÇAR'**
  String get livreComecar;

  /// No description provided for @livreNovo.
  ///
  /// In pt, this message translates to:
  /// **'Novo reino'**
  String get livreNovo;

  /// No description provided for @livreApagaAviso.
  ///
  /// In pt, this message translates to:
  /// **'Começar um novo reino apaga o que está salvo.'**
  String get livreApagaAviso;

  /// No description provided for @livreDicaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Seu reino, suas regras'**
  String get livreDicaTitulo;

  /// No description provided for @livreDicaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Aqui não tem vitória nem relógio: construa de tudo, venda no mercado, pesquise e, se quiser, conquiste os vizinhos e saqueie os recursos deles. A partida fica salva sozinha.'**
  String get livreDicaTexto;

  /// No description provided for @livreCaiuTexto.
  ///
  /// In pt, this message translates to:
  /// **'Seu reino caiu. Comece outro e proteja melhor o Centro da Vila.'**
  String get livreCaiuTexto;

  /// No description provided for @sair.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get sair;

  /// No description provided for @precisaDe.
  ///
  /// In pt, this message translates to:
  /// **'Precisa de {nome}'**
  String precisaDe(String nome);

  /// No description provided for @objLivrePaz.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 vizinho em paz} other{{n} vizinhos em paz}}'**
  String objLivrePaz(int n);

  /// No description provided for @objLivreGuerra.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 vizinho em guerra} other{{n} vizinhos em guerra}}'**
  String objLivreGuerra(int n);

  /// No description provided for @conquista.
  ///
  /// In pt, this message translates to:
  /// **'Reino conquistado! Agora a vila trabalha e paga impostos para você.'**
  String get conquista;

  /// No description provided for @quartelGeneral.
  ///
  /// In pt, this message translates to:
  /// **'Quartel General'**
  String get quartelGeneral;

  /// No description provided for @descQuartelGeneral.
  ///
  /// In pt, this message translates to:
  /// **'Guarda o exército escondido: a cidade fica arrumada e o inimigo não vê quantos você tem.'**
  String get descQuartelGeneral;

  /// No description provided for @qgVazio.
  ///
  /// In pt, this message translates to:
  /// **'Soldados novos e parados na cidade entram sozinhos.'**
  String get qgVazio;

  /// No description provided for @qgSoltar.
  ///
  /// In pt, this message translates to:
  /// **'Soltar'**
  String get qgSoltar;

  /// No description provided for @qgGuardar.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get qgGuardar;

  /// No description provided for @novQgTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Quartel General'**
  String get novQgTitulo;

  /// No description provided for @novQgTexto.
  ///
  /// In pt, this message translates to:
  /// **'Construa o Quartel General: os soldados entram nele e somem do mapa. A vila fica arrumada, o inimigo não sabe a sua força e, se ele chegar perto, todos saem para lutar.'**
  String get novQgTexto;

  /// No description provided for @qgGuardados.
  ///
  /// In pt, this message translates to:
  /// **'{n} de {max} guardados'**
  String qgGuardados(int n, int max);

  /// No description provided for @estrategiaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Como atacar?'**
  String get estrategiaTitulo;

  /// No description provided for @estrategiaFrente.
  ///
  /// In pt, this message translates to:
  /// **'Pela frente'**
  String get estrategiaFrente;

  /// No description provided for @estrategiaAldeoes.
  ///
  /// In pt, this message translates to:
  /// **'Aldeões'**
  String get estrategiaAldeoes;

  /// No description provided for @estrategiaPredios.
  ///
  /// In pt, this message translates to:
  /// **'Casas e prédios'**
  String get estrategiaPredios;

  /// No description provided for @estrategiaCentro.
  ///
  /// In pt, this message translates to:
  /// **'Direto ao Centro'**
  String get estrategiaCentro;

  /// No description provided for @recuar.
  ///
  /// In pt, this message translates to:
  /// **'Recuar'**
  String get recuar;

  /// No description provided for @estrategiaCatapulta.
  ///
  /// In pt, this message translates to:
  /// **'Catapultas derrubam muros e torres primeiro.'**
  String get estrategiaCatapulta;

  /// No description provided for @balista.
  ///
  /// In pt, this message translates to:
  /// **'Balista'**
  String get balista;

  /// No description provided for @descBalista.
  ///
  /// In pt, this message translates to:
  /// **'Torre de flecha gigante: alcance longo e dano enorme em catapultas e barcos.'**
  String get descBalista;

  /// No description provided for @novBalistaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Balista'**
  String get novBalistaTitulo;

  /// No description provided for @novBalistaTexto.
  ///
  /// In pt, this message translates to:
  /// **'A balista atira longe e acaba com catapultas (e machuca cavaleiros). Ponha uma perto dos muros e das torres!'**
  String get novBalistaTexto;

  /// No description provided for @novEstrategiasTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Estratégias de ataque'**
  String get novEstrategiasTitulo;

  /// No description provided for @novEstrategiasTexto.
  ///
  /// In pt, this message translates to:
  /// **'Ao tocar em Atacar!, escolha: pela frente, caçar os aldeões, derrubar as casas ou ir direto ao Centro. Recuar traz todo mundo de volta.'**
  String get novEstrategiasTexto;

  /// No description provided for @estrategiaSub.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 soldado} other{{n} soldados}}. Escolha o jeito:'**
  String estrategiaSub(int n);

  /// No description provided for @estrategiaFogo.
  ///
  /// In pt, this message translates to:
  /// **'Atear fogo'**
  String get estrategiaFogo;

  /// No description provided for @atearFogo.
  ///
  /// In pt, this message translates to:
  /// **'Atear fogo'**
  String get atearFogo;

  /// No description provided for @apagarFogo.
  ///
  /// In pt, this message translates to:
  /// **'Apagar o fogo'**
  String get apagarFogo;

  /// No description provided for @semAldeoes.
  ///
  /// In pt, this message translates to:
  /// **'Você não tem aldeões livres para apagar.'**
  String get semAldeoes;

  /// No description provided for @cIncendio.
  ///
  /// In pt, this message translates to:
  /// **'Fogo na vila! Mande os aldeões apagarem.'**
  String get cIncendio;

  /// No description provided for @poco.
  ///
  /// In pt, this message translates to:
  /// **'Poço'**
  String get poco;

  /// No description provided for @descPoco.
  ///
  /// In pt, this message translates to:
  /// **'Água perto: os aldeões apagam incêndio bem mais rápido em volta dele.'**
  String get descPoco;

  /// No description provided for @novFogoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Fogo!'**
  String get novFogoTitulo;

  /// No description provided for @novFogoTexto.
  ///
  /// In pt, this message translates to:
  /// **'Agora dá para atear fogo nos prédios inimigos (toque num prédio deles ou escolha Atear fogo no Atacar!). O fogo cresce e pula para os vizinhos. Se pegar na sua vila, toque no prédio e mande apagar; um poço perto ajuda muito.'**
  String get novFogoTexto;

  /// No description provided for @formacaoLinha.
  ///
  /// In pt, this message translates to:
  /// **'Linha'**
  String get formacaoLinha;

  /// No description provided for @formacaoBloco.
  ///
  /// In pt, this message translates to:
  /// **'Bloco'**
  String get formacaoBloco;

  /// No description provided for @formacaoCunha.
  ///
  /// In pt, this message translates to:
  /// **'Cunha'**
  String get formacaoCunha;

  /// No description provided for @formacaoEspalhada.
  ///
  /// In pt, this message translates to:
  /// **'Espalhada'**
  String get formacaoEspalhada;

  /// No description provided for @loboDomesticado.
  ///
  /// In pt, this message translates to:
  /// **'Lobo domesticado! Agora é o seu cão de guarda.'**
  String get loboDomesticado;

  /// No description provided for @semComidaParaDomar.
  ///
  /// In pt, this message translates to:
  /// **'Falta comida: domesticar custa {n}.'**
  String semComidaParaDomar(int n);

  /// No description provided for @caesDemais.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem {n} cães.'**
  String caesDemais(int n);

  /// No description provided for @cDomar.
  ///
  /// In pt, this message translates to:
  /// **'Lobo perto da vila! Toque em Fazer para domesticar (30 de comida).'**
  String get cDomar;

  /// No description provided for @navio.
  ///
  /// In pt, this message translates to:
  /// **'Navio de guerra'**
  String get navio;

  /// No description provided for @descNavio.
  ///
  /// In pt, this message translates to:
  /// **'Atira de longe em barcos, na margem e nas armas da costa.'**
  String get descNavio;

  /// No description provided for @reinoCavaleiros.
  ///
  /// In pt, this message translates to:
  /// **'Chegou o Reino dos Cavaleiros: ataca cedo e a cavalo. Procure no mapinha.'**
  String get reinoCavaleiros;

  /// No description provided for @reinoArqueiros.
  ///
  /// In pt, this message translates to:
  /// **'Chegou o Reino dos Arqueiros: flechas e torres. Procure no mapinha.'**
  String get reinoArqueiros;

  /// No description provided for @reinoFortaleza.
  ///
  /// In pt, this message translates to:
  /// **'Chegou o Reino Fortaleza: torres e catapultas, demora mas vem forte.'**
  String get reinoFortaleza;

  /// No description provided for @reinoMercador.
  ///
  /// In pt, this message translates to:
  /// **'Chegou o Reino Mercador: rico em ouro, faz exércitos grandes.'**
  String get reinoMercador;

  /// No description provided for @reinoHorda.
  ///
  /// In pt, this message translates to:
  /// **'Uma Horda Bárbara chegou ao mapa e já vem atacando!'**
  String get reinoHorda;

  /// No description provided for @vilaTomada.
  ///
  /// In pt, this message translates to:
  /// **'Um reino inimigo tomou uma das suas vilas! Retome derrubando o Centro dela.'**
  String get vilaTomada;

  /// No description provided for @catEconomia.
  ///
  /// In pt, this message translates to:
  /// **'Economia'**
  String get catEconomia;

  /// No description provided for @catExercito.
  ///
  /// In pt, this message translates to:
  /// **'Exército'**
  String get catExercito;

  /// No description provided for @catDefesa.
  ///
  /// In pt, this message translates to:
  /// **'Defesa'**
  String get catDefesa;

  /// No description provided for @livreSalvoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Reino salvo'**
  String get livreSalvoTitulo;

  /// No description provided for @livreSalvoTexto.
  ///
  /// In pt, this message translates to:
  /// **'Você tem um reino em andamento. Quer continuar de onde parou ou começar um reino novo?'**
  String get livreSalvoTexto;

  /// No description provided for @comecarDeNovo.
  ///
  /// In pt, this message translates to:
  /// **'Começar de novo'**
  String get comecarDeNovo;

  /// No description provided for @eraModerna.
  ///
  /// In pt, this message translates to:
  /// **'Era Moderna'**
  String get eraModerna;

  /// No description provided for @eraModernaTexto.
  ///
  /// In pt, this message translates to:
  /// **'A civilização evoluiu: energia do vento e do sol, água potável e tanques. Com energia o quartel treina mais rápido; com água a vila cresce e se cura melhor.'**
  String get eraModernaTexto;

  /// No description provided for @tanque.
  ///
  /// In pt, this message translates to:
  /// **'Tanque'**
  String get tanque;

  /// No description provided for @descTanque.
  ///
  /// In pt, this message translates to:
  /// **'Canhão forte contra soldados e prédios. Lento. Precisa de energia na vila. A balista é a arma antitanque.'**
  String get descTanque;

  /// No description provided for @eolica.
  ///
  /// In pt, this message translates to:
  /// **'Torre eólica'**
  String get eolica;

  /// No description provided for @descEolica.
  ///
  /// In pt, this message translates to:
  /// **'Energia do vento (+1). Energia treina e pesquisa mais rápido e libera o tanque.'**
  String get descEolica;

  /// No description provided for @estacaoAgua.
  ///
  /// In pt, this message translates to:
  /// **'Estação de água'**
  String get estacaoAgua;

  /// No description provided for @descEstacaoAgua.
  ///
  /// In pt, this message translates to:
  /// **'Água potável: +10 de população (até 2 estações) e quem está na base se cura 2 vezes mais rápido.'**
  String get descEstacaoAgua;

  /// No description provided for @usinaSolar.
  ///
  /// In pt, this message translates to:
  /// **'Usina solar'**
  String get usinaSolar;

  /// No description provided for @descUsinaSolar.
  ///
  /// In pt, this message translates to:
  /// **'Energia do sol (+2). Mais energia, treino e pesquisa mais rápidos.'**
  String get descUsinaSolar;

  /// No description provided for @cEnergia.
  ///
  /// In pt, this message translates to:
  /// **'Faça energia: uma torre eólica (ou usina solar) acelera o quartel e libera o tanque.'**
  String get cEnergia;

  /// No description provided for @cAgua.
  ///
  /// In pt, this message translates to:
  /// **'A vila está cheia. Uma estação de água dá lugar para mais 10 pessoas.'**
  String get cAgua;

  /// No description provided for @cAntitanque.
  ///
  /// In pt, this message translates to:
  /// **'Tanque inimigo chegando! Ponha uma balista na frente da vila: ela é a arma antitanque.'**
  String get cAntitanque;

  /// No description provided for @novEnergiaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Energia!'**
  String get novEnergiaTitulo;

  /// No description provided for @novEnergiaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Chegou a torre eólica: o vento vira energia. Cada ponto de energia deixa o treino e a pesquisa 10% mais rápidos.'**
  String get novEnergiaTexto;

  /// No description provided for @novAguaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Água potável'**
  String get novAguaTitulo;

  /// No description provided for @novAguaTexto.
  ///
  /// In pt, this message translates to:
  /// **'A estação de água deixa a vila crescer além das casas (+10 de população) e cura os feridos na base 2 vezes mais rápido.'**
  String get novAguaTexto;

  /// No description provided for @novTanqueTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Tanque!'**
  String get novTanqueTitulo;

  /// No description provided for @novTanqueTexto.
  ///
  /// In pt, this message translates to:
  /// **'O tanque derruba soldados e prédios com o canhão, mas só sai de uma vila com energia. Cuidado com as balistas: elas são a arma antitanque!'**
  String get novTanqueTexto;

  /// No description provided for @novSolarTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Usina solar'**
  String get novSolarTitulo;

  /// No description provided for @novSolarTexto.
  ///
  /// In pt, this message translates to:
  /// **'A usina solar gera o dobro da energia da torre eólica. Até 6 de energia contam.'**
  String get novSolarTexto;

  /// No description provided for @exercitoCheio.
  ///
  /// In pt, this message translates to:
  /// **'Exército no limite ({n} soldados): o resto da população fica para os aldeões. Construa casas ou conquiste vilas para ter mais.'**
  String exercitoCheio(int n);

  /// No description provided for @ouroNovo.
  ///
  /// In pt, this message translates to:
  /// **'Um veio de ouro novo apareceu no mapa! Procure no mapinha e ponha uma mina.'**
  String get ouroNovo;

  /// No description provided for @terraNova.
  ///
  /// In pt, this message translates to:
  /// **'Terras novas! A névoa se abriu e o mapa cresceu. Explore, tem bosques, minas e bichos por lá.'**
  String get terraNova;

  /// No description provided for @limiteDeObras.
  ///
  /// In pt, this message translates to:
  /// **'Seu reino já tem prédios demais para o celular aguentar (máximo {n}). Derrube algum para construir outro.'**
  String limiteDeObras(int n);

  /// No description provided for @mundoCheio.
  ///
  /// In pt, this message translates to:
  /// **'O mundo está lotado de gente! Espere alguém cair para treinar mais.'**
  String get mundoCheio;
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
