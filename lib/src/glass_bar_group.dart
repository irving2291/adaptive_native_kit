import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'glass_buttons.dart';
import 'glass_menu.dart';
import 'glass_menu_group.dart';
import 'glass_support.dart';
import 'glass_theme.dart';

/// Una opción del menú de un [GlassBarItem].
class GlassMenuAction {
  final String label;

  /// El SF Symbol del menú nativo y el ícono del respaldo.
  final String sfSymbol;
  final IconData icon;

  const GlassMenuAction({
    required this.label,
    required this.sfSymbol,
    required this.icon,
  });
}

/// Un botón de [GlassBarGroup].
class GlassBarItem {
  /// El ícono del respaldo (Android, iOS anterior a 26).
  final IconData icon;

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
  /// desde el botón en vidrio (HIG, Pull-down buttons); antes de iOS 26 la
  /// hoja de acciones, y en Android el menú de Material. [onSelected]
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
  }) : assert(menu == null || sections == null,
            'Un botón lleva menu o sections, no los dos.');

  bool get hasMenu => menu != null && menu!.isNotEmpty;

  bool get hasSections =>
      sections != null && sections!.any((s) => s.items.isNotEmpty);
}

/// Los botones de la barra de arriba que van juntos (por ejemplo llamar, notas y más).
///
/// En iOS 26+ es una sola cápsula de vidrio nativa con los botones dentro
/// (`GlassEffectContainer` de SwiftUI, donde el vidrio de los botones se
/// funde en una pieza), como agrupa el sistema los botones de una barra de
/// navegación: «Group related bar items» y «In iOS 26 and later, bar items
/// share a Liquid Glass background» (HIG, Toolbars). Un solo botón es un
/// [GlassBarButton] redondo. Antes de iOS 26 y en Android son los
/// `IconButton` de siempre, uno al lado del otro.
///
/// https://developer.apple.com/design/human-interface-guidelines/toolbars
class GlassBarGroup extends StatelessWidget {
  final List<GlassBarItem> items;

  const GlassBarGroup({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final native = GlassSupport.isNative(context);
    if (native && items.any((i) => i.hasSections)) {
      // Con un menú de secciones: la cápsula propia, en SwiftUI.
      return GlassMenuGroup(items: items);
    }
    if (native && items.length == 1 && !items.first.hasMenu) {
      final item = items.first;
      return _withDot(
        item,
        GlassBarButton(
          icon: item.icon,
          sfSymbol: item.sfSymbol,
          tooltip: item.tooltip,
          onPressed: item.onPressed,
          badge: item.badge,
        ),
        size: kGlassButtonSize,
      );
    }
    if (native) {
      // Con espacio cero, el vidrio de los botones se funde en una cápsula.
      final group = Semantics(
        // El grupo nativo no da nombres a VoiceOver: van aquí, en orden.
        label: items.map((i) => i.tooltip).join(', '),
        child: CNGlassButtonGroup(
          spacing: 0,
          buttons: [
            for (final item in items)
              if (item.hasMenu)
                CNButtonData.popup(
                  icon: CNSymbol(item.sfSymbol, size: 17),
                  popupItems: [
                    for (final a in item.menu!)
                      CNButtonDataPopupItem(label: a.label, sfSymbol: a.sfSymbol),
                  ],
                  onMenuSelected: (i) => item.onSelected?.call(i),
                  config: _nativeConfig,
                )
              else
                CNButtonData.icon(
                  icon: CNSymbol(item.sfSymbol, size: 17),
                  onPressed: item.onPressed,
                  enabled: item.onPressed != null,
                  badgeCount: item.badge > 0 ? item.badge : null,
                  config: _nativeConfig,
                ),
          ],
        ),
      );
      final dots = [
        for (var i = 0; i < items.length; i++)
          if (items[i].dot != null && items[i].badge <= 0) i,
      ];
      if (dots.isEmpty) return group;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          group,
          for (final i in dots)
            Positioned(
              left: kGlassButtonSize * (i + 1) - 14,
              top: 10,
              child: IgnorePointer(child: _Dot(color: items[i].dot!)),
            ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (final item in items) _FallbackBarButton(item: item)],
    );
  }

  static const _nativeConfig = CNButtonDataConfig(
    style: CNButtonStyle.glass,
    width: kGlassButtonSize,
    minHeight: kGlassButtonSize,
  );

  Widget _withDot(GlassBarItem item, Widget button, {required double size}) {
    if (item.dot == null || item.badge > 0) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          right: 9,
          top: 9,
          child: IgnorePointer(child: _Dot(color: item.dot!)),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;

  const _Dot({required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// El `IconButton` de la barra de siempre, con su número o su punto.
class _FallbackBarButton extends StatelessWidget {
  final GlassBarItem item;

  const _FallbackBarButton({required this.item});

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    final icon = Icon(item.icon, color: colors.secondaryForeground);
    if (item.hasSections) {
      // El respaldo de GlassMenuButton: hoja de acciones o menú de Material.
      return GlassMenuButton(
        key: item.key,
        icon: item.icon,
        sfSymbol: item.sfSymbol,
        tooltip: item.tooltip,
        sections: item.sections!,
        onSelected: (v) => item.onSectionSelected?.call(v),
      );
    }
    if (item.hasMenu) return _FallbackMenuButton(item: item, icon: icon);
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

/// El botón con menú del respaldo: la hoja de acciones en iOS anterior a 26
/// y el menú desplegable en Android, cada uno como lo espera su sistema.
class _FallbackMenuButton extends StatelessWidget {
  final GlassBarItem item;
  final Widget icon;

  const _FallbackMenuButton({required this.item, required this.icon});

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    final menu = item.menu!;
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return IconButton(
        key: item.key,
        tooltip: item.tooltip,
        icon: icon,
        onPressed: () async {
          final picked = await showCupertinoModalPopup<int>(
            context: context,
            builder: (ctx) => CupertinoActionSheet(
              actions: [
                for (var i = 0; i < menu.length; i++)
                  CupertinoActionSheetAction(
                    onPressed: () => Navigator.of(ctx).pop(i),
                    child: Text(menu[i].label),
                  ),
              ],
              cancelButton: CupertinoActionSheetAction(
                isDefaultAction: true,
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
              ),
            ),
          );
          if (picked != null) item.onSelected?.call(picked);
        },
      );
    }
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
                Text(menu[i].label,
                    style: TextStyle(color: colors.foreground, fontSize: 15)),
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
      icon: Icon(fallbackIcon,
          color: fallbackColor ?? context.glassColors.foreground),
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
