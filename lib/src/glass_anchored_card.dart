import 'package:flutter/material.dart';

import 'glass_support.dart';
import 'glass_surface.dart';

/// Una tarjeta flotante anclada a un rectángulo de la pantalla (el
/// calendario de `showGlassDatePicker`, `showGlassPopover`): de [maxWidth]
/// como máximo, debajo del ancla si hay más espacio abajo y si no arriba, o
/// al centro sin ancla. Las esquinas son las de una tarjeta flotante de
/// iOS 26 (34 pt).
///
/// En iOS 26+ con [glass], el fondo es Liquid Glass (`glassEffect`); si no,
/// una superficie opaca del tema con sombra. Interna del kit.
class GlassAnchoredCard extends StatelessWidget {
  final Rect? anchor;
  final Widget child;
  final double maxWidth;
  final EdgeInsets padding;
  final bool glass;
  final double radius;

  /// La clave de la tarjeta misma (no del área que la ubica), para las
  /// pruebas.
  final Key? cardKey;

  const GlassAnchoredCard({
    super.key,
    required this.anchor,
    required this.child,
    this.maxWidth = 360,
    this.padding = const EdgeInsets.fromLTRB(12, 12, 12, 8),
    this.glass = false,
    this.radius = 34,
    this.cardKey,
  });

  /// La transición de entrada: aparece y crece un poco desde 0,94.
  static Widget transition(Animation<double> animation, Widget child) =>
      FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween(begin: 0.94, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;
    final width = (size.width - 32).clamp(0.0, maxWidth);
    final inner = Padding(
      padding: padding,
      child: SizedBox(width: width - padding.horizontal, child: child),
    );
    final Widget box;
    if (glass && GlassSupport.isNative(context)) {
      box = Material(
        type: MaterialType.transparency,
        child: GlassSurface(radius: radius, child: inner),
      );
    } else {
      final ios = Theme.of(context).platform == TargetPlatform.iOS;
      box = Material(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        elevation: 8,
        shadowColor: Colors.black26,
        // Android: el radio extra grande de Material 3 (28 dp).
        borderRadius: BorderRadius.circular(ios ? radius : 28),
        clipBehavior: Clip.antiAlias,
        child: inner,
      );
    }
    final card = KeyedSubtree(key: cardKey, child: box);
    final a = anchor;
    if (a == null) return Center(child: card);
    final left = (a.center.dx - width / 2).clamp(16.0, size.width - width - 16);
    final below = size.height - a.bottom;
    final above = a.top - media.padding.top;
    return Stack(
      children: [
        Positioned(
          left: left,
          width: width,
          top: below >= above ? a.bottom + 8 : null,
          bottom: below >= above ? null : size.height - a.top + 8,
          child: card,
        ),
      ],
    );
  }
}
