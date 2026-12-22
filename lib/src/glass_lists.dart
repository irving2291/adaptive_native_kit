import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass_support.dart';
import 'glass_theme.dart';

/// Lo que va al final de una [GlassListRow] (los accesorios de una celda).
enum GlassListAccessory {
  none,

  /// `>`: la fila lleva a otra pantalla (disclosure indicator).
  chevron,

  /// ✓ del acento: la opción elegida en una lista de opciones (picker en
  /// línea).
  checkmark,
}

/// Una sección de una lista agrupada (la de Ajustes).
///
/// En iOS es la sección `.insetGrouped`: una tarjeta con [header] y
/// [footer] fuera, 16 pt de margen a los lados y líneas entre filas que
/// empiezan donde empieza el texto. En iOS 26 las esquinas son más
/// redondas (26 pt; antes 10 pt), siguiendo la curva concéntrica de las
/// demás piezas. En Android, una tarjeta de Material 3 (`surfaceContainer`,
/// 16 dp de radio) con el encabezado en el color primario.
///
/// Las filas suelen ser [GlassListRow], y las acciones al deslizar,
/// `GlassSwipeActions`.
///
/// https://developer.apple.com/design/human-interface-guidelines/lists-and-tables
/// https://m3.material.io/components/lists/overview
class GlassListSection extends StatelessWidget {
  final String? header;
  final String? footer;
  final List<Widget> children;

  /// El margen de las líneas desde el borde de inicio (null: el del texto
  /// de una fila sin ícono, 16 pt; con íconos, 58 pt).
  final double? dividerInset;

  const GlassListSection({
    super.key,
    this.header,
    this.footer,
    required this.children,
    this.dividerInset,
  });

  /// El radio de las esquinas de la sección en iOS 26 (y antes).
  static const double radius = 26;
  static const double legacyRadius = 10;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (GlassSupport.usesMaterial(context)) {
      final scheme = theme.colorScheme;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (header != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  header!,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ),
            Material(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: dividerInset ?? 16,
                        color: scheme.outlineVariant,
                      ),
                    children[i],
                  ],
                ],
              ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  footer!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      );
    }
    final r = GlassSupport.isNative(context) ? radius : legacyRadius;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return CupertinoListSection.insetGrouped(
      header: header == null
          ? null
          : Text(header!, style: TextStyle(fontSize: 13, color: secondary)),
      footer: footer == null
          ? null
          : Text(footer!, style: TextStyle(fontSize: 13, color: secondary)),
      backgroundColor: Colors.transparent,
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
          context,
        ),
        borderRadius: BorderRadius.circular(r),
      ),
      dividerMargin: dividerInset ?? 0,
      additionalDividerMargin: dividerInset == null ? 16 : 0,
      children: children,
    );
  }
}

/// Una fila de una lista: ícono, título, subtítulo, valor y accesorio.
///
/// En iOS es la celda del sistema: al menos 44 pt de alto, título de
/// 17 pt, subtítulo de 15 pt gris, [value] gris a la derecha, el `>` gris
/// ([GlassListAccessory.chevron]) o la ✓ del acento, y el gris de celda
/// tocada mientras se toca. En Android, el `ListTile` de Material 3
/// (56 dp, o 72 con subtítulo).
///
/// HIG: el `>` solo para ir a otra pantalla; para ver detalles, un botón
/// de información aparte.
class GlassListRow extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String? subtitle;

  /// Un valor corto a la derecha («Activado», «3»).
  final String? value;

  /// Un control propio a la derecha (un `GlassSwitch`); va antes del
  /// accesorio.
  final Widget? trailing;
  final GlassListAccessory accessory;
  final VoidCallback? onTap;

  /// En rojo (borrar, cerrar sesión).
  final bool destructive;

  const GlassListRow({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.value,
    this.trailing,
    this.accessory = GlassListAccessory.none,
    this.onTap,
    this.destructive = false,
  });

  /// El alto mínimo de una fila en iOS.
  static const double minHeight = 44;

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    if (GlassSupport.usesMaterial(context)) {
      final scheme = Theme.of(context).colorScheme;
      final color = destructive ? scheme.error : null;
      return ListTile(
        leading: leading,
        title: Text(title, style: TextStyle(color: color)),
        subtitle: subtitle == null ? null : Text(subtitle!),
        onTap: onTap,
        trailing: _materialTrailing(scheme),
      );
    }
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final Widget? acc = switch (accessory) {
      GlassListAccessory.none => null,
      GlassListAccessory.chevron => const CupertinoListTileChevron(),
      GlassListAccessory.checkmark => Icon(
        CupertinoIcons.checkmark_alt,
        size: 22,
        color: colors.accentInk,
      ),
    };
    final ends = [
      if (value != null)
        Text(value!, style: TextStyle(fontSize: 17, color: secondary)),
      ?trailing,
      ?acc,
    ];
    return CupertinoListTile(
      leading: leading,
      leadingSize: 30,
      title: Text(
        title,
        style: destructive
            ? TextStyle(color: CupertinoColors.systemRed.resolveFrom(context))
            : null,
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 11, 16, 11),
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap!();
            },
      trailing: ends.isEmpty
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < ends.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  ends[i],
                ],
              ],
            ),
    );
  }

  Widget? _materialTrailing(ColorScheme scheme) {
    final parts = <Widget>[
      if (value != null)
        Text(value!, style: TextStyle(color: scheme.onSurfaceVariant)),
      ?trailing,
      if (accessory == GlassListAccessory.chevron)
        Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
      if (accessory == GlassListAccessory.checkmark)
        Icon(Icons.check, color: scheme.primary),
    ];
    if (parts.isEmpty) return null;
    if (parts.length == 1) return parts.single;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          parts[i],
        ],
      ],
    );
  }
}

/// Mostrar u ocultar contenido relacionado debajo de una fila
/// (`DisclosureGroup`).
///
/// En iOS, el título con un `>` del acento al final que gira 90° hacia abajo
/// al abrir, y el contenido que se despliega (0,3 s, curva suave; sin
/// animación con Reducir movimiento). En Android, el `ExpansionTile` de
/// Material 3.
///
/// HIG: una etiqueta que diga qué se muestra, el control cerca de lo que
/// oculta.
///
/// https://developer.apple.com/design/human-interface-guidelines/disclosure-controls
/// https://developer.apple.com/documentation/swiftui/disclosuregroup
class GlassDisclosureGroup extends StatefulWidget {
  final String title;
  final Widget? leading;
  final List<Widget> children;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;

  const GlassDisclosureGroup({
    super.key,
    required this.title,
    required this.children,
    this.leading,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
  });

  @override
  State<GlassDisclosureGroup> createState() => _GlassDisclosureGroupState();
}

class _GlassDisclosureGroupState extends State<GlassDisclosureGroup>
    with SingleTickerProviderStateMixin {
  late bool _open = widget.initiallyExpanded;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: _open ? 1 : 0,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _c,
    curve: Curves.easeInOut,
  );

  @override
  void dispose() {
    _curve.dispose();
    _c.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() => _open = !_open);
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = _open ? 1 : 0;
    } else if (_open) {
      _c.forward();
    } else {
      _c.reverse();
    }
    widget.onExpansionChanged?.call(_open);
  }

  @override
  Widget build(BuildContext context) {
    if (GlassSupport.usesMaterial(context)) {
      return ExpansionTile(
        leading: widget.leading,
        title: Text(widget.title),
        initiallyExpanded: widget.initiallyExpanded,
        onExpansionChanged: widget.onExpansionChanged,
        children: widget.children,
      );
    }
    final accent = context.glassColors.accentInk;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: GestureDetector(
            key: const Key('glass-disclosure-header'),
            behavior: HitTestBehavior.opaque,
            onTap: _toggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: GlassListRow.minHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    if (widget.leading != null) ...[
                      widget.leading!,
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        widget.title,
                        style: const TextStyle(fontSize: 17),
                      ),
                    ),
                    RotationTransition(
                      turns: Tween(begin: 0.0, end: 0.25).animate(_curve),
                      child: Icon(
                        CupertinoIcons.chevron_forward,
                        size: 16,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _c,
          // Cerrado del todo, el contenido sale del árbol (ni se dibuja ni
          // lo lee VoiceOver).
          builder: (context, child) => _c.isDismissed
              ? const SizedBox.shrink()
              : ClipRect(
                  child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: _curve.value,
                    child: child,
                  ),
                ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: widget.children,
          ),
        ),
      ],
    );
  }
}
