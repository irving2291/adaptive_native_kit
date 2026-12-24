# API reference

Generated from the source of v0.13.0 (`lib/src/`). Constructor and function
signatures: `required` marks mandatory parameters; the rest are nullable or
have the default shown. Every name below is exported by
`package:adaptive_native_kit/adaptive_native_kit.dart`. The doc comments in
`lib/src/` (in Spanish) explain each parameter.

Regenerate after API changes: see "Keeping the guide in sync" in `AGENTS.md`.

## `glass_app_bar.dart`

- `GlassAppBar({title, subtitle, leadingItem, leading, automaticallyImplyLeading = true, items = const [], actions = const [], bottom, backgroundColor, edgeColor, titleSpacing, centerTitle})`
- `GlassAppBar.extendsBody(BuildContext context)`
- `GlassAppBar.contentTop(BuildContext context, {PreferredSizeWidget? bottom})`
- `GlassActionBarButton({required label, required onPressed, prominent = false, key})`
- `GlassActionBar({status, required actions, fallback})`

## `glass_bar_group.dart`

- `GlassMenuAction({required label, required sfSymbol, required icon, materialIcon})`
- `GlassBarItem({required icon, required sfSymbol, required tooltip, required onPressed, materialIcon, badge = 0, badgeColor, badgeTextColor, dot, key, menu, onSelected, sections, onSectionSelected, prominent = false})`
- `GlassBarGroup({required items})`
- `GlassBackButton({required fallbackIcon, onPressed, fallbackColor})`
- `GlassTopEdge({required color})`
- `GlassScrollEdgeEffect({required color, edge = GlassScrollEdge.top, hard = false, fallbackVisible = true})`

## `glass_buttons.dart`

- `GlassIconButton({required icon, materialIcon, required sfSymbol, required tooltip, required onPressed, badge, size = kGlassButtonSize, prominent = false, iconColor})`
- `GlassFloatingButton({required icon, materialIcon, required sfSymbol, required tooltip, required onPressed, badge = 0, size = kGlassButtonSize})`
- `GlassBarButton({required icon, materialIcon, required sfSymbol, required tooltip, required onPressed, badge = 0, prominent = false})`
- `GlassBarButton.gap(BuildContext context)`
- `GlassBarButton.trailing(BuildContext context)`
- `GlassButton({required label, required onPressed, style = GlassButtonStyle.glass, sfSymbol, icon, materialIcon, expand = false})`
- `GlassCloseButton({onPressed, tooltip})`
- `GlassBadge({count = 0, dot = false, child, color})`

## `glass_composer_bar.dart`

- `GlassComposerBar({required field, required actionIcon, required actionTooltip, required onAction, leadingIcon, leadingTooltip, onLeading, fieldTrailing, fieldColor, padding = const EdgeInsets.fromLTRB(6, 4, 6, 6)})`

## `glass_controls.dart`

- `GlassSwitch({required value, required onChanged, activeColor, semanticLabel})`
- `GlassConfirmAction({required label, required value, destructive = false, key})`
- `Future<T?> showGlassConfirmation<T>({required BuildContext context, required List<GlassConfirmAction<T>> actions, String? title, String? message, String? cancelLabel, BuildContext? anchor, Rect? anchorRect})`
- `Future<bool> showGlassConfirm({required BuildContext context, required String confirmLabel, String? title, String? message, String? cancelLabel, bool destructive = false, BuildContext? anchor, Rect? anchorRect})`
- `Rect? glassAnchorRect(BuildContext? context)`
- `GlassDatePicker({required value, required onChanged, firstDate, lastDate, mode = GlassDatePickerMode.date, semanticLabel})`
- `GlassDateRangeFields({required value, required onChanged, required startLabel, required endLabel, firstDate, lastDate, labelStyle, dividerColor})`
- `Future<DateTime?> showGlassDatePicker({required BuildContext context, required DateTime initial, DateTime? firstDate, DateTime? lastDate, BuildContext? anchor, String? doneLabel})`

## `glass_expanding_search.dart`

- `GlassSearchController({bool open = false})` (`isOpen`, `open()`, `close()`, `toggle()`)
- `GlassExpandingSearch({required placeholder, controller, searchController, onChanged, onSubmitted, onOpen, onClose, actions = const [], leading, searchTooltip, closeTooltip, focusNode, autofocus = true, clearOnClose = true, searchSfSymbol = 'magnifyingglass', searchIcon = CupertinoIcons.search, materialSearchIcon = Icons.search, closeIcon = CupertinoIcons.xmark, materialCloseIcon = Icons.close, height = kGlassButtonSize, gap = 10, color, iconColor, textStyle, placeholderStyle, cursorColor})`
- `GlassExpandingSearch.groupWidth(int actions, {double height = kGlassButtonSize})`

## `glass_large_title.dart`

- `GlassBarActions({required actions, required child})`
- `GlassLargeTitleList({required title, onRefresh, actions = const [], leading, compactTitleAlignment = GlassCompactTitleAlignment.auto, header, itemCount = 0, itemBuilder, padding = EdgeInsets.zero, placeholder, slivers, backgroundColor})`
- `GlassLargeTitleList.enabledFor(BuildContext context)`
- `GlassMinimizeOnScroll({required minimized, required onChanged, required child})`

## `glass_lists.dart`

- `GlassListSection({header, footer, required children, dividerInset})`
- `GlassListRow({required title, leading, subtitle, value, trailing, accessory = GlassListAccessory.none, onTap, destructive = false})`
- `GlassDisclosureGroup({required title, required children, leading, initiallyExpanded = false, onExpansionChanged})`

## `glass_menu.dart`

- `GlassMenuItem({required value, required label, required sfSymbol, required icon, materialIcon, destructive = false})`
- `GlassMenuSection({title, required items})`
- `GlassMenuButton({required icon, required sfSymbol, required tooltip, required sections, required onSelected, iconColor, prominent = false, materialIcon, enabled = true})`
- `GlassMenuButton.plain({required icon, required sfSymbol, required tooltip, required sections, required onSelected, iconColor, foregroundColor, materialIcon, size = kGlassButtonSize, iconSize = 21, enabled = true})`

## `glass_menu_group.dart`

- `GlassMenuGroup({required items, plain = false, size = kGlassButtonSize, iconSize = glyphSize, foregroundColor})`

## `glass_overlays.dart`

- `GlassAlertAction({required label, value, preferred = false, cancel = false, destructive = false, key})`
- `GlassAlertTextField({placeholder, initialText, obscureText = false})`
- `GlassAlertResult({value, textFields = const []})`
- `Future<GlassAlertResult<T>?> showGlassAlert<T>({required BuildContext context, required List<GlassAlertAction<T>> actions, String? title, String? message, List<GlassAlertTextField> textFields = const []})` (result: `.value`, `.textFields` as `List<String>`)
- `Future<T?> showGlassPopover<T>({required BuildContext context, required WidgetBuilder builder, BuildContext? anchor, Rect? anchorRect, double maxWidth = 320})`
- `GlassContextMenu({required sections, required onSelected, required child, showsPreview = true, previewBuilder, previewCornerRadius = 12, enabled = true})`

## `glass_pickers.dart`

- `GlassWheelPicker({required options, required value, required onChanged, label})`
- `GlassColorWell({required color, required onChanged, title, supportsAlpha = false, size = 28, semanticLabel})`
- `List<List<Color>> glassColorGrid()`
- `Future<Color?> showGlassColorGrid({required BuildContext context, required Color initial, String? title})`

## `glass_press_effect.dart`

- `GlassPressEffect({required child, shape = const StadiumBorder(), scale = 1.08, glow = true, glowColor, enabled = true})`

## `glass_progress.dart`

- `GlassProgressBar({required value, color, trackColor, height = 4, semanticLabel})`
- `GlassActivityIndicator({size = GlassActivitySize.medium, color, semanticLabel})`
- `GlassGauge({required value, min = 0, max = 1, style = GlassGaugeStyle.circularCapacity, label, currentValueLabel, minimumValueLabel, maximumValueLabel, color, semanticLabel})`

## `glass_search_field.dart`

- `GlassSearchField({required controller, required hint, onChanged, onSubmitted, focusNode})`

## `glass_select_menu.dart`

- `GlassSelectOption({required value, required label, sfSymbol, icon, materialIcon, enabled = true})`
- `GlassSelectSection({title, required options})`
- `GlassSelectMenu({required value, required sections, required onChanged, semanticLabel})`
- `GlassSelectMenu.options({required value, required List<GlassSelectOption<T>> options, required onChanged, semanticLabel})`

## `glass_sheet.dart`

- `GlassTextButton({required label, required onPressed, prominent = false})`
- `Future<T?> showGlassSheet<T>({required BuildContext context, required String title, required String doneLabel, required Widget Function(BuildContext context, ScrollController controller) builder, Widget? trailing, List<double> detents = const [GlassSheetMetrics.medium, GlassSheetMetrics.large]})`
- `Future<T?> showGlassModalSheet<T>({required BuildContext context, required WidgetBuilder builder, Color? color, bool useRootNavigator = false})`
- `GlassSheetBackground({required child, expansion = 0, color, fallbackRadius = GlassSheetMetrics.cornerRadius, fullRadius = GlassSheetMetrics.cornerRadius})`
- `GlassSheetBar({required title, required doneLabel, trailing})`
- `GlassSheetGrabber()`

## `glass_support.dart`

- `GlassSupport.isNative(BuildContext context)`
- `GlassSupport.usesMaterial(BuildContext context)`

## `glass_surface.dart`

- `GlassSurface({required child, radius, circle = false, tint, fallback})`
- `GlassBottomPanel({required child, required padding, required color, required borderColor})`

## `glass_swipe_actions.dart`

- `GlassSwipeAction({required icon, required label, required onPressed, materialIcon, color, foregroundColor, destructive = false, dismissesRow, confirm, key})`
- `GlassSwipeActions({required child, leadingActions = const [], trailingActions = const [], leadingFullSwipe = true, trailingFullSwipe = true, onDismissed, borderRadius, swipedRowColor, enabled = true})`

## `glass_tab_bar.dart`

- `GlassTabItem({required icon, required sfSymbol, required activeSfSymbol, required label, materialIcon, selectedMaterialIcon, badge = 0})`
- `GlassTabSearch({required label, required placeholder, sfSymbol = 'magnifyingglass', icon = Icons.search, materialIcon, onChanged, onSubmitted, onActiveChanged})`
- `GlassTabBar({required items, required currentIndex, required onTap, contentColor, minimized = false, onExpand, search, bottomAccessory})`
- `GlassTabBar.floats(BuildContext context, int itemCount)`
- `GlassSidebar({required items, required currentIndex, required onTap, extended = false})`

## `glass_text_fields.dart`

- `GlassTextField({controller, focusNode, placeholder, onChanged, onSubmitted, keyboardType, textInputAction, autofillHints, enabled = true, autofocus = false, prefixIcon, errorText})`
- `GlassTextField.secure({controller, focusNode, placeholder, onChanged, onSubmitted, textInputAction, autofillHints = const [AutofillHints.password], enabled = true, autofocus = false, prefixIcon, errorText, revealLabel})`
- `GlassTextField.multiline({controller, focusNode, placeholder, onChanged, minLines = 3, maxLines = 8, enabled = true, autofocus = false, errorText})`
- `GlassTokenField({required tokens, required onChanged, placeholder, separators = const [',', ';'], enabled = true, removeLabel})`

## `glass_theme.dart`

- `GlassIconButtonFallback({required icon, required tooltip, required onPressed, required size, badge, iconColor})`
- `GlassSearchFieldFallback({required controller, required hint, focusNode, onChanged, onSubmitted, capsule = false})`
- `LiquidGlassThemeData({accentColor, accentInkColor, onAccentColor, badgeColor, destructiveColor, foregroundColor, secondaryForegroundColor, mutedForegroundColor, barColor, backgroundColor, separatorColor, selectedIndicatorColor, floatingButtonColor, menuIconColor, wideLayoutMinWidth = 840, iconButtonFallbackBuilder, searchFieldFallbackBuilder, pressEffect = true})`
- `GlassColors({required accent, required accentInk, required onAccent, required badge, required destructive, required foreground, required secondaryForeground, required mutedForeground, required bar, required background, required separator, required selectedIndicator, required floatingButton, menuIcon})`
- `LiquidGlassTheme({required data, required child})`
- `LiquidGlassTheme.of(BuildContext context)`
- `LiquidGlassTheme.colorsOf(BuildContext context)`
- `LiquidGlassTheme.isWide(BuildContext context)`

## `glass_value_controls.dart`

- `GlassSegment({required value, required label, sfSymbol, icon})`
- `GlassSegmentedControl({required segments, required value, required onChanged, color, expand = true, showsSelectedIconOnAndroid = true, semanticLabel})`
- `GlassSlider({required value, required onChanged, onChangeStart, onChangeEnd, min = 0, max = 1, divisions, showsTicks = false, neutralValue, color, leading, trailing, semanticLabel})`
- `GlassStepper({required value, required onChanged, min = 0, max = 100, step = 1, wraps = false, color, semanticLabel})`
- `GlassPageControl({required count, currentPage = 0, onChanged, controller, hidesForSinglePage = true, semanticLabel})`

## `measure_height.dart`

- `MeasureHeight({required onChange, child})`

## `material/m3_app_bar.dart`

- `M3TopAppBar({title, subtitle, leading, automaticallyImplyLeading = true, actions = const [], bottom, backgroundColor, titleSpacing, centerTitle})`
- `M3ActionBarButton({required label, required onPressed, prominent = false, key})`
- `M3ActionBar({status, required actions})`

## `material/m3_buttons.dart`

- `M3Badge({required count, required child, dot, color, textColor})`
- `M3IconButton({required icon, required tooltip, required onPressed, badge = 0, dot, badgeColor, badgeTextColor, style = M3IconButtonStyle.standard, size = 40, iconSize, iconColor})`
- `M3FloatingButton({required icon, required tooltip, required onPressed, badge = 0, size = 48})`

## `material/m3_composer.dart`

- `M3ComposerBar({required field, required actionIcon, required actionTooltip, required onAction, leadingIcon, leadingTooltip, onLeading, fieldTrailing, fieldColor, padding = const EdgeInsets.fromLTRB(4, 4, 6, 6)})`
- `M3ComposerAction({required icon, required tooltip, required onPressed, color, iconColor, size = M3ComposerBar.height})`

## `material/m3_large_title.dart`

- `M3LargeTitleScrollView({required title, actions = const [], leading, header, onRefresh, itemCount = 0, itemBuilder, padding = EdgeInsets.zero, placeholder, slivers, backgroundColor, size = M3TopAppBarSize.large})`

## `material/m3_menu.dart`

- `M3MenuItem({required value, required label, icon, destructive = false, enabled = true})`
- `M3MenuSection({title, required items})`
- `M3MenuButton({required icon, required tooltip, required sections, required onSelected, enabled = true, iconColor, iconSize, badge = 0, style = M3IconButtonStyle.standard})`
- `M3SelectMenu({required value, required sections, required onChanged, semanticLabel})`

## `material/m3_navigation.dart`

- `M3NavItem({required icon, required label, selectedIcon, badge = 0})`
- `M3NavigationBar({required items, required currentIndex, required onTap, backgroundColor})`
- `M3NavigationRail({required items, required currentIndex, required onTap, extended = false, backgroundColor, leading})`

## `material/m3_notice.dart`

- `M3Notice.show(BuildContext context, {required String message, IconData? icon, Color? iconColor, String? actionLabel, VoidCallback? onAction, Duration duration = const Duration(seconds: 4), ScaffoldMessengerState? messenger})`
- `M3Notice.snackBar({required String message, IconData? icon, Color? iconColor, String? actionLabel, VoidCallback? onAction, Duration duration = const Duration(seconds: 4)})`
- `M3Notice.announce(BuildContext context, String message)`

## `material/m3_search.dart`

- `M3SearchField({required controller, required hint, onChanged, onSubmitted, focusNode, autofocus = false, color, searchIcon = Icons.search, clearIcon = Icons.close})`

## `material/m3_selection.dart`

- `M3SelectionAction({required icon, required tooltip, required onPressed, key})`
- `M3SelectionAppBar({required count, required onClose, required closeTooltip, countLabel, actions = const [], overflow = const []})`

## `material/m3_support.dart`

- `M3Support.isMaterial(BuildContext context)`

## `material/m3_system_bars.dart`

- `M3SystemBars.enableEdgeToEdge()`
- `M3SystemBars.style(Brightness themeBrightness)`

## `material/m3_theme.dart`

- `MaterialExpressiveThemeData({mediumMinWidth = 600, expandedMinWidth = 840, largeMinWidth = 1200, extraLargeMinWidth = 1600, badgeColor, onBadgeColor, destructiveColor, indicatorColor, selectedForegroundColor, accentColor, onAccentColor})`
- `M3Colors({required badge, required onBadge, required destructive, required indicator, required selectedForeground, required accent, required onAccent})`
- `MaterialExpressiveTheme({required data, required child})`
- `MaterialExpressiveTheme.of(BuildContext context)`
- `M3Theme.colorScheme({required Color seed, required Brightness brightness, DynamicSchemeVariant variant = DynamicSchemeVariant.tonalSpot, ColorScheme Function(ColorScheme generated)? brand})`
- `M3Theme.textTheme(ColorScheme scheme, {TargetPlatform platform = TargetPlatform.android})`

## Enums and constants

- `GlassScrollEdge`: top, bottom
- `GlassButtonStyle`: glass, prominent, clear
- `GlassDatePickerMode`: date, time, dateAndTime
- `GlassCompactTitleAlignment`: auto, leading, center
- `GlassListAccessory`: none, chevron, checkmark
- `GlassActivitySize`: medium, large
- `GlassGaugeStyle`: circular, circularCapacity, linearCapacity, linear
- `M3IconButtonStyle`: standard, tonal, filled
- `M3TopAppBarSize`: medium, large
- `M3WindowWidth`: compact, medium, expanded, large, extraLarge
- `kGlassButtonSize` = 44 (pt): glass circle buttons.
- `GlassSheetMetrics.medium` = 0.5, `GlassSheetMetrics.large` = 1.0: detents for `showGlassSheet`.
- `M3WindowWidth.of(context)` / `M3WindowWidth.forWidth(width)`; getters
  `usesRail` (≥ medium), `showsListDetail` (≥ expanded), `extendsRail`
  (≥ large).

## Context extensions

- `context.glassColors` → `GlassColors` (accent, accentInk, onAccent, badge,
  destructive, foreground, secondaryForeground, mutedForeground, bar,
  background, separator, selectedIndicator, floatingButton, menuIcon).
- `context.m3Colors` → `M3Colors` (badge, onBadge, destructive, indicator,
  selectedForeground, accent, onAccent).
- `TextStyle.emphasized` → the M3 Expressive emphasized variant (one
  weight heavier).
- `M3Motion.spatialFast` / `spatial` / `spatialSlow` / `effectsFast` /
  `effects` / `effectsSlow`: M3 Expressive springs (`SpringDescription`).

## Testing switches

- `GlassSupport.debugNativeOverride` (`bool?`): force the native iOS 26
  path (`true`) or the fallback (`false`). Reset to `null` in `tearDown`.
- `M3Support.debugMaterialOverride` (`bool?`): same for the Material path.
