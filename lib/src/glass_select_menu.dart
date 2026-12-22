import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:material_expressive_kit/material_expressive_kit.dart'
    show M3MenuItem, M3MenuSection, M3SelectMenu;

import 'glass_support.dart';
import 'glass_theme.dart';

/// Una opción de [GlassSelectMenu].
class GlassSelectOption<T> {
  /// Lo que recibe [GlassSelectMenu.onChanged]; se compara con `==` con
  /// [GlassSelectMenu.value].
  final T value;
  final String label;

  /// El SF Symbol de la opción en el menú nativo.
  final String? sfSymbol;

  /// El ícono de la opción en el respaldo (y junto al valor en el botón).
  final IconData? icon;

  /// En Android (Material 3), en vez de [icon]: un Material Symbol.
  final IconData? materialIcon;

  final bool enabled;

  const GlassSelectOption({
    required this.value,
    required this.label,
    this.sfSymbol,
    this.icon,
    this.materialIcon,
    this.enabled = true,
  });
}

/// Un grupo de opciones de [GlassSelectMenu], con un título gris opcional.
class GlassSelectSection<T> {
  final String? title;
  final List<GlassSelectOption<T>> options;

  const GlassSelectSection({this.title, required this.options});
}

/// Elegir un valor entre pocas opciones: el botón con el valor actual y el
/// chevron doble (⌃⌄) en el color de acento, que abre un menú anclado a él
/// con un ícono por opción y ✓ en la elegida.
///
/// En iOS 26+ es el pop-up button del sistema (\`UIButton\` con un \`UIMenu\`,
/// \`showsMenuAsPrimaryAction\` y \`changesSelectionAsPrimaryAction\`, como un
/// \`Picker\` de SwiftUI con estilo \`.menu\`): el menú de vidrio crece desde el
/// botón. Antes de iOS 26 y en Android es el menú desplegable de Material 3
/// (\`MenuAnchor\`), anclado al botón, con las secciones separadas por una
/// línea.
///
/// Va al final de una fila de ajustes o de un formulario («Tema  Clara ⌃⌄»).
/// Para listas largas o con búsqueda, una hoja.
///
/// https://developer.apple.com/design/human-interface-guidelines/pop-up-buttons
/// https://developer.apple.com/documentation/uikit/uibutton/changesselectionasprimaryaction
/// https://m3.material.io/components/menus/overview
class GlassSelectMenu<T> extends StatelessWidget {
  final T value;
  final List<GlassSelectSection<T>> sections;

  /// Nulo deshabilita el botón.
  final ValueChanged<T>? onChanged;

  /// Lo que VoiceOver lee antes del valor («Tema, Clara, botón emergente»).
  final String? semanticLabel;

  const GlassSelectMenu({
    super.key,
    required this.value,
    required this.sections,
    required this.onChanged,
    this.semanticLabel,
  });

  /// Las opciones sin secciones.
  GlassSelectMenu.options({
    super.key,
    required this.value,
    required List<GlassSelectOption<T>> options,
    required this.onChanged,
    this.semanticLabel,
  }) : sections = [GlassSelectSection(options: options)];

  Iterable<GlassSelectOption<T>> get _all => sections.expand((s) => s.options);

  GlassSelectOption<T>? get _selected {
    for (final o in _all) {
      if (o.value == value) return o;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (GlassSupport.isNative(context)) return _native(context);
    if (GlassSupport.usesMaterial(context)) {
      return M3SelectMenu<T>(
        value: value,
        semanticLabel: semanticLabel,
        onChanged: onChanged,
        sections: [
          for (final s in sections)
            M3MenuSection(
              title: s.title,
              items: [
                for (final o in s.options)
                  M3MenuItem(
                    value: o.value,
                    label: o.label,
                    icon: o.materialIcon ?? o.icon,
                    enabled: o.enabled,
                  ),
              ],
            ),
        ],
      );
    }
    return _GlassSelectFallback<T>(menu: this);
  }

  Widget _native(BuildContext context) {
    CNPopUpButtonItem<T> item(GlassSelectOption<T> o) => CNPopUpButtonItem<T>(
      value: o.value,
      label: o.label,
      icon: o.sfSymbol == null ? null : CNSymbol(o.sfSymbol!),
      enabled: o.enabled,
    );
    final visible = [
      for (final s in sections)
        if (s.options.isNotEmpty) s,
    ];
    final single = visible.length == 1 && visible.first.title == null;
    return CNPopUpButton<T>(
      value: value,
      items: single
          ? [for (final o in visible.first.options) item(o)]
          : [
              for (final s in visible)
                CNPopUpButtonSection<T>(
                  title: s.title,
                  items: [for (final o in s.options) item(o)],
                ),
            ],
      onChanged: onChanged,
      enabled: onChanged != null,
      tint: context.glassColors.accentInk,
      semanticLabel: semanticLabel,
    );
  }
}

class _GlassSelectFallback<T> extends StatefulWidget {
  final GlassSelectMenu<T> menu;

  const _GlassSelectFallback({super.key, required this.menu});

  @override
  State<_GlassSelectFallback<T>> createState() =>
      _GlassSelectFallbackState<T>();
}

class _GlassSelectFallbackState<T> extends State<_GlassSelectFallback<T>> {
  final _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final menu = widget.menu;
    final colors = context.glassColors;
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    final selected = menu._selected;
    final enabled = menu.onChanged != null;
    final ink = enabled ? colors.accentInk : colors.mutedForeground;
    final visible = [
      for (final s in menu.sections)
        if (s.options.isNotEmpty) s,
    ];

    final children = <Widget>[];
    for (var i = 0; i < visible.length; i++) {
      final s = visible[i];
      if (i > 0) children.add(const Divider(height: 8));
      if (s.title != null) {
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              s.title!,
              style: TextStyle(color: colors.mutedForeground, fontSize: 13),
            ),
          ),
        );
      }
      for (final o in s.options) {
        final isSelected = o.value == menu.value;
        children.add(
          MenuItemButton(
            key: ValueKey('glass-select-${o.value}'),
            leadingIcon: o.icon == null ? null : Icon(o.icon, size: 20),
            trailingIcon: isSelected
                ? Icon(
                    ios ? CupertinoIcons.checkmark : Icons.check,
                    size: 20,
                    color: colors.accentInk,
                  )
                : null,
            onPressed: o.enabled && enabled
                ? () {
                    if (o.value != menu.value) menu.onChanged!(o.value);
                  }
                : null,
            child: Text(o.label),
          ),
        );
      }
    }

    return MenuAnchor(
      controller: _controller,
      menuChildren: children,
      child: Semantics(
        button: true,
        label: menu.semanticLabel,
        value: selected?.label,
        excludeSemantics: true,
        child: TextButton(
          key: const Key('glass-select-button'),
          style: TextButton.styleFrom(
            foregroundColor: ink,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: const Size(44, 44),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  selected?.label ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                ios
                    ? CupertinoIcons.chevron_up_chevron_down
                    : Icons.unfold_more,
                size: ios ? 14 : 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
