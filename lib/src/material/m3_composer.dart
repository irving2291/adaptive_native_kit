import 'package:flutter/material.dart';

import 'm3_theme.dart';

/// La barra de escribir de Material 3: un botón a la izquierda (adjuntar),
/// el campo en píldora y la acción principal (enviar) en un círculo del
/// acento. Todo con 48 dp, onda al tocar y nombre para TalkBack.
///
/// Deja la zona de gestos (o los tres botones) debajo: con edge-to-edge la
/// barra se dibuja hasta el borde y el contenido queda arriba de la zona.
class M3ComposerBar extends StatelessWidget {
  final Widget field;
  final IconData? leadingIcon;
  final String? leadingTooltip;
  final VoidCallback? onLeading;
  final Widget? fieldTrailing;
  final IconData actionIcon;
  final String actionTooltip;
  final VoidCallback? onAction;
  final Color? fieldColor;
  final EdgeInsets padding;

  const M3ComposerBar({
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
    this.padding = const EdgeInsets.fromLTRB(4, 4, 6, 6),
  });

  /// El alto de la píldora y del botón de acción.
  static const double height = 48;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final safe = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: padding.copyWith(bottom: padding.bottom + safe),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (leadingIcon != null)
            SizedBox.square(
              dimension: height,
              child: IconButton(
                key: const Key('glass-composer-leading'),
                tooltip: leadingTooltip,
                onPressed: onLeading,
                icon: Icon(leadingIcon, color: scheme.onSurfaceVariant),
              ),
            )
          else
            const SizedBox(width: 4),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: height),
              padding: const EdgeInsetsDirectional.only(start: 16, end: 2),
              decoration: BoxDecoration(
                color: fieldColor ?? scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(height / 2),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: field),
                  fieldTrailing ?? const SizedBox(width: 12, height: height),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          M3ComposerAction(
            key: const Key('glass-composer-action'),
            icon: actionIcon,
            tooltip: actionTooltip,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}

/// El círculo del acento de la barra de escribir (enviar, grabar): 48 dp,
/// onda, nombre para TalkBack. [onPressed] nulo lo deja quieto pero visible
/// (la app puede manejar el gesto encima, como «mantener para grabar»).
class M3ComposerAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? iconColor;
  final double size;

  const M3ComposerAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.iconColor,
    this.size = M3ComposerBar.height,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.m3Colors;
    return Semantics(
      button: true,
      label: tooltip,
      excludeSemantics: true,
      child: Material(
        color: color ?? colors.accent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size < M3Metrics.minTouchTarget
                ? M3Metrics.minTouchTarget
                : size,
            child: Icon(icon, size: 24, color: iconColor ?? colors.onAccent),
          ),
        ),
      ),
    );
  }
}
