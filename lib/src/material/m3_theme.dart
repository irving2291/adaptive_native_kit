import 'package:flutter/material.dart';

/// Lo que el kit no puede sacar del `ColorScheme` ni del `TextTheme`: los
/// cortes de ancho de las clases de ventana y algunos colores de marca.
///
/// Se pone como extensión del tema (`ThemeData.extensions`) o con un
/// [MaterialExpressiveTheme] encima, igual que `LiquidGlassThemeData`.
@immutable
class MaterialExpressiveThemeData
    extends ThemeExtension<MaterialExpressiveThemeData> {
  /// Desde qué ancho la ventana es *medium* (rail en vez de barra abajo).
  final double mediumMinWidth;

  /// Desde qué ancho la ventana es *expanded* (lista y detalle).
  final double expandedMinWidth;

  /// Desde qué ancho la ventana es *large* (rail con nombres).
  final double largeMinWidth;

  /// Desde qué ancho la ventana es *extra-large*.
  final double extraLargeMinWidth;

  /// El globo de las pestañas y botones. Por defecto, `error`.
  final Color? badgeColor;
  final Color? onBadgeColor;

  /// El texto y el ícono de una opción destructiva. Por defecto, `error`.
  final Color? destructiveColor;

  /// El indicador de la pestaña elegida. Por defecto, `secondaryContainer`.
  final Color? indicatorColor;

  /// El ícono y el rótulo de la pestaña elegida. Por defecto, los de M3.
  final Color? selectedForegroundColor;

  /// La acción principal del compositor y los botones destacados. Por
  /// defecto, `primary` y `onPrimary`.
  final Color? accentColor;
  final Color? onAccentColor;

  const MaterialExpressiveThemeData({
    this.mediumMinWidth = 600,
    this.expandedMinWidth = 840,
    this.largeMinWidth = 1200,
    this.extraLargeMinWidth = 1600,
    this.badgeColor,
    this.onBadgeColor,
    this.destructiveColor,
    this.indicatorColor,
    this.selectedForegroundColor,
    this.accentColor,
    this.onAccentColor,
  });

  @override
  MaterialExpressiveThemeData copyWith({
    double? mediumMinWidth,
    double? expandedMinWidth,
    double? largeMinWidth,
    double? extraLargeMinWidth,
    Color? badgeColor,
    Color? onBadgeColor,
    Color? destructiveColor,
    Color? indicatorColor,
    Color? selectedForegroundColor,
    Color? accentColor,
    Color? onAccentColor,
  }) => MaterialExpressiveThemeData(
    mediumMinWidth: mediumMinWidth ?? this.mediumMinWidth,
    expandedMinWidth: expandedMinWidth ?? this.expandedMinWidth,
    largeMinWidth: largeMinWidth ?? this.largeMinWidth,
    extraLargeMinWidth: extraLargeMinWidth ?? this.extraLargeMinWidth,
    badgeColor: badgeColor ?? this.badgeColor,
    onBadgeColor: onBadgeColor ?? this.onBadgeColor,
    destructiveColor: destructiveColor ?? this.destructiveColor,
    indicatorColor: indicatorColor ?? this.indicatorColor,
    selectedForegroundColor:
        selectedForegroundColor ?? this.selectedForegroundColor,
    accentColor: accentColor ?? this.accentColor,
    onAccentColor: onAccentColor ?? this.onAccentColor,
  );

  @override
  MaterialExpressiveThemeData lerp(
    covariant ThemeExtension<MaterialExpressiveThemeData>? other,
    double t,
  ) {
    if (other is! MaterialExpressiveThemeData) return this;
    Color? c(Color? a, Color? b) => Color.lerp(a, b, t);
    final near = t < 0.5 ? this : other;
    return MaterialExpressiveThemeData(
      mediumMinWidth: near.mediumMinWidth,
      expandedMinWidth: near.expandedMinWidth,
      largeMinWidth: near.largeMinWidth,
      extraLargeMinWidth: near.extraLargeMinWidth,
      badgeColor: c(badgeColor, other.badgeColor),
      onBadgeColor: c(onBadgeColor, other.onBadgeColor),
      destructiveColor: c(destructiveColor, other.destructiveColor),
      indicatorColor: c(indicatorColor, other.indicatorColor),
      selectedForegroundColor: c(
        selectedForegroundColor,
        other.selectedForegroundColor,
      ),
      accentColor: c(accentColor, other.accentColor),
      onAccentColor: c(onAccentColor, other.onAccentColor),
    );
  }
}

/// Los colores ya resueltos de [MaterialExpressiveThemeData]: lo que la app
/// dio, o el rol del `ColorScheme`.
@immutable
class M3Colors {
  final Color badge;
  final Color onBadge;
  final Color destructive;
  final Color indicator;
  final Color? selectedForeground;
  final Color accent;
  final Color onAccent;

  const M3Colors({
    required this.badge,
    required this.onBadge,
    required this.destructive,
    required this.indicator,
    required this.selectedForeground,
    required this.accent,
    required this.onAccent,
  });
}

/// Pone un [MaterialExpressiveThemeData] para lo de abajo. Gana sobre la
/// extensión del tema.
class MaterialExpressiveTheme extends InheritedWidget {
  final MaterialExpressiveThemeData data;

  const MaterialExpressiveTheme({
    super.key,
    required this.data,
    required super.child,
  });

  static const _fallback = MaterialExpressiveThemeData();

  static MaterialExpressiveThemeData of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<MaterialExpressiveTheme>()
          ?.data ??
      Theme.of(context).extension<MaterialExpressiveThemeData>() ??
      _fallback;

  static M3Colors colorsOf(BuildContext context) {
    final d = of(context);
    final s = Theme.of(context).colorScheme;
    return M3Colors(
      badge: d.badgeColor ?? s.error,
      onBadge: d.onBadgeColor ?? s.onError,
      destructive: d.destructiveColor ?? s.error,
      indicator: d.indicatorColor ?? s.secondaryContainer,
      selectedForeground: d.selectedForegroundColor,
      accent: d.accentColor ?? s.primary,
      onAccent: d.onAccentColor ?? s.onPrimary,
    );
  }

  @override
  bool updateShouldNotify(MaterialExpressiveTheme oldWidget) =>
      data != oldWidget.data;
}

extension M3ColorsContext on BuildContext {
  /// Los colores del kit para esta pantalla.
  M3Colors get m3Colors => MaterialExpressiveTheme.colorsOf(this);
}

/// El tema de Material 3 a partir de un color de marca.
abstract final class M3Theme {
  /// El `ColorScheme` completo (todos los roles tonales: `surfaceContainer*`,
  /// `primaryContainer`, `outlineVariant`…) generado desde [seed], con lo
  /// que la marca necesita conservar encima ([brand]).
  ///
  /// ```dart
  /// M3Theme.colorScheme(
  ///   seed: const Color(0xFF00A884),
  ///   brightness: Brightness.light,
  ///   brand: (s) => s.copyWith(primary: const Color(0xFF00A884)),
  /// )
  /// ```
  static ColorScheme colorScheme({
    required Color seed,
    required Brightness brightness,
    DynamicSchemeVariant variant = DynamicSchemeVariant.tonalSpot,
    ColorScheme Function(ColorScheme generated)? brand,
  }) {
    final generated = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: variant,
    );
    return brand == null ? generated : brand(generated);
  }

  /// La escala tipográfica de Material 3 (display, headline, title, body y
  /// label, en L/M/S) con los colores de [scheme].
  static TextTheme textTheme(
    ColorScheme scheme, {
    TargetPlatform platform = TargetPlatform.android,
  }) {
    final typography = Typography.material2021(
      platform: platform,
      colorScheme: scheme,
    );
    final base = scheme.brightness == Brightness.dark
        ? typography.white
        : typography.black;
    return base
        .merge(typography.englishLike)
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
  }
}

extension M3TextStyleEmphasis on TextStyle {
  /// La variante *Emphasized* de Material 3 Expressive: el mismo tamaño,
  /// un peso más.
  TextStyle get emphasized {
    final w = fontWeight ?? FontWeight.w400;
    final next =
        FontWeight.values[(FontWeight.values.indexOf(w) + 2).clamp(
          0,
          FontWeight.values.length - 1,
        )];
    return copyWith(fontWeight: next);
  }
}

/// Los resortes de Material 3 Expressive: *spatial* para lo que se mueve o
/// cambia de tamaño (con rebote en el esquema expresivo) y *effects* para
/// color y opacidad (sin rebote).
abstract final class M3Motion {
  static final SpringDescription spatialFast =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 800, ratio: 0.6);
  static final SpringDescription spatial = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 380,
    ratio: 0.8,
  );
  static final SpringDescription spatialSlow =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 200, ratio: 0.8);
  static final SpringDescription effectsFast =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 3800, ratio: 1);
  static final SpringDescription effects = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 1600,
    ratio: 1,
  );
  static final SpringDescription effectsSlow =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 800, ratio: 1);
}

/// Medidas de Material 3 que usan varias piezas.
abstract final class M3Metrics {
  /// El área táctil mínima.
  static const double minTouchTarget = 48;

  /// Las esquinas de arriba de una hoja de abajo.
  static const double sheetCornerRadius = 28;
}
