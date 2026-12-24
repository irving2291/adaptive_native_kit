import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';
import 'material/material.dart';

import 'glass_buttons.dart';
import 'glass_menu.dart';
import 'glass_menu_group.dart';
import 'glass_press_effect.dart';
import 'glass_support.dart';
import 'glass_theme.dart';

/// Una opción del menú de un [GlassBarItem].
class GlassMenuAction {
  final String label;

  /// El SF Symbol del menú nativo y el ícono del respaldo.
  final String sfSymbol;
  final IconData icon;

  /// En Android (Material 3), en vez de [icon]: un Material Symbol.
  final IconData? materialIcon;

  const GlassMenuAction({
    required this.label,
    required this.sfSymbol,
    required this.icon,
    this.materialIcon,
  });
}

/// Un botón de [GlassBarGroup].
class GlassBarItem {
  /// El ícono del respaldo (iOS anterior a 26, y Android sin [materialIcon]).
  final IconData icon;

  /// En Android (Material 3), en vez de [icon]: un Material Symbol.
  final IconData? materialIcon;

  /// El SF Symbol del botón nativo.
  final String sfSymbol;

  /// El nombre del botón: el tooltip del respaldo y lo que lee VoiceOver.
  final String tooltip;
  final VoidCallback? onPressed;

  /// Un número sobre el botón (0: sin número). En iOS 26+ es el globo rojo
  /// del sistema; en el respaldo, del color de [badgeColor].
  final int badge;
  final Color? badgeColor;
  final Color? badgeTextColor;

  /// Un punto sin número (algo espera), del color dado.
  final Color? dot;

  /// La key del botón del respaldo, para las pruebas.
  final Key? key;

  /// Con opciones, tocar el botón abre un menú anclado a él en vez de
  /// llamar a [onPressed]: en iOS 26+ el `UIMenu` del sistema, que crece
  /// desde el botón en vidrio (HIG, Pull-down buttons); antes de iOS 26 y
  /// en Android, el menú desplegable de Material. [onSelected]
  /// recibe el índice de la opción elegida.
  final List<GlassMenuAction>? menu;
  final ValueChanged<int>? onSelected;

  /// Un menú con secciones (título y separadores) en vez de [menu]: en
  /// iOS 26+ el botón sigue dentro de la cápsula unida del grupo, con un
  /// `Menu` de SwiftUI (ver [GlassMenuGroup]). [onSectionSelected] recibe el
  /// [GlassMenuItem.value] elegido.
  final List<GlassMenuSection>? sections;
  final ValueChanged<String>? onSectionSelected;

  /// La acción principal: vidrio teñido del acento (solo en un grupo con
  /// secciones; en los demás, usar [GlassBarButton.prominent]).
  final bool prominent;

  const GlassBarItem({
    required this.icon,
    required this.sfSymbol,
    required this.tooltip,
    required this.onPressed,
    this.materialIcon,
    this.badge = 0,
    this.badgeColor,
    this.badgeTextColor,
    this.dot,
    this.key,
    this.menu,
    this.onSelected,
    this.sections,
    this.onSectionSelected,
    this.prominent = false,
  }) : assert(
         menu == null || sections == null,
         'Un botón lleva menu o sections, no los dos.',
       );

  bool get hasMenu => menu != null && menu!.isNotEmpty;

  bool get hasSections =>
      sections != null && sections!.any((s) => s.items.isNotEmpty);
}

/// Los botones de la barra de arriba que van juntos (por ejemplo llamar, notas y más).
///
/// En iOS 26+ es una sola cápsula de vidrio nativa de 44 pt con los botones
/// dentro ([GlassMenuGroup]: una `Capsule()` con `.glassEffect`, sin formas
/// que se fundan), como agrupa el sistema los botones de una barra de
/// navegación: «Group related bar items» y «In iOS 26 and later, bar items
/// share a Liquid Glass background» (HIG, Toolbars). Un solo botón es un
/// círculo de 44 pt. Antes de iOS 26 y en Android son los `IconButton` de
/// siempre, uno al lado del otro.
///
/// https://developer.apple.com/design/human-interface-guidelines/toolbars
class GlassBarGroup extends StatelessWidget {
  final List<GlassBarItem> items;

  const GlassBarGroup({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    if (GlassSupport.isNative(context)) {
      // Una sola cápsula de vidrio nativa, con menús con secciones si hay.
      return GlassMenuGroup(items: items);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (final item in items) _FallbackBarButton(item: item)],
    );
  }
}

/// El `IconButton` de la barra de siempre, con su número o su punto.
class _FallbackBarButton extends StatelessWidget {
  final GlassBarItem item;

  const _FallbackBarButton({required this.item});

  // El brillo y el rebote del vidrio de iOS 26 al tocar un botón de la barra.
  @override
  Widget build(BuildContext context) => glassPressFallback(
    context,
    enabled: item.onPressed != null || item.hasMenu || item.hasSections,
    _button(context),
  );

  Widget _button(BuildContext context) {
    final colors = context.glassColors;
    final icon = Icon(item.icon, color: colors.secondaryForeground);
    if (item.hasSections) {
      // El respaldo de GlassMenuButton: el menú desplegable de Material.
      return GlassMenuButton(
        key: item.key,
        icon: item.icon,
        materialIcon: item.materialIcon,
        sfSymbol: item.sfSymbol,
        tooltip: item.tooltip,
        sections: item.sections!,
        onSelected: (v) => item.onSectionSelected?.call(v),
      );
    }
    final material = GlassSupport.usesMaterial(context);
    if (item.hasMenu && material) {
      final menu = item.menu!;
      return M3MenuButton<int>(
        key: item.key,
        icon: item.materialIcon ?? item.icon,
        tooltip: item.tooltip,
        badge: item.badge,
        iconColor: colors.secondaryForeground,
        sections: [
          M3MenuSection(
            items: [
              for (var i = 0; i < menu.length; i++)
                M3MenuItem(
                  value: i,
                  label: menu[i].label,
                  icon: menu[i].materialIcon ?? menu[i].icon,
                ),
            ],
          ),
        ],
        onSelected: (i) => item.onSelected?.call(i),
      );
    }
    if (item.hasMenu) return _FallbackMenuButton(item: item, icon: icon);
    if (material) {
      return M3IconButton(
        key: item.key,
        icon: item.materialIcon ?? item.icon,
        tooltip: item.tooltip,
        onPressed: item.onPressed,
        badge: item.badge,
        dot: item.dot,
        badgeColor: item.badgeColor ?? colors.badge,
        badgeTextColor: item.badgeTextColor ?? Colors.white,
        iconColor: colors.secondaryForeground,
      );
    }
    return IconButton(
      key: item.key,
      tooltip: item.tooltip,
      onPressed: item.onPressed,
      icon: item.badge > 0
          ? Badge(
              label: Text(item.badge > 99 ? '99+' : '${item.badge}'),
              backgroundColor: item.badgeColor ?? context.glassColors.badge,
              textColor: item.badgeTextColor ?? Colors.white,
              child: icon,
            )
          : item.dot != null
          ? Badge(smallSize: 9, backgroundColor: item.dot, child: icon)
          : icon,
    );
  }
}

/// El botón con menú del respaldo (iOS anterior a 26 y Android): el menú
/// desplegable de Material anclado al botón, como el de [GlassMenuButton].
class _FallbackMenuButton extends StatelessWidget {
  final GlassBarItem item;
  final Widget icon;

  const _FallbackMenuButton({required this.item, required this.icon});

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    final menu = item.menu!;
    return PopupMenuButton<int>(
      key: item.key,
      tooltip: item.tooltip,
      icon: icon,
      onSelected: item.onSelected,
      itemBuilder: (ctx) => [
        for (var i = 0; i < menu.length; i++)
          PopupMenuItem(
            value: i,
            child: Row(
              children: [
                Icon(menu[i].icon, size: 18, color: colors.secondaryForeground),
                const SizedBox(width: 12),
                Text(
                  menu[i].label,
                  style: TextStyle(color: colors.foreground, fontSize: 15),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// El botón de volver de una pantalla empujada.
///
/// En iOS 26+ es un botón redondo de vidrio con la flecha del sistema
/// (`chevron.backward`), como el botón atrás de la barra de navegación de
/// iOS 26, que flota en vidrio sin barra detrás (HIG, Toolbars: «the back
/// button … appear[s] in a Liquid Glass background»). Antes de iOS 26 y en
/// Android, el `IconButton` de siempre con la flecha de cada sistema.
class GlassBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData fallbackIcon;
  final Color? fallbackColor;

  const GlassBackButton({
    super.key,
    required this.fallbackIcon,
    this.onPressed,
    this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    final tooltip = MaterialLocalizations.of(context).backButtonTooltip;
    final action = onPressed ?? () => Navigator.of(context).maybePop();
    if (GlassSupport.isNative(context)) {
      return Center(
        child: GlassBarButton(
          icon: fallbackIcon,
          sfSymbol: 'chevron.backward',
          tooltip: tooltip,
          onPressed: action,
        ),
      );
    }
    return IconButton(
      icon: Icon(
        fallbackIcon,
        color: fallbackColor ?? context.glassColors.foreground,
      ),
      tooltip: tooltip,
      onPressed: action,
    );
  }
}

/// Lo que va detrás de la barra de arriba de una pantalla.
///
/// En iOS 26+ no hay fondo de barra: el contenido pasa por detrás y el
/// efecto de borde del sistema (`UIScrollEdgeEffect`) lo difumina bajo los
/// botones para que se sigan leyendo («In iOS 26 and later, a scroll edge
/// effect … replaces the bar background»; HIG, Toolbars). Siempre el estilo
/// `.soft`, un desenfoque progresivo que se desvanece hacia abajo, sin línea
/// ni borde: el `.automatic` de UIKit es `.hard` en iOS 27 (una banda opaca
/// con un corte), y así se veía la barra en TestFlight. Con Reducir
/// transparencia el efecto es una banda opaca del color de [color]. Antes
/// de iOS 26 y en Android es el fondo de barra de siempre, de [color].
///
/// https://developer.apple.com/documentation/uikit/uiscrolledgeeffect
class GlassTopEdge extends StatelessWidget {
  final Color color;

  const GlassTopEdge({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    if (!GlassSupport.isNative(context)) return ColoredBox(color: color);
    return LayoutBuilder(
      builder: (context, constraints) => CNScrollEdgeEffect(
        edge: CNScrollEdge.top,
        style: CNScrollEdgeStyle.soft,
        height: constraints.maxHeight,
        backgroundColor: color,
      ),
    );
  }
}

/// El borde de [GlassScrollEdgeEffect].
enum GlassScrollEdge { top, bottom }

/// El efecto de borde de desplazamiento de iOS 26 para una barra propia
/// que flota sobre una lista (arriba o abajo).
///
/// En iOS 26+ es `UIScrollEdgeEffect` (`CNScrollEdgeEffect`): bajo la
/// barra, el contenido que pasa por detrás se difumina y se funde con
/// [color] para que los controles se sigan leyendo; [hard] da la banda
/// opaca con un borde marcado (`.hard`, para barras con mucho texto), y si
/// no, la suave (`.soft`). Con Reducir transparencia es una banda opaca.
/// Antes de iOS 26 y en Android, una banda de [color] (o nada si
/// [fallbackVisible] es false).
///
/// Las barras del kit (`GlassAppBar`, `GlassTabBar`, [GlassTopEdge]) ya lo
/// llevan; esto es para las barras propias de una app. Va detrás de la
/// barra, del alto de ella más la zona segura.
///
/// HIG (Scroll views): usarlo solo cuando hay controles flotando sobre el
/// contenido, uno por borde.
///
/// https://developer.apple.com/documentation/uikit/uiscrolledgeeffect
class GlassScrollEdgeEffect extends StatelessWidget {
  final GlassScrollEdge edge;
  final Color color;
  final bool hard;
  final bool fallbackVisible;

  const GlassScrollEdgeEffect({
    super.key,
    required this.color,
    this.edge = GlassScrollEdge.top,
    this.hard = false,
    this.fallbackVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!GlassSupport.isNative(context)) {
      return fallbackVisible
          ? ColoredBox(color: color)
          : const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) => CNScrollEdgeEffect(
        edge: edge == GlassScrollEdge.top
            ? CNScrollEdge.top
            : CNScrollEdge.bottom,
        style: hard ? CNScrollEdgeStyle.hard : CNScrollEdgeStyle.soft,
        height: constraints.maxHeight,
        backgroundColor: color,
      ),
    );
  }
}
