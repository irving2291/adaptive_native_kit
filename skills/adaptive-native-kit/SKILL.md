---
name: adaptive-native-kit
description: Build Flutter UI with the adaptive_native_kit package (Glass* and M3* widgets) so each screen is native on every device - real iOS 26 Liquid Glass controls on iPhone/iPad, Cupertino on older iOS, Material 3 Expressive on Android. Use when writing or reviewing Flutter screens in an app that depends on adaptive_native_kit, when choosing which component to use (menus, sheets, alerts, swipe actions, pickers, tab bars, buttons, lists), or when asked about iOS 26 HIG / Liquid Glass or Material 3 rules in such an app.
---

# adaptive_native_kit: build native-feeling Flutter UI on iOS and Android

> **Package identity.** Package name `adaptive_native_kit`, import
> `package:adaptive_native_kit/adaptive_native_kit.dart`, skill folder
> `skills/adaptive-native-kit/`. If the package is renamed, find-and-replace
> these three strings in this folder, `AGENTS.md` and `llms.txt`; nothing
> else in the guide depends on the name. Widget names (`Glass*`, `M3*`) are
> stable and do not change with the package name.

One import gives you two families of widgets:

| Family | What it is | When app code uses it |
|---|---|---|
| `Glass*` widgets, `showGlass*` functions | **The adaptive API.** Each one decides per device: iOS 26+ → the real UIKit/SwiftUI control (platform view, system Liquid Glass, haptics, morphing); iOS < 26 → a Cupertino look-alike; Android → the matching `M3*` piece. | **Always, by default.** One call, native everywhere. |
| `M3*` widgets, `M3Theme`, `M3SystemBars`, `M3WindowWidth`, `M3Notice` | The Material 3 / M3 Expressive half (what `Glass*` draws on Android). | App setup (theme, edge-to-edge, window size) and the few Android-only pieces with no `Glass*` twin (`M3Notice`, `M3SelectionAppBar`). |

Read `references/api.md` (next to this file) for every constructor
signature before writing code. Never guess a parameter name.

## 1. Decide: which component?

Columns: what renders on **iOS 26+** / **Android**. iOS < 26 always gets a
Cupertino fallback with the same behavior.

### Navigation and bars

| I need… | Use | iOS 26+ | Android |
|---|---|---|---|
| Top bar of a pushed screen (back, title, actions) | `GlassAppBar` (+ `Scaffold.extendBodyBehindAppBar: GlassAppBar.extendsBody(context)` and `GlassAppBar.contentTop(context)` as list top padding) | Transparent bar, glass back button, actions in one glass capsule, soft scroll edge effect | `M3TopAppBar` (small, with subtitle) |
| Root tab with a big title that collapses on scroll | `GlassLargeTitleList` | 34 pt large title → 17 pt inline title, glass buttons | `M3LargeTitleScrollView` (large/medium top app bar) |
| App sections at the bottom (phone) | `GlassTabBar` | Floating `UITabBar`, glass pill, badges | `M3NavigationBar` (filled icon when selected) |
| App sections on a tablet / wide window | `GlassSidebar` (switch with `LiquidGlassTheme.isWide(context)` or `M3WindowWidth.of(context).usesRail`) | Glass sidebar | `M3NavigationRail` |
| Tab bar that minimizes when scrolling down | `GlassMinimizeOnScroll` + `GlassTabBar(minimized:, onExpand:)` | Bar collapses into a glass capsule | Never collapses (Material doesn't) |
| Search as a tab | `GlassTabBar(search: GlassTabSearch(...))` | `UISearchTab` | One more destination |
| Mini player / ongoing task above the tab bar | `GlassTabBar(bottomAccessory: ...)` | `tabViewBottomAccessory`, inline when minimized | Strip above the bar |
| Bottom bar with status + Save/Publish | `GlassActionBar` + `GlassActionBarButton(prominent:)` | Floating glass buttons, no strip | `M3ActionBar` |
| Several related bar buttons together | `GlassBarGroup` with `GlassBarItem`s | One 44 pt glass capsule, 48 pt per button | Row of 48 dp `M3IconButton`s |
| A search button (alone or next to "+") that opens into a full-width field with a close X | `GlassExpandingSearch` (`actions:`, `leading:`, `onChanged`, `onClose`, `GlassSearchController`) | One SwiftUI view: `GlassEffectContainer` + `glassEffectID`, the group morphs into the field and the X splits off like a drop; interactive glass | Same morph drawn in Flutter (spring + metaball neck), M3 colors and icons; back button closes it |
| A custom control that should glow and bounce like glass when touched | `GlassPressEffect` | — (native glass already does it) | Spring scale + glow under the finger (`LiquidGlassThemeData.pressEffect` turns it off) |
| A single bar button | `GlassBarButton` / `GlassBarItem` in `GlassAppBar.items` | 44 pt glass circle, SF Symbol 22 pt | `M3IconButton` |
| Back button over content without an app bar | `GlassBackButton` | Glass `chevron.backward` | Platform back arrow |
| Blur under a custom top/bottom bar | `GlassScrollEdgeEffect` / `GlassTopEdge` | `UIScrollEdgeEffect` `.soft` (or `.hard`) | Solid band of `color` |
| Chat / message composer | `GlassComposerBar` | Floating glass "+", capsule field, tinted send | `M3ComposerBar` (48 dp) |
| Measure what floats over a list | `MeasureHeight` | — | — |

### Actions and choices

| I need… | Use | iOS 26+ | Android |
|---|---|---|---|
| A button that opens a few actions ("⋯", "+", attach) | `GlassMenuButton` (or `GlassBarItem(sections:)` inside a bar group); `.plain` inside another surface | `UIMenu` pull-down with sections, SF Symbols, destructive in red | `M3MenuButton` (`MenuAnchor`) |
| Long-press menu on content, with lifted preview | `GlassContextMenu` | `UIContextMenuInteraction` | M3 menu at the press point |
| Pick one value from a few options (setting, filter) | `GlassSelectMenu` (`.options` for one section) | Pop-up button: value + ⌃⌄, glass menu with ✓ | `M3SelectMenu` with ✓ |
| Pick from a long list in place (time zones, quantities) | `GlassWheelPicker` | `UIPickerView` wheel | M3 `DropdownMenu` |
| 2–5 views of the same content | `GlassSegmentedControl` | `UISegmentedControl`, glass pill | M3 `SegmentedButton` |
| Confirm an action that came **from a button** (delete, sign out) | `showGlassConfirm` / `showGlassConfirmation` with `anchor:` = the button's context | Action sheet as a glass popover pointing at the button | M3 dialog |
| Interrupt with important info, or ask for text | `showGlassAlert` (with `GlassAlertTextField`s) | `UIAlertController` `.alert` | M3 `AlertDialog` |
| Short transient feedback ("Archived", "Undo") | `M3Notice.show` on Android; on iOS prefer inline state change or an alert only if critical | — (no toasts in the HIG) | Snackbar + TalkBack announcement |
| Row actions on swipe (Mail / WhatsApp style) | `GlassSwipeActions` with `GlassSwipeAction`s | Round buttons that grow, full swipe = first action, haptic at threshold | Material swipe: row over the action color, rest in a menu |
| Multi-select mode header (Android) | `M3SelectionAppBar` | — (use `GlassAppBar` with a Done item) | Contextual top bar |

### Buttons

| I need… | Use | iOS 26+ | Android |
|---|---|---|---|
| Text button (primary / secondary) | `GlassButton(style: GlassButtonStyle.prominent / glass / clear)` | `UIButton` `.prominentGlass()` / `.glass()` / `.clearGlass()` | M3 `FilledButton` / tonal |
| Round icon button next to content (search row) | `GlassIconButton` | `.glass()` circle | `M3IconButton` tonal, 48 dp |
| Floating button over content (scroll to bottom) | `GlassFloatingButton` | Glass circle | `M3FloatingButton` |
| Close a sheet / modal | `GlassCloseButton` | Glass ✕ (`role: .close`) | Grey ⓧ |
| "Done"/"Cancel" in a sheet bar | `GlassTextButton` / `GlassSheetBar` | Glass capsule as wide as its text | Text button |
| Count or dot on something | `GlassBadge` (or `badge:` / `dot:` on bar items) | 18 pt red bubble, 99+ | M3 `Badge` |

### Presenting content

| I need… | Use | iOS 26+ | Android |
|---|---|---|---|
| Sheet with a title, Done, resizable medium↔large | `showGlassSheet(detents:)` | Page sheet (form sheet on iPad), floating glass at medium, opaque at large | M3 modal bottom sheet |
| Short sheet sized to its content (pick, small form) | `showGlassModalSheet` | Floating glass sheet, system grabber | M3 modal bottom sheet |
| Your own sheet chrome | `GlassSheetBackground`, `GlassSheetGrabber` | Glass background / grabber | M3 surface / drag handle |
| Small rich content anchored to a control | `showGlassPopover(anchor:)` | Liquid Glass bubble, 34 pt corners | M3 surface, 28 dp corners |

### Inputs and values

| I need… | Use | iOS 26+ | Android |
|---|---|---|---|
| On/off setting | `GlassSwitch` inside a list row | `UISwitch` (glass thumb) | M3 `Switch` with ✓ |
| Continuous value | `GlassSlider` (`divisions`, `showsTicks`, `neutralValue`) | `UISlider` | M3 `Slider` |
| Small integer/step value | `GlassStepper` | `UIStepper` | − / + tonal 48 dp |
| A date or time | `GlassDatePicker(mode:)` | Compact `UIDatePicker` → floating calendar | Tonal chip → M3 date/time picker |
| A date range | `GlassDateRangeFields` | Two compact pickers "From / To" | Two M3 pickers |
| Calendar anchored to a row | `showGlassDatePicker(anchor:)` | Inline calendar in a floating card | M3 date picker |
| A color | `GlassColorWell` | `UIColorWell` + system picker | Swatch + color grid sheet |
| Text | `GlassTextField` / `.secure` / `.multiline` | 44 pt field, ⓧ clear | M3 filled `TextField` |
| Tokens / recipients | `GlassTokenField` | Accent tokens | `InputChip`s |
| Search inside content (above a list) | `GlassSearchField` | System capsule field (not glass: it's content) | `M3SearchField` (`SearchBar`) |

### Lists, status and paging

| I need… | Use | iOS 26+ | Android |
|---|---|---|---|
| Grouped settings-style list | `GlassListSection` + `GlassListRow(value:, accessory:)` | `.insetGrouped`, 26 pt corners | M3 card + `ListTile` |
| Expandable group | `GlassDisclosureGroup` | Rotating chevron | `ExpansionTile` |
| Determinate / indeterminate progress | `GlassProgressBar(value:)` (`null` = indeterminate) | 4 pt `UIProgressView` look | `LinearProgressIndicator` |
| Spinner | `GlassActivityIndicator` | 20/37 pt spinner | `CircularProgressIndicator` |
| A level within a range (storage, score) | `GlassGauge(style:)` | SwiftUI `Gauge` | Flutter replica |
| Page dots | `GlassPageControl(controller:)` | `UIPageControl` | Dots with accent pill |
| Glass behind your own floating Flutter control | `GlassSurface` / `GlassBottomPanel` | `glassEffect` (no hit testing) | The given decoration |

If nothing in the kit fits, build it from the app's theme (section 4), and
keep the same rules. Don't reach for `cupertino_native_better`'s `CN*`
widgets or raw `Cupertino*` / Material widgets when a `Glass*` piece
exists.

## 2. iOS 26 design rules (HIG, Liquid Glass)

- **Glass is for the navigation layer only**: tab bars, toolbars/app bars,
  floating buttons, sheets, menus, popovers. **Never in the content layer**
  (list rows, cards, chat bubbles, filter chips, the search field above a
  list). No glass on glass.
- **Hierarchy**: content goes edge to edge and scrolls *under* the bars;
  bars have no background. Use `GlassAppBar.extendsBody` / `contentTop`,
  `GlassLargeTitleList`, and the scroll edge effect instead of opaque bars.
- **Group related bar actions** in one capsule (`GlassBarGroup`); a single
  primary action is tinted (`prominent: true`), at the trailing end, **at
  most one per screen**.
- **Concentricity**: corner radii nest around their container (sheet 38 pt,
  floating card 34 pt, list sections 26 pt, controls capsule). Don't set
  your own radii on kit pieces.
- **Scroll edge effect** `.soft` under bars; `.hard` only for a dense
  custom bar with text that must stay legible.
- **Touch targets ≥ 44 × 44 pt**; kit controls already comply. Spacing
  between bar buttons comes from the kit.
- **Haptics** come from the system controls (switch, slider steps, full
  swipe threshold); don't add extra `HapticFeedback` on kit controls.
- **Menus over sheets for actions** that come from a button; **pop-up
  buttons (`GlassSelectMenu`) for choosing a value**; action sheets anchored
  to the button that triggered them; alerts only for important, blocking
  information.
- **SF Symbols**: every native piece needs an `sfSymbol` name; use `.fill`
  variants for the selected tab (`activeSfSymbol`). The Material icon is
  the fallback (`icon`) and `materialIcon` overrides it on Android.
- **Large titles** only on root/tab screens, not on pushed detail screens
  and not on tablets or in landscape (`GlassLargeTitleList` handles it).
- **Accessibility**: Reduce Transparency, Increase Contrast and Reduce
  Motion are applied by iOS to native glass automatically. Every icon-only
  button needs a `tooltip` (it is the VoiceOver label). Support Dynamic
  Type: don't fix text sizes or heights around text.

## 3. Android design rules (Material 3 / Expressive)

- **Touch targets ≥ 48 × 48 dp**; `M3*` pieces already comply.
- **Edge-to-edge** is mandatory from Android 15: call
  `M3SystemBars.enableEdgeToEdge()` at startup and wrap the app in
  `AnnotatedRegion(value: M3SystemBars.style(brightness))`; let content draw
  behind transparent system bars and pad with `MediaQuery.paddingOf`.
- **Colors come from the `ColorScheme`** (`M3Theme.colorScheme(seed:)`,
  tonal roles: `primary`, `onPrimary`, `primaryContainer`,
  `surfaceContainer*`, `error`…). Never hard-code hex colors in widgets.
- **Typography** from `M3Theme.textTheme(scheme)`; use `.emphasized` for
  M3 Expressive emphasis instead of ad-hoc weights.
- **Navigation by window width** (`M3WindowWidth.of(context)`): compact
  (< 600 dp) → navigation bar; medium/expanded → navigation rail
  (`usesRail`); large and up → extended rail (`extendsRail`) and
  list-detail (`showsListDetail` from 840 dp).
- **Top app bar** title is left-aligned on Android (the kit does it; don't
  force `centerTitle`). Back arrow is the platform one.
- **Feedback**: snackbars (`M3Notice`) for transient messages, dialogs only
  for decisions.
- **TalkBack**: every icon button has a `tooltip`; swipe actions are also
  exposed as accessibility actions; `M3Notice` announces its message.
  Respect font scale (no fixed heights around text).
- **Predictive back**: don't intercept back with custom gestures; use the
  route/`PopScope` system.

## 4. Theme setup (once per app)

```dart
import 'package:adaptive_native_kit/adaptive_native_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const brand = Color(0xFF00A884);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await M3SystemBars.enableEdgeToEdge(); // Android 14 and older
  runApp(const App());
}

ThemeData buildTheme(Brightness brightness) {
  final scheme = M3Theme.colorScheme(seed: brand, brightness: brightness);
  return ThemeData(
    colorScheme: scheme,
    textTheme: M3Theme.textTheme(scheme),
    extensions: const [
      LiquidGlassThemeData(accentColor: brand), // null fields → ColorScheme
      MaterialExpressiveThemeData(),
    ],
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: M3SystemBars.style(Theme.of(context).brightness),
          child: child!,
        ),
        home: const HomePage(),
      );
}
```

Read colors in widgets with `context.glassColors` (accent, destructive,
foreground, separator…) or `Theme.of(context).colorScheme` /
`context.m3Colors`. Branch on platform with `GlassSupport.isNative(context)`
(real iOS 26 glass) and `GlassSupport.usesMaterial(context)` (Android),
never with `Platform.isIOS` (it ignores the theme and breaks tests).

## 5. Short, correct examples

Pushed screen with actions and a list under the bar:

```dart
Scaffold(
  extendBodyBehindAppBar: GlassAppBar.extendsBody(context),
  appBar: GlassAppBar(
    title: const Text('Contacts'),
    items: [
      GlassBarItem(icon: Icons.add, sfSymbol: 'plus', tooltip: 'New contact', onPressed: create),
      GlassBarItem(
        icon: Icons.more_horiz,
        sfSymbol: 'ellipsis',
        tooltip: 'More',
        onPressed: null,
        sections: const [
          GlassMenuSection(items: [
            GlassMenuItem(value: 'import', label: 'Import', sfSymbol: 'square.and.arrow.down', icon: Icons.download),
          ]),
          GlassMenuSection(items: [
            GlassMenuItem(value: 'clear', label: 'Delete all', sfSymbol: 'trash', icon: Icons.delete, destructive: true),
          ]),
        ],
        onSectionSelected: onMenu,
      ),
    ],
  ),
  body: ListView(
    padding: EdgeInsets.only(top: GlassAppBar.contentTop(context)),
    children: rows,
  ),
);
```

Swipe actions on a row:

```dart
GlassSwipeActions(
  leadingActions: [
    GlassSwipeAction(icon: Icons.mark_email_read, label: 'Read', onPressed: () => markRead(chat)),
  ],
  trailingActions: [
    GlassSwipeAction(icon: Icons.archive, label: 'Archive', destructive: true, onPressed: () => archive(chat)),
  ],
  onDismissed: () => setState(() => chats.remove(chat)),
  child: ChatRow(chat),
);
```

Confirmation anchored to the button that asked for it:

```dart
Builder(
  builder: (buttonContext) => GlassButton(
    label: 'Sign out',
    onPressed: () async {
      final ok = await showGlassConfirm(
        context: context,
        anchor: buttonContext,
        title: 'Sign out?',
        confirmLabel: 'Sign out',
        destructive: true,
      );
      if (ok) signOut();
    },
  ),
);
```

Choose a value (not an action sheet, not a bottom sheet):

```dart
GlassListRow(
  title: 'Language',
  trailing: GlassSelectMenu<String>.options(
    value: lang,
    options: const [
      GlassSelectOption(value: 'en', label: 'English'),
      GlassSelectOption(value: 'es', label: 'Español'),
    ],
    onChanged: (v) => setState(() => lang = v),
  ),
);
```

Settings list with a switch:

```dart
GlassListSection(
  header: 'Notifications',
  children: [
    GlassListRow(
      title: 'Sounds',
      trailing: GlassSwitch(value: sounds, onChanged: (v) => setState(() => sounds = v)),
    ),
    GlassListRow(title: 'Quiet hours', value: '22:00–07:00', accessory: GlassListAccessory.chevron, onTap: openQuietHours),
  ],
);
```

Sheet with detents:

```dart
showGlassSheet<void>(
  context: context,
  title: 'Notifications',
  doneLabel: 'Done',
  builder: (context, controller) => ListView(controller: controller, children: items),
);
```

Tab bar that switches to a rail on wide windows:

```dart
const tabs = [
  GlassTabItem(icon: Icons.chat_bubble_outline, selectedMaterialIcon: Icons.chat_bubble,
      sfSymbol: 'bubble.left', activeSfSymbol: 'bubble.left.fill', label: 'Chats'),
  GlassTabItem(icon: Icons.settings_outlined, selectedMaterialIcon: Icons.settings,
      sfSymbol: 'gearshape', activeSfSymbol: 'gearshape.fill', label: 'Settings'),
];
final wide = LiquidGlassTheme.isWide(context);
Scaffold(
  extendBody: true,
  body: wide
      ? Row(children: [
          GlassSidebar(items: tabs, currentIndex: index, onTap: select),
          Expanded(child: pages[index]),
        ])
      : pages[index],
  bottomNavigationBar: wide ? null : GlassTabBar(items: tabs, currentIndex: index, onTap: select),
);
```

### Search button that opens into a field (top bar)

```dart
// Closed: avatar at the start, "+" and the magnifying glass in one glass
// group at the end. Tapping the glass morphs the group into a full-width
// field with a close X; closing morphs it back and clears the text.
GlassExpandingSearch(
  placeholder: 'Search',
  leading: const CircleAvatar(child: Icon(Icons.person)),
  actions: [
    GlassBarItem(
      icon: Icons.add,
      sfSymbol: 'plus',
      tooltip: 'New',
      onPressed: () {},
    ),
  ],
  onChanged: (q) {},
  onSubmitted: (q) {},
  onClose: () {},
)
```

## 6. Rules

1. **Kit first.** If a `Glass*` piece exists for the job, use it. Don't
   use loose `AlertDialog`, `showModalBottomSheet`, `PopupMenuButton`,
   `Switch`, `CupertinoActionSheet`, `CupertinoSwitch`, `AppBar`,
   `BottomNavigationBar`, `CNButton`… in app screens.
2. **No fixed colors.** Use `LiquidGlassThemeData` / `ColorScheme` /
   `context.glassColors`. Pass `color:` to kit pieces only with a theme
   color.
3. **Glass only on navigation and floating controls** (see section 2).
4. **Platform views are expensive**: never put native pieces
   (`GlassIconButton`, `GlassSwitch`, `GlassSelectMenu`, `GlassSlider`…) in
   every row of a long `ListView.builder`; a handful per screen. Progress
   bars and activity indicators are drawn in Flutter and are fine in lists.
5. **Every icon has `sfSymbol` + `icon` (+ optional `materialIcon`), every
   icon-only control has a `tooltip`/`semanticLabel`.**
6. **One prominent action per screen.**
7. **Anchor** confirmations, popovers and calendars to the control that
   opened them (`anchor: buttonContext`).
8. **Don't edit the package from an app.** If an app copies it (git
   subtree), change the package repo, tag a version and pull it.
9. **Tests**: native views don't render in `flutter test`. Use
   `GlassSupport.debugNativeOverride` / `M3Support.debugMaterialOverride`
   to force a path and reset them in `tearDown`; set the platform through
   `ThemeData(platform:)`.

## 7. Common mistakes

| Mistake | Fix |
|---|---|
| `Platform.isIOS` to pick a widget | `GlassSupport.isNative(context)` / `usesMaterial(context)`, or just use the `Glass*` piece |
| Bottom sheet or action sheet to pick a value | `GlassSelectMenu` |
| Centered alert to confirm a button's action | `showGlassConfirm(anchor:)` |
| Glass card / glass list rows / glass search field | Plain content surfaces; glass only on bars and floating controls |
| Opaque `AppBar` + content starting below it | `GlassAppBar` + `extendsBody` + `contentTop` |
| Two tinted (`prominent`) buttons | One prominent, the rest `glass` |
| `GlassBarItem` with both `menu` and `sections` | One or the other (assert) |
| Missing `sfSymbol` names or invented ones | Use real SF Symbols names (check in the SF Symbols app) |
| Hex colors / `Colors.green` inside screens | Theme colors |
| `GlassSwitch` with its own text next to it | Put it in a `GlassListRow` (`trailing:`); the row has the label |
| Forgetting edge-to-edge on Android | `M3SystemBars.enableEdgeToEdge()` + `AnnotatedRegion` |
| Fixed `height:` around text | Let it size; respect text scaling |
| Wrapping a kit piece in `GestureDetector` for haptics | The system control already vibrates |

## 8. What can't be done (don't try)

- Morphing glass *between* separate widgets (`glassEffectID` across
  views): each native piece is its own platform view. Shapes morph only
  inside one piece (`GlassExpandingSearch`, buttons coming and going in
  one `GlassBarGroup`).
- A native `UISheetPresentationController` hosting Flutter widgets:
  `showGlassSheet` is a replica with the system's measurements.
- Native `UITextField` inside Flutter: fields are Flutter with iOS metrics.
- Liquid Glass on Android: it's Material 3 there, by design.
