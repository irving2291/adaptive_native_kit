import 'package:flutter/material.dart';

/// La top app bar *small* de Material 3: título a la izquierda (con
/// subtítulo opcional, como la *flexible* de Expressive), volver o cerrar a
/// la izquierda y acciones a la derecha. Toma `surfaceContainer` cuando el
/// contenido pasa por debajo (*scrolled under*).
class M3TopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final String? subtitle;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;
  final Color? backgroundColor;
  final double? titleSpacing;
  final bool? centerTitle;

  const M3TopAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.actions = const [],
    this.bottom,
    this.backgroundColor,
    this.titleSpacing,
    this.centerTitle,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final center = centerTitle ?? false;
    Widget? titleWidget = title;
    if (title != null && subtitle != null && subtitle!.isNotEmpty) {
      titleWidget = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: center
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          DefaultTextStyle.merge(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: title!,
          ),
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }
    return AppBar(
      backgroundColor: backgroundColor,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      title: titleWidget,
      titleSpacing: titleSpacing,
      centerTitle: center,
      actions: [...actions, if (actions.isNotEmpty) const SizedBox(width: 4)],
      bottom: bottom,
    );
  }
}

/// Un botón de una [M3ActionBar].
class M3ActionBarButton {
  final String label;
  final VoidCallback? onPressed;

  /// La acción principal (botón lleno); las demás, con borde.
  final bool prominent;
  final Key? key;

  const M3ActionBarButton({
    required this.label,
    required this.onPressed,
    this.prominent = false,
    this.key,
  });
}

/// Barra de acciones de abajo: un estado corto a la izquierda y los botones
/// a la derecha, sobre `surfaceContainer` y sin línea (M3 no separa con
/// divisores; lo hace la superficie). Deja la zona de gestos debajo.
class M3ActionBar extends StatelessWidget {
  final Widget? status;
  final List<M3ActionBarButton> actions;

  const M3ActionBar({super.key, this.status, required this.actions});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          // Del alto de los botones: un [status] con `Align` se estiraría a
          // todo el alto suelto de `bottomNavigationBar`.
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(child: status ?? const SizedBox.shrink()),
                for (final a in actions) ...[
                  const SizedBox(width: 8),
                  if (a.prominent)
                    FilledButton(
                      key: a.key,
                      onPressed: a.onPressed,
                      child: Text(a.label),
                    )
                  else
                    OutlinedButton(
                      key: a.key,
                      onPressed: a.onPressed,
                      child: Text(a.label),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
