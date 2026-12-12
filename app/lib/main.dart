import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'servicos/anuncios.dart';
import 'servicos/progresso.dart';
import 'servicos/servicos.dart';
import 'servicos/som.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  final progresso = await Progresso.carregar();
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final som = android ? SomReal(progresso) : const SomMudo();
  somDosBotoes = som;
  final servicos = Servicos(progresso: progresso, anuncios: android ? AnunciosAdMob() : const SemAnuncios(), som: som);
  runApp(ReinosApp(servicos: servicos));

  // Depois do primeiro quadro, para o jogo abrir rápido.
  await servicos.anuncios.iniciar();
}
