import 'package:flutter/widgets.dart';

import 'm3_theme.dart';

/// Las clases de ancho de ventana de Material 3.
///
/// | Clase | Ancho | Navegación |
/// |---|---|---|
/// | compact | < 600 dp | barra de abajo |
/// | medium | 600–840 dp | rail |
/// | expanded | 840–1200 dp | rail; lista y detalle |
/// | large | 1200–1600 dp | rail con nombres; lista y detalle |
/// | extraLarge | ≥ 1600 dp | ídem |
///
/// Los cortes salen de [MaterialExpressiveThemeData].
///
/// https://developer.android.com/develop/ui/compose/layouts/adaptive/use-window-size-classes
enum M3WindowWidth {
  compact,
  medium,
  expanded,
  large,
  extraLarge;

  /// La clase de la ventana de [context].
  static M3WindowWidth of(BuildContext context) => forWidth(
    MediaQuery.sizeOf(context).width,
    MaterialExpressiveTheme.of(context),
  );

  /// La clase de un ancho, con los cortes de [data].
  static M3WindowWidth forWidth(
    double width, [
    MaterialExpressiveThemeData data = const MaterialExpressiveThemeData(),
  ]) {
    if (width >= data.extraLargeMinWidth) return extraLarge;
    if (width >= data.largeMinWidth) return large;
    if (width >= data.expandedMinWidth) return expanded;
    if (width >= data.mediumMinWidth) return medium;
    return compact;
  }

  /// Rail en vez de barra de abajo (desde *medium*).
  bool get usesRail => index >= medium.index;

  /// Lista y detalle lado a lado (desde *expanded*).
  bool get showsListDetail => index >= expanded.index;

  /// Rail con los nombres al lado del ícono (desde *large*).
  bool get extendsRail => index >= large.index;
}
