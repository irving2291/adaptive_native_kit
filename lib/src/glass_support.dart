import 'dart:io' show Platform;

import 'package:cupertino_native_better/cupertino_native_better.dart'
    show PlatformVersion;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:material_expressive_kit/material_expressive_kit.dart'
    show M3Support;

/// Cuándo las piezas de vidrio usan el Liquid Glass nativo de iOS.
///
/// Solo en un iPhone o iPad con iOS 26 o posterior: ahí cada pieza es una
/// vista de UIKit o SwiftUI de verdad (un `UITabBar`, un `UIButton` con
/// `.glass()`, un `glassEffect`), metida en la pantalla como platform view.
/// En iOS anterior y en Android cada pieza dibuja el estilo de siempre de la
/// app, en Flutter.
abstract final class GlassSupport {
  /// Para las pruebas: `true` toma el camino nativo y `false` el de respaldo,
  /// sin importar el sistema. En `flutter test` las vistas nativas no se
  /// dibujan (no hay UIKit), así que el camino nativo solo se puede probar en
  /// que arma sin romper; cómo se ve se revisa en el iPhone.
  @visibleForTesting
  static bool? debugNativeOverride;

  /// Si esta pantalla dibuja el vidrio nativo.
  ///
  /// La plataforma se lee del tema, como `isCupertino`, y además se pide que
  /// el proceso corra de verdad en iOS: una prueba en Windows o Linux que
  /// pide el aspecto de iPhone recibe el respaldo, porque ahí no hay UIKit.
  static bool isNative(BuildContext context) {
    final override = debugNativeOverride;
    if (override != null) return override;
    if (kIsWeb) return false;
    if (Theme.of(context).platform != TargetPlatform.iOS) return false;
    if (!Platform.isIOS) return false;
    return PlatformVersion.shouldUseNativeGlass;
  }

  /// Si esta pantalla usa las piezas de Material 3 de
  /// `material_expressive_kit` en vez del respaldo propio: en Android (la
  /// plataforma del tema, como `isCupertino`). En iOS anterior a 26 cada
  /// pieza sigue con el respaldo de siempre.
  static bool usesMaterial(BuildContext context) =>
      !isNative(context) && M3Support.isMaterial(context);
}
