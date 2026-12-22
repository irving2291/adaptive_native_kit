import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';

import 'glass_support.dart';

/// Un fondo de vidrio para un control dibujado en Flutter: la píldora donde
/// se escribe, el botón de enviar.
///
/// En iOS 26+ es el `glassEffect` de SwiftUI (vidrio normal, o teñido con
/// [tint] para la acción principal) detrás de [child]. El vidrio no toma
/// toques: [child] sigue recibiéndolos en Flutter, así que un `TextField` o
/// el «mantener para grabar» siguen funcionando igual. Antes de iOS 26 y en
/// Android es [fallback] (la decoración de siempre) o [child] sin más.
///
/// Apple reserva el vidrio para la capa de controles y navegación: no va en
/// burbujas, tarjetas ni filas de una lista (HIG, Materials: «Don't use
/// Liquid Glass in the content layer»). Es una platform view: una por
/// control, nunca dentro de una lista larga.
class GlassSurface extends StatelessWidget {
  final Widget child;

  /// El radio de las esquinas; nulo para una cápsula (extremos redondos).
  final double? radius;

  /// Un círculo en vez de cápsula (botones redondos).
  final bool circle;

  /// El color del vidrio teñido (la acción principal); nulo, vidrio normal.
  final Color? tint;

  /// La decoración del respaldo.
  final BoxDecoration? fallback;

  const GlassSurface({
    super.key,
    required this.child,
    this.radius,
    this.circle = false,
    this.tint,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (!GlassSupport.isNative(context)) {
      final decoration = fallback;
      return decoration == null
          ? child
          : DecoratedBox(decoration: decoration, child: child);
    }
    return LiquidGlassContainer(
      config: LiquidGlassConfig(
        shape: circle
            ? CNGlassEffectShape.circle
            : radius == null
            ? CNGlassEffectShape.capsule
            : CNGlassEffectShape.rect,
        cornerRadius: radius,
        tint: tint,
      ),
      child: child,
    );
  }
}

/// Una barra de abajo con contenido propio (la conversación archivada, la
/// conversación cerrada). En iOS 26+ flota: una tarjeta de vidrio con
/// margen, sin franja de lado a lado, y el contenido se ve por detrás. Antes de
/// iOS 26 y en Android es la barra de siempre, de [color] con una línea
/// arriba. [padding] es el de adentro, sin la zona segura de abajo, que
/// suma el panel.
class GlassBottomPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final Color borderColor;

  const GlassBottomPanel({
    super.key,
    required this.child,
    required this.padding,
    required this.color,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context).bottom;
    if (!GlassSupport.isNative(context)) {
      return Container(
        padding: padding.copyWith(bottom: padding.bottom + safe),
        decoration: BoxDecoration(
          color: color,
          border: Border(top: BorderSide(color: borderColor, width: 0.5)),
        ),
        child: child,
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(8, 4, 8, safe + 6),
      child: GlassSurface(
        radius: 24,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
