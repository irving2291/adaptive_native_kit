import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';
import 'package:material_expressive_kit/material_expressive_kit.dart';
import 'glass_bar_group.dart';
import 'glass_menu_group.dart';
import 'glass_support.dart';
import 'glass_theme.dart';

/// El lado de un botón redondo: 44 pt, el mínimo que Apple pide para tocar
/// (HIG, Buttons: «a hit region of at least 44x44 pt»).
const double kGlassButtonSize = 44;

/// El tamaño del SF Symbol dentro de un botón de [size] pt.
double _symbolSize(double size) => (size * 0.4).roundToDouble();

/// Un botón redondo de la capa de controles: los que acompañan al buscador.
///
/// En iOS 26+ es un `UIButton` con el estilo `.glass()` del sistema (vidrio
/// que reacciona al toque, se aclara u oscurece con lo de atrás y respeta
/// Reducir transparencia y Aumentar contraste por sí solo). Con [prominent]
/// es `.prominentGlass()` teñido del color de acento: la acción más probable
/// de la pantalla (el «+» de crear), como pide Apple («use a prominent
/// button style so the system can apply an accent color»), una por pantalla
/// y al final de la fila. Antes de iOS 26 y en Android es el botón que dé
/// [LiquidGlassThemeData.iconButtonFallbackBuilder], o un círculo tonal.
///
/// [icon] es el ícono del respaldo y [sfSymbol] el SF Symbol del nativo
/// (Apple pide SF Symbols en sus controles). [tooltip] es también lo que lee
/// VoiceOver: Apple pide un nombre para cada ícono.
class GlassIconButton extends StatelessWidget {
  final IconData icon;

  /// En Android (Material 3), en vez de [icon]: un Material Symbol.
  final IconData? materialIcon;
  final String sfSymbol;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Un número sobre el botón (lo que espera detrás).
  final int? badge;
  final double size;

  /// La acción principal: vidrio teñido del acento en iOS 26+.
  final bool prominent;

  /// La tinta del ícono en el respaldo, si no es la de siempre.
  final Color? iconColor;

  const GlassIconButton({
    super.key,
    required this.icon,
    this.materialIcon,
    required this.sfSymbol,
    required this.tooltip,
    required this.onPressed,
    this.badge,
    this.size = kGlassButtonSize,
    this.prominent = false,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    if (GlassSupport.usesMaterial(context)) {
      // Android: el círculo tonal de Material 3, con 48 dp de área táctil.
      return M3IconButton(
        icon: materialIcon ?? icon,
        tooltip: tooltip,
        onPressed: onPressed,
        badge: badge ?? 0,
        badgeColor: context.glassColors.badge,
        style: prominent ? M3IconButtonStyle.filled : M3IconButtonStyle.tonal,
        size: size < 40 ? size : 40,
        iconColor: prominent ? null : iconColor,
      );
    }
    if (!GlassSupport.isNative(context)) {
      final spec = GlassIconButtonFallback(
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
        badge: badge,
        size: size,
        iconColor: iconColor,
      );
      final builder = LiquidGlassTheme.of(context).iconButtonFallbackBuilder;
      return builder != null
          ? builder(context, spec)
          : _DefaultCircleButton(spec: spec);
    }
    return _NativeGlassButton(
      sfSymbol: sfSymbol,
      tooltip: tooltip,
      onPressed: onPressed,
      badge: badge,
      size: size,
      style: prominent ? CNButtonStyle.prominentGlass : CNButtonStyle.glass,
      tint: prominent ? context.glassColors.accent : null,
    );
  }
}

/// El respaldo por defecto de [GlassIconButton]: un círculo tonal con el
/// ícono y, si hay, el número.
class _DefaultCircleButton extends StatelessWidget {
  final GlassIconButtonFallback spec;

  const _DefaultCircleButton({required this.spec});

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    final badge = spec.badge ?? 0;
    return Badge(
      isLabelVisible: badge > 0,
      label: Text(badge > 99 ? '99+' : '$badge'),
      backgroundColor: colors.badge,
      child: SizedBox(
        width: spec.size,
        height: spec.size,
        child: IconButton.filledTonal(
          tooltip: spec.tooltip,
          onPressed: spec.onPressed,
          padding: EdgeInsets.zero,
          icon: Icon(
            spec.icon,
            size: (spec.size * 0.45).roundToDouble(),
            color: spec.iconColor ?? colors.secondaryForeground,
          ),
        ),
      ),
    );
  }
}

/// Un botón que flota sobre el contenido, como «bajar al último mensaje».
///
/// En iOS 26+ es un `UIButton` de vidrio (flota en la capa de controles, el
/// contenido se ve pasar por detrás). Antes de iOS 26 y en Android, el círculo con
/// sombra de siempre, del color de las burbujas.
class GlassFloatingButton extends StatelessWidget {
  final IconData icon;

  /// En Android (Material 3), en vez de [icon]: un Material Symbol.
  final IconData? materialIcon;
  final String sfSymbol;
  final String tooltip;
  final VoidCallback onPressed;

  /// Un número sobre el botón (0 o nada: sin número).
  final int badge;

  /// El lado del botón nativo; el de respaldo es el de siempre (42).
  final double size;

  const GlassFloatingButton({
    super.key,
    required this.icon,
    this.materialIcon,
    required this.sfSymbol,
    required this.tooltip,
    required this.onPressed,
    this.badge = 0,
    this.size = kGlassButtonSize,
  });

  @override
  Widget build(BuildContext context) {
    if (GlassSupport.isNative(context)) {
      return _NativeGlassButton(
        sfSymbol: sfSymbol,
        tooltip: tooltip,
        onPressed: onPressed,
        badge: badge,
        size: size,
        style: CNButtonStyle.glass,
      );
    }
    if (GlassSupport.usesMaterial(context)) {
      return M3FloatingButton(
        icon: materialIcon ?? icon,
        tooltip: tooltip,
        onPressed: onPressed,
        badge: badge,
        size: size,
      );
    }
    final colors = context.glassColors;
    return Badge(
      isLabelVisible: badge > 0,
      label: Text(badge > 99 ? '99+' : '$badge'),
      backgroundColor: context.glassColors.accent,
      textColor: colors.onAccent,
      offset: const Offset(-2, -4),
      child: Material(
        color: colors.floatingButton,
        shape: const CircleBorder(),
        elevation: 2,
        shadowColor: Colors.black38,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Tooltip(
            message: tooltip,
            child: SizedBox(
              width: 42,
              height: 42,
              child: Icon(icon, color: colors.secondaryForeground, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}

/// El `UIButton` de vidrio de iOS 26+, redondo y de [size] pt.
class _NativeGlassButton extends StatelessWidget {
  final String sfSymbol;
  final String tooltip;
  final VoidCallback? onPressed;
  final int? badge;
  final double size;
  final CNButtonStyle style;
  final Color? tint;

  const _NativeGlassButton({
    required this.sfSymbol,
    required this.tooltip,
    required this.onPressed,
    required this.size,
    required this.style,
    this.badge,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    // Sin `Tooltip` ni otro detector de Flutter por encima: un reconocedor de
    // Flutter sobre la vista nativa le retrasaría el toque (el sistema espera
    // a que Flutter lo suelte). El nombre se lo da a VoiceOver el propio
    // botón, con [tooltip].
    return SizedBox(
      width: size,
      height: size,
      child: CNButton.icon(
        icon: CNSymbol(sfSymbol, size: _symbolSize(size)),
        onPressed: onPressed,
        enabled: onPressed != null,
        tint: tint,
        badgeCount: (badge ?? 0) > 0 ? badge : null,
        semanticLabel: tooltip,
        config: CNButtonConfig(style: style, width: size, minHeight: size),
      ),
    );
  }
}

/// Un botón de la barra de arriba (por ejemplo, notificaciones).
///
/// En iOS 26+ es un círculo de vidrio de 44 pt con su SF Symbol de 17 pt, la
/// misma vista que [GlassBarGroup] ([GlassMenuGroup]), como los botones de
/// la barra de navegación del sistema, que en iOS 26 llevan vidrio (HIG,
/// Toolbars). Antes de iOS 26 y en Android, el `IconButton` de la barra de
/// siempre, con el globo rojo.
class GlassBarButton extends StatelessWidget {
  final IconData icon;

  /// En Android (Material 3), en vez de [icon]: un Material Symbol.
  final IconData? materialIcon;
  final String sfSymbol;
  final String tooltip;
  final VoidCallback? onPressed;
  final int badge;

  /// La acción principal de la pantalla (crear): en iOS 26+ con
  /// `.prominentGlass()` teñido del acento. Una por pantalla, al final.
  final bool prominent;

  const GlassBarButton({
    super.key,
    required this.icon,
    this.materialIcon,
    required this.sfSymbol,
    required this.tooltip,
    required this.onPressed,
    this.badge = 0,
    this.prominent = false,
  });

  /// El espacio entre dos botones de la barra, y después del último.
  static double gap(BuildContext context) =>
      GlassSupport.isNative(context) ? 12 : 0;
  static double trailing(BuildContext context) =>
      GlassSupport.isNative(context) ? 16 : 4;

  @override
  Widget build(BuildContext context) {
    if (GlassSupport.isNative(context)) {
      return GlassMenuGroup(
        items: [
          GlassBarItem(
            icon: icon,
            sfSymbol: sfSymbol,
            tooltip: tooltip,
            onPressed: onPressed,
            badge: badge,
            prominent: prominent,
          ),
        ],
      );
    }
    final ink = context.glassColors.foreground;
    if (GlassSupport.usesMaterial(context)) {
      return M3IconButton(
        icon: materialIcon ?? icon,
        tooltip: tooltip,
        onPressed: onPressed,
        badge: badge,
        badgeColor: context.glassColors.badge,
        badgeTextColor: Colors.white,
        style: prominent
            ? M3IconButtonStyle.filled
            : M3IconButtonStyle.standard,
        iconColor: prominent ? null : ink,
      );
    }
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: badge > 0,
        label: Text(
          badge > 99 ? '99+' : '$badge',
          style: const TextStyle(fontSize: 10, color: Colors.white),
        ),
        backgroundColor: context.glassColors.badge,
        child: Icon(icon, size: 22, color: ink),
      ),
    );
  }
}
