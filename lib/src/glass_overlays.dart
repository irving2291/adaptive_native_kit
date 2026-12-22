import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass_anchored_card.dart';
import 'glass_controls.dart' show glassAnchorRect;
import 'glass_menu.dart';
import 'glass_support.dart';
import 'glass_theme.dart';

// ---------------------------------------------------------------------------
// Alerta
// ---------------------------------------------------------------------------

/// Un botón de [showGlassAlert].
@immutable
class GlassAlertAction<T> {
  final String label;

  /// Lo que devuelve [GlassAlertResult.value] si se toca.
  final T? value;

  /// La acción más probable, en negrita (una por alerta). Apple pide que no
  /// sea la destructiva.
  final bool preferred;

  /// «Cancelar»: va a la izquierda (o abajo) y en negrita si no hay otra
  /// preferida. Una por alerta.
  final bool cancel;

  /// Borra o no se deshace: en rojo.
  final bool destructive;

  /// La clave del botón en el respaldo (para las pruebas).
  final Key? key;

  const GlassAlertAction({
    required this.label,
    this.value,
    this.preferred = false,
    this.cancel = false,
    this.destructive = false,
    this.key,
  });
}

/// Un campo de texto de [showGlassAlert] (pedir un nombre, una contraseña).
@immutable
class GlassAlertTextField {
  final String? placeholder;
  final String? initialText;

  /// Campo seguro (contraseña).
  final bool obscureText;

  const GlassAlertTextField({
    this.placeholder,
    this.initialText,
    this.obscureText = false,
  });
}

/// Lo que respondió la persona en [showGlassAlert].
@immutable
class GlassAlertResult<T> {
  /// El [GlassAlertAction.value] del botón tocado.
  final T? value;

  /// El texto de cada [GlassAlertTextField], en orden.
  final List<String> textFields;

  const GlassAlertResult({this.value, this.textFields = const []});
}

/// Una alerta: información crítica que pide una respuesta ahora.
///
/// En iOS 26+ es el `UIAlertController` `.alert` del sistema (`CNAlert`),
/// de Liquid Glass, con sus botones en cápsula; [preferred] va en negrita
/// y [destructive] en rojo. Antes de iOS 26, el `CupertinoAlertDialog`; en
/// Android, el `AlertDialog` de Material 3. No se cierra tocando fuera:
/// siempre termina en uno de los botones.
///
/// HIG: «Use alerts sparingly»; hasta tres botones (dos, uno al lado del
/// otro, es lo mejor); «Cancel» para cancelar; no usar una alerta para
/// elegir entre acciones de un botón (para eso, `showGlassConfirmation`).
///
/// https://developer.apple.com/design/human-interface-guidelines/alerts
/// https://developer.apple.com/documentation/uikit/uialertcontroller
/// https://m3.material.io/components/dialogs/overview
Future<GlassAlertResult<T>?> showGlassAlert<T>({
  required BuildContext context,
  required List<GlassAlertAction<T>> actions,
  String? title,
  String? message,
  List<GlassAlertTextField> textFields = const [],
}) async {
  assert(actions.isNotEmpty, 'Una alerta sin botones no se puede cerrar.');
  assert(actions.where((a) => a.cancel).length <= 1);
  assert(actions.where((a) => a.preferred).length <= 1);
  if (GlassSupport.isNative(context)) {
    final r = await CNAlert.show<T>(
      context: context,
      title: title,
      message: message,
      textFields: [
        for (final f in textFields)
          CNAlertTextField(
            placeholder: f.placeholder,
            initialText: f.initialText,
            obscureText: f.obscureText,
          ),
      ],
      actions: [
        for (final a in actions)
          CNAlertAction<T>(
            label: a.label,
            value: a.value,
            isDefault: a.preferred,
            isCancel: a.cancel,
            isDestructive: a.destructive,
          ),
      ],
    );
    return r == null
        ? null
        : GlassAlertResult<T>(value: r.value, textFields: r.textFields);
  }
  final controllers = [
    for (final f in textFields) TextEditingController(text: f.initialText),
  ];
  GlassAlertResult<T> done(GlassAlertAction<T> a) => GlassAlertResult<T>(
    value: a.value,
    textFields: [for (final c in controllers) c.text],
  );
  try {
    if (GlassSupport.usesMaterial(context)) {
      // Material 3: cancelar primero, luego las demás; la preferida rellena.
      final ordered = [
        ...actions.where((a) => a.cancel),
        ...actions.where((a) => !a.cancel),
      ];
      return await showDialog<GlassAlertResult<T>>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: title == null ? null : Text(title),
          content: textFields.isEmpty && message == null
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (message != null) Text(message),
                    for (var i = 0; i < textFields.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: TextField(
                          key: Key('glass-alert-field-$i'),
                          controller: controllers[i],
                          obscureText: textFields[i].obscureText,
                          autofocus: i == 0,
                          decoration: InputDecoration(
                            labelText: textFields[i].placeholder,
                          ),
                        ),
                      ),
                  ],
                ),
          actions: [
            for (final a in ordered)
              TextButton(
                key: a.key,
                style: a.destructive
                    ? TextButton.styleFrom(
                        foregroundColor: Theme.of(ctx).colorScheme.error,
                      )
                    : null,
                onPressed: () => Navigator.of(ctx).pop(done(a)),
                child: Text(a.label),
              ),
          ],
        ),
      );
    }
    final hasPreferred = actions.any((a) => a.preferred);
    return await showCupertinoDialog<GlassAlertResult<T>>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: title == null ? null : Text(title),
        content: textFields.isEmpty && message == null
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message != null) Text(message),
                  for (var i = 0; i < textFields.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: CupertinoTextField(
                        key: Key('glass-alert-field-$i'),
                        controller: controllers[i],
                        placeholder: textFields[i].placeholder,
                        obscureText: textFields[i].obscureText,
                        autofocus: i == 0,
                      ),
                    ),
                ],
              ),
        actions: [
          for (final a in actions)
            CupertinoDialogAction(
              key: a.key,
              isDefaultAction: a.preferred || (a.cancel && !hasPreferred),
              isDestructiveAction: a.destructive,
              onPressed: () => Navigator.of(ctx).pop(done(a)),
              child: Text(a.label),
            ),
        ],
      ),
    );
  } finally {
    for (final c in controllers) {
      c.dispose();
    }
  }
}

// ---------------------------------------------------------------------------
// Popover
// ---------------------------------------------------------------------------

/// Muestra contenido propio en un globo flotante anclado a un control.
///
/// En iOS 26+ el globo es de Liquid Glass (`glassEffect` detrás del
/// contenido de Flutter), de esquinas de 34 pt, arriba o abajo de [anchor]
/// según el espacio, y crece desde 0,94 al aparecer, como los popovers del
/// sistema que salen de su botón («buttons fluidly morph into menus and
/// popovers»). Antes de iOS 26, la misma tarjeta opaca con sombra. En
/// Android, una superficie de Material 3 (28 dp de radio) en el mismo
/// lugar. Tocar fuera lo cierra (devuelve null).
///
/// Para un globo con filas, interruptores o acciones del sistema, sin
/// contenido de Flutter, está `CNPopover` de `cupertino_native_better`.
///
/// HIG: un popover a la vez; no usarlo para avisos; en pantallas
/// compactas, preferir una hoja si el contenido es largo.
///
/// https://developer.apple.com/design/human-interface-guidelines/popovers
Future<T?> showGlassPopover<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  BuildContext? anchor,
  Rect? anchorRect,
  double maxWidth = 320,
}) {
  final rect = anchorRect ?? glassAnchorRect(anchor);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.08),
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220),
    pageBuilder: (ctx, _, _) => GlassAnchoredCard(
      cardKey: const Key('glass-popover-card'),
      anchor: rect,
      maxWidth: maxWidth,
      glass: true,
      padding: const EdgeInsets.all(16),
      child: Builder(builder: builder),
    ),
    transitionBuilder: (ctx, animation, _, child) =>
        GlassAnchoredCard.transition(animation, child),
  );
}

// ---------------------------------------------------------------------------
// Menú contextual
// ---------------------------------------------------------------------------

/// Mantener pulsado un elemento para ver sus acciones (menú contextual).
///
/// En iOS 26+ es el menú contextual del sistema (`UIContextMenuInteraction`
/// con `CNContextMenu`): el elemento (o lo que dé [previewBuilder]) se
/// levanta sobre la pantalla difuminada con el menú de Liquid Glass al
/// lado, con vibración al abrirse; las secciones van separadas con una
/// línea y las destructivas en rojo. Antes de iOS 26, el
/// `CupertinoContextMenu` de Flutter (la misma vista previa con las
/// acciones debajo). En Android, el menú de Material 3 donde se pulsó, con
/// la vibración de pulsación larga.
///
/// [child] sigue recibiendo sus toques. Las secciones usan las mismas
/// [GlassMenuSection] que [GlassMenuButton]; los títulos de sección solo
/// se ven en Android (el menú contextual de iOS los separa con una línea).
///
/// HIG: ocultar (no atenuar) lo que no se puede hacer; las destructivas al
/// final; no más de unas tres secciones.
///
/// https://developer.apple.com/design/human-interface-guidelines/context-menus
/// https://developer.apple.com/documentation/uikit/uicontextmenuinteraction
class GlassContextMenu extends StatelessWidget {
  final List<GlassMenuSection> sections;

  /// Recibe el [GlassMenuItem.value] elegido.
  final ValueChanged<String> onSelected;
  final Widget child;

  /// Levantar el elemento al abrir (iOS). Cada región con vista previa es
  /// una platform view: en una lista larga, solo en las filas que lo
  /// necesitan.
  final bool showsPreview;

  /// Lo que se levanta en vez de [child] (una foto entera en vez de su
  /// miniatura).
  final WidgetBuilder? previewBuilder;

  /// El radio de la vista previa levantada (el de [child]).
  final double previewCornerRadius;

  final bool enabled;

  const GlassContextMenu({
    super.key,
    required this.sections,
    required this.onSelected,
    required this.child,
    this.showsPreview = true,
    this.previewBuilder,
    this.previewCornerRadius = 12,
    this.enabled = true,
  });

  List<GlassMenuItem> get _items => [for (final s in sections) ...s.items];

  @override
  Widget build(BuildContext context) {
    if (!enabled || _items.isEmpty) return child;
    if (GlassSupport.isNative(context)) {
      final entries = <CNPopupMenuEntry>[];
      final values = <String?>[];
      final iconColor = LiquidGlassTheme.of(context).menuIconColor;
      for (final s in sections) {
        if (s.items.isEmpty) continue;
        if (entries.isNotEmpty) {
          entries.add(const CNPopupMenuDivider());
          values.add(null);
        }
        for (final i in s.items) {
          entries.add(
            CNPopupMenuItem(
              label: i.label,
              icon: CNSymbol(i.sfSymbol),
              iconColor: i.destructive ? null : iconColor,
              isDestructive: i.destructive,
            ),
          );
          values.add(i.value);
        }
      }
      return CNContextMenu(
        items: entries,
        showsPreview: showsPreview,
        previewBuilder: previewBuilder,
        previewCornerRadius: previewCornerRadius,
        onSelected: (path) {
          if (path.isEmpty || path.first >= values.length) return;
          final v = values[path.first];
          if (v != null) onSelected(v);
        },
        child: child,
      );
    }
    if (GlassSupport.usesMaterial(context)) {
      return _MaterialContextMenu(
        sections: sections,
        onSelected: onSelected,
        child: child,
      );
    }
    final colors = context.glassColors;
    return CupertinoContextMenu.builder(
      actions: [
        for (final i in _items)
          CupertinoContextMenuAction(
            key: Key('glass-context-${i.value}'),
            isDestructiveAction: i.destructive,
            trailingIcon: i.icon,
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
              onSelected(i.value);
            },
            child: Text(
              i.label,
              style: i.destructive
                  ? TextStyle(color: colors.destructive)
                  : null,
            ),
          ),
      ],
      builder: (context, animation) {
        final lifted = previewBuilder;
        if (lifted != null &&
            animation.value > CupertinoContextMenu.animationOpensAt) {
          return lifted(context);
        }
        return child;
      },
    );
  }
}

/// Android: el menú de Material 3 donde se mantuvo pulsado.
class _MaterialContextMenu extends StatelessWidget {
  final List<GlassMenuSection> sections;
  final ValueChanged<String> onSelected;
  final Widget child;

  const _MaterialContextMenu({
    required this.sections,
    required this.onSelected,
    required this.child,
  });

  Future<void> _open(BuildContext context, Offset global) async {
    Feedback.forLongPress(context);
    HapticFeedback.mediumImpact();
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      global & const Size(1, 1),
      Offset.zero & overlay.size,
    );
    final scheme = Theme.of(context).colorScheme;
    final entries = <PopupMenuEntry<String>>[];
    for (final s in sections) {
      if (s.items.isEmpty) continue;
      if (entries.isNotEmpty) entries.add(const PopupMenuDivider());
      final title = s.title;
      if (title != null) {
        entries.add(
          PopupMenuItem<String>(
            enabled: false,
            height: 32,
            child: Text(title, style: Theme.of(context).textTheme.labelMedium),
          ),
        );
      }
      for (final i in s.items) {
        final color = i.destructive ? scheme.error : null;
        entries.add(
          PopupMenuItem<String>(
            key: Key('glass-context-${i.value}'),
            value: i.value,
            child: Row(
              children: [
                Icon(i.materialIcon ?? i.icon, size: 24, color: color),
                const SizedBox(width: 12),
                Text(i.label, style: TextStyle(color: color)),
              ],
            ),
          ),
        );
      }
    }
    final v = await showMenu<String>(
      context: context,
      position: position,
      items: entries,
    );
    if (v != null) onSelected(v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPressStart: (d) => _open(context, d.globalPosition),
      onSecondaryTapUp: (d) => _open(context, d.globalPosition),
      child: child,
    );
  }
}
