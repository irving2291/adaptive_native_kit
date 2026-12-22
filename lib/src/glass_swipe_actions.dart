import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart'
    show CupertinoColors, CupertinoDynamicColor;
import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'glass_support.dart';
import 'glass_theme.dart';

/// Una acción que aparece al deslizar una fila ([GlassSwipeActions]).
@immutable
class GlassSwipeAction {
  /// El ícono del botón (en Android, si no hay [materialIcon]).
  final IconData icon;

  /// En Android va en lugar de [icon] (por ejemplo, un Material Symbol).
  final IconData? materialIcon;

  /// El nombre: va debajo del círculo en iOS (si la fila es lo bastante
  /// alta), junto al ícono en Android, y siempre para VoiceOver y TalkBack.
  final String label;

  /// El color del botón. Null: el rojo de [GlassColors.destructive] si es
  /// [destructive], si no el acento ([GlassColors.accent]).
  final Color? color;

  /// El ícono sobre [color]. Null: blanco con un [color] propio, si no el
  /// de encima del acento o del rojo.
  final Color? foregroundColor;

  /// Una acción que borra o quita algo (rojo por defecto y, sin
  /// [dismissesRow], la fila sale al hacerla).
  final bool destructive;

  /// Si al hacerla la fila sale de la lista (se va de lado y se cierra su
  /// alto) antes de llamar a [onPressed] y a
  /// [GlassSwipeActions.onDismissed]. Null: igual que [destructive].
  ///
  /// La fila queda cerrada (de alto cero): quítala de la lista en
  /// [onPressed] o en [GlassSwipeActions.onDismissed].
  final bool? dismissesRow;

  /// Pide confirmar antes de hacerla (por ejemplo, una alerta). Si devuelve
  /// `false`, la fila se cierra y no pasa nada.
  final Future<bool> Function()? confirm;

  /// Lo que hace la acción.
  final VoidCallback onPressed;

  /// La clave del botón (para las pruebas).
  final Key? key;

  const GlassSwipeAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.materialIcon,
    this.color,
    this.foregroundColor,
    this.destructive = false,
    this.dismissesRow,
    this.confirm,
    this.key,
  });

  /// Si al hacerla la fila sale de la lista.
  bool get removesRow => dismissesRow ?? destructive;
}

/// Deslizar una fila para ver sus acciones, a los dos lados, como en Mail y
/// Mensajes de iOS 26.
///
/// - Deslizar hacia el final (a la izquierda, en español) muestra
///   [trailingActions] al final de la fila; hacia el principio,
///   [leadingActions] al principio. La primera de cada lista es la del
///   borde.
/// - En iOS cada acción es un botón redondo con su nombre debajo, que crece
///   mientras se desliza. La fila se redondea y se queda abierta; tocar un
///   botón hace la acción, y tocar fuera, desplazar la lista o deslizar de
///   vuelta la cierra.
/// - Con [trailingFullSwipe] / [leadingFullSwipe], seguir deslizando más
///   allá de un umbral estira el primer botón hasta una pastilla que ocupa
///   la fila (vibra al cruzarlo) y al soltar hace esa acción.
/// - En Android es el gesto de Material: la fila se arrastra entera sobre el
///   color de la primera acción de ese lado, vibra al cruzar el umbral y al
///   soltar la hace. Las demás acciones no tienen gesto: ponlas en un menú.
/// - Las acciones van también como acciones de accesibilidad (el rotor
///   «Acciones» de VoiceOver, el menú de TalkBack).
///
/// Dentro de una tarjeta con esquinas redondeadas, pasa su [borderRadius]
/// (el de la fila: arriba en la primera, abajo en la última) para que lo
/// que se desliza no se salga de la tarjeta.
class GlassSwipeActions extends StatefulWidget {
  /// La fila.
  final Widget child;

  /// Las acciones del principio (deslizar hacia el final del texto: a la
  /// derecha en español). La primera es la del borde.
  final List<GlassSwipeAction> leadingActions;

  /// Las acciones del final (deslizar a la izquierda en español). La primera
  /// es la del borde.
  final List<GlassSwipeAction> trailingActions;

  /// Si deslizar hasta el fondo hacia la derecha hace la primera acción de
  /// [leadingActions].
  final bool leadingFullSwipe;

  /// Si deslizar hasta el fondo hacia la izquierda hace la primera acción de
  /// [trailingActions].
  final bool trailingFullSwipe;

  /// Después de una acción que quita la fila ([GlassSwipeAction.removesRow])
  /// y de su `onPressed`, cuando la fila ya salió.
  final VoidCallback? onDismissed;

  /// Las esquinas de la fila: recorta lo que se desliza (en una tarjeta).
  final BorderRadius? borderRadius;

  /// El fondo de la fila mientras está deslizada en iOS (se redondea). Null:
  /// el gris del sistema (`systemGrey5`).
  final Color? swipedRowColor;

  /// Sin gesto (por ejemplo, eligiendo varias filas).
  final bool enabled;

  const GlassSwipeActions({
    super.key,
    required this.child,
    this.leadingActions = const [],
    this.trailingActions = const [],
    this.leadingFullSwipe = true,
    this.trailingFullSwipe = true,
    this.onDismissed,
    this.borderRadius,
    this.swipedRowColor,
    this.enabled = true,
  });

  @override
  State<GlassSwipeActions> createState() => GlassSwipeActionsState();
}

/// El estado de [GlassSwipeActions]: con una `GlobalKey` se puede cerrar la
/// fila ([close]) o traerla de vuelta después de quitarla ([reset]).
class GlassSwipeActionsState extends State<GlassSwipeActions>
    with TickerProviderStateMixin {
  // Lo ancho de cada botón de iOS, su círculo y el margen de la orilla.
  static const double _slot = 74;
  static const double _maxCircle = 50;
  static const double _edge = 8;
  static const double _labelGap = 4;
  static const double _labelHeight = 15;

  /// Cuánto de la fila se desliza para hacer la acción en Android.
  static const double _materialThreshold = 0.35;

  /// Cuánto de la fila se desliza para el gesto hasta el fondo en iOS.
  static const double _fullThreshold = 0.6;

  /// Cuánto se mueve la fila, positivo hacia el principio del texto (deja
  /// ver [GlassSwipeActions.leadingActions]).
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
  );

  /// 1 con el primer botón estirado en pastilla (gesto hasta el fondo).
  late final AnimationController _full = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );

  /// El alto de la fila: baja a 0 al quitarla.
  late final AnimationController _resize = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 220),
  );

  double _width = 0;
  bool _fullActive = false;
  bool _busy = false;
  bool _material = false;
  ScrollPosition? _scroll;

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  /// Si la fila está abierta (o deslizándose).
  bool get isOpen => _offset.value != 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _material = GlassSupport.usesMaterial(context);
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.isScrollingNotifier.removeListener(_onScroll);
      _scroll = scroll;
      _scroll?.isScrollingNotifier.addListener(_onScroll);
    }
  }

  @override
  void didUpdateWidget(GlassSwipeActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si ya no hay acciones del lado abierto, se cierra.
    final s = _offset.value;
    if ((s > 0 && widget.leadingActions.isEmpty) ||
        (s < 0 && widget.trailingActions.isEmpty) ||
        !widget.enabled) {
      if (s != 0 && !_busy) close();
    }
  }

  @override
  void dispose() {
    _scroll?.isScrollingNotifier.removeListener(_onScroll);
    _offset.dispose();
    _full.dispose();
    _resize.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll?.isScrollingNotifier.value == true && isOpen && !_busy) {
      close();
    }
  }

  List<GlassSwipeAction> _actions(double s) => s > 0
      ? widget.leadingActions
      : s < 0
      ? widget.trailingActions
      : const [];

  bool _fullAllowed(double s) =>
      _material ||
      (s > 0 ? widget.leadingFullSwipe : s < 0 && widget.trailingFullSwipe);

  /// Hasta dónde se queda abierta la fila en iOS con [count] botones.
  double _openExtent(int count) => count * _slot + _edge;

  double _threshold(double s) {
    if (_material) return _width * _materialThreshold;
    final open = _openExtent(_actions(s).length);
    return math.max(_width * _fullThreshold, open + 48);
  }

  /// Cierra la fila.
  Future<void> close() {
    _setFull(false, haptic: false);
    return _springTo(0);
  }

  /// Trae la fila de vuelta (alto completo y cerrada) después de quitarla,
  /// si la lista no la sacó.
  void reset() {
    _busy = false;
    _setFull(false, haptic: false);
    _offset.value = 0;
    _resize.forward();
  }

  Future<void> _springTo(double target, [double velocity = 0]) {
    final spring = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 380,
      ratio: 0.92,
    );
    final done = _offset.animateWith(
      SpringSimulation(spring, _offset.value, target, velocity),
    );
    // El resorte termina a una fracción de píxel: se deja en el valor exacto
    // (cerrada es 0). Si un arrastre lo corta, no se toca.
    done.then((_) {
      if (mounted) _offset.value = target;
    });
    return done;
  }

  void _setFull(bool on, {bool haptic = true}) {
    if (on == _fullActive) return;
    _fullActive = on;
    if (haptic) HapticFeedback.mediumImpact();
    if (on) {
      _full.forward();
    } else {
      _full.reverse();
    }
  }

  // -- El gesto -------------------------------------------------------------

  void _onDragStart(DragStartDetails _) {
    if (_busy) return;
    _offset.stop();
  }

  void _onDragUpdate(DragUpdateDetails d) {
    if (_busy) return;
    final delta = (d.primaryDelta ?? 0) * (_rtl ? -1 : 1);
    var s = _offset.value;
    var step = delta;
    final actions = _actions(s == 0 ? delta : s);
    if (!_material && actions.isNotEmpty) {
      final open = _openExtent(actions.length);
      // Sin gesto hasta el fondo, más allá de los botones cuesta más.
      if (!_fullAllowed(s == 0 ? delta : s) &&
          s.abs() > open &&
          (s + delta).abs() > s.abs()) {
        step = delta * 0.25;
      }
    }
    s += step;
    // Sin acciones de un lado, no se abre hacia ese lado.
    if (s > 0 && widget.leadingActions.isEmpty) s = 0;
    if (s < 0 && widget.trailingActions.isEmpty) s = 0;
    s = s.clamp(-_width, _width);
    _offset.value = s;
    if (s == 0) {
      _setFull(false, haptic: false);
    } else {
      _setFull(_fullAllowed(s) && s.abs() >= _threshold(s));
    }
  }

  void _onDragEnd(DragEndDetails d) {
    if (_busy) return;
    final s = _offset.value;
    if (s == 0) return;
    final actions = _actions(s);
    if (_fullActive && actions.isNotEmpty) {
      _perform(actions.first, s.sign, full: true);
      return;
    }
    if (_material) {
      _springTo(0);
      return;
    }
    final v = d.primaryVelocity ?? 0;
    final velocity = v * (_rtl ? -1 : 1);
    final open = _openExtent(actions.length);
    // Un golpe rápido hacia afuera abre y hacia adentro cierra; si no, abre
    // pasada la mitad de los botones.
    final toward = velocity * s.sign;
    final opens = toward > 400 || (toward > -400 && s.abs() >= open / 2);
    _springTo(opens ? open * s.sign : 0, velocity);
  }

  // -- Las acciones ---------------------------------------------------------

  Future<void> _perform(
    GlassSwipeAction action,
    double side, {
    bool full = false,
  }) async {
    if (_busy) return;
    _busy = true;
    try {
      final confirm = action.confirm;
      if (confirm != null) {
        // Mientras se pregunta, la fila se queda donde está.
        if (_material) unawaited(_springTo(0));
        final ok = await confirm();
        if (!mounted) return;
        if (!ok) {
          _busy = false;
          await close();
          return;
        }
      }
      if (action.removesRow) {
        _setFull(true, haptic: false);
        final out = (_width == 0 ? 400.0 : _width) * side;
        await _offset.animateTo(
          out,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeIn,
        );
        if (!mounted) return;
        await _resize.reverse();
        if (!mounted) return;
        action.onPressed();
        widget.onDismissed?.call();
        // Se queda en _busy: la fila salió (ver reset).
        return;
      }
      action.onPressed();
      _busy = false;
      if (mounted) await close();
    } finally {
      if (mounted && !action.removesRow) _busy = false;
    }
  }

  // -- El dibujo ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final semantics = <CustomSemanticsAction, VoidCallback>{
      if (widget.enabled)
        for (final (side, list) in [
          (1.0, widget.leadingActions),
          (-1.0, widget.trailingActions),
        ])
          for (final a in list)
            CustomSemanticsAction(label: a.label): () => _perform(a, side),
    };

    Widget row = LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth.isFinite ? constraints.maxWidth : 0;
        return AnimatedBuilder(
          animation: Listenable.merge([_offset, _full]),
          builder: (context, _) => _buildRow(context),
        );
      },
    );

    if (widget.enabled) {
      row = GestureDetector(
        onHorizontalDragStart: _onDragStart,
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        child: row,
      );
    }

    row = SizeTransition(
      sizeFactor: _resize,
      alignment: AlignmentDirectional.topStart,
      child: row,
    );
    if (widget.borderRadius != null) {
      row = ClipRRect(borderRadius: widget.borderRadius!, child: row);
    }

    return TapRegion(
      onTapOutside: (_) {
        if (isOpen && !_busy) close();
      },
      child: Semantics(customSemanticsActions: semantics, child: row),
    );
  }

  Widget _buildRow(BuildContext context) {
    final s = _offset.value;
    final dx = _rtl ? -s : s;
    final open = s != 0;
    final actions = _actions(s);
    // Cuánto se ve deslizado (0 → 1 en los primeros 24 px).
    final t = (s.abs() / 24).clamp(0.0, 1.0);

    Widget content = widget.child;
    if (open) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _busy ? null : close,
        child: AbsorbPointer(child: content),
      );
    }
    if (!_material && t > 0) {
      final inner = content;
      final base = widget.borderRadius ?? BorderRadius.zero;
      content = LayoutBuilder(
        builder: (context, c) {
          final radius = math.min(
            24.0,
            c.maxHeight.isFinite ? c.maxHeight / 2 : 24.0,
          );
          final r = BorderRadius.lerp(base, BorderRadius.circular(radius), t)!;
          final color =
              widget.swipedRowColor ??
              CupertinoDynamicColor.resolve(
                CupertinoColors.systemGrey5,
                context,
              );
          return ClipRRect(
            borderRadius: r,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color.lerp(color.withValues(alpha: 0), color, t),
              ),
              child: inner,
            ),
          );
        },
      );
    }

    return Stack(
      children: [
        if (open && actions.isNotEmpty)
          Positioned.fill(
            child: _material
                ? _MaterialBackground(
                    action: actions.first,
                    leading: s > 0,
                    armed: _fullActive,
                  )
                : _CupertinoActions(
                    actions: actions,
                    leading: s > 0,
                    revealed: s.abs(),
                    full: _full.value,
                    onPressed: (a) => _perform(a, s.sign),
                    enabled: !_busy,
                  ),
          ),
        Transform.translate(offset: Offset(dx, 0), child: content),
      ],
    );
  }
}

Color _fill(
  BuildContext context,
  GlassSwipeAction a, {
  required bool material,
}) {
  if (a.color != null) return a.color!;
  if (a.destructive) {
    return material
        ? Theme.of(context).colorScheme.error
        : context.glassColors.destructive;
  }
  return context.glassColors.accent;
}

Color _ink(BuildContext context, GlassSwipeAction a) {
  if (a.foregroundColor != null) return a.foregroundColor!;
  if (a.color != null) return Colors.white;
  return a.destructive
      ? Theme.of(context).colorScheme.onError
      : context.glassColors.onAccent;
}

/// Los botones redondos de iOS 26 detrás de la fila, en la parte que dejó
/// ver ([revealed] px desde el borde).
class _CupertinoActions extends StatelessWidget {
  final List<GlassSwipeAction> actions;
  final bool leading;
  final double revealed;
  final double full;
  final ValueChanged<GlassSwipeAction> onPressed;
  final bool enabled;

  const _CupertinoActions({
    required this.actions,
    required this.leading,
    required this.revealed,
    required this.full,
    required this.onPressed,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // El borde de donde salen: el izquierdo para las del principio en LTR.
    final fromLeft = leading != rtl;
    final labelColor = context.glassColors.secondaryForeground;
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight;
        final width = c.maxWidth;
        // Con nombre debajo si cabe un círculo de al menos 36 pt; si no,
        // solo el círculo (el nombre sigue para VoiceOver).
        const labelRoom =
            GlassSwipeActionsState._labelGap +
            GlassSwipeActionsState._labelHeight +
            8;
        final withLabels = h - labelRoom >= 36;
        final circle = withLabels
            ? math.min(GlassSwipeActionsState._maxCircle, h - labelRoom)
            : math.min(
                GlassSwipeActionsState._maxCircle,
                math.max(28.0, h - 12),
              );
        final blockH = withLabels
            ? circle +
                  GlassSwipeActionsState._labelGap +
                  GlassSwipeActionsState._labelHeight
            : circle;
        final top = (h - blockH) / 2;
        final n = actions.length;
        // Cada botón tiene su parte de lo que se ve; crece hasta su ancho.
        final room = math.max(0.0, revealed - GlassSwipeActionsState._edge);
        final slot = room / n;
        final grow = (slot / GlassSwipeActionsState._slot).clamp(0.0, 1.0);
        final children = <Widget>[];
        // Del más adentro al borde, así el del borde (y su pastilla) va
        // encima.
        for (var i = n - 1; i >= 0; i--) {
          final a = actions[i];
          final first = i == 0;
          final f = first ? full : 0.0;
          final fade = first ? 1.0 : (1 - full);
          final d = circle * (0.35 + 0.65 * grow);
          // Centro del espacio del botón, contado desde el borde.
          final center = GlassSwipeActionsState._edge / 2 + slot * (i + 0.5);
          final outerGap =
              (center - d / 2) * (1 - f) + GlassSwipeActionsState._edge * f;
          final pillW = math.max(
            d,
            revealed - 2 * GlassSwipeActionsState._edge,
          );
          final w = d + (pillW - d) * f;
          final fromEdge = outerGap.clamp(0.0, width);
          final circleTop = top + (circle - d) / 2;
          final fill = _fill(context, a, material: false);
          final ink = _ink(context, a);
          final button = Semantics(
            excludeSemantics: true,
            child: GestureDetector(
              key: a.key,
              behavior: HitTestBehavior.opaque,
              onTap: enabled ? () => onPressed(a) : null,
              child: SizedBox(
                width: w,
                height: d,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(d / 2),
                  ),
                  child: Align(
                    // El ícono va del lado de la fila (adentro) en la
                    // pastilla.
                    alignment: fromLeft
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: SizedBox(
                      width: d,
                      child: Icon(a.icon, color: ink, size: d * 0.46),
                    ),
                  ),
                ),
              ),
            ),
          );
          children.add(
            Positioned(
              top: circleTop,
              left: fromLeft ? fromEdge : null,
              right: fromLeft ? null : fromEdge,
              child: Opacity(opacity: fade.clamp(0.0, 1.0), child: button),
            ),
          );
          if (withLabels) {
            final labelOpacity = (grow * (1 - full)).clamp(0.0, 1.0);
            final labelW = GlassSwipeActionsState._slot;
            final labelEdge = center - labelW / 2;
            children.add(
              Positioned(
                top: top + circle + GlassSwipeActionsState._labelGap,
                left: fromLeft ? labelEdge : null,
                right: fromLeft ? null : labelEdge,
                width: labelW,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Opacity(
                      opacity: labelOpacity,
                      child: Text(
                        a.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: labelColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
        }
        return ClipRect(child: Stack(children: children));
      },
    );
  }
}

/// El fondo de Material: el color de la acción con su ícono y su nombre en
/// el borde; el ícono crece al pasar el umbral.
class _MaterialBackground extends StatelessWidget {
  final GlassSwipeAction action;
  final bool leading;
  final bool armed;

  const _MaterialBackground({
    required this.action,
    required this.leading,
    required this.armed,
  });

  @override
  Widget build(BuildContext context) {
    final ink = _ink(context, action);
    return Container(
      key: action.key,
      color: _fill(context, action, material: true),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      alignment: leading
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: armed ? 1.2 : 1,
            duration: const Duration(milliseconds: 150),
            child: Icon(
              action.materialIcon ?? action.icon,
              color: ink,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            action.label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}
