import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension TextosDoContexto on BuildContext {
  /// Textos do jogo no idioma atual: `context.t.jogar`.
  Textos get t => Textos.of(this);
}
