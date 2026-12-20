import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'glass_buttons.dart';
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

  /// Borra o deshace algo: en rojo.
  final bool destructive;

  const GlassMenuItem({
    required this.value,
    required this.label,
    required this.sfSymbol,
    required this.icon,
    this.destructive = false,
  });
}

/// Un grupo de opciones del menú, con un título gris opcional encima.
class GlassMenuSection {
  final String? title;
  final List<GlassMenuItem> items;

  const GlassMenuSection({this.title, required this.items});
}

/// Un botón de vidrio que abre un menú anclado a él.
///
/// En iOS 26+ es el `UIMenu` del sistema sobre un `UIButton` de vidrio: el
/// menú crece desde el botón en Liquid Glass, con las secciones separadas y
/// su título en gris (`UIMenu` con `.displayInline`), y cada opción con su
/// SF Symbol a la izquierda. Apple pide un menú así para las acciones que no
/// caben en la barra («Use a pull-down button to offer a list of actions
/// related to the button's purpose»; HIG, Pull-down buttons y Menus). Antes
/// de iOS 26 es la hoja de acciones de iOS, y en Android el menú desplegable
/// de Material, con un separador entre secciones.
///
/// https://developer.apple.com/design/human-interface-guidelines/pull-down-buttons
/// https://developer.apple.com/design/human-interface-guidelines/menus
/// https://developer.apple.com/documentation/uikit/uimenu/options-swift.struct/displayinline
class GlassMenuButton extends StatelessWidget {
  final IconData icon;
  final String sfSymbol;
  final String tooltip;
  final List<GlassMenuSection> sections;
  final ValueChanged<String> onSelected;

  /// El color de los íconos del menú nativo (el de acento de la app).
  final Color? iconColor;

  /// La acción principal de la pantalla (el «+»): en iOS 26+ el botón es
  /// `.prominentGlass()` teñido del acento, como [GlassBarButton.prominent].
  final bool prominent;

  const GlassMenuButton({
    super.key,
    required this.icon,
    required this.sfSymbol,
    required this.tooltip,
    required this.sections,
    required this.onSelected,
    this.iconColor,
    this.prominent = false,
  });

  List<GlassMenuSection> get _sections =>
      [for (final s in sections) if (s.items.isNotEmpty) s];

  @override
  Widget build(BuildContext context) {
    final sections = _sections;
    if (sections.isEmpty) return const SizedBox.shrink();
    if (GlassSupport.isNative(context)) return _native(context, sections);
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return _cupertinoFallback(context, sections);
    }
    return _materialFallback(context, sections);
  }

  Widget _native(BuildContext context, List<GlassMenuSection> sections) {
    final entries = <CNPopupMenuEntry>[];
    // El valor de cada opción según su camino en el menú.
    final byPath = <String, String>{};
    CNPopupMenuItem item(GlassMenuItem i) => CNPopupMenuItem(
          label: i.label,
          icon: CNSymbol(i.sfSymbol),
          iconColor: i.destructive ? null : iconColor,
          isDestructive: i.destructive,
        );
    for (var s = 0; s < sections.length; s++) {
      final section = sections[s];
      if (section.title != null) {
        byPath.addAll({
          for (var j = 0; j < section.items.length; j++)
            '${entries.length},$j': section.items[j].value,
        });
        entries.add(CNPopupMenuSubmenu(
          label: section.title!,
          style: CNPopupMenuSubmenuStyle.inline,
          items: [for (final i in section.items) item(i)],
        ));
      } else {
        if (s > 0) entries.add(const CNPopupMenuDivider());
        for (final i in section.items) {
          byPath['${entries.length}'] = i.value;
          entries.add(item(i));
        }
      }
    }
    return SizedBox(
      width: kGlassButtonSize,
      height: kGlassButtonSize,
      child: CNPopupMenuButton.icon(
        buttonIcon: CNSymbol(sfSymbol, size: 17),
        size: kGlassButtonSize,
        buttonStyle:
            prominent ? CNButtonStyle.prominentGlass : CNButtonStyle.glass,
        tint: prominent ? context.glassColors.accent : null,
        semanticLabel: tooltip,
        items: entries,
        onPathSelected: (path) {
          final value = byPath[path.join(',')];
          if (value != null) onSelected(value);
        },
      ),
    );
  }

  Widget _cupertinoFallback(
      BuildContext context, List<GlassMenuSection> sections) {
    final colors = context.glassColors;
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon, color: colors.secondaryForeground),
      onPressed: () async {
        final picked = await showCupertinoModalPopup<String>(
          context: context,
          builder: (ctx) => CupertinoActionSheet(
            actions: [
              for (final s in sections)
                for (final i in s.items)
                  CupertinoActionSheetAction(
                    isDestructiveAction: i.destructive,
                    onPressed: () => Navigator.of(ctx).pop(i.value),
                    child: Text(i.label),
                  ),
            ],
            cancelButton: CupertinoActionSheetAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
            ),
          ),
        );
        if (picked != null) onSelected(picked);
      },
    );
  }

  Widget _materialFallback(
      BuildContext context, List<GlassMenuSection> sections) {
    final colors = context.glassColors;
    return PopupMenuButton<String>(
      tooltip: tooltip,
      icon: Icon(icon, color: colors.secondaryForeground),
      onSelected: onSelected,
      itemBuilder: (ctx) => [
        for (var s = 0; s < sections.length; s++) ...[
          if (s > 0) const PopupMenuDivider(),
          for (final i in sections[s].items)
            PopupMenuItem(
              value: i.value,
              child: Row(
                children: [
                  Icon(i.icon,
                      size: 18,
                      color: i.destructive
                          ? colors.destructive
                          : colors.secondaryForeground),
                  const SizedBox(width: 12),
                  Text(
                    i.label,
                    style: TextStyle(
                      color: i.destructive
                          ? colors.destructive
                          : colors.foreground,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
