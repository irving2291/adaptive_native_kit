import 'package:flutter/material.dart';

/// Builds the fallback (pre‑iOS 26 / Android) round icon button, so an app
/// can keep its own look. See [LiquidGlassThemeData.iconButtonFallbackBuilder].
typedef GlassIconButtonFallbackBuilder =
    Widget Function(BuildContext context, GlassIconButtonFallback button);

/// Builds the fallback search field. See
/// [LiquidGlassThemeData.searchFieldFallbackBuilder].
typedef GlassSearchFieldFallbackBuilder =
    Widget Function(BuildContext context, GlassSearchFieldFallback field);

/// What a fallback round icon button needs to draw itself.
@immutable
class GlassIconButtonFallback {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final int? badge;
  final double size;
  final Color? iconColor;

  const GlassIconButtonFallback({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.size,
    this.badge,
    this.iconColor,
  });
}

/// What a search field needs to draw itself.
@immutable
class GlassSearchFieldFallback {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// True on iOS 26+: draw it as a capsule, like the system's field.
  final bool capsule;

  const GlassSearchFieldFallback({
    required this.controller,
    required this.hint,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.capsule = false,
  });
}

/// Colors and hooks of the Liquid Glass kit.
///
/// The native glass (iOS 26+) takes most of its look from the system; these
/// values tint the prominent buttons, the badges and the native menu icons,
/// and paint the fallback widgets used before iOS 26 and on Android. Every
/// value is optional: a null one comes from the app's [ColorScheme].
///
/// Give it to the widgets either as a [ThemeData] extension
/// (`ThemeData(extensions: [LiquidGlassThemeData(...)])`, so every route and
/// test that uses the app's theme gets it) or with a [LiquidGlassTheme]
/// widget, which wins over the extension.
@immutable
class LiquidGlassThemeData extends ThemeExtension<LiquidGlassThemeData> {
  /// The tint of prominent glass (the screen's main action) and of the
  /// selected tab in the fallback bar.
  final Color? accentColor;

  /// The accent as text or icon on a plain background (often a darker shade
  /// of [accentColor], for contrast).
  final Color? accentInkColor;

  /// Text and icons on top of [accentColor].
  final Color? onAccentColor;

  /// The badge bubble (unread counts).
  final Color? badgeColor;

  /// Destructive menu items in the fallback menus.
  final Color? destructiveColor;

  /// Main text and icons of the fallback widgets.
  final Color? foregroundColor;

  /// Secondary icons (bar buttons) of the fallback widgets.
  final Color? secondaryForegroundColor;

  /// Muted icons and labels (unselected tabs).
  final Color? mutedForegroundColor;

  /// The fallback bar background (tab bar, top bar).
  final Color? barColor;

  /// The page background (sheets, large title list).
  final Color? backgroundColor;

  /// Hairlines in the fallback widgets.
  final Color? separatorColor;

  /// The selected pill behind a fallback tab.
  final Color? selectedIndicatorColor;

  /// The fallback floating button (e.g. "scroll to bottom").
  final Color? floatingButtonColor;

  /// The color of the icons in native menus (null: the system's).
  final Color? menuIconColor;

  /// From this width on the layout is "wide" (tablet): no large titles,
  /// sidebar instead of tab bar. Defaults to 840 (Material's expanded).
  final double wideLayoutMinWidth;

  /// Draws the fallback [GlassIconButton]; null uses a plain round button.
  final GlassIconButtonFallbackBuilder? iconButtonFallbackBuilder;

  /// Draws [GlassSearchField] (on every platform: the field is never glass,
  /// only a capsule on iOS 26+); null uses a `CupertinoSearchTextField`.
  final GlassSearchFieldFallbackBuilder? searchFieldFallbackBuilder;

  /// The fallback glow and bounce when a glass control is touched
  /// (`GlassPressEffect`, the stand-in for iOS 26's interactive glass before
  /// iOS 26 and on Android). True by default; false turns it off everywhere.
  final bool pressEffect;

  const LiquidGlassThemeData({
    this.accentColor,
    this.accentInkColor,
    this.onAccentColor,
    this.badgeColor,
    this.destructiveColor,
    this.foregroundColor,
    this.secondaryForegroundColor,
    this.mutedForegroundColor,
    this.barColor,
    this.backgroundColor,
    this.separatorColor,
    this.selectedIndicatorColor,
    this.floatingButtonColor,
    this.menuIconColor,
    this.wideLayoutMinWidth = 840,
    this.iconButtonFallbackBuilder,
    this.searchFieldFallbackBuilder,
    this.pressEffect = true,
  });

  @override
  LiquidGlassThemeData copyWith({
    Color? accentColor,
    Color? accentInkColor,
    Color? onAccentColor,
    Color? badgeColor,
    Color? destructiveColor,
    Color? foregroundColor,
    Color? secondaryForegroundColor,
    Color? mutedForegroundColor,
    Color? barColor,
    Color? backgroundColor,
    Color? separatorColor,
    Color? selectedIndicatorColor,
    Color? floatingButtonColor,
    Color? menuIconColor,
    double? wideLayoutMinWidth,
    GlassIconButtonFallbackBuilder? iconButtonFallbackBuilder,
    GlassSearchFieldFallbackBuilder? searchFieldFallbackBuilder,
    bool? pressEffect,
  }) => LiquidGlassThemeData(
    accentColor: accentColor ?? this.accentColor,
    accentInkColor: accentInkColor ?? this.accentInkColor,
    onAccentColor: onAccentColor ?? this.onAccentColor,
    badgeColor: badgeColor ?? this.badgeColor,
    destructiveColor: destructiveColor ?? this.destructiveColor,
    foregroundColor: foregroundColor ?? this.foregroundColor,
    secondaryForegroundColor:
        secondaryForegroundColor ?? this.secondaryForegroundColor,
    mutedForegroundColor: mutedForegroundColor ?? this.mutedForegroundColor,
    barColor: barColor ?? this.barColor,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    separatorColor: separatorColor ?? this.separatorColor,
    selectedIndicatorColor:
        selectedIndicatorColor ?? this.selectedIndicatorColor,
    floatingButtonColor: floatingButtonColor ?? this.floatingButtonColor,
    menuIconColor: menuIconColor ?? this.menuIconColor,
    wideLayoutMinWidth: wideLayoutMinWidth ?? this.wideLayoutMinWidth,
    iconButtonFallbackBuilder:
        iconButtonFallbackBuilder ?? this.iconButtonFallbackBuilder,
    searchFieldFallbackBuilder:
        searchFieldFallbackBuilder ?? this.searchFieldFallbackBuilder,
    pressEffect: pressEffect ?? this.pressEffect,
  );

  @override
  LiquidGlassThemeData lerp(
    covariant ThemeExtension<LiquidGlassThemeData>? other,
    double t,
  ) {
    if (other is! LiquidGlassThemeData) return this;
    Color? c(Color? a, Color? b) => Color.lerp(a, b, t);
    final near = t < 0.5 ? this : other;
    return LiquidGlassThemeData(
      accentColor: c(accentColor, other.accentColor),
      accentInkColor: c(accentInkColor, other.accentInkColor),
      onAccentColor: c(onAccentColor, other.onAccentColor),
      badgeColor: c(badgeColor, other.badgeColor),
      destructiveColor: c(destructiveColor, other.destructiveColor),
      foregroundColor: c(foregroundColor, other.foregroundColor),
      secondaryForegroundColor: c(
        secondaryForegroundColor,
        other.secondaryForegroundColor,
      ),
      mutedForegroundColor: c(mutedForegroundColor, other.mutedForegroundColor),
      barColor: c(barColor, other.barColor),
      backgroundColor: c(backgroundColor, other.backgroundColor),
      separatorColor: c(separatorColor, other.separatorColor),
      selectedIndicatorColor: c(
        selectedIndicatorColor,
        other.selectedIndicatorColor,
      ),
      floatingButtonColor: c(floatingButtonColor, other.floatingButtonColor),
      menuIconColor: c(menuIconColor, other.menuIconColor),
      wideLayoutMinWidth: near.wideLayoutMinWidth,
      iconButtonFallbackBuilder: near.iconButtonFallbackBuilder,
      searchFieldFallbackBuilder: near.searchFieldFallbackBuilder,
      pressEffect: near.pressEffect,
    );
  }
}

/// The resolved colors: every value of [LiquidGlassThemeData] filled in from
/// the [ColorScheme] when the app left it null.
@immutable
class GlassColors {
  final Color accent;
  final Color accentInk;
  final Color onAccent;
  final Color badge;
  final Color destructive;
  final Color foreground;
  final Color secondaryForeground;
  final Color mutedForeground;
  final Color bar;
  final Color background;
  final Color separator;
  final Color selectedIndicator;
  final Color floatingButton;
  final Color? menuIcon;

  const GlassColors({
    required this.accent,
    required this.accentInk,
    required this.onAccent,
    required this.badge,
    required this.destructive,
    required this.foreground,
    required this.secondaryForeground,
    required this.mutedForeground,
    required this.bar,
    required this.background,
    required this.separator,
    required this.selectedIndicator,
    required this.floatingButton,
    this.menuIcon,
  });
}

/// Provides [LiquidGlassThemeData] to the glass widgets below it.
///
/// Put it above the app's pages (for instance in `MaterialApp.builder`), or
/// add the data to the [ThemeData] as an extension instead. Without either,
/// every widget uses the defaults from the [ColorScheme].
class LiquidGlassTheme extends InheritedWidget {
  final LiquidGlassThemeData data;

  const LiquidGlassTheme({super.key, required this.data, required super.child});

  static const _fallback = LiquidGlassThemeData();

  /// The nearest [LiquidGlassTheme], else the [ThemeData] extension, else
  /// the defaults.
  static LiquidGlassThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LiquidGlassTheme>()?.data ??
      Theme.of(context).extension<LiquidGlassThemeData>() ??
      _fallback;

  /// The resolved colors for [context].
  static GlassColors colorsOf(BuildContext context) {
    final d = of(context);
    final s = Theme.of(context).colorScheme;
    return GlassColors(
      accent: d.accentColor ?? s.primary,
      accentInk: d.accentInkColor ?? d.accentColor ?? s.primary,
      onAccent: d.onAccentColor ?? s.onPrimary,
      badge: d.badgeColor ?? s.error,
      destructive: d.destructiveColor ?? s.error,
      foreground: d.foregroundColor ?? s.onSurface,
      secondaryForeground: d.secondaryForegroundColor ?? s.onSurfaceVariant,
      mutedForeground:
          d.mutedForegroundColor ?? s.onSurfaceVariant.withValues(alpha: 0.7),
      bar: d.barColor ?? s.surfaceContainer,
      background: d.backgroundColor ?? s.surface,
      separator: d.separatorColor ?? s.outlineVariant,
      selectedIndicator: d.selectedIndicatorColor ?? s.secondaryContainer,
      floatingButton: d.floatingButtonColor ?? s.surfaceContainerHighest,
      menuIcon: d.menuIconColor,
    );
  }

  /// Whether [context] is in the wide (tablet) layout.
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= of(context).wideLayoutMinWidth;

  @override
  bool updateShouldNotify(LiquidGlassTheme oldWidget) => data != oldWidget.data;
}

/// Shorthand: `context.glassColors`.
extension GlassColorsContext on BuildContext {
  GlassColors get glassColors => LiquidGlassTheme.colorsOf(this);
}
