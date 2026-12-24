import 'dart:math' as math;
import 'dart:ui';

/// El puente de «metaball» entre dos círculos: la forma de gota que une dos
/// vidrios cercanos mientras se separan, para el respaldo en Flutter del
/// morph de `GlassEffectContainer`.
///
/// Es el método clásico de Hiroyuki Sato (el «metaball» de Paper.js): de
/// cada círculo salen dos puntos en un ángulo que se abre según la
/// distancia, y dos curvas de Bézier los unen con tangentes que siguen al
/// borde. Rellenado junto con los dos círculos da una sola forma con un
/// cuello que se estira y se corta. Es un `Path`, así que se dibuja igual en
/// Impeller y en Skia, sin shaders.
///
/// Devuelve null cuando no hay puente: un círculo dentro del otro, o más
/// lejos que [maxDistance] (por defecto, `r1 + r2 * 2.5`).
///
/// [spread] (0 a 1) es cuánto se abre el cuello; [handle], el largo de las
/// tangentes.
Path? liquidBridge(
  Offset c1,
  double r1,
  Offset c2,
  double r2, {
  double spread = 0.5,
  double handle = 2.4,
  double? maxDistance,
}) {
  final d = (c2 - c1).distance;
  final max = maxDistance ?? r1 + r2 * 2.5;
  if (r1 <= 0 || r2 <= 0 || d > max || d <= (r1 - r2).abs()) return null;

  var u1 = 0.0;
  var u2 = 0.0;
  if (d < r1 + r2) {
    // Los círculos se solapan: el cuello sale de donde se cruzan.
    u1 = math.acos(
      ((r1 * r1 + d * d - r2 * r2) / (2 * r1 * d)).clamp(-1.0, 1.0),
    );
    u2 = math.acos(
      ((r2 * r2 + d * d - r1 * r1) / (2 * r2 * d)).clamp(-1.0, 1.0),
    );
  }
  final between = math.atan2(c2.dy - c1.dy, c2.dx - c1.dx);
  final maxSpread = math.acos(((r1 - r2) / d).clamp(-1.0, 1.0));

  final a1 = between + u1 + (maxSpread - u1) * spread;
  final a2 = between - u1 - (maxSpread - u1) * spread;
  final a3 = between + math.pi - u2 - (math.pi - u2 - maxSpread) * spread;
  final a4 = between - math.pi + u2 + (math.pi - u2 - maxSpread) * spread;

  Offset polar(Offset c, double a, double r) =>
      c + Offset(math.cos(a) * r, math.sin(a) * r);

  final p1 = polar(c1, a1, r1);
  final p2 = polar(c1, a2, r1);
  final p3 = polar(c2, a3, r2);
  final p4 = polar(c2, a4, r2);

  final total = r1 + r2;
  final d2 =
      math.min(spread * handle, (p1 - p3).distance / total) *
      math.min(1.0, d * 2 / total);
  final h1r = r1 * d2;
  final h2r = r2 * d2;

  final h1 = polar(p1, a1 - math.pi / 2, h1r);
  final h2 = polar(p2, a2 + math.pi / 2, h1r);
  final h3 = polar(p3, a3 + math.pi / 2, h2r);
  final h4 = polar(p4, a4 - math.pi / 2, h2r);

  return Path()
    ..moveTo(p1.dx, p1.dy)
    ..cubicTo(h1.dx, h1.dy, h3.dx, h3.dy, p3.dx, p3.dy)
    ..lineTo(p4.dx, p4.dy)
    ..cubicTo(h4.dx, h4.dy, h2.dx, h2.dy, p2.dx, p2.dy)
    ..close();
}
