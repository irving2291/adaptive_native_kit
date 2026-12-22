import 'package:flutter/material.dart';

import 'm3_buttons.dart';
import 'm3_theme.dart';

/// Una opción de un menú de acciones de Material 3.
class M3MenuItem<T> {
  final T value;
  final String label;
  final IconData? icon;
  final bool destructive;
  final bool enabled;

  const M3MenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
    this.enabled = true,
  });
}

/// Un grupo de opciones, con título opcional. Los grupos se separan con una
/// línea; el título va arriba, en `labelMedium` y `onSurfaceVariant`.
class M3MenuSection<T> {
  final String? title;
  final List<M3MenuItem<T>> items;

  const M3MenuSection({this.title, required this.items});
}

/// Las filas de un menú de M3 (`MenuItemButton` de 48 dp con ícono de
/// 24 dp), con los títulos y separadores de las [sections]. [selected]
/// marca con ✓ la opción elegida (menús de selección).
List<Widget> m3MenuChildren<T>(
  BuildContext context, {
  required List<M3MenuSection<T>> sections,
  required ValueChanged<T> onSelected,
  T? selected,
  bool hasSelection = false,
  IconData checkIcon = Icons.check,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final colors = context.m3Colors;
  final visible = [
    for (final s in sections)
      if (s.items.isNotEmpty) s,
  ];
  final children = <Widget>[];
  for (var i = 0; i < visible.length; i++) {
    final s = visible[i];
    if (i > 0) children.add(const Divider(height: 16));
    if (s.title != null) {
      children.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Semantics(
            header: true,
            child: Text(
              s.title!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }
    for (final item in s.items) {
      final color = item.destructive ? colors.destructive : null;
      final isSelected = hasSelection && item.value == selected;
      children.add(
        MenuItemButton(
          key: ValueKey('m3-menu-${item.value}'),
          style: MenuItemButton.styleFrom(
            minimumSize: const Size(112, 48),
            foregroundColor: color,
            iconColor: color,
            textStyle: theme.textTheme.labelLarge,
          ),
          leadingIcon: item.icon == null ? null : Icon(item.icon, size: 24),
          trailingIcon: isSelected
              ? Icon(
                  checkIcon,
                  size: 24,
                  color: colors.selectedForeground ?? scheme.primary,
                )
              : null,
          onPressed: item.enabled ? () => onSelected(item.value) : null,
          child: Text(item.label),
        ),
      );
    }
  }
  return children;
}

/// Un menú de acciones de Material 3 anclado a un botón de ícono
/// (`MenuAnchor`): secciones con título, íconos de 24 dp, filas de 48 dp y
/// las destructivas en rojo. El botón tiene 48 dp de área táctil.
class M3MenuButton<T> extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final List<M3MenuSection<T>> sections;
  final ValueChanged<T> onSelected;
  final bool enabled;
  final Color? iconColor;
  final double? iconSize;
  final int badge;
  final M3IconButtonStyle style;

  const M3MenuButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.sections,
    required this.onSelected,
    this.enabled = true,
    this.iconColor,
    this.iconSize,
    this.badge = 0,
    this.style = M3IconButtonStyle.standard,
  });

  @override
  State<M3MenuButton<T>> createState() => _M3MenuButtonState<T>();
}

class _M3MenuButtonState<T> extends State<M3MenuButton<T>> {
  final _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final w = widget;
    return MenuAnchor(
      controller: _controller,
      menuChildren: m3MenuChildren<T>(
        context,
        sections: w.sections,
        onSelected: w.onSelected,
      ),
      child: M3IconButton(
        icon: w.icon,
        tooltip: w.tooltip,
        badge: w.badge,
        style: w.style,
        iconColor: w.iconColor,
        iconSize: w.iconSize,
        onPressed: w.enabled
            ? () =>
                  _controller.isOpen ? _controller.close() : _controller.open()
            : null,
      ),
    );
  }
}

/// Elegir un valor entre pocas opciones: el valor actual con ⌄ abre un menú
/// de M3 anclado (`MenuAnchor`) con ✓ en el elegido. Lo lee TalkBack como
/// botón con su valor.
class M3SelectMenu<T> extends StatefulWidget {
  final T value;
  final List<M3MenuSection<T>> sections;
  final ValueChanged<T>? onChanged;
  final String? semanticLabel;

  const M3SelectMenu({
    super.key,
    required this.value,
    required this.sections,
    required this.onChanged,
    this.semanticLabel,
  });

  @override
  State<M3SelectMenu<T>> createState() => _M3SelectMenuState<T>();
}

class _M3SelectMenuState<T> extends State<M3SelectMenu<T>> {
  final _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.m3Colors;
    M3MenuItem<T>? selected;
    for (final s in w.sections) {
      for (final o in s.items) {
        if (o.value == w.value) selected = o;
      }
    }
    final enabled = w.onChanged != null;
    final ink = enabled
        ? (colors.selectedForeground ?? scheme.primary)
        : scheme.onSurface.withValues(alpha: 0.38);
    return MenuAnchor(
      controller: _controller,
      menuChildren: m3MenuChildren<T>(
        context,
        sections: w.sections,
        selected: w.value,
        hasSelection: true,
        onSelected: (v) {
          if (v != w.value) w.onChanged?.call(v);
        },
      ),
      child: Semantics(
        button: true,
        label: w.semanticLabel,
        value: selected?.label,
        excludeSemantics: true,
        child: TextButton(
          key: const Key('m3-select-button'),
          style: TextButton.styleFrom(
            foregroundColor: ink,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            textStyle: theme.textTheme.labelLarge,
          ),
          onPressed: enabled
              ? () => _controller.isOpen
                    ? _controller.close()
                    : _controller.open()
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected?.icon != null) ...[
                Icon(selected!.icon, size: 18),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  selected?.label ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_drop_down, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}
