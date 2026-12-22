import 'package:flutter/material.dart';

import 'm3_buttons.dart';
import 'm3_theme.dart';

/// Un destino de [M3NavigationBar] o [M3NavigationRail].
class M3NavItem {
  final IconData icon;

  /// El ícono del destino elegido. Sin él, [icon] relleno (`fill: 1`, que
  /// funciona con las fuentes variables como Material Symbols).
  final IconData? selectedIcon;
  final String label;

  /// Cuántos esperan (0: sin globo).
  final int badge;

  const M3NavItem({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badge = 0,
  });
}

Widget _icon(M3NavItem item, {required bool selected}) => M3Badge(
  count: item.badge,
  child: Icon(
    selected ? (item.selectedIcon ?? item.icon) : item.icon,
    fill: selected ? 1 : 0,
  ),
);

/// La barra de navegación de abajo de Material 3 (ventanas *compact*): de 3
/// a 5 destinos, el elegido con el ícono relleno dentro de la píldora del
/// indicador, sin línea arriba (la superficie la separa) y dibujada hasta
/// el borde: la zona de gestos queda dentro de su propio fondo.
class M3NavigationBar extends StatelessWidget {
  final List<M3NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color? backgroundColor;

  const M3NavigationBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.m3Colors;
    return NavigationBar(
      selectedIndex: currentIndex.clamp(0, items.length - 1),
      onDestinationSelected: onTap,
      backgroundColor: backgroundColor,
      indicatorColor: colors.indicator,
      destinations: [
        for (final item in items)
          NavigationDestination(
            icon: _icon(item, selected: false),
            selectedIcon: _icon(item, selected: true),
            label: item.label,
          ),
      ],
    );
  }
}

/// El navigation rail de Material 3 (ventanas *medium* y más anchas): los
/// destinos a la izquierda con su rótulo debajo, o al lado con [extended]
/// (*large*), el elegido relleno en la píldora.
class M3NavigationRail extends StatelessWidget {
  final List<M3NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool extended;
  final Color? backgroundColor;

  /// Arriba de los destinos (un FAB, el logo).
  final Widget? leading;

  const M3NavigationRail({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.extended = false,
    this.backgroundColor,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.m3Colors;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedInk =
        colors.selectedForeground ?? scheme.onSecondaryContainer;
    return NavigationRail(
      backgroundColor: backgroundColor ?? scheme.surface,
      selectedIndex: currentIndex.clamp(0, items.length - 1),
      onDestinationSelected: onTap,
      extended: extended,
      leading: leading,
      labelType: extended
          ? NavigationRailLabelType.none
          : NavigationRailLabelType.all,
      minWidth: 80,
      minExtendedWidth: 220,
      groupAlignment: -1,
      indicatorColor: colors.indicator,
      selectedIconTheme: IconThemeData(color: selectedInk, size: 24),
      unselectedIconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        size: 24,
      ),
      selectedLabelTextStyle: theme.textTheme.labelMedium?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: theme.textTheme.labelMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      destinations: [
        for (final item in items)
          NavigationRailDestination(
            icon: _icon(item, selected: false),
            selectedIcon: _icon(item, selected: true),
            label: Text(item.label),
          ),
      ],
    );
  }
}
