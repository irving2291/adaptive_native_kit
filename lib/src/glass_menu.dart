import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';
import 'package:material_expressive_kit/material_expressive_kit.dart'
    show M3IconButtonStyle, M3MenuButton, M3MenuItem, M3MenuSection;

import 'glass_bar_group.dart';
import 'glass_buttons.dart';
import 'glass_menu_group.dart';
import 'glass_support.dart';
import 'glass_theme.dart';

/// Una opción de [GlassMenuButton].
class GlassMenuItem {
  /// Lo que recibe [GlassMenuButton.onSelected].
  final String value;
  final String label;

  /// El SF Symbol del menú nativo y el ícono del respaldo.
  final String sfSymbol;
  final IconData icon;

  /// En Android (Material 3), en vez de [icon]: un Material Symbol.
  final IconData? materialIcon;

  /// Borra o deshace algo: en rojo.
  final bool destructive;

  const GlassMenuItem({
    required this.value,
    required this.label,
    required this.sfSymbol,
    required this.icon,
    this.materialIcon,
    this.destructive = false,
  });
}

/// Un grupo de opciones del menú, con un título gris opcional encima.
class GlassMenuSection {
  final String? title;
  final List<GlassMenuItem> items;

  const GlassMenuSection({this.title, required this.items});

  /// Las mismas secciones para un menú de Material 3 (Android).
  static List<M3MenuSection<String>> toMaterial(
    List<GlassMenuSection> sections,
  ) => [
    for (final s in sections)
      M3MenuSection(
        title: s.title,
        items: [
          for (final i in s.items)
            M3MenuItem(
              value: i.value,
              label: i.label,
              icon: i.materialIcon ?? i.icon,
              destructive: i.destructive,
            ),
        ],
      ),
  ];
}

/// Un botón que abre un menú de acciones anclado a él: tocar una opción hace
/// la acción, no elige un valor (para eso, [GlassSelectMenu]).
///
/// En iOS 26+ el menú es el `UIMenu` del sistema, que crece desde el botón en
/// Liquid Glass, con las secciones separadas y su título en gris (`UIMenu`
/// con `.displayInline`), y cada opción con su SF Symbol a la izquierda.
/// Apple pide un menú así para las acciones que no caben en la barra («Use a
/// pull-down button to offer a list of actions related to the button's
/// purpose»; HIG, Pull-down buttons y Menus).
///
/// - [GlassMenuButton.new]: el círculo de vidrio de 44 pt de la barra
///   ([GlassMenuGroup]).
/// - [GlassMenuButton.plain]: solo el ícono, sin vidrio propio, para ir
///   dentro de otra superficie (el clip de una barra de escribir): el mismo
///   `UIButton` con `showsMenuAsPrimaryAction` ([GlassMenuGroup.plain]).
///
/// Es el único menú de acciones del kit y se comporta igual en los dos: al
/// tocar el botón, el botón se oculta y el menú sale de su lugar; al
/// cerrarlo, vuelve el botón (como los menús de una barra de iOS 26).
///
/// En Android, el menú de Material 3 (`M3MenuButton`, un `MenuAnchor`):
/// títulos de sección, íconos de 24 dp y filas de 48 dp. Antes de iOS 26, el
/// menú desplegable de Material anclado al botón, con el ícono de cada
/// opción y un separador entre secciones.
///
/// https://developer.apple.com/design/human-interface-guidelines/pull-down-buttons
/// https://developer.apple.com/design/human-interface-guidelines/menus
/// https://developer.apple.com/documentation/uikit/uimenu/options-swift.struct/displayinline
/// https://developer.apple.com/documentation/uikit/uicontrol/showsmenuasprimaryaction
class GlassMenuButton extends StatelessWidget {
  final IconData icon;

  /// En Android (Material 3), en vez de [icon]: un Material Symbol.
  final IconData? materialIcon;
  final String sfSymbol;
  final String tooltip;
  final List<GlassMenuSection> sections;
  final ValueChanged<String> onSelected;

  /// El color de los íconos de las opciones en el respaldo.
  final Color? iconColor;

  /// La acción principal de la pantalla (el «+»): en iOS 26+ el botón es
  /// `.prominentGlass()` teñido del acento, como [GlassBarButton.prominent].
  final bool prominent;

  /// Falso: el círculo de vidrio de la barra. Verdadero: solo el ícono
  /// ([GlassMenuButton.plain]).
  final bool plain;

  /// El color del ícono del botón (solo [GlassMenuButton.plain]; el de la
  /// barra sigue al tema). Nulo: `secondaryForeground`.
  final Color? foregroundColor;

  /// El lado del área que se toca (solo [GlassMenuButton.plain]).
  final double size;

  /// El tamaño del ícono del botón (solo [GlassMenuButton.plain]).
  final double iconSize;

  /// Falso: el botón está apagado y no abre el menú.
  final bool enabled;

  const GlassMenuButton({
    super.key,
    required this.icon,
    required this.sfSymbol,
    required this.tooltip,
    required this.sections,
    required this.onSelected,
    this.iconColor,
    this.prominent = false,
    this.materialIcon,
    this.enabled = true,
  }) : plain = false,
       foregroundColor = null,
       size = kGlassButtonSize,
       iconSize = 24;

  /// Solo el ícono, sin vidrio propio, con el mismo menú: para un botón
  /// dentro de una superficie que ya es de vidrio (una barra de escribir).
  const GlassMenuButton.plain({
    super.key,
    required this.icon,
    required this.sfSymbol,
    required this.tooltip,
    required this.sections,
    required this.onSelected,
    this.iconColor,
    this.foregroundColor,
    this.materialIcon,
    this.size = kGlassButtonSize,
    this.iconSize = 21,
    this.enabled = true,
  }) : plain = true,
       prominent = false;

  List<GlassMenuSection> get _sections => [
    for (final s in sections)
      if (s.items.isNotEmpty) s,
  ];

  @override
  Widget build(BuildContext context) {
    final sections = _sections;
    if (sections.isEmpty) return const SizedBox.shrink();
    if (GlassSupport.isNative(context)) {
      return plain
          ? _nativePlain(context, sections)
          : _native(context, sections);
    }
    if (GlassSupport.usesMaterial(context)) {
      return M3MenuButton<String>(
        icon: materialIcon ?? icon,
        tooltip: tooltip,
        sections: GlassMenuSection.toMaterial(sections),
        onSelected: onSelected,
        enabled: enabled,
        iconColor: plain ? foregroundColor : null,
        iconSize: plain ? 24 : null,
        style: prominent
            ? M3IconButtonStyle.filled
            : M3IconButtonStyle.standard,
      );
    }
    return _materialFallback(context, sections);
  }

  Widget _native(BuildContext context, List<GlassMenuSection> sections) {
    // El mismo círculo de vidrio de 44 pt que los demás botones de la barra
    // (GlassMenuGroup), con el menú nativo con secciones.
    return GlassMenuGroup(
      items: [
        GlassBarItem(
          icon: icon,
          sfSymbol: sfSymbol,
          tooltip: tooltip,
          onPressed: null,
          sections: enabled ? sections : const [],
          onSectionSelected: onSelected,
          prominent: prominent,
        ),
      ],
    );
  }

  /// Las mismas secciones como entradas de `CNPopupMenuButton` (para quien
  /// use ese botón de `cupertino_native_better` directamente): una
  /// sección sin título va suelta; si hay varias, cada una es un submenú
  /// `.inline` (su título en gris y una línea entre secciones).
  static List<CNPopupMenuEntry> nativeEntries(List<GlassMenuSection> sections) {
    CNPopupMenuItem item(GlassMenuItem i) => CNPopupMenuItem(
      label: i.label,
      icon: CNSymbol(i.sfSymbol),
      isDestructive: i.destructive,
    );
    final visible = [
      for (final s in sections)
        if (s.items.isNotEmpty) s,
    ];
    if (visible.length == 1 && visible.first.title == null) {
      return [for (final i in visible.first.items) item(i)];
    }
    return [
      for (final s in visible)
        CNPopupMenuSubmenu(
          label: s.title ?? '',
          style: CNPopupMenuSubmenuStyle.inline,
          items: [for (final i in s.items) item(i)],
        ),
    ];
  }

  /// El valor de la opción en el `path` de `onPathSelected`, con las
  /// entradas de [nativeEntries]. Nulo si no hay opción ahí.
  static String? valueAtPath(List<GlassMenuSection> sections, List<int> path) {
    final visible = [
      for (final s in sections)
        if (s.items.isNotEmpty) s,
    ];
    if (visible.isEmpty) return null;
    if (visible.length == 1 && visible.first.title == null) {
      final items = visible.first.items;
      return path.length == 1 && path[0] >= 0 && path[0] < items.length
          ? items[path[0]].value
          : null;
    }
    if (path.length != 2 || path[0] < 0 || path[0] >= visible.length) {
      return null;
    }
    final items = visible[path[0]].items;
    return path[1] >= 0 && path[1] < items.length ? items[path[1]].value : null;
  }

  Widget _nativePlain(BuildContext context, List<GlassMenuSection> sections) {
    final color = foregroundColor ?? context.glassColors.secondaryForeground;
    if (!enabled) {
      // Apagado: el ícono atenuado, sin vista nativa ni menú.
      return SizedBox.square(
        dimension: size,
        child: Center(
          child: Icon(
            icon,
            size: iconSize,
            color: color.withValues(alpha: 0.38),
          ),
        ),
      );
    }
    // La misma vista nativa que el círculo de la barra, sin vidrio: el menú
    // sale de su lugar y el ícono se oculta mientras está abierto. El menú
    // mantiene el orden de las opciones (`preferredMenuElementOrder =
    // .fixed`) aunque abra hacia arriba.
    return GlassMenuGroup(
      plain: true,
      size: size,
      iconSize: iconSize,
      foregroundColor: color,
      items: [
        GlassBarItem(
          icon: icon,
          sfSymbol: sfSymbol,
          tooltip: tooltip,
          onPressed: null,
          sections: sections,
          onSectionSelected: onSelected,
        ),
      ],
    );
  }

  Widget _materialFallback(
    BuildContext context,
    List<GlassMenuSection> sections,
  ) {
    final colors = context.glassColors;
    final buttonColor = plain
        ? (foregroundColor ?? colors.secondaryForeground)
        : colors.secondaryForeground;
    final button = PopupMenuButton<String>(
      tooltip: tooltip,
      enabled: enabled,
      icon: Icon(icon, color: buttonColor, size: plain ? iconSize : null),
      padding: plain ? EdgeInsets.zero : const EdgeInsets.all(8),
      onSelected: onSelected,
      itemBuilder: (ctx) => [
        for (var s = 0; s < sections.length; s++) ...[
          if (s > 0) const PopupMenuDivider(),
          for (final i in sections[s].items)
            PopupMenuItem(
              value: i.value,
              child: Row(
                children: [
                  Icon(
                    i.icon,
                    size: 18,
                    color: i.destructive
                        ? colors.destructive
                        : (iconColor ?? colors.secondaryForeground),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      i.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: i.destructive
                            ? colors.destructive
                            : colors.foreground,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
    return plain ? SizedBox.square(dimension: size, child: button) : button;
  }
}
