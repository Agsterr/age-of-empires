import 'package:material_ui/material_ui.dart';

import 'jogo/fases.dart';
import 'jogo/regras.dart';

/// Cores do jogo: noite real (roxo), ouro e as bandeiras dos reinos.
abstract final class Cores {
  static const fundoEscuro = Color(0xFF1A1446);
  static const fundoMeio = Color(0xFF3B1C8C);
  static const fundoClaro = Color(0xFF6D3BE0);
  static const ouro = Color(0xFFFFC83D);
  static const ouroEscuro = Color(0xFFE08A00);
  static const turquesa = Color(0xFF2EE6D6);
  static const menta = Color(0xFF3BE08A);
  static const rosa = Color(0xFFFF4F8B);
  static const laranja = Color(0xFFFF7A1C);
  static const painel = Color(0xFF2A1A6E);
  static const painelClaro = Color(0xFF3D2A94);
  static const texto = Colors.white;
  static const textoSuave = Color(0xFFD3C8FF);
}

extension CoresDoLado on Lado {
  Color get cor => switch (this) {
    Lado.jogador => const Color(0xFF2F8CFF),
    Lado.vermelho => const Color(0xFFFF3D5A),
    Lado.laranja => const Color(0xFFFF9F1C),
    Lado.roxo => const Color(0xFF8E44EC),
    Lado.natureza => const Color(0xFF8A6A4A),
  };

  Color get corClara => switch (this) {
    Lado.jogador => const Color(0xFF8CC8FF),
    Lado.vermelho => const Color(0xFFFF9AAA),
    Lado.laranja => const Color(0xFFFFD27A),
    Lado.roxo => const Color(0xFFCDA8FF),
    Lado.natureza => const Color(0xFFC9B39A),
  };

  Color get corEscura => Color.lerp(cor, Colors.black, 0.45)!;
}

/// Ícone e cor de cada recurso.
extension CoresDoRecurso on Recurso {
  Color get cor => switch (this) {
    Recurso.comida => const Color(0xFFFF6B6B),
    Recurso.madeira => const Color(0xFFC98A4B),
    Recurso.ouro => const Color(0xFFFFC83D),
  };

  IconData get icone => switch (this) {
    Recurso.comida => Icons.restaurant_rounded,
    Recurso.madeira => Icons.forest_rounded,
    Recurso.ouro => Icons.diamond_rounded,
  };
}

/// Cada era tem o seu chão, o seu céu e a sua cor no mapa de fases.
extension CoresDaEra on Era {
  /// Chão do mapa (claro no meio, escuro nas bordas).
  List<Color> get chao => switch (this) {
    Era.pedra => const [Color(0xFF8BE36A), Color(0xFF4DB84F), Color(0xFF2E8A3E)],
    Era.bronze => const [Color(0xFFFFE08A), Color(0xFFF2B957), Color(0xFFD08A35)],
    Era.medieval => const [Color(0xFF7FE0B0), Color(0xFF3FB98A), Color(0xFF238A6C)],
    Era.imperial => const [Color(0xFFF4FAFF), Color(0xFFCFE3F7), Color(0xFF9DBDE3)],
    Era.ouro => const [Color(0xFFFFD9A8), Color(0xFFF2B276), Color(0xFFD9824A)],
    Era.lendaria => const [Color(0xFFE6D9FF), Color(0xFFBFA6F5), Color(0xFF8E6BDB)],
    Era.moderna => const [Color(0xFFD9F5E6), Color(0xFF9FDABF), Color(0xFF5DAE8D)],
  };

  /// Chão conforme o cenário do modo livre (o campo usa o da era).
  List<Color> chaoNo(Cenario c) => switch (c) {
    Cenario.campo => chao,
    Cenario.deserto => const [Color(0xFFFFE7A8), Color(0xFFF5CD7A), Color(0xFFDDA75A)],
    Cenario.gelo => const [Color(0xFFFFFFFF), Color(0xFFE3F1FB), Color(0xFFB9D6EE)],
  };

  /// Água conforme o cenário (no gelo é bem clara e fria).
  Color aguaNo(Cenario c) => switch (c) {
    Cenario.campo => agua,
    Cenario.deserto => const Color(0xFF27B9C9),
    Cenario.gelo => const Color(0xFF6FB4E6),
  };

  /// Água em volta do mapa.
  Color get agua => switch (this) {
    Era.pedra => const Color(0xFF39B6F0),
    Era.bronze => const Color(0xFF2FC4D0),
    Era.medieval => const Color(0xFF3A8EF0),
    Era.imperial => const Color(0xFF5B7BEA),
    Era.ouro => const Color(0xFF2BB0C9),
    Era.lendaria => const Color(0xFF4FD3E8),
    Era.moderna => const Color(0xFF3FA9F5),
  };

  /// Degradê do selo da era (mapa de fases, títulos).
  List<Color> get degrade => switch (this) {
    Era.pedra => const [Color(0xFF6EE06A), Color(0xFF1FA67A)],
    Era.bronze => const [Color(0xFFFFC23D), Color(0xFFFF7A1C)],
    Era.medieval => const [Color(0xFFFF6FA8), Color(0xFF9B3CF0)],
    Era.imperial => const [Color(0xFF6FE7FF), Color(0xFF3D6BF0)],
    Era.ouro => const [Color(0xFFFFE066), Color(0xFFE08A10)],
    Era.lendaria => const [Color(0xFFF08CFF), Color(0xFF6A2CD9)],
    Era.moderna => const [Color(0xFF5EF2C2), Color(0xFF1C7CD6)],
  };

  IconData get icone => switch (this) {
    Era.pedra => Icons.landscape_rounded,
    Era.bronze => Icons.wb_sunny_rounded,
    Era.medieval => Icons.fort_rounded,
    Era.imperial => Icons.ac_unit_rounded,
    Era.ouro => Icons.eco_rounded,
    Era.lendaria => Icons.auto_awesome_rounded,
    Era.moderna => Icons.bolt_rounded,
  };
}

const fonte = 'Fredoka';

TextStyle estilo(double tamanho, {Color cor = Cores.texto, FontWeight peso = FontWeight.w700, double? altura}) =>
    TextStyle(fontFamily: fonte, fontSize: tamanho, color: cor, fontWeight: peso, height: altura);

/// Sombra de texto que deixa o branco legível em cima de qualquer cor.
const sombraTexto = [Shadow(color: Color(0x99000000), offset: Offset(0, 2), blurRadius: 4)];

ThemeData criarTema() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  fontFamily: fonte,
  scaffoldBackgroundColor: Cores.fundoEscuro,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Cores.fundoClaro,
    brightness: Brightness.dark,
    primary: Cores.ouro,
    secondary: Cores.turquesa,
  ),
  dialogTheme: const DialogThemeData(backgroundColor: Cores.painel),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: Cores.painelClaro,
    contentTextStyle: estilo(16, peso: FontWeight.w500),
    behavior: SnackBarBehavior.floating,
  ),
);
