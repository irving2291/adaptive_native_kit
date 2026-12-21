import 'package:flutter/material.dart';
import 'package:material_expressive_kit/material_expressive_kit.dart';

import 'glass_support.dart';
import 'glass_surface.dart';
import 'glass_theme.dart';

/// La barra flotante donde se escribe: un botón a la izquierda (adjuntar),
/// el campo en una cápsula y la acción principal redonda (enviar, grabar).
///
/// En iOS 26+ las tres piezas son de vidrio y flotan sobre el contenido,
/// sin franja de fondo: el «+» en un círculo de vidrio, la cápsula de vidrio
/// detrás del campo de Flutter y la acción en vidrio teñido del acento. El
/// vidrio no toma toques: el campo y los botones siguen siendo de Flutter
/// (el foco, el teclado, el «mantener para grabar» funcionan igual). Antes
/// de iOS 26 y en Android, la cápsula de [fieldColor] y el círculo del
/// acento, también sin franja.
///
/// Pensada para ir encima de una lista que pasa por detrás: ver
/// [MeasureHeight] para dejarle lugar al final de la lista. La zona segura
/// de abajo la suma la barra.
///
/// https://developer.apple.com/design/human-interface-guidelines/materials
class GlassComposerBar extends StatelessWidget {
  /// El campo de texto (sin borde ni relleno: la cápsula lo pone).
  final Widget field;

  /// El botón de la izquierda; null, sin botón.
  final IconData? leadingIcon;
  final String? leadingTooltip;
  final VoidCallback? onLeading;

  /// Lo que va dentro de la cápsula, a la derecha del campo (por ejemplo,
  /// la cámara).
  final Widget? fieldTrailing;

  /// La acción principal, redonda y teñida del acento.
  final IconData actionIcon;
  final String actionTooltip;
  final VoidCallback? onAction;

  /// La cápsula del respaldo (null: la superficie del tema).
  final Color? fieldColor;

  /// El margen alrededor (la zona segura de abajo se suma aparte).
  final EdgeInsets padding;

  const GlassComposerBar({
    super.key,
    required this.field,
    required this.actionIcon,
    required this.actionTooltip,
    required this.onAction,
    this.leadingIcon,
    this.leadingTooltip,
    this.onLeading,
    this.fieldTrailing,
    this.fieldColor,
    this.padding = const EdgeInsets.fromLTRB(6, 4, 6, 6),
  });

  /// El alto de la cápsula y de los botones.
  static const double height = 48;

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    if (GlassSupport.usesMaterial(context)) {
      // Android: la barra de Material 3, con 48 dp, onda y nombres.
      return MaterialExpressiveTheme(
        data: MaterialExpressiveTheme.of(
          context,
        ).copyWith(accentColor: colors.accent, onAccentColor: colors.onAccent),
        child: M3ComposerBar(
          field: field,
          leadingIcon: leadingIcon,
          leadingTooltip: leadingTooltip,
          onLeading: onLeading,
          fieldTrailing: fieldTrailing,
          actionIcon: actionIcon,
          actionTooltip: actionTooltip,
          onAction: onAction,
          fieldColor: fieldColor,
          padding: padding,
        ),
      );
    }
    final native = GlassSupport.isNative(context);
    final safe = MediaQuery.paddingOf(context).bottom;

    Widget? leading;
    if (leadingIcon != null) {
      final button = SizedBox(
        width: 44,
        height: native ? 44 : height,
        child: IconButton(
          key: const Key('glass-composer-leading'),
          tooltip: leadingTooltip,
          onPressed: onLeading,
          icon: Icon(leadingIcon, color: colors.secondaryForeground, size: 24),
        ),
      );
      leading = native
          ? Padding(
              padding: const EdgeInsetsDirectional.only(end: 6, bottom: 2),
              child: GlassSurface(circle: true, child: button),
            )
          : button;
    }

    final capsule = GlassSurface(
      radius: height / 2,
      fallback: BoxDecoration(
        color:
            fieldColor ?? Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Container(
        constraints: const BoxConstraints(minHeight: height),
        padding: const EdgeInsetsDirectional.only(start: 14, end: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: field),
            fieldTrailing ?? const SizedBox(width: 10, height: height),
          ],
        ),
      ),
    );

    final icon = Icon(actionIcon, color: colors.onAccent, size: 21);
    final action = Semantics(
      button: true,
      label: actionTooltip,
      child: GestureDetector(
        key: const Key('glass-composer-action'),
        onTap: onAction,
        child: native
            ? GlassSurface(
                circle: true,
                tint: colors.accent,
                child: SizedBox(
                  width: height,
                  height: height,
                  child: Center(child: icon),
                ),
              )
            : Container(
                width: height,
                height: height,
                decoration: BoxDecoration(
                  color: colors.accent,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: icon,
              ),
      ),
    );

    return Padding(
      padding: padding.copyWith(bottom: padding.bottom + safe),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (leading != null) leading else const SizedBox(width: 4),
          Expanded(child: capsule),
          const SizedBox(width: 6),
          action,
        ],
      ),
    );
  }
}
