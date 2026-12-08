import 'package:material_ui/material_ui.dart';

import 'l10n/l10n.dart';
import 'servicos/servicos.dart';
import 'tema.dart';
import 'telas/inicio_tela.dart';

class ReinosApp extends StatelessWidget {
  const ReinosApp({super.key, required this.servicos, this.home});

  final Servicos servicos;

  /// Tela inicial (os testes abrem direto uma tela qualquer).
  final Widget? home;

  static final tema = criarTema();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale?>(
    valueListenable: servicos.idioma,
    builder: (context, idioma, _) => MaterialApp(
      onGenerateTitle: (context) => context.t.nomeDoJogo,
      debugShowCheckedModeBanner: false,
      theme: tema,
      locale: idioma,
      supportedLocales: Textos.supportedLocales,
      localizationsDelegates: const [Textos.delegate, ...GlobalMaterialLocalizations.delegates],
      // Português, inglês e espanhol; qualquer outro idioma do aparelho cai no inglês.
      localeResolutionCallback: (aparelho, suportados) {
        for (final s in suportados) {
          if (s.languageCode == aparelho?.languageCode) return s;
        }
        return const Locale('en');
      },
      home: home ?? InicioTela(servicos: servicos),
    ),
  );
}

/// Transição entre telas: desliza e aparece.
Route<T> rota<T>(Widget tela) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 320),
  pageBuilder: (_, _, _) => tela,
  transitionsBuilder: (_, anim, _, filho) {
    final curva = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curva,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(curva),
        child: filho,
      ),
    );
  },
);
