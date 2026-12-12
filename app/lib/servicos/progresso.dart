import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../jogo/fases.dart';

/// Tudo que o jogo guarda no aparelho.
class Progresso {
  Progresso._(this._prefs);

  static Future<Progresso> carregar() async => Progresso._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  /// Maior fase liberada (começa na 1).
  int get faseLiberada => _prefs.getInt('faseLiberada') ?? 1;

  int estrelas(int fase) => _prefs.getInt('estrelas_$fase') ?? 0;

  int get totalEstrelas {
    var total = 0;
    for (var n = 1; n <= faseLiberada; n++) {
      total += estrelas(n);
    }
    return total;
  }

  int get moedas => _prefs.getInt('moedas') ?? 60;
  int get reforcos => _prefs.getInt('reforco') ?? 1;
  int get carrocas => _prefs.getInt('carroca') ?? 1;

  /// Fases jogadas (vencidas ou perdidas): usado para espaçar os anúncios grandes.
  int get rodadas => _prefs.getInt('rodadas') ?? 0;

  /// Dia (aaaammdd) em que abriu o baú grátis do Tesouro.
  int get bauAberto => _prefs.getInt('bauAberto') ?? 0;

  /// Partida em andamento (uma só): número da fase, tempo de jogo e o estado do jogo.
  ({int fase, double tempo, Map<String, Object?> jogo})? get partidaSalva {
    final texto = _prefs.getString('partida');
    if (texto == null) return null;
    try {
      final j = jsonDecode(texto) as Map<String, Object?>;
      return (
        fase: j['fase']! as int,
        tempo: (j['tempo']! as num).toDouble(),
        jogo: j['jogo']! as Map<String, Object?>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> salvarPartida(int fase, double tempo, Map<String, Object?> jogo) =>
      _prefs.setString('partida', jsonEncode({'fase': fase, 'tempo': tempo, 'jogo': jogo}));

  Future<void> apagarPartida() => _prefs.remove('partida');

  /// Reino do modo livre em andamento (guardado à parte das fases).
  ({ModoLivre modo, double tempo, Map<String, Object?> jogo})? get partidaLivre {
    final texto = _prefs.getString('partidaLivre');
    if (texto == null) return null;
    try {
      final j = jsonDecode(texto) as Map<String, Object?>;
      final modo = ModoLivre.restaurar(j['modo']);
      if (modo == null) return null;
      return (modo: modo, tempo: (j['tempo']! as num).toDouble(), jogo: j['jogo']! as Map<String, Object?>);
    } catch (_) {
      return null;
    }
  }

  Future<void> salvarPartidaLivre(ModoLivre modo, double tempo, Map<String, Object?> jogo) =>
      _prefs.setString('partidaLivre', jsonEncode({'modo': modo.salvar(), 'tempo': tempo, 'jogo': jogo}));

  Future<void> apagarPartidaLivre() => _prefs.remove('partidaLivre');

  bool get som => _prefs.getBool('som') ?? true;
  Future<void> setSom(bool v) => _prefs.setBool('som', v);

  bool get musica => _prefs.getBool('musica') ?? true;
  Future<void> setMusica(bool v) => _prefs.setBool('musica', v);

  bool get vibrar => _prefs.getBool('vibrar') ?? true;
  Future<void> setVibrar(bool v) => _prefs.setBool('vibrar', v);

  /// Modo automático (botão Auto da partida): o que o jogador deixou ligado vale para as próximas fases.
  bool autoLigado(String parte) => _prefs.getBool('auto_$parte') ?? false;
  Future<void> setAuto(String parte, bool v) => _prefs.setBool('auto_$parte', v);

  /// Formação preferida do exército (nome de [Formacao]; vazio = cada um do seu jeito).
  String? get formacao => _prefs.getString('formacao');
  Future<void> setFormacao(String? v) => v == null ? _prefs.remove('formacao') : _prefs.setString('formacao', v);

  /// Idioma escolhido ('pt', 'en', 'es'), ou `null` para seguir o do aparelho.
  String? get idioma => _prefs.getString('idioma');
  Future<void> setIdioma(String? codigo) =>
      codigo == null ? _prefs.remove('idioma') : _prefs.setString('idioma', codigo);

  /// Dicas de primeira vez já mostradas (tutorial).
  bool viuDica(String id) => (_prefs.getStringList('dicas') ?? const []).contains(id);

  Future<void> marcarDica(String id) async {
    final vistas = {...?_prefs.getStringList('dicas'), id};
    await _prefs.setStringList('dicas', vistas.toList());
  }

  Future<void> esquecerDicas() => _prefs.remove('dicas');

  Future<void> somarMoedas(int n) => _prefs.setInt('moedas', moedas + n);

  /// Gasta moedas se tiver o bastante. Devolve se gastou.
  Future<bool> gastar(int n) async {
    if (moedas < n) return false;
    await _prefs.setInt('moedas', moedas - n);
    return true;
  }

  Future<void> somarReforco(int n) => _prefs.setInt('reforco', reforcos + n);
  Future<void> somarCarroca(int n) => _prefs.setInt('carroca', carrocas + n);

  Future<void> abrirBau(int dia) => _prefs.setInt('bauAberto', dia);

  /// Registra o fim de uma fase. Só melhora as estrelas; vencer libera a próxima.
  Future<void> terminarFase(int fase, {required int estrelas, required int moedas}) async {
    await _prefs.setInt('rodadas', rodadas + 1);
    if (estrelas == 0) return;
    if (estrelas > this.estrelas(fase)) await _prefs.setInt('estrelas_$fase', estrelas);
    if (fase + 1 > faseLiberada) await _prefs.setInt('faseLiberada', fase + 1);
    await somarMoedas(moedas);
  }
}
