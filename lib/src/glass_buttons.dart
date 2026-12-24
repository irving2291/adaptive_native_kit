import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'material/material.dart';

import 'glass_bar_group.dart';
import 'glass_menu_group.dart';
import 'glass_press_effect.dart';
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
      return glassPressFallback(
        context,
        enabled: onPressed != null,
        M3IconButton(
          icon: materialIcon ?? icon,
          tooltip: tooltip,
          onPressed: onPressed,
          badge: badge ?? 0,
          badgeColor: context.glassColors.badge,
          style: prominent ? M3IconButtonStyle.filled : M3IconButtonStyle.tonal,
          size: size < 40 ? size : 40,
          iconColor: prominent ? null : iconColor,
        ),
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
      // El brillo y el rebote del vidrio de iOS 26, también sobre el botón
      // propio de la app.
      return glassPressFallback(
        context,
        enabled: onPressed != null,
        builder != null
            ? builder(context, spec)
            : _DefaultCircleButton(spec: spec),
      );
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
      return glassPressFallback(
        context,
        M3FloatingButton(
          icon: materialIcon ?? icon,
          tooltip: tooltip,
          onPressed: onPressed,
          badge: badge,
          size: size,
        ),
      );
    }
    final colors = context.glassColors;
    return glassPressFallback(context, _cupertinoFallback(context, colors));
  }

  Widget _cupertinoFallback(BuildContext context, GlassColors colors) {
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
    return glassPressFallback(
      context,
      enabled: onPressed != null,
      _fallback(context),
    );
  }

  Widget _fallback(BuildContext context) {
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

/// El estilo de [GlassButton] (los de `UIButton.Configuration` de iOS 26).
enum GlassButtonStyle {
  /// `.glass()`: vidrio normal (`.glass` en SwiftUI).
  glass,

  /// `.prominentGlass()`: vidrio teñido del acento, la acción principal
  /// (`.glassProminent`). Apple pide una o dos por vista.
  prominent,

  /// `.clearGlass()`: vidrio más transparente, sobre fotos o video.
  clear,
}

/// Un botón con texto (y SF Symbol opcional) de la capa de controles:
/// «Continuar», «Añadir a la lista».
///
/// En iOS 26+ es un `UIButton` con la configuración de vidrio de [style]
/// (`CNButton`): una cápsula de 44 pt de alto del ancho de su texto, que
/// reacciona al toque con el brillo del vidrio. Antes de iOS 26, el botón
/// relleno (prominente) o gris de Cupertino. En Android, `FilledButton` o
/// `FilledButton.tonal` de Material 3, con su ícono.
///
/// Para solo «Listo» en una hoja está [GlassTextButton]; para solo un
/// ícono, [GlassIconButton].
///
/// HIG: «Keep the number of prominent buttons to one or two per view»; no
/// hacer prominente una acción destructiva.
///
/// https://developer.apple.com/design/human-interface-guidelines/buttons
/// https://developer.apple.com/documentation/uikit/uibutton/configuration-swift.struct/glass()
class GlassButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final GlassButtonStyle style;

  /// El SF Symbol antes del texto (iOS 26+).
  final String? sfSymbol;

  /// El ícono del respaldo y de Android.
  final IconData? icon;

  /// En Android, en vez de [icon]: un Material Symbol.
  final IconData? materialIcon;

  /// Todo el ancho disponible en vez del ancho del texto.
  final bool expand;

  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = GlassButtonStyle.glass,
    this.sfSymbol,
    this.icon,
    this.materialIcon,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    final prominent = style == GlassButtonStyle.prominent;
    if (GlassSupport.isNative(context)) {
      final text = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: prominent ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final symbol = sfSymbol == null ? 0.0 : 22 + 6;
      final natural = (text.width + symbol + 40).ceilToDouble().clamp(
        kGlassButtonSize,
        double.infinity,
      );
      text.dispose();
      Widget button(double width) => SizedBox(
        width: width,
        height: kGlassButtonSize,
        child: CNButton(
          label: label,
          icon: sfSymbol == null ? null : CNSymbol(sfSymbol!, size: 17),
          onPressed: onPressed,
          enabled: onPressed != null,
          semanticLabel: label,
          tint: prominent ? colors.accent : null,
          config: CNButtonConfig(
            style: switch (style) {
              GlassButtonStyle.glass => CNButtonStyle.glass,
              GlassButtonStyle.prominent => CNButtonStyle.prominentGlass,
              GlassButtonStyle.clear => CNButtonStyle.clearGlass,
            },
            width: width,
            minHeight: kGlassButtonSize,
          ),
        ),
      );
      if (!expand) return button(natural);
      return LayoutBuilder(
        builder: (context, c) =>
            button(c.hasBoundedWidth ? c.maxWidth : natural),
      );
    }
    final iconData = GlassSupport.usesMaterial(context)
        ? materialIcon ?? icon
        : icon;
    final child = iconData == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(iconData, size: 18),
              const SizedBox(width: 8),
              Flexible(child: Text(label)),
            ],
          );
    final Widget b;
    if (GlassSupport.usesMaterial(context)) {
      b = prominent
          ? FilledButton(onPressed: onPressed, child: child)
          : FilledButton.tonal(onPressed: onPressed, child: child);
    } else {
      b = prominent
          ? CupertinoButton.filled(
              onPressed: onPressed,
              color: colors.accent,
              borderRadius: BorderRadius.circular(kGlassButtonSize / 2),
              minimumSize: const Size(kGlassButtonSize, kGlassButtonSize),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: colors.onAccent,
                  fontWeight: FontWeight.w600,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: colors.onAccent),
                  child: child,
                ),
              ),
            )
          : CupertinoButton.tinted(
              onPressed: onPressed,
              borderRadius: BorderRadius.circular(kGlassButtonSize / 2),
              minimumSize: const Size(kGlassButtonSize, kGlassButtonSize),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: child,
            );
    }
    final pressed = glassPressFallback(
      context,
      enabled: onPressed != null,
      shape: const StadiumBorder(),
      scale: 1.04,
      b,
    );
    return expand ? SizedBox(width: double.infinity, child: pressed) : pressed;
  }
}

/// El botón de cerrar de iOS 26 (`Button(role: .close)`): la ✕ en un
/// círculo de vidrio de 44 pt, arriba de una hoja o de una vista modal.
///
/// En iOS 26+ es un [GlassIconButton] con `xmark`. Antes de iOS 26, el
/// círculo gris con la ✕ (`xmark.circle.fill`) de las hojas de iOS. En
/// Android, el `IconButton` de cerrar de Material 3. Sin [onPressed],
/// cierra la ruta (`Navigator.maybePop`).
///
/// https://developer.apple.com/documentation/swiftui/buttonrole/close
class GlassCloseButton extends StatelessWidget {
  final VoidCallback? onPressed;

  /// Lo que lee VoiceOver (null: «Cerrar» del idioma de la app).
  final String? tooltip;

  const GlassCloseButton({super.key, this.onPressed, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final label =
        tooltip ?? MaterialLocalizations.of(context).closeButtonTooltip;
    void close() =>
        onPressed != null ? onPressed!() : Navigator.of(context).maybePop();
    if (GlassSupport.isNative(context)) {
      return GlassIconButton(
        icon: Icons.close,
        sfSymbol: 'xmark',
        tooltip: label,
        onPressed: close,
      );
    }
    if (GlassSupport.usesMaterial(context)) {
      return glassPressFallback(
        context,
        IconButton(
          key: const Key('glass-close'),
          tooltip: label,
          onPressed: close,
          icon: const Icon(Icons.close),
        ),
      );
    }
    return glassPressFallback(
      context,
      Semantics(
        button: true,
        label: label,
        child: CupertinoButton(
          key: const Key('glass-close'),
          padding: EdgeInsets.zero,
          minimumSize: const Size(kGlassButtonSize, kGlassButtonSize),
          onPressed: close,
          child: Icon(
            CupertinoIcons.xmark_circle_fill,
            size: 30,
            color: CupertinoColors.systemGrey3.resolveFrom(context),
          ),
        ),
      ),
    );
  }
}

/// Un globo con un número (o un punto) sobre un ícono o al final de una
/// fila: lo que espera.
///
/// En iOS, el globo rojo del sistema (o [LiquidGlassThemeData.badgeColor]):
/// 18 pt de alto, cápsula, texto blanco de 13 pt, «99+» desde 100; con
/// [count] 0 no se ve. En Android, el `Badge` de Material 3 (16 dp; un punto
/// de 6 dp con [dot]).
///
/// https://developer.apple.com/documentation/uikit/uitabbaritem/badgevalue
/// https://m3.material.io/components/badges/overview
class GlassBadge extends StatelessWidget {
  final int count;

  /// Un punto sin número.
  final bool dot;

  /// Sobre qué va (null: el globo solo, para el final de una fila).
  final Widget? child;
  final Color? color;

  const GlassBadge({
    super.key,
    this.count = 0,
    this.dot = false,
    this.child,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final visible = dot || count > 0;
    final bg = color ?? context.glassColors.badge;
    final text = count > 99 ? '99+' : '$count';
    if (GlassSupport.usesMaterial(context)) {
      return Badge(
        isLabelVisible: visible,
        backgroundColor: bg,
        label: dot ? null : Text(text),
        child: child,
      );
    }
    final bubble = dot
        ? Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          )
        : Container(
            constraints: const BoxConstraints(minWidth: 18),
            height: 18,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: bg,
              shape: const StadiumBorder(),
            ),
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.1,
              ),
            ),
          );
    final c = child;
    if (c == null) return visible ? bubble : const SizedBox.shrink();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        c,
        if (visible)
          PositionedDirectional(top: -6, end: dot ? -2 : -9, child: bubble),
      ],
    );
  }
}
