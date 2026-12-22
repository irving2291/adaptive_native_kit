import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass_select_menu.dart' show GlassSelectOption;
import 'glass_support.dart';
import 'glass_theme.dart';

// ---------------------------------------------------------------------------
// Rueda
// ---------------------------------------------------------------------------

/// Elegir un valor de una lista girando una rueda (`UIPickerView`).
///
/// En iOS es la rueda del sistema dibujada en Flutter (`CupertinoPicker`,
/// idéntica: filas de 32 pt, 216 pt de alto, la franja gris de la fila
/// elegida y una vibración leve en cada fila). La rueda no lleva vidrio, así
/// que no hace falta una vista nativa. En Android no hay ruedas: el menú
/// desplegable de Material 3 (`DropdownMenu`) con las mismas opciones.
///
/// HIG: para pocas opciones, mejor un menú (`GlassSelectMenu`); para
/// muchas, una lista. Las opciones en línea dentro de una lista son filas
/// con ✓ (`GlassListRow` con `GlassListAccessory.checkmark`).
///
/// https://developer.apple.com/design/human-interface-guidelines/pickers
/// https://developer.apple.com/documentation/uikit/uipickerview
class GlassWheelPicker<T> extends StatefulWidget {
  final List<GlassSelectOption<T>> options;
  final T value;
  final ValueChanged<T>? onChanged;

  /// La etiqueta del menú en Android.
  final String? label;

  const GlassWheelPicker({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
  });

  /// El alto de una fila y de la rueda (`UIPickerView`).
  static const double itemExtent = 32;
  static const double height = 216;

  @override
  State<GlassWheelPicker<T>> createState() => _GlassWheelPickerState<T>();
}

class _GlassWheelPickerState<T> extends State<GlassWheelPicker<T>> {
  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: _index);

  int get _index {
    final i = widget.options.indexWhere((o) => o.value == widget.value);
    return i < 0 ? 0 : i;
  }

  @override
  void didUpdateWidget(GlassWheelPicker<T> old) {
    super.didUpdateWidget(old);
    if (_controller.hasClients && _controller.selectedItem != _index) {
      _controller.jumpToItem(_index);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onChanged = widget.onChanged;
    if (GlassSupport.usesMaterial(context)) {
      return DropdownMenu<T>(
        key: const Key('glass-wheel-menu'),
        initialSelection: widget.value,
        label: widget.label == null ? null : Text(widget.label!),
        enabled: onChanged != null,
        expandedInsets: EdgeInsets.zero,
        onSelected: (v) {
          if (v != null && v != widget.value) onChanged?.call(v);
        },
        dropdownMenuEntries: [
          for (final o in widget.options)
            DropdownMenuEntry<T>(
              value: o.value,
              label: o.label,
              leadingIcon: o.icon == null
                  ? null
                  : Icon(o.materialIcon ?? o.icon),
            ),
        ],
      );
    }
    return SizedBox(
      height: GlassWheelPicker.height,
      child: AbsorbPointer(
        absorbing: onChanged == null,
        child: CupertinoPicker(
          scrollController: _controller,
          itemExtent: GlassWheelPicker.itemExtent,
          useMagnifier: true,
          magnification: 1.05,
          squeeze: 1.25,
          onSelectedItemChanged: (i) {
            final v = widget.options[i].value;
            if (v != widget.value) onChanged?.call(v);
          },
          children: [
            for (final o in widget.options)
              Center(
                child: Text(
                  o.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Color
// ---------------------------------------------------------------------------

/// Elegir un color con el pozo de color del sistema (`UIColorWell`).
///
/// En iOS 26+ es el `UIColorWell` (`CNColorWell`): un círculo con el anillo
/// del espectro alrededor del color elegido; al tocarlo abre el selector de
/// color del sistema (cuadrícula, espectro, controles deslizantes, cuenta
/// gotas y colores guardados). Antes de iOS 26 y en Android, el mismo
/// círculo dibujado en Flutter, que abre una hoja con una cuadrícula de
/// colores (la pestaña «Cuadrícula» del selector de iOS: 12 tonos en 10
/// luminosidades, más los grises).
///
/// HIG: «prefer the system color picker».
///
/// https://developer.apple.com/design/human-interface-guidelines/color-wells
/// https://developer.apple.com/documentation/uikit/uicolorwell
class GlassColorWell extends StatelessWidget {
  final Color color;
  final ValueChanged<Color>? onChanged;

  /// El título del selector («Color de la etiqueta»).
  final String? title;

  /// Permitir transparencia (iOS 26+).
  final bool supportsAlpha;

  /// El lado del círculo.
  final double size;
  final String? semanticLabel;

  const GlassColorWell({
    super.key,
    required this.color,
    required this.onChanged,
    this.title,
    this.supportsAlpha = false,
    this.size = 28,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    if (GlassSupport.isNative(context)) {
      return CNColorWell(
        color: color,
        onChanged: onChanged ?? (_) {},
        enabled: onChanged != null,
        title: title,
        supportsAlpha: supportsAlpha,
        size: size,
        semanticLabel: semanticLabel,
      );
    }
    return Semantics(
      button: true,
      label: semanticLabel ?? title,
      child: GestureDetector(
        key: const Key('glass-color-well'),
        onTap: onChanged == null
            ? null
            : () async {
                final picked = await showGlassColorGrid(
                  context: context,
                  initial: color,
                  title: title,
                );
                if (picked != null && picked != color) onChanged(picked);
              },
        child: SizedBox.square(
          dimension: size < 44 ? 44 : size,
          child: Center(
            child: CustomPaint(
              size: Size.square(size),
              painter: _WellPainter(color),
            ),
          ),
        ),
      ),
    );
  }
}

class _WellPainter extends CustomPainter {
  final Color color;

  _WellPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final ring = r * 0.16;
    canvas.drawCircle(
      center,
      r - ring / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring
        ..shader = const SweepGradient(
          colors: [
            Color(0xFFFF3B30),
            Color(0xFFFFCC00),
            Color(0xFF34C759),
            Color(0xFF00C7BE),
            Color(0xFF007AFF),
            Color(0xFFAF52DE),
            Color(0xFFFF3B30),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawCircle(center, r - ring * 1.6, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WellPainter old) => old.color != color;
}

/// Los colores de la cuadrícula: una fila de grises y 10 filas de 12 tonos
/// de oscuro a claro.
List<List<Color>> glassColorGrid() {
  final rows = <List<Color>>[
    [
      for (var i = 0; i < 12; i++)
        HSLColor.fromAHSL(1, 0, 0, 1 - i / 11).toColor(),
    ],
  ];
  for (var row = 0; row < 10; row++) {
    final light = 0.18 + row * 0.07;
    rows.add([
      for (var hue = 0; hue < 12; hue++)
        HSLColor.fromAHSL(1, hue * 30.0, 0.85, light).toColor(),
    ]);
  }
  return rows;
}

/// Abre la hoja con la cuadrícula de colores (el respaldo de
/// [GlassColorWell]); devuelve el color tocado o null.
Future<Color?> showGlassColorGrid({
  required BuildContext context,
  required Color initial,
  String? title,
}) {
  final grid = glassColorGrid();
  return showModalBottomSheet<Color>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            // Celdas de 30 pt como mucho, como la cuadrícula de iOS.
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        title,
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                    ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Column(
                      children: [
                        for (final row in grid)
                          Row(
                            children: [
                              for (final c in row)
                                Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: GestureDetector(
                                      key: Key(
                                        'glass-color-${c.toARGB32().toRadixString(16)}',
                                      ),
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        Navigator.of(ctx).pop(c);
                                      },
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: c,
                                          border:
                                              c.toARGB32() == initial.toARGB32()
                                              ? Border.all(
                                                  color: ctx
                                                      .glassColors
                                                      .foreground,
                                                  width: 3,
                                                )
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
