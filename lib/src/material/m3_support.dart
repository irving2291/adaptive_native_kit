import 'package:flutter/material.dart';

/// Cuándo una pantalla dibuja las piezas de Material 3.
///
/// La plataforma se lee del tema (como `isCupertino` de una app): Android,
/// y también Fuchsia, Linux y Windows. En iOS y macOS cada pieza deja el
/// lugar a quien la usa (por ejemplo, las piezas `Glass*` y su vidrio).
abstract final class M3Support {
  /// Para las pruebas: `true` fuerza las piezas de Material y `false` las
  /// apaga, sin importar el tema.
  @visibleForTesting
  static bool? debugMaterialOverride;

  /// Si esta pantalla usa las piezas de Material 3.
  static bool isMaterial(BuildContext context) {
    final override = debugMaterialOverride;
    if (override != null) return override;
    final platform = Theme.of(context).platform;
    return platform != TargetPlatform.iOS && platform != TargetPlatform.macOS;
  }
}
