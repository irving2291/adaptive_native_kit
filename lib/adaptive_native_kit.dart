/// Adaptive native UI for Flutter: one widget per component that is the real
/// iOS 26 Liquid Glass control on iPhone and iPad (UIKit and SwiftUI views
/// embedded as platform views), a Cupertino fallback on earlier iOS, and
/// Material 3 / Material 3 Expressive on Android.
///
/// - `Glass*` widgets and `showGlass*` functions are the adaptive API: use
///   them in app code. Colors come from [LiquidGlassTheme].
/// - `M3*` widgets are the Material 3 half (what each `Glass*` widget draws
///   on Android); they can also be used on their own. Colors come from the
///   app's `ColorScheme` and [MaterialExpressiveTheme].
///
/// See README.md for the component tables and `skills/adaptive-native-kit/`
/// for the guide for AI coding agents.
library;

export 'src/glass_app_bar.dart';
export 'src/glass_bar_group.dart';
export 'src/glass_buttons.dart';
export 'src/glass_controls.dart';
export 'src/glass_expanding_search.dart'
    show GlassExpandingSearch, GlassSearchController, kGlassSearchGroupViewType;
export 'src/glass_composer_bar.dart';
export 'src/glass_large_title.dart';
export 'src/glass_lists.dart';
export 'src/glass_menu.dart';
export 'src/glass_menu_group.dart'
    hide kGlassEagerGestures, kGlassOutset, glassMenuGroupParams;
export 'src/glass_overlays.dart';
export 'src/glass_pickers.dart';
export 'src/glass_press_effect.dart' hide glassPressFallback;
export 'src/glass_progress.dart';
export 'src/glass_search_field.dart';
export 'src/glass_select_menu.dart';
export 'src/glass_sheet.dart';
export 'src/glass_support.dart';
export 'src/glass_surface.dart';
export 'src/glass_swipe_actions.dart';
export 'src/glass_tab_bar.dart';
export 'src/glass_text_fields.dart';
export 'src/glass_theme.dart';
export 'src/glass_value_controls.dart';
export 'src/measure_height.dart';
export 'src/material/material.dart';
