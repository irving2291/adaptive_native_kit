import 'package:flutter/material.dart';

import 'm3_buttons.dart';

/// Una acción de la [M3SelectionAppBar].
class M3SelectionAction {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Key? key;

  const M3SelectionAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.key,
  });
}

/// La barra contextual del modo selección de Android: reemplaza a la barra
/// de arriba mientras hay elementos elegidos (mantener presionado un
/// mensaje). A la izquierda, cerrar (sale del modo); el número de
/// elegidos; y a la derecha las acciones sobre la selección, con las que no
/// caben en [overflow] (un menú ⋮).
class M3SelectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int count;
  final String? countLabel;
  final VoidCallback onClose;
  final String closeTooltip;
  final List<M3SelectionAction> actions;

  /// Acciones de menos uso, en el menú ⋮.
  final List<Widget> overflow;

  const M3SelectionAppBar({
    super.key,
    required this.count,
    required this.onClose,
    required this.closeTooltip,
    this.countLabel,
    this.actions = const [],
    this.overflow = const [],
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppBar(
      key: const Key('m3-selection-app-bar'),
      backgroundColor: scheme.surfaceContainer,
      automaticallyImplyLeading: false,
      leading: IconButton(
        key: const Key('m3-selection-close'),
        tooltip: closeTooltip,
        onPressed: onClose,
        icon: const Icon(Icons.close),
      ),
      title: Semantics(liveRegion: true, child: Text(countLabel ?? '$count')),
      actions: [
        for (final a in actions)
          M3IconButton(
            key: a.key,
            icon: a.icon,
            tooltip: a.tooltip,
            onPressed: a.onPressed,
          ),
        if (overflow.isNotEmpty)
          MenuAnchor(
            menuChildren: overflow,
            builder: (context, controller, _) => IconButton(
              tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
              onPressed: () =>
                  controller.isOpen ? controller.close() : controller.open(),
              icon: const Icon(Icons.more_vert),
            ),
          ),
        const SizedBox(width: 4),
      ],
    );
  }
}
