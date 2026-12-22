import 'package:flutter/material.dart';

import 'm3_theme.dart';

String _badgeText(int n) => n > 99 ? '99+' : '$n';

/// Envuelve [child] con el globo de M3 si [count] > 0, o un punto si hay
/// [dot].
class M3Badge extends StatelessWidget {
  final int count;
  final Color? dot;
  final Color? color;
  final Color? textColor;
  final Widget child;

  const M3Badge({
    super.key,
    required this.count,
    required this.child,
    this.dot,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.m3Colors;
    if (count > 0) {
      return Badge(
        label: Text(_badgeText(count)),
        backgroundColor: color ?? colors.badge,
        textColor: textColor ?? colors.onBadge,
        child: child,
      );
    }
    if (dot != null) {
      return Badge(smallSize: 8, backgroundColor: dot, child: child);
    }
    return child;
  }
}

/// El estilo de un [M3IconButton].
enum M3IconButtonStyle {
  /// Solo el ícono (barras).
  standard,

  /// Círculo tonal (`secondaryContainer`), al lado de un buscador.
  tonal,

  /// Círculo del acento: la acción principal.
  filled,
}

/// Un botón de ícono de Material 3, siempre con 48 dp de área táctil, onda
/// al tocar, globo y el nombre para TalkBack ([tooltip]).
class M3IconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final int badge;
  final Color? dot;
  final Color? badgeColor;
  final Color? badgeTextColor;
  final M3IconButtonStyle style;

  /// El diámetro visible (el área táctil nunca baja de 48 dp).
  final double size;
  final double? iconSize;
  final Color? iconColor;

  const M3IconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge = 0,
    this.dot,
    this.badgeColor,
    this.badgeTextColor,
    this.style = M3IconButtonStyle.standard,
    this.size = 40,
    this.iconSize,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final glyph = M3Badge(
      count: badge,
      dot: dot,
      color: badgeColor,
      textColor: badgeTextColor,
      child: Icon(icon, size: iconSize ?? 24, color: iconColor),
    );
    final buttonStyle = IconButton.styleFrom(
      fixedSize: Size.square(size),
      minimumSize: Size.square(size),
      tapTargetSize: MaterialTapTargetSize.padded,
      padding: EdgeInsets.zero,
    );
    final colors = context.m3Colors;
    final button = switch (style) {
      M3IconButtonStyle.standard => IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: buttonStyle,
        icon: glyph,
      ),
      M3IconButtonStyle.tonal => IconButton.filledTonal(
        tooltip: tooltip,
        onPressed: onPressed,
        style: buttonStyle,
        icon: glyph,
      ),
      M3IconButtonStyle.filled => IconButton.filled(
        tooltip: tooltip,
        onPressed: onPressed,
        style: buttonStyle.copyWith(
          backgroundColor: WidgetStatePropertyAll(colors.accent),
          foregroundColor: WidgetStatePropertyAll(colors.onAccent),
        ),
        icon: glyph,
      ),
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: M3Metrics.minTouchTarget,
        minHeight: M3Metrics.minTouchTarget,
      ),
      child: Center(widthFactor: 1, heightFactor: 1, child: button),
    );
  }
}

/// Un botón redondo que flota sobre el contenido (ir al final del chat, la
/// barra de pestañas recogida): superficie elevada, sombra, onda y 48 dp.
class M3FloatingButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final int badge;
  final double size;

  const M3FloatingButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge = 0,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final side = size < M3Metrics.minTouchTarget
        ? M3Metrics.minTouchTarget
        : size;
    return M3Badge(
      count: badge,
      color: context.m3Colors.accent,
      textColor: context.m3Colors.onAccent,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: scheme.surfaceContainerHigh,
          shape: const CircleBorder(),
          elevation: 3,
          shadowColor: scheme.shadow,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Semantics(
              button: true,
              label: tooltip,
              excludeSemantics: true,
              child: SizedBox.square(
                dimension: side,
                child: Icon(icon, size: 24, color: scheme.onSurfaceVariant),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
