import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass_support.dart';
import 'glass_theme.dart';

// ---------------------------------------------------------------------------
// Switch
// ---------------------------------------------------------------------------

/// El interruptor (Toggle) de iOS 26.
///
/// En iOS 26+ es el `UISwitch` del sistema (`CNSwitch`): al tocarlo o
/// arrastrarlo el pulgar se estira y se vuelve de Liquid Glass, más grande
/// que el carril, y al soltar vuelve a su tamaño en la nueva posición.
/// Encendido es del acento ([GlassColors.accent]) y apagado, gris. El
/// sistema da la vibración al cambiar. Antes de iOS 26, el
/// `CupertinoSwitch` (vibra al cambiar). En Android, el `Switch` de
/// Material 3, con un ✓ en el pulgar encendido.
///
/// HIG: «Use a switch to toggle between two opposing states». Un switch va
/// en una fila con su nombre; no lleva texto propio.
///
/// https://developer.apple.com/design/human-interface-guidelines/toggles
/// https://developer.apple.com/documentation/uikit/uiswitch
/// https://m3.material.io/components/switch/overview
class GlassSwitch extends StatelessWidget {
  final bool value;

  /// Null: apagado (no se puede cambiar).
  final ValueChanged<bool>? onChanged;

  /// El color encendido. Null: el acento.
  final Color? activeColor;

  /// El nombre para VoiceOver y TalkBack (si la fila no lo da).
  final String? semanticLabel;

  const GlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final color = activeColor ?? context.glassColors.accent;
    final onChanged = this.onChanged;
    if (GlassSupport.isNative(context)) {
      return CNSwitch(
        value: value,
        enabled: onChanged != null,
        onChanged: onChanged ?? (_) {},
        color: color,
        semanticLabel: semanticLabel,
      );
    }
    Widget sw;
    if (GlassSupport.usesMaterial(context)) {
      sw = Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: color,
        thumbIcon: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const Icon(Icons.check)
              : null,
        ),
      );
    } else {
      sw = CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: color,
      );
    }
    return semanticLabel == null
        ? sw
        : Semantics(label: semanticLabel, child: sw);
  }
}

// ---------------------------------------------------------------------------
// Confirmación
// ---------------------------------------------------------------------------

/// Una acción de [showGlassConfirmation].
@immutable
class GlassConfirmAction<T> {
  final String label;

  /// Lo que devuelve [showGlassConfirmation] si se elige.
  final T value;

  /// Borra, sale o no se deshace: en rojo.
  final bool destructive;

  /// La clave del botón en el respaldo (para las pruebas).
  final Key? key;

  const GlassConfirmAction({
    required this.label,
    required this.value,
    this.destructive = false,
    this.key,
  });
}

/// Pide confirmar una acción con un globo anclado al botón que la abrió.
///
/// En iOS 26+ es la hoja de acciones del sistema (`UIAlertController` con
/// `.actionSheet`) presentada desde [anchor]: en iOS 26 sale como un globo
/// de Liquid Glass con la flecha hacia el botón, arriba o abajo según el
/// espacio, con [title], [message] y las acciones (las destructivas en
/// rojo). Tocar fuera cancela (devuelve null); el «Cancelar» no se ve en el
/// globo. Así lo hace `confirmationDialog` de SwiftUI.
///
/// Antes de iOS 26, la hoja de acciones de Cupertino desde abajo, con
/// [cancelLabel]. En Android, el diálogo de Material 3 con [cancelLabel] y
/// las acciones como botones de texto (las destructivas en el color de
/// error).
///
/// [anchor] es el contexto del botón que la abre (su rectángulo en
/// pantalla); [anchorRect], uno ya calculado en coordenadas globales.
///
/// HIG: «Use an action sheet — not an alert — to offer choices related to
/// an intentional action» y «In iOS 26, action sheets display as popovers
/// pointing to the element that opened them».
///
/// https://developer.apple.com/design/human-interface-guidelines/action-sheets
/// https://developer.apple.com/documentation/swiftui/view/confirmationdialog(_:ispresented:titlevisibility:presenting:actions:message:)
Future<T?> showGlassConfirmation<T>({
  required BuildContext context,
  required List<GlassConfirmAction<T>> actions,
  String? title,
  String? message,
  String? cancelLabel,
  BuildContext? anchor,
  Rect? anchorRect,
}) async {
  final cancel =
      cancelLabel ?? MaterialLocalizations.of(context).cancelButtonLabel;
  if (GlassSupport.isNative(context)) {
    final rect = anchorRect ?? glassAnchorRect(anchor);
    return CNActionSheet.show<T>(
      context: context,
      title: title,
      message: message,
      cancelLabel: cancel,
      anchorRect: rect,
      actions: [
        for (final a in actions)
          CNActionSheetAction<T>(
            label: a.label,
            value: a.value,
            isDestructive: a.destructive,
          ),
      ],
    );
  }
  final colors = context.glassColors;
  if (GlassSupport.usesMaterial(context)) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: title == null ? null : Text(title),
        content: message == null ? null : Text(message),
        actions: [
          TextButton(
            key: const Key('glass-confirm-cancel'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(cancel),
          ),
          for (final a in actions)
            TextButton(
              key: a.key,
              style: a.destructive
                  ? TextButton.styleFrom(
                      foregroundColor: Theme.of(ctx).colorScheme.error,
                    )
                  : null,
              onPressed: () => Navigator.of(ctx).pop(a.value),
              child: Text(a.label),
            ),
        ],
      ),
    );
  }
  return showCupertinoModalPopup<T>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: title == null ? null : Text(title),
      message: message == null ? null : Text(message),
      actions: [
        for (final a in actions)
          CupertinoActionSheetAction(
            key: a.key,
            isDestructiveAction: a.destructive,
            onPressed: () => Navigator.of(ctx).pop(a.value),
            child: Text(
              a.label,
              style: a.destructive
                  ? TextStyle(color: colors.destructive)
                  : null,
            ),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        key: const Key('glass-confirm-cancel'),
        isDefaultAction: true,
        onPressed: () => Navigator.of(ctx).pop(),
        child: Text(cancel),
      ),
    ),
  );
}

/// «¿Seguro?» con una sola acción: true solo si se confirmó. Ver
/// [showGlassConfirmation].
Future<bool> showGlassConfirm({
  required BuildContext context,
  required String confirmLabel,
  String? title,
  String? message,
  String? cancelLabel,
  bool destructive = false,
  BuildContext? anchor,
  Rect? anchorRect,
}) async {
  final ok = await showGlassConfirmation<bool>(
    context: context,
    title: title,
    message: message,
    cancelLabel: cancelLabel,
    anchor: anchor,
    anchorRect: anchorRect,
    actions: [
      GlassConfirmAction(
        key: const Key('glass-confirm-ok'),
        label: confirmLabel,
        value: true,
        destructive: destructive,
      ),
    ],
  );
  return ok == true;
}

/// El rectángulo en pantalla del widget de [context] (null si no está
/// dibujado).
Rect? glassAnchorRect(BuildContext? context) {
  if (context == null || !context.mounted) return null;
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize || !box.attached) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

// ---------------------------------------------------------------------------
// Fecha
// ---------------------------------------------------------------------------

/// Elegir un día con la cápsula de iOS 26.
///
/// En iOS es el `UIDatePicker` compacto del sistema (`CNDatePicker`): una
/// cápsula gris con la fecha; al tocarla, el calendario sale en una tarjeta
/// flotante de Liquid Glass anclada a ella (no una hoja), con mes y año y un
/// chevrón para cambiar a la rueda de mes y año, flechas de mes, los días de
/// la semana del idioma de la app y el día elegido en un círculo del acento.
/// Antes de iOS 26, la cápsula abre la rueda de Cupertino. En Android, una
/// cápsula tonal de Material 3 que abre el calendario de Material
/// (`showDatePicker`).
///
/// Para un rango («Desde» / «Hasta»), [GlassDateRangeFields].
///
/// https://developer.apple.com/design/human-interface-guidelines/pickers
/// https://developer.apple.com/documentation/uikit/uidatepickerstyle/compact
class GlassDatePicker extends StatelessWidget {
  /// El día elegido.
  final DateTime value;
  final ValueChanged<DateTime>? onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// El nombre para VoiceOver y TalkBack (por ejemplo «Desde»).
  final String? semanticLabel;

  const GlassDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.semanticLabel,
  });

  DateTime get _first => DateUtils.dateOnly(firstDate ?? DateTime(2000));
  DateTime get _last => DateUtils.dateOnly(lastDate ?? DateTime(2100));

  DateTime get _clamped {
    final d = DateUtils.dateOnly(value);
    if (d.isBefore(_first)) return _first;
    if (d.isAfter(_last)) return _last;
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    if (GlassSupport.usesMaterial(context)) {
      return _MaterialDatePill(
        value: _clamped,
        first: _first,
        last: _last,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
      );
    }
    return CNDatePicker(
      value: _clamped,
      mode: CNDatePickerMode.date,
      style: CNDatePickerStyle.compact,
      minimumDate: _first,
      maximumDate: _last,
      tint: context.glassColors.accent,
      enabled: onChanged != null,
      locale: Localizations.maybeLocaleOf(context),
      semanticLabel: semanticLabel,
      onChanged: (d) => onChanged?.call(DateUtils.dateOnly(d)),
    );
  }
}

/// La cápsula de Android: la fecha en una cápsula tonal que abre el
/// calendario de Material.
class _MaterialDatePill extends StatelessWidget {
  final DateTime value;
  final DateTime first;
  final DateTime last;
  final ValueChanged<DateTime>? onChanged;
  final String? semanticLabel;

  const _MaterialDatePill({
    required this.value,
    required this.first,
    required this.last,
    required this.onChanged,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final text = MaterialLocalizations.of(context).formatMediumDate(value);
    final onChanged = this.onChanged;
    return Semantics(
      label: semanticLabel,
      button: true,
      child: FilledButton.tonal(
        key: const Key('glass-date-pill'),
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        onPressed: onChanged == null
            ? null
            : () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: value,
                  firstDate: first,
                  lastDate: last,
                );
                if (picked != null) {
                  HapticFeedback.selectionClick();
                  onChanged(DateUtils.dateOnly(picked));
                }
              },
        child: Text(text),
      ),
    );
  }
}

/// Un rango de días: dos filas, «Desde» y «Hasta», cada una con su
/// [GlassDatePicker]. «Hasta» no puede ser antes de «Desde» (cada cápsula
/// limita a la otra).
class GlassDateRangeFields extends StatelessWidget {
  final DateTimeRange value;
  final ValueChanged<DateTimeRange>? onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String startLabel;
  final String endLabel;

  /// El texto de cada fila. Null: el del cuerpo del tema.
  final TextStyle? labelStyle;

  /// La línea entre las dos filas. Null: sin línea.
  final Color? dividerColor;

  const GlassDateRangeFields({
    super.key,
    required this.value,
    required this.onChanged,
    required this.startLabel,
    required this.endLabel,
    this.firstDate,
    this.lastDate,
    this.labelStyle,
    this.dividerColor,
  });

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final start = DateUtils.dateOnly(value.start);
    final end = DateUtils.dateOnly(value.end);
    Widget row(String label, Widget picker) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: labelStyle ?? Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          picker,
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row(
          startLabel,
          GlassDatePicker(
            key: const Key('glass-range-start'),
            value: start,
            firstDate: firstDate,
            lastDate: end,
            semanticLabel: startLabel,
            onChanged: onChanged == null
                ? null
                : (d) => onChanged(
                    DateTimeRange(start: d, end: d.isAfter(end) ? d : end),
                  ),
          ),
        ),
        if (dividerColor != null) Divider(height: 1, color: dividerColor),
        row(
          endLabel,
          GlassDatePicker(
            key: const Key('glass-range-end'),
            value: end,
            firstDate: start,
            lastDate: lastDate,
            semanticLabel: endLabel,
            onChanged: onChanged == null
                ? null
                : (d) => onChanged(
                    DateTimeRange(start: d.isBefore(start) ? d : start, end: d),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Elegir un día desde una fila o un botón, sin una cápsula en pantalla.
///
/// En iOS 26+ el calendario del sistema (`UIDatePicker` en línea) sale en
/// una tarjeta flotante redondeada (no una hoja), arriba o abajo de [anchor]
/// según el espacio; tocar un día lo elige y cierra la tarjeta, y tocar
/// fuera la cierra sin elegir. Antes de iOS 26, la rueda de Cupertino en la
/// misma tarjeta, con «Listo» ([doneLabel]). En Android, el calendario de
/// Material (`showDatePicker`).
///
/// Devuelve el día sin hora, o null si se cerró sin elegir.
Future<DateTime?> showGlassDatePicker({
  required BuildContext context,
  required DateTime initial,
  DateTime? firstDate,
  DateTime? lastDate,
  BuildContext? anchor,
  String? doneLabel,
}) async {
  final first = DateUtils.dateOnly(firstDate ?? DateTime(2000));
  final last = DateUtils.dateOnly(lastDate ?? DateTime(2100));
  var start = DateUtils.dateOnly(initial);
  if (start.isBefore(first)) start = first;
  if (start.isAfter(last)) start = last;

  if (GlassSupport.usesMaterial(context)) {
    final picked = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: first,
      lastDate: last,
    );
    return picked == null ? null : DateUtils.dateOnly(picked);
  }

  final native = GlassSupport.isNative(context);
  final rect = glassAnchorRect(anchor);
  final done = doneLabel ?? MaterialLocalizations.of(context).okButtonLabel;
  return showGeneralDialog<DateTime>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.12),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (ctx, _, _) {
      var picked = start;
      final colors = ctx.glassColors;
      final Widget body = native
          ? CNDatePicker(
              value: start,
              mode: CNDatePickerMode.date,
              style: CNDatePickerStyle.inline,
              minimumDate: first,
              maximumDate: last,
              tint: colors.accent,
              locale: Localizations.maybeLocaleOf(ctx),
              onChanged: (d) => Navigator.of(ctx).pop(DateUtils.dateOnly(d)),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  height: 216,
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: start,
                    minimumDate: first,
                    maximumDate: last,
                    onDateTimeChanged: (d) => picked = d,
                  ),
                ),
                CupertinoButton(
                  key: const Key('glass-date-done'),
                  onPressed: () =>
                      Navigator.of(ctx).pop(DateUtils.dateOnly(picked)),
                  child: Text(
                    done,
                    style: TextStyle(
                      color: colors.accentInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
      return _FloatingCard(anchor: rect, child: body);
    },
    transitionBuilder: (ctx, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      ),
    ),
  );
}

/// La tarjeta flotante del calendario: 360 pt de ancho como máximo, con las
/// esquinas de una tarjeta de iOS 26 (34 pt), arriba o abajo del ancla según
/// el espacio, o al centro sin ancla.
class _FloatingCard extends StatelessWidget {
  final Rect? anchor;
  final Widget child;

  const _FloatingCard({required this.anchor, required this.child});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;
    final width = (size.width - 32).clamp(0.0, 360.0);
    final card = Material(
      key: const Key('glass-date-card'),
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      elevation: 8,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(34),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: SizedBox(width: width - 24, child: child),
      ),
    );
    final a = anchor;
    if (a == null) return Center(child: card);
    final left = (a.center.dx - width / 2).clamp(16.0, size.width - width - 16);
    final below = size.height - a.bottom;
    final above = a.top - media.padding.top;
    return Stack(
      children: [
        Positioned(
          left: left,
          width: width,
          top: below >= above ? a.bottom + 8 : null,
          bottom: below >= above ? null : size.height - a.top + 8,
          child: card,
        ),
      ],
    );
  }
}
