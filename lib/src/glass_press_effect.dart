import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import 'glass_support.dart';
import 'glass_theme.dart';

/// El brillo y el rebote del vidrio al tocarlo, dibujados en Flutter: el
/// respaldo de `Glass.interactive()` para iOS anterior a 26 y Android.
///
/// En iOS 26 el vidrio interactivo (`glassEffect(.regular.interactive())`
/// en SwiftUI, `UIGlassEffect.isInteractive` en UIKit, y los `UIButton`
/// con `.glass()`) crece un poco bajo el dedo, se ilumina desde el punto
/// tocado y al soltar vuelve a su tamaño con un resorte. Este widget lo
/// imita:
///
/// - **Rebote**: al apoyar el dedo [child] crece hasta [scale] con un
///   resorte, y al soltar vuelve a 1 con un resorte poco amortiguado
///   (se pasa un poco y se asienta), como el del sistema.
/// - **Brillo**: un resplandor radial de [glowColor] que nace en el punto
///   tocado y lo sigue mientras el dedo se mueve, recortado a [shape].
///
/// No compite por el toque: escucha los punteros con un `Listener`, así
/// que el botón de dentro ([child]) sigue recibiendo su `onPressed` igual.
/// Con «Reducir movimiento» (`MediaQuery.disableAnimations`) no crece,
/// solo brilla. Si el tema lo apaga
/// ([LiquidGlassThemeData.pressEffect] en false) devuelve [child] sin más.
///
/// Las piezas del kit ya lo llevan en su respaldo; sirve también para un
/// control propio de la app que deba sentirse como el vidrio.
///
/// https://developer.apple.com/documentation/swiftui/glass/interactive(_:)
/// https://developer.apple.com/documentation/uikit/uiglasseffect/isinteractive
class GlassPressEffect extends StatefulWidget {
  final Widget child;

  /// La forma del brillo (el recorte). Por defecto, una cápsula.
  final ShapeBorder shape;

  /// Cuánto crece al apoyar el dedo (1: no crece).
  final double scale;

  /// Si dibuja el brillo bajo el dedo.
  final bool glow;

  /// El color del brillo (nulo: blanco suave en oscuro y en claro).
  final Color? glowColor;

  /// Sin efecto (por ejemplo, un botón desactivado).
  final bool enabled;

  const GlassPressEffect({
    super.key,
    required this.child,
    this.shape = const StadiumBorder(),
    this.scale = 1.08,
    this.glow = true,
    this.glowColor,
    this.enabled = true,
  });

  /// El resorte de ida (apoyar): rápido y sin pasarse.
  static const SpringDescription pressSpring = SpringDescription(
    mass: 1,
    stiffness: 900,
    damping: 60,
  );

  /// El resorte de vuelta (soltar): poco amortiguado, se pasa y se asienta.
  static const SpringDescription releaseSpring = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 16,
  );

  @override
  State<GlassPressEffect> createState() => _GlassPressEffectState();
}

class _GlassPressEffectState extends State<GlassPressEffect>
    with TickerProviderStateMixin {
  // 0 suelto, 1 apretado; sin límites, para que el resorte se pase.
  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    reverseDuration: const Duration(milliseconds: 420),
  );
  final ValueNotifier<Offset?> _point = ValueNotifier(null);
  int _pointers = 0;

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _down(PointerDownEvent e) {
    _pointers++;
    _point.value = e.localPosition;
    if (!_reduceMotion) {
      _press.animateWith(
        SpringSimulation(
          GlassPressEffect.pressSpring,
          _press.value,
          1,
          _press.velocity,
        ),
      );
    }
    _glow.forward();
  }

  void _move(PointerMoveEvent e) => _point.value = e.localPosition;

  void _up(PointerEvent e) {
    _pointers = (_pointers - 1).clamp(0, 1 << 20);
    if (_pointers > 0) return;
    if (!_reduceMotion) {
      _press.animateWith(
        SpringSimulation(
          GlassPressEffect.releaseSpring,
          _press.value,
          0,
          _press.velocity,
        ),
      );
    }
    _glow.reverse();
  }

  @override
  void dispose() {
    _press.dispose();
    _glow.dispose();
    _point.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.enabled && LiquidGlassTheme.of(context).pressEffect;
    if (!on) return widget.child;
    final brightness = MediaQuery.maybePlatformBrightnessOf(context);
    final glowColor =
        widget.glowColor ??
        (brightness == Brightness.dark
            ? const Color(0x47FFFFFF)
            : const Color(0x66FFFFFF));
    Widget child = widget.child;
    if (widget.glow) {
      child = CustomPaint(
        foregroundPainter: _GlowPainter(
          point: _point,
          glow: _glow,
          shape: widget.shape,
          color: glowColor,
          textDirection: Directionality.maybeOf(context),
        ),
        child: child,
      );
    }
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: AnimatedBuilder(
        animation: _press,
        builder: (context, child) => Transform.scale(
          scale: 1 + (widget.scale - 1) * _press.value,
          child: child,
        ),
        child: child,
      ),
    );
  }
}

/// El resplandor radial bajo el dedo, recortado a la forma del botón.
class _GlowPainter extends CustomPainter {
  final ValueNotifier<Offset?> point;
  final Animation<double> glow;
  final ShapeBorder shape;
  final Color color;
  final TextDirection? textDirection;

  _GlowPainter({
    required this.point,
    required this.glow,
    required this.shape,
    required this.color,
    required this.textDirection,
  }) : super(repaint: Listenable.merge([point, glow]));

  @override
  void paint(Canvas canvas, Size size) {
    final t = glow.value;
    final p = point.value;
    if (t <= 0 || p == null) return;
    final rect = Offset.zero & size;
    final radius = size.shortestSide * 0.9 + 24;
    canvas.save();
    canvas.clipPath(shape.getOuterPath(rect, textDirection: textDirection));
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: color.a * t),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: p, radius: radius)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.shape != shape || old.color != color || old.point != point;
}

/// El [GlassPressEffect] de los respaldos de los botones del kit: en
/// Android solo el rebote, porque la onda de Material (que nace donde toca
/// el dedo) ya hace de brillo; antes de iOS 26, rebote y brillo.
Widget glassPressFallback(
  BuildContext context,
  Widget child, {
  ShapeBorder shape = const CircleBorder(),
  bool enabled = true,
  double scale = 1.1,
}) => GlassPressEffect(
  shape: shape,
  glow: !GlassSupport.usesMaterial(context),
  enabled: enabled,
  scale: scale,
  child: child,
);
