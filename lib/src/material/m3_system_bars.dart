import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Edge-to-edge: la app se dibuja detrás de la barra de estado y de la de
/// navegación, las dos transparentes.
///
/// Android 15 lo impone a las apps con `targetSdk` 35 y Android 16 ya no
/// deja salir. En Android 14 y anteriores hay que pedirlo
/// ([enableEdgeToEdge]); si no, la barra de navegación queda opaca con el
/// color que se le dé.
///
/// La barra de gestos va sin fondo. Con la de tres botones el sistema pone
/// un velo para que los botones se lean; [style] lo quita
/// (`systemNavigationBarContrastEnforced: false`) porque las pantallas
/// dibujan su propia superficie debajo (la barra de pestañas, el compositor
/// o el fondo de la lista).
///
/// https://developer.android.com/design/ui/mobile/guides/foundations/system-bars
abstract final class M3SystemBars {
  /// Pide edge-to-edge (en Android 14 y anteriores no viene por defecto).
  static Future<void> enableEdgeToEdge() =>
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  /// Las dos barras transparentes, con los íconos claros u oscuros según el
  /// brillo del tema.
  static SystemUiOverlayStyle style(Brightness themeBrightness) {
    final dark = themeBrightness == Brightness.dark;
    final icons = dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: themeBrightness,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
    );
  }
}
