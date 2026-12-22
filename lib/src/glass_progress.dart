import 'dart:math' as math;

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'glass_support.dart';
import 'glass_theme.dart';

// ---------------------------------------------------------------------------
// Barra de progreso
// ---------------------------------------------------------------------------

/// Cuánto falta de una tarea de duración conocida (determinada).
///
/// En iOS (todas las versiones) es la barra de `UIProgressView`, dibujada en
/// Flutter con sus medidas: un carril de 4 pt con extremos redondos, gris de
/// relleno del sistema, que se llena del acento desde el borde de inicio y
/// anima cada cambio. No es una vista nativa a propósito: la barra no lleva
/// vidrio y suele ir dentro de listas y tarjetas, donde una platform view por
/// fila sale cara. En Android, el `LinearProgressIndicator` de Material 3.
///
/// Con [value] null (tarea de duración desconocida) iOS no tiene barra:
/// se muestra la ruedita ([GlassActivityIndicator]), como hace UIKit; en
/// Android, la barra indeterminada.
///
/// HIG: «When possible, use a determinate progress indicator» y no cambiar
/// de barra a círculo a mitad de la tarea.
///
/// https://developer.apple.com/design/human-interface-guidelines/progress-indicators
/// https://developer.apple.com/documentation/uikit/uiprogressview
/// https://m3.material.io/components/progress-indicators/overview
class GlassProgressBar extends StatelessWidget {
  /// De 0 a 1; null: indeterminado.
  final double? value;

  /// El color de lo hecho (null: el acento).
  final Color? color;

  /// El color del carril (null: el gris de relleno del sistema).
  final Color? trackColor;

  /// El grosor del carril.
  final double height;

  /// Lo que lee VoiceOver antes del porcentaje («Subiendo, 40 %»).
  final String? semanticLabel;

  const GlassProgressBar({
    super.key,
    required this.value,
    this.color,
    this.trackColor,
    this.height = 4,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final v = value?.clamp(0.0, 1.0);
    final tint = color ?? context.glassColors.accent;
    if (GlassSupport.usesMaterial(context)) {
      return LinearProgressIndicator(
        value: v,
        color: color,
        backgroundColor: trackColor,
        minHeight: height,
        borderRadius: BorderRadius.circular(height / 2),
        semanticsLabel: semanticLabel,
        semanticsValue: v == null ? null : '${(v * 100).round()}%',
      );
    }
    if (v == null) {
      return Center(child: GlassActivityIndicator(color: color));
    }
    final track = trackColor ?? CupertinoColors.systemFill.resolveFrom(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: semanticLabel,
      value: '${(v * 100).round()}%',
      child: SizedBox(
        height: height,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: v),
          duration: reduce ? Duration.zero : const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          builder: (context, t, _) => CustomPaint(
            key: const Key('glass-progress-bar'),
            size: Size.infinite,
            painter: _BarPainter(
              fraction: t,
              color: tint,
              track: track,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  final double fraction;
  final Color color;
  final Color track;
  final bool rtl;

  _BarPainter({
    required this.fraction,
    required this.color,
    required this.track,
    required this.rtl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, r),
      Paint()..color = track,
    );
    if (fraction <= 0) return;
    final w = size.width * fraction;
    final left = rtl ? size.width - w : 0.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(left, 0, w, size.height), r),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.fraction != fraction ||
      old.color != color ||
      old.track != track ||
      old.rtl != rtl;
}

// ---------------------------------------------------------------------------
// Indicador de actividad
// ---------------------------------------------------------------------------

/// El tamaño de [GlassActivityIndicator], como `UIActivityIndicatorView`.
enum GlassActivitySize {
  /// `.medium`: 20 pt.
  medium,

  /// `.large`: 37 pt.
  large,
}

/// Algo que carga, de duración desconocida (la ruedita).
///
/// En iOS es la ruedita del sistema (`UIActivityIndicatorView`, 20 pt o
/// 37 pt), que Flutter dibuja igual (`CupertinoActivityIndicator`): no lleva
/// vidrio, así que no hace falta una vista nativa. En Android, el
/// `CircularProgressIndicator` de Material 3 del mismo tamaño.
///
/// https://developer.apple.com/documentation/uikit/uiactivityindicatorview
class GlassActivityIndicator extends StatelessWidget {
  final GlassActivitySize size;

  /// Null: gris del sistema en iOS y el acento en Android.
  final Color? color;
  final String? semanticLabel;

  const GlassActivityIndicator({
    super.key,
    this.size = GlassActivitySize.medium,
    this.color,
    this.semanticLabel,
  });

  /// El diámetro en pt.
  double get diameter => size == GlassActivitySize.large ? 37 : 20;

  @override
  Widget build(BuildContext context) {
    if (GlassSupport.usesMaterial(context)) {
      return SizedBox.square(
        dimension: diameter,
        child: CircularProgressIndicator(
          color: color ?? context.glassColors.accent,
          strokeWidth: size == GlassActivitySize.large ? 4 : 2.5,
          semanticsLabel: semanticLabel,
        ),
      );
    }
    return Semantics(
      label: semanticLabel,
      child: CupertinoActivityIndicator(radius: diameter / 2, color: color),
    );
  }
}

// ---------------------------------------------------------------------------
// Medidor
// ---------------------------------------------------------------------------

/// Cómo dibuja [GlassGauge] su valor (los estilos del `Gauge` de SwiftUI).
enum GlassGaugeStyle {
  /// Un anillo abierto con una marca en el valor, como un velocímetro
  /// (`.accessoryCircular`).
  circular,

  /// Un anillo que se llena hasta el valor (`.accessoryCircularCapacity`).
  circularCapacity,

  /// Una barra que se llena hasta el valor (`.linearCapacity`).
  linearCapacity,

  /// Una línea fina con una marca en el valor (`.accessoryLinear`).
  linear,
}

/// Un valor dentro de un rango, como nivel: almacenamiento, batería, una
/// meta.
///
/// En iOS 26+ es el `Gauge` de SwiftUI (`CNGauge`) en el estilo de [style],
/// con sus etiquetas ([label], [currentValueLabel], [minimumValueLabel] y
/// [maximumValueLabel]) donde el sistema las pone. Antes de iOS 26 y en
/// Android, una réplica en Flutter: el anillo de 3/4 o completo con el valor
/// adentro, o la barra con la etiqueta arriba y los extremos a los lados.
///
/// HIG: «Write succinct labels that describe the current value and both
/// endpoints of the range».
///
/// https://developer.apple.com/design/human-interface-guidelines/gauges
/// https://developer.apple.com/documentation/swiftui/gauge
class GlassGauge extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final GlassGaugeStyle style;
  final String? label;
  final String? currentValueLabel;
  final String? minimumValueLabel;
  final String? maximumValueLabel;

  /// Null: el acento.
  final Color? color;
  final String? semanticLabel;

  const GlassGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.style = GlassGaugeStyle.circularCapacity,
    this.label,
    this.currentValueLabel,
    this.minimumValueLabel,
    this.maximumValueLabel,
    this.color,
    this.semanticLabel,
  }) : assert(max > min);

  double get _fraction => ((value - min) / (max - min)).clamp(0.0, 1.0);

  /// El lado del anillo del respaldo (el del `Gauge` circular de SwiftUI).
  static const double ringSize = 58;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.glassColors.accent;
    if (GlassSupport.isNative(context)) {
      return CNGauge(
        value: value,
        min: min,
        max: max,
        style: switch (style) {
          GlassGaugeStyle.circular => CNGaugeStyle.circular,
          GlassGaugeStyle.circularCapacity => CNGaugeStyle.circularCapacity,
          GlassGaugeStyle.linearCapacity => CNGaugeStyle.capacity,
          GlassGaugeStyle.linear => CNGaugeStyle.linear,
        },
        tint: tint,
        label: label,
        currentValueLabel: currentValueLabel,
        minimumValueLabel: minimumValueLabel,
        maximumValueLabel: maximumValueLabel,
        semanticLabel: semanticLabel,
      );
    }
    final theme = Theme.of(context);
    final material = GlassSupport.usesMaterial(context);
    final track = material
        ? theme.colorScheme.surfaceContainerHighest
        : CupertinoColors.systemFill.resolveFrom(context);
    final small = theme.textTheme.labelSmall?.copyWith(
      color: material
          ? theme.colorScheme.onSurfaceVariant
          : CupertinoColors.secondaryLabel.resolveFrom(context),
    );
    final percent = '${(_fraction * 100).round()}%';
    final Widget body;
    switch (style) {
      case GlassGaugeStyle.circular:
      case GlassGaugeStyle.circularCapacity:
        final open = style == GlassGaugeStyle.circular;
        body = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: ringSize,
              child: CustomPaint(
                key: const Key('glass-gauge-ring'),
                painter: _RingPainter(
                  fraction: _fraction,
                  color: tint,
                  track: track,
                  open: open,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: FittedBox(
                      child: Text(
                        currentValueLabel ?? percent,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (open &&
                (minimumValueLabel != null || maximumValueLabel != null))
              SizedBox(
                width: ringSize,
                child: Row(
                  children: [
                    Text(minimumValueLabel ?? '', style: small),
                    const Spacer(),
                    Text(maximumValueLabel ?? '', style: small),
                  ],
                ),
              ),
            if (label != null) ...[
              const SizedBox(height: 4),
              Text(label!, style: small),
            ],
          ],
        );
      case GlassGaugeStyle.linearCapacity:
      case GlassGaugeStyle.linear:
        final thin = style == GlassGaugeStyle.linear;
        body = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label != null || currentValueLabel != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    if (label != null)
                      Expanded(
                        child: Text(label!, style: theme.textTheme.bodyMedium),
                      ),
                    if (currentValueLabel != null)
                      Text(currentValueLabel!, style: small),
                  ],
                ),
              ),
            Row(
              children: [
                if (minimumValueLabel != null) ...[
                  Text(minimumValueLabel!, style: small),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: SizedBox(
                    height: thin ? 12 : 6,
                    child: CustomPaint(
                      key: const Key('glass-gauge-line'),
                      painter: _LinePainter(
                        fraction: _fraction,
                        color: tint,
                        track: track,
                        marker: thin,
                        rtl: Directionality.of(context) == TextDirection.rtl,
                      ),
                    ),
                  ),
                ),
                if (maximumValueLabel != null) ...[
                  const SizedBox(width: 6),
                  Text(maximumValueLabel!, style: small),
                ],
              ],
            ),
          ],
        );
    }
    return Semantics(
      label: semanticLabel ?? label,
      value: currentValueLabel ?? percent,
      child: ExcludeSemantics(child: body),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double fraction;
  final Color color;
  final Color track;

  /// Abierto abajo (3/4 de vuelta) con una marca, o completo y lleno.
  final bool open;

  _RingPainter({
    required this.fraction,
    required this.color,
    required this.track,
    required this.open,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 6.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final start = open ? math.pi * 0.75 : -math.pi / 2;
    final sweep = open ? math.pi * 1.5 : math.pi * 2;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      base..color = open ? color.withValues(alpha: 0.35) : track,
    );
    if (open) {
      final a = start + sweep * fraction;
      final c =
          rect.center + Offset(math.cos(a), math.sin(a)) * (rect.width / 2);
      canvas.drawCircle(c, stroke / 2 + 1.5, Paint()..color = color);
      canvas.drawCircle(
        c,
        stroke / 2 - 0.5,
        Paint()..color = const Color(0xFFFFFFFF),
      );
    } else if (fraction > 0) {
      canvas.drawArc(rect, start, sweep * fraction, false, base..color = color);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction ||
      old.color != color ||
      old.track != track ||
      old.open != open;
}

class _LinePainter extends CustomPainter {
  final double fraction;
  final Color color;
  final Color track;
  final bool marker;
  final bool rtl;

  _LinePainter({
    required this.fraction,
    required this.color,
    required this.track,
    required this.marker,
    required this.rtl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final h = marker ? 4.0 : size.height;
    final top = (size.height - h) / 2;
    final r = Radius.circular(h / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, top, size.width, h), r),
      Paint()..color = marker ? color.withValues(alpha: 0.35) : track,
    );
    final x = size.width * (rtl ? 1 - fraction : fraction);
    if (marker) {
      final c = Offset(
        x.clamp(size.height / 2, size.width - size.height / 2),
        size.height / 2,
      );
      canvas.drawCircle(c, size.height / 2, Paint()..color = color);
      canvas.drawCircle(
        c,
        size.height / 2 - 2,
        Paint()..color = const Color(0xFFFFFFFF),
      );
    } else if (fraction > 0) {
      final w = size.width * fraction;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rtl ? size.width - w : 0, top, w, h),
          r,
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.fraction != fraction ||
      old.color != color ||
      old.track != track ||
      old.marker != marker ||
      old.rtl != rtl;
}
