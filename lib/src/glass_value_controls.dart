import 'dart:async';

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass_support.dart';
import 'glass_theme.dart';

// ---------------------------------------------------------------------------
// Control segmentado
// ---------------------------------------------------------------------------

/// Un segmento de [GlassSegmentedControl].
@immutable
class GlassSegment<T> {
  /// Lo que recibe [GlassSegmentedControl.onChanged].
  final T value;

  /// El texto del segmento (y lo que lee VoiceOver si lleva ícono).
  final String label;

  /// Un SF Symbol en vez del texto (iOS 26+). Apple pide no mezclar texto e
  /// íconos en el mismo control: o todos llevan ícono o ninguno.
  final String? sfSymbol;

  /// El ícono del respaldo y de Android (en vez del texto, si hay
  /// [sfSymbol]).
  final IconData? icon;

  const GlassSegment({
    required this.value,
    required this.label,
    this.sfSymbol,
    this.icon,
  });
}

/// Elegir una de pocas vistas o modos (control segmentado).
///
/// En iOS 26+ es el `UISegmentedControl` del sistema (`CNSegmentedControl`):
/// la cápsula con el segmento elegido en una píldora que se desliza (y se
/// vuelve de vidrio al arrastrarla). Antes de iOS 26, el
/// `CupertinoSlidingSegmentedControl`. En Android, el `SegmentedButton` de
/// Material 3 (con ✓ en el elegido si [showsSelectedIconOnAndroid]).
///
/// HIG: «no more than about five segments on iPhone»; no mezclar texto e
/// imágenes; para secciones de la app, una barra de pestañas.
///
/// https://developer.apple.com/design/human-interface-guidelines/segmented-controls
/// https://m3.material.io/components/segmented-buttons/overview
class GlassSegmentedControl<T extends Object> extends StatelessWidget {
  final List<GlassSegment<T>> segments;

  /// El segmento elegido.
  final T value;

  /// Null: apagado.
  final ValueChanged<T>? onChanged;

  /// El color del segmento elegido en iOS 26+ (null: el del sistema).
  final Color? color;

  /// Todo el ancho que le dejen (true) o el de sus textos (false).
  final bool expand;

  /// La ✓ de Material 3 en el segmento elegido (Android).
  final bool showsSelectedIconOnAndroid;

  /// El nombre del control para VoiceOver y TalkBack.
  final String? semanticLabel;

  const GlassSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.color,
    this.expand = true,
    this.showsSelectedIconOnAndroid = true,
    this.semanticLabel,
  }) : assert(segments.length >= 2, 'Un control segmentado tiene 2 o más.');

  /// La altura del control en iOS (`UISegmentedControl`).
  static const double height = 32;

  int get _index {
    final i = segments.indexWhere((s) => s.value == value);
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    void pick(T v) {
      if (v != value) onChanged?.call(v);
    }

    if (GlassSupport.isNative(context)) {
      final symbols = segments.every((s) => s.sfSymbol != null)
          ? [for (final s in segments) CNSymbol(s.sfSymbol!)]
          : null;
      return CNSegmentedControl(
        labels: [for (final s in segments) symbols == null ? s.label : ''],
        sfSymbols: symbols,
        selectedIndex: _index,
        enabled: onChanged != null,
        color: color,
        height: height,
        shrinkWrap: !expand,
        semanticLabel: semanticLabel,
        onValueChanged: (i) => pick(segments[i].value),
      );
    }
    if (GlassSupport.usesMaterial(context)) {
      final control = SegmentedButton<T>(
        showSelectedIcon: showsSelectedIconOnAndroid,
        segments: [
          for (final s in segments)
            ButtonSegment<T>(
              value: s.value,
              tooltip: s.icon != null ? s.label : null,
              label: s.icon != null && s.sfSymbol != null
                  ? null
                  : Text(s.label, maxLines: 1, overflow: TextOverflow.ellipsis),
              icon: s.icon != null && s.sfSymbol != null ? Icon(s.icon) : null,
            ),
        ],
        selected: {value},
        onSelectionChanged: onChanged == null
            ? null
            : (s) {
                if (s.isNotEmpty) pick(s.first);
              },
      );
      return Semantics(
        label: semanticLabel,
        child: expand
            ? SizedBox(width: double.infinity, child: control)
            : control,
      );
    }
    final control = CupertinoSlidingSegmentedControl<T>(
      groupValue: value,
      onValueChanged: (v) {
        if (v != null && onChanged != null) pick(v);
      },
      children: {
        for (final s in segments)
          s.value: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: s.icon != null && s.sfSymbol != null
                ? Icon(s.icon, size: 18, semanticLabel: s.label)
                : Text(s.label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
      },
    );
    return Semantics(
      label: semanticLabel,
      child: expand
          ? SizedBox(width: double.infinity, child: control)
          : control,
    );
  }
}

// ---------------------------------------------------------------------------
// Slider
// ---------------------------------------------------------------------------

/// Elegir un valor en un rango arrastrando un pulgar.
///
/// En iOS 26+ es el `UISlider` del sistema (`CNSlider`): el pulgar se vuelve
/// de Liquid Glass y crece mientras se arrastra («the knob transforms into
/// Liquid Glass during interaction»), el carril se llena del acento desde el
/// mínimo (o desde [neutralValue], como el `UISlider` de iOS 26) y, con
/// [divisions] y [showsTicks], lleva marcas y se pega a ellas con una
/// vibración. Antes de iOS 26, el `CupertinoSlider`. En Android, el `Slider`
/// de Material 3.
///
/// [leading] y [trailing] son los íconos de los extremos (el mínimo a la
/// izquierda, como pide Apple: «the leading end represents the minimum»).
///
/// https://developer.apple.com/design/human-interface-guidelines/sliders
/// https://developer.apple.com/documentation/uikit/uislider
/// https://m3.material.io/components/sliders/overview
class GlassSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;

  /// En cuántos pasos se divide el rango (null: continuo).
  final int? divisions;

  /// Marcas en el carril en cada paso (iOS 26+ y Android).
  final bool showsTicks;

  /// Desde dónde se llena el carril (iOS 26+; null: desde [min]).
  final double? neutralValue;

  /// El color del carril lleno (null: el acento).
  final Color? color;

  final Widget? leading;
  final Widget? trailing;
  final String? semanticLabel;

  const GlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.showsTicks = false,
    this.neutralValue,
    this.color,
    this.leading,
    this.trailing,
    this.semanticLabel,
  }) : assert(max > min),
       assert(divisions == null || divisions > 0);

  double get _clamped => value.clamp(min, max).toDouble();

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.glassColors.accent;
    final onChanged = this.onChanged;
    final divisions = this.divisions;
    final Widget slider;
    if (GlassSupport.isNative(context)) {
      slider = CNSlider(
        value: _clamped,
        min: min,
        max: max,
        enabled: onChanged != null,
        color: tint,
        step: divisions == null ? null : (max - min) / divisions,
        numberOfTicks: divisions != null && showsTicks ? divisions + 1 : null,
        neutralValue: neutralValue,
        semanticLabel: semanticLabel,
        onChanged: onChanged ?? (_) {},
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
      );
    } else if (GlassSupport.usesMaterial(context)) {
      slider = Slider(
        value: _clamped,
        min: min,
        max: max,
        divisions: divisions,
        activeColor: color,
        label: null,
        semanticFormatterCallback: semanticLabel == null
            ? null
            : (v) =>
                  '$semanticLabel ${v.toStringAsFixed(divisions == null ? 2 : 0)}',
        onChanged: onChanged,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
      );
    } else {
      slider = Semantics(
        label: semanticLabel,
        child: CupertinoSlider(
          value: _clamped,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: tint,
          onChanged: onChanged == null
              ? null
              : (v) {
                  // Con pasos, una vibración leve en cada uno (como el
                  // UISlider con marcas).
                  if (divisions != null && v != _clamped) {
                    HapticFeedback.selectionClick();
                  }
                  onChanged(v);
                },
          onChangeStart: onChangeStart,
          onChangeEnd: onChangeEnd,
        ),
      );
    }
    if (leading == null && trailing == null) return slider;
    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 8)],
        Expanded(child: slider),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Stepper
// ---------------------------------------------------------------------------

/// Subir o bajar un valor de a un paso (− / +).
///
/// En iOS 26+ es el `UIStepper` del sistema (`CNStepper`): dos mitades en
/// una cápsula, con repetición al mantener pulsado. Antes de iOS 26, una
/// réplica de 94 × 32 pt con el mismo comportamiento. En Android, dos
/// botones tonales de Material 3 (− y +) de 48 dp.
///
/// El stepper no muestra el valor: va junto a un texto con él (HIG: «Make
/// the value affected by the stepper obvious»).
///
/// https://developer.apple.com/design/human-interface-guidelines/steppers
/// https://developer.apple.com/documentation/uikit/uistepper
class GlassStepper extends StatelessWidget {
  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final double step;

  /// Pasar del máximo al mínimo (y al revés).
  final bool wraps;

  final Color? color;
  final String? semanticLabel;

  const GlassStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.wraps = false,
    this.color,
    this.semanticLabel,
  }) : assert(max > min),
       assert(step > 0);

  /// La medida del `UIStepper`.
  static const Size size = Size(94, 32);

  double _next(double delta) {
    var v = value + delta;
    if (v > max) v = wraps ? min : max;
    if (v < min) v = wraps ? max : min;
    return v;
  }

  bool get _canDecrement => wraps || value > min;
  bool get _canIncrement => wraps || value < max;

  void _apply(double delta) {
    final onChanged = this.onChanged;
    if (onChanged == null) return;
    final v = _next(delta);
    if (v == value) return;
    HapticFeedback.selectionClick();
    onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    if (GlassSupport.isNative(context)) {
      return CNStepper(
        value: value.clamp(min, max).toDouble(),
        min: min,
        max: max,
        step: step,
        wraps: wraps,
        enabled: onChanged != null,
        color: color,
        semanticLabel: semanticLabel,
        onChanged: onChanged ?? (_) {},
      );
    }
    if (GlassSupport.usesMaterial(context)) {
      return Semantics(
        label: semanticLabel,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton.filledTonal(
              key: const Key('glass-stepper-minus'),
              tooltip: MaterialLocalizations.of(context).collapsedHint,
              onPressed: onChanged != null && _canDecrement
                  ? () => _apply(-step)
                  : null,
              icon: const Icon(Icons.remove),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              key: const Key('glass-stepper-plus'),
              tooltip: MaterialLocalizations.of(context).expandedHint,
              onPressed: onChanged != null && _canIncrement
                  ? () => _apply(step)
                  : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      );
    }
    return _CupertinoStepper(
      onDecrement: onChanged != null && _canDecrement
          ? () => _apply(-step)
          : null,
      onIncrement: onChanged != null && _canIncrement
          ? () => _apply(step)
          : null,
      color: color,
      semanticLabel: semanticLabel,
      value: value,
    );
  }
}

/// La réplica del `UIStepper`: 94 × 32 pt, fondo gris de relleno, radio 8,
/// una línea en medio y repetición al mantener pulsado (tras 0,5 s, cada
/// 0,1 s).
class _CupertinoStepper extends StatefulWidget {
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final Color? color;
  final String? semanticLabel;
  final double value;

  const _CupertinoStepper({
    required this.onDecrement,
    required this.onIncrement,
    required this.color,
    required this.semanticLabel,
    required this.value,
  });

  @override
  State<_CupertinoStepper> createState() => _CupertinoStepperState();
}

class _CupertinoStepperState extends State<_CupertinoStepper> {
  Timer? _timer;
  int _direction = 0;

  bool _fire() {
    final action = _direction < 0 ? widget.onDecrement : widget.onIncrement;
    if (action == null) return false;
    action();
    return true;
  }

  void _press(int direction) {
    _direction = direction;
    if (!_fire()) return;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), () {
      _timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
        if (!mounted || !_fire()) t.cancel();
      });
    });
  }

  void _release() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  Widget _half(String key, int direction, IconData icon, VoidCallback? action) {
    final color = action == null
        ? CupertinoColors.tertiaryLabel.resolveFrom(context)
        : widget.color ?? CupertinoColors.label.resolveFrom(context);
    return Expanded(
      child: GestureDetector(
        key: Key(key),
        behavior: HitTestBehavior.opaque,
        onTapDown: action == null ? null : (_) => _press(direction),
        onTapUp: (_) => _release(),
        onTapCancel: _release,
        child: Center(child: Icon(icon, size: 20, color: color)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      value: widget.value.toString(),
      increasedValue: widget.onIncrement == null ? null : '+',
      decreasedValue: widget.onDecrement == null ? null : '−',
      onIncrease: widget.onIncrement,
      onDecrease: widget.onDecrement,
      child: Container(
        width: GlassStepper.size.width,
        height: GlassStepper.size.height,
        decoration: BoxDecoration(
          color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            _half(
              'glass-stepper-minus',
              -1,
              CupertinoIcons.minus,
              widget.onDecrement,
            ),
            Container(
              width: 1,
              height: 18,
              color: CupertinoColors.separator.resolveFrom(context),
            ),
            _half(
              'glass-stepper-plus',
              1,
              CupertinoIcons.plus,
              widget.onIncrement,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Control de página
// ---------------------------------------------------------------------------

/// Los puntos de una serie de páginas (un carrusel, una presentación).
///
/// En iOS 26+ es el `UIPageControl` del sistema (`CNPageControl`): los
/// puntos sobre una cápsula de vidrio al tocarlos, deslizar sobre ellos
/// recorre las páginas. Antes de iOS 26, una réplica (puntos de 7 pt a 9 pt
/// de distancia; tocar a un lado pasa de página). En Android, los puntos de
/// Material 3: el actual es una píldora del acento.
///
/// Con [controller], sigue y mueve un `PageView`.
///
/// HIG: «More than about 10 dots are hard to count»; los puntos van
/// centrados abajo y sin colores propios.
///
/// https://developer.apple.com/design/human-interface-guidelines/page-controls
/// https://developer.apple.com/documentation/uikit/uipagecontrol
class GlassPageControl extends StatefulWidget {
  final int count;
  final int currentPage;
  final ValueChanged<int>? onChanged;
  final PageController? controller;

  /// Sin puntos cuando hay una sola página.
  final bool hidesForSinglePage;
  final String? semanticLabel;

  const GlassPageControl({
    super.key,
    required this.count,
    this.currentPage = 0,
    this.onChanged,
    this.controller,
    this.hidesForSinglePage = true,
    this.semanticLabel,
  }) : assert(count >= 0);

  @override
  State<GlassPageControl> createState() => _GlassPageControlState();
}

class _GlassPageControlState extends State<GlassPageControl> {
  late int _page = widget.currentPage;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(GlassPageControl old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?.removeListener(_onScroll);
      widget.controller?.addListener(_onScroll);
    }
    if (old.currentPage != widget.currentPage) _page = widget.currentPage;
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final c = widget.controller;
    if (c == null || !c.hasClients || c.positions.length != 1) return;
    final p = c.page?.round();
    if (p != null && p != _page) setState(() => _page = p);
  }

  void _go(int page) {
    final p = page.clamp(0, widget.count - 1);
    if (p == _page) return;
    HapticFeedback.selectionClick();
    setState(() => _page = p);
    final c = widget.controller;
    if (c != null && c.hasClients) {
      c.animateToPage(
        p,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
    widget.onChanged?.call(p);
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.count;
    if (count == 0 || (count == 1 && widget.hidesForSinglePage)) {
      return const SizedBox.shrink();
    }
    if (GlassSupport.isNative(context)) {
      return CNPageControl(
        numberOfPages: count,
        currentPage: _page.clamp(0, count - 1),
        controller: widget.controller,
        hidesForSinglePage: widget.hidesForSinglePage,
        semanticLabel: widget.semanticLabel,
        onChanged: widget.onChanged,
      );
    }
    final material = GlassSupport.usesMaterial(context);
    final colors = context.glassColors;
    final scheme = Theme.of(context).colorScheme;
    final on = material
        ? colors.accent
        : CupertinoColors.label.resolveFrom(context);
    final off = material
        ? scheme.outlineVariant
        : CupertinoColors.tertiaryLabel.resolveFrom(context);
    final dot = material ? 8.0 : 7.0;
    final gap = material ? 8.0 : 9.0;
    return Semantics(
      label: widget.semanticLabel,
      value: '${_page + 1} / $count',
      increasedValue: _page < count - 1 ? '${_page + 2} / $count' : null,
      decreasedValue: _page > 0 ? '$_page / $count' : null,
      onIncrease: _page < count - 1 ? () => _go(_page + 1) : null,
      onDecrease: _page > 0 ? () => _go(_page - 1) : null,
      child: LayoutBuilder(
        builder: (context, constraints) => GestureDetector(
          key: const Key('glass-page-control'),
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) {
            final half =
                (constraints.hasBoundedWidth
                    ? constraints.maxWidth
                    : count * (dot + gap)) /
                2;
            _go(d.localPosition.dx < half ? _page - 1 : _page + 1);
          },
          child: SizedBox(
            height: material ? 24 : 28,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < count; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    margin: EdgeInsets.symmetric(horizontal: gap / 2),
                    width: material && i == _page ? dot * 3 : dot,
                    height: dot,
                    decoration: BoxDecoration(
                      color: i == _page ? on : off,
                      borderRadius: BorderRadius.circular(dot / 2),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
