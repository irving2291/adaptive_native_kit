# adaptive_native_kit

**Adaptive native UI for Flutter: one widget per component, native on every
device.** On iPhone and iPad with iOS 26 or later each widget is the real
UIKit / SwiftUI control (embedded as a platform view), so it gets the
system's Liquid Glass, morphing and haptics. On earlier iOS it falls back to
Cupertino widgets, and on Android it is Material 3 / Material 3 Expressive
(the `M3*` widgets in `lib/src/material/`). It ships no colors or strings of
its own: they come from the app's `ColorScheme`, `LiquidGlassTheme` and
`MaterialExpressiveTheme`.

> Formerly two packages: `liquid_glass_kit` (iOS) and
> `material_expressive_kit` (Android), merged in 0.12.0. The widget names
> (`Glass*`, `M3*`) did not change; only the import did:
> `package:adaptive_native_kit/adaptive_native_kit.dart`.

**For AI coding agents** (Claude Code, Codex, Cursor…): read
[`AGENTS.md`](AGENTS.md) and the skill
[`skills/adaptive-native-kit/SKILL.md`](skills/adaptive-native-kit/SKILL.md)
— which component to use for each need on iOS and Android, the iOS 26 HIG
and Material 3 rules, verified examples and common mistakes. Copy the
folder to `.claude/skills/` to install it as a Claude Code skill. Also
[`llms.txt`](llms.txt).

Covers the HIG components for iOS: tab bar (with search tab and bottom
accessory), toolbars and bar button groups, an expanding search (a search
button that morphs into a full-width field with a close button, with the
liquid merge-and-split of iOS 26 glass and a Flutter fallback), the
interactive glow-and-bounce on touch, large titles, glass and
prominent-glass buttons, close button, pull-down and pop-up menus, context
menus with preview, action sheets, alerts, sheets with detents, popovers,
segmented controls, sliders, steppers, toggles, wheel / menu / inline
pickers, date and time pickers, color wells, progress bars, activity
indicators, page controls, gauges, grouped lists with swipe actions,
disclosure groups, text / secure / multiline fields, token fields, badges
and scroll edge effects; and on Android the Material 3 equivalents plus
theme from a seed color, edge-to-edge system bars, window size classes,
navigation bar / rail, snackbars and the selection bar. See the tables below
(in Spanish) and the example app.

| Android (Material 3) | | |
|---|---|---|
| ![Android catalog 1](https://raw.githubusercontent.com/irving2291/adaptive_native_kit/main/doc/screenshots/android_catalog.png) | ![Android catalog 2](https://raw.githubusercontent.com/irving2291/adaptive_native_kit/main/doc/screenshots/android_catalog_2.png) | ![Android catalog 3](https://raw.githubusercontent.com/irving2291/adaptive_native_kit/main/doc/screenshots/android_catalog_3.png) |

iOS 26 screenshots (native Liquid Glass) are pending: they need an iPhone or
the Xcode 26 simulator (see PUBLISHING.md).

---


Componentes nativos en cada dispositivo para Flutter. En un iPhone o iPad con
**iOS 26 o posterior** cada pieza es una vista nativa de UIKit o SwiftUI
(metida como platform view) con **Liquid Glass**; en iOS anterior dibuja un
respaldo de Cupertino en Flutter y en Android, la pieza de **Material 3**
de `lib/src/material/`. No trae colores, textos ni modelos de ninguna app: el
color de acento y lo demás se configuran con `LiquidGlassTheme` y
`MaterialExpressiveTheme`.

Se apoya en [`cupertino_native_better`](https://pub.dev/packages/cupertino_native_better)
(2.25.x desde 2.25.1) para los controles nativos y suma una vista propia en
SwiftUI: la **cápsula de botones unidos con menús con secciones** (ver abajo).

## Componentes

| Pieza | iOS 26+ (nativo) | Android (Material 3, `lib/src/material/`) e iOS < 26 (respaldo) |
|---|---|---|
| `GlassAppBar` | La barra de arriba sin fondo: volver de vidrio (cerrar si la pantalla es un diálogo), título y subtítulo centrados, acciones (`items`) juntas en una cápsula con menú nativo si llevan `sections`, `UIScrollEdgeEffect` `.soft` detrás | Android: `M3TopAppBar`. iOS < 26: el `AppBar` de siempre, con `backgroundColor` e `IconButton` |
| `GlassActionBar` | Barra de acciones de abajo sin franja: estado corto a la izquierda y botones de vidrio, el principal (`prominent`) teñido a la derecha | `fallback` (la barra de la app); si no, Android: `M3ActionBar`, iOS < 26: una barra con botones de Material |
| `GlassTabBar` | `UITabBar` flotante, píldora de vidrio, globo, `UIScrollEdgeEffect` `.soft` debajo; se recoge al bajar (`minimized`) | `NavigationBar` de Material 3; en Android `M3NavigationBar`, con el ícono relleno en la elegida |
| `GlassSidebar` | Barra lateral de vidrio (tableta) | `NavigationRail`; en Android `M3NavigationRail` |
| `GlassBarButton` | Círculo de vidrio de 44 pt (la vista de `GlassMenuGroup`) con su SF Symbol de 22 pt; 12 pt hasta el siguiente botón; `prominent` → teñido del acento | Android: `M3IconButton` (48 dp). iOS < 26: `IconButton` con globo |
| `GlassIconButton` | `UIButton` `.glass()` redondo | Android: `M3IconButton` tonal (lleno si `prominent`), 48 dp. iOS < 26: el que dé `iconButtonFallbackBuilder`, o un círculo tonal |
| `GlassFloatingButton` | `UIButton` `.glass()` sobre el contenido | Android: `M3FloatingButton`. iOS < 26: círculo con sombra |
| `GlassBarGroup` | Una sola cápsula de vidrio de 44 pt con los botones dentro (48 pt cada uno, 8 pt entre dos: dos botones = 104 × 44), menús con secciones si hay | Android: `M3IconButton` uno al lado del otro. iOS < 26: `IconButton` |
| `GlassExpandingSearch` / `GlassSearchController` | **Buscador que se abre**: la lupa (sola o en un grupo de vidrio con otros botones, como «+») se convierte, con morph líquido, en un campo a lo ancho con la X de cerrar al lado; al cerrar vuelve a ser el botón. Una sola vista de SwiftUI: `GlassEffectContainer` con `glassEffectID` (el grupo y el campo son la misma forma de vidrio; la X sale del campo como una gota que se separa) y vidrio `.interactive()`. El texto lo escribe un campo de Flutter sobre el vidrio. `leading` (título, avatar) se desvanece al abrir | El mismo morph en Flutter con un resorte: el cuello de gota entre el campo y la X es un puente de metaball (`Path`, sin shaders); brillo y rebote al tocar. En Android, íconos y colores de Material 3 y el botón atrás cierra el buscador |
| `GlassPressEffect` | — (el vidrio nativo ya brilla y rebota: `.interactive()`, `UIButton` `.glass()`) | El brillo que sigue al dedo y el rebote con resorte del vidrio interactivo, para controles propios. Los botones del kit ya lo llevan en su respaldo (en Android solo el rebote: la onda de Material es el brillo). Se apaga con `LiquidGlassThemeData.pressEffect: false`; con Reducir movimiento no crece |
| `GlassMenuGroup` | La vista propia (SwiftUI) de todos los botones de barra: **una sola capa** `Capsule()` con `.glassEffect(.regular.interactive())` alrededor de los botones (así el toque llega al vidrio, que brilla y crece bajo el dedo; la vista nativa es 8 pt más grande por lado para que no se recorte), los botones que entran o salen se funden con un resorte, SF Symbols de 22 pt peso regular escala media; los botones con menú son un `UIButton` con el `UIMenu` del sistema, y el botón se oculta mientras el menú está abierto (el menú sale de su lugar y al cerrar vuelve el botón). `plain`: el mismo botón sin vidrio | Menú desplegable de Material |
| `GlassMenuButton` | Menú de acciones (pull-down): círculo de vidrio de 44 pt con el `UIMenu` del sistema, con SF Symbol por opción, secciones con título y separadores. `GlassMenuButton.plain`: solo el ícono, sin vidrio propio, para ir dentro de otra superficie (el clip de una barra de escribir), con la misma vista (`GlassMenuGroup` `plain`). En los dos el botón se oculta mientras el menú está abierto | Menú desplegable de Material anclado al botón |
| `GlassBackButton` | Botón redondo de vidrio con `chevron.backward` | Flecha de cada sistema |
| `GlassTopEdge` | `UIScrollEdgeEffect` `.soft` en vez del fondo de la barra | Fondo de barra de un color |
| `GlassLargeTitleList` | Título grande de 34 pt que se va al subir; el pequeño (17 pt) entra cuando el grande se fue. Barra sin fondo. Alineación `auto` (izquierda, centro con botón a la izquierda) | Android: `M3LargeTitleScrollView` (top app bar large de M3 que se encoge); iOS anterior: no se usa |
| `GlassSearchField` | Campo del sistema en cápsula (no es vidrio: va en el contenido) | Android: `M3SearchField` (`SearchBar` de M3). iOS < 26: el que dé `searchFieldFallbackBuilder`, o `CupertinoSearchTextField` |
| `showGlassSheet` / `GlassSheetBar` / `GlassTextButton` | Hoja con agarradera: page sheet en iPhone, form sheet en iPad, con las medidas de `UISheetPresentationController`. A media altura flota con margen y vidrio del sistema; a altura completa se pega a los bordes y es opaca. «Listo» en cápsula del ancho de su texto | Hoja modal de Material 3 |
| `GlassSwipeActions` / `GlassSwipeAction` | Deslizar una fila para ver sus acciones a los dos lados (como Mail): botones redondos con su nombre debajo que crecen al deslizar; la fila se redondea y se queda abierta. Hasta el fondo, el primer botón se estira en pastilla, vibra al cruzar el umbral y al soltar hace la acción (`leadingFullSwipe` / `trailingFullSwipe`). `confirm` opcional, `dismissesRow` (por defecto en las destructivas) saca la fila con animación y llama a `onDismissed`. Tocar fuera, desplazar la lista o tocar la fila la cierra. Acciones también para VoiceOver | Android: el gesto de Material (la fila entera sobre el color de la primera acción de ese lado, vibra en el umbral, al soltar la hace). Las demás acciones, en un menú. iOS < 26: el mismo de iOS 26 |
| `GlassSwitch` | `UISwitch` del sistema: el pulgar se estira y se vuelve de vidrio al tocarlo o arrastrarlo; del acento encendido | Android: `Switch` de M3 con ✓. iOS < 26: `CupertinoSwitch` |
| `showGlassConfirmation` / `showGlassConfirm` | Hoja de acciones del sistema desde el botón (`anchor`): en iOS 26 un globo de vidrio con flecha, título, mensaje y la acción destructiva en rojo; tocar fuera cancela | Android: diálogo de M3. iOS < 26: hoja de acciones de Cupertino |
| `GlassDatePicker` / `GlassDateRangeFields` / `showGlassDatePicker` | `UIDatePicker` compacto: cápsula con la fecha que abre el calendario en una tarjeta flotante de vidrio anclada; rango «Desde» / «Hasta». `showGlassDatePicker`: el calendario en línea en una tarjeta flotante anclada a una fila | Android: cápsula tonal que abre el calendario de M3. iOS < 26: la rueda de Cupertino |
| `GlassSelectMenu` / `GlassSelectOption` / `GlassSelectSection` | Pop-up button del sistema (`UIButton` con `UIMenu`, `changesSelectionAsPrimaryAction`): el valor con ⌃⌄ en el acento abre un menú de vidrio anclado, con un ícono por opción, ✓ en la elegida y secciones opcionales. Para elegir un valor entre pocas opciones | Menú desplegable de Material 3 (`MenuAnchor`) con ✓ |
| `showGlassModalSheet` / `GlassSheetBackground` / `GlassSheetGrabber` | Hoja del alto de su contenido (detent `.custom`), flotante y de vidrio, con la agarradera del sistema; `GlassSheetBackground` es el fondo para hojas propias | Hoja modal de Material 3 con su agarradera |
| `GlassSurface` | `glassEffect` de SwiftUI detrás de un control de Flutter (no toma toques) | La decoración que se le pase |
| `GlassBottomPanel` | Tarjeta de vidrio flotante abajo, sin franja | Barra de un color con línea arriba |
| `GlassComposerBar` | Barra de escribir flotante: «+», campo en cápsula y acción teñida, todo de vidrio | Android: `M3ComposerBar` (48 dp, onda, nombres). iOS < 26: cápsula y círculo del acento, sin franja |
| `MeasureHeight` | — | Avisa el alto de lo que flota sobre una lista |
| `GlassSegmentedControl` | `UISegmentedControl` (32 pt): la píldora elegida se desliza y se vuelve de vidrio al arrastrarla | Android: `SegmentedButton` de M3. iOS < 26: `CupertinoSlidingSegmentedControl` |
| `GlassSlider` | `UISlider`: el pulgar se vuelve de vidrio al arrastrar; pasos, marcas y `neutralValue` de iOS 26 | Android: `Slider` de M3. iOS < 26: `CupertinoSlider` (vibra en cada paso) |
| `GlassStepper` | `UIStepper` | Android: − y + tonales de 48 dp. iOS < 26: réplica de 94 × 32 pt con repetición |
| `GlassPageControl` | `UIPageControl` (sigue un `PageController`) | Android: puntos con la píldora del acento. iOS < 26: puntos de 7 pt |
| `GlassProgressBar` / `GlassActivityIndicator` | La barra de 4 pt de `UIProgressView` y la ruedita de 20 / 37 pt, en Flutter (no llevan vidrio; sin platform view en listas) | `LinearProgressIndicator` / `CircularProgressIndicator` de M3 |
| `GlassGauge` | `Gauge` de SwiftUI (anillo, anillo de capacidad, barra, línea) | Réplica en Flutter con las mismas etiquetas |
| `showGlassAlert` | `UIAlertController` `.alert` de vidrio, con campos de texto | Android: `AlertDialog` de M3. iOS < 26: `CupertinoAlertDialog` |
| `showGlassPopover` | Globo de Liquid Glass (34 pt) con contenido de Flutter, anclado arriba o abajo | Tarjeta opaca anclada (28 dp en Android) |
| `GlassContextMenu` | Menú contextual del sistema con vista previa levantada (`UIContextMenuInteraction`) | Android: menú de M3 donde se pulsó. iOS < 26: `CupertinoContextMenu` |
| `GlassTextField` (`.secure`, `.multiline`) / `GlassTokenField` | Campo de 12 pt de radio, ≥ 44 pt, con ⓧ; seguro; editor; fichas del acento (en Flutter: un campo nativo pelea con el teclado) | `TextField` relleno de M3 (con el ojo en el seguro) e `InputChip` |
| `GlassListSection` / `GlassListRow` / `GlassDisclosureGroup` | Lista `.insetGrouped` con 26 pt de radio en iOS 26 (10 antes), filas con valor, `>` o ✓, grupo desplegable con chevrón que gira | Tarjeta de M3, `ListTile`, `ExpansionTile` |
| `GlassWheelPicker` | Rueda de `UIPickerView` (216 pt, filas de 32) | Android: `DropdownMenu` de M3 |
| `GlassColorWell` | `UIColorWell` con el selector de color del sistema | Círculo con anillo y hoja con la cuadrícula de colores |
| `GlassButton` / `GlassCloseButton` | `UIButton` `.glass()`, `.prominentGlass()`, `.clearGlass()` con texto y símbolo; la ✕ de vidrio (`role: .close`) | `FilledButton` / tonal de M3; `CupertinoButton` relleno o teñido; ⓧ gris |
| `GlassBadge` | Globo de 18 pt (99+) o punto | `Badge` de M3 |
| `GlassScrollEdgeEffect` | `UIScrollEdgeEffect` `.soft` o `.hard`, arriba o abajo, para barras propias | Banda de un color |
| `GlassTabBar(search:, bottomAccessory:)` | Pestaña de búsqueda (`UISearchTab`) y accesorio de abajo (`tabViewBottomAccessory`), que se mete en línea al recogerse la barra | Una pestaña más que avisa; franja encima de la barra |

Cuándo hay vidrio nativo: `GlassSupport.isNative(context)` (iOS 26+ de verdad,
con la plataforma del tema en iOS). En pruebas, `GlassSupport.debugNativeOverride`.

Cuándo hay Material 3: `GlassSupport.usesMaterial(context)` (la plataforma del
tema es Android). Ahí cada pieza usa la de Material 3 de `lib/src/material/`
(ver «Piezas de Material 3» abajo), y los
`iconButtonFallbackBuilder` y `searchFieldFallbackBuilder` de la app quedan
solo para iOS anterior a 26.

Los menús (`GlassMenuButton`, los de `GlassBarGroup` y `GlassSelectMenu`)
son en Android los de M3 con `MenuAnchor`. Cada ícono acepta un
`materialIcon` opcional para Android (por ejemplo, un Material Symbol);
la pestaña elegida lo lleva relleno, o usa `selectedMaterialIcon`.

## Cobertura de la HIG (iOS 26)

Componentes de la HIG (Components) y de «Adopting Liquid Glass», y la pieza
del kit que los cubre.

| HIG | Pieza | Nota |
|---|---|---|
| Navigation bar con título grande | `GlassAppBar`, `GlassLargeTitleList` | Título de 34 pt que se va al subir; barra sin fondo con `UIScrollEdgeEffect` |
| Toolbars / grupos de botones | `GlassActionBar`, `GlassBarGroup`, `GlassMenuGroup`, `GlassBarButton` | Cápsula única de 44 pt, 48 pt por botón, 8 pt entre botones |
| Tab bar (minimizar, búsqueda, accesorio) | `GlassTabBar`, `GlassSidebar` | `search` = `UISearchTab`; `bottomAccessory` en línea al recogerse |
| Search field | `GlassSearchField`, `GlassTabBar(search:)`, `GlassExpandingSearch` | Campo en cápsula en el contenido; la pestaña de búsqueda es nativa; la búsqueda minimizada en un botón (`searchToolbarBehavior(.minimize)`) que se abre en el campo con morph |
| Liquid Glass interactivo y morph | `GlassMenuGroup`, `GlassExpandingSearch`, `GlassPressEffect` | `.interactive()` (brillo y rebote al tocar); `GlassEffectContainer` + `glassEffectID` (fusión y separación) dentro de una misma pieza |
| Buttons (glass, glassProminent, clear) | `GlassButton`, `GlassIconButton`, `GlassTextButton`, `GlassFloatingButton` | `UIButton.Configuration` `.glass()` / `.prominentGlass()` / `.clearGlass()` |
| Close button | `GlassCloseButton` | `xmark` de vidrio |
| Pull-down buttons / menus | `GlassMenuButton`, menús de `GlassBarGroup` | `UIMenu` con secciones; el botón se oculta mientras el menú está abierto |
| Pop-up buttons / picker de menú | `GlassSelectMenu` | `changesSelectionAsPrimaryAction` |
| Context menus con vista previa | `GlassContextMenu` | `UIContextMenuInteraction` |
| Action sheets / confirmation dialog | `showGlassConfirmation`, `showGlassConfirm` | Globo anclado al botón en iOS 26 |
| Alerts | `showGlassAlert` | Con campos de texto |
| Sheets con detents | `showGlassSheet(detents:)`, `showGlassModalSheet`, `GlassSheetBar`, `GlassSheetGrabber` | Flotante de vidrio a media altura, opaca a altura completa; form sheet en iPad |
| Popovers | `showGlassPopover` | Contenido de Flutter sobre vidrio |
| Segmented controls | `GlassSegmentedControl` | ≤ 5 segmentos en iPhone |
| Sliders | `GlassSlider` | Pulgar de vidrio, marcas, valor neutro |
| Steppers | `GlassStepper` | |
| Toggles | `GlassSwitch` | Pulgar de vidrio; solo en filas de lista |
| Pickers (rueda, menú, en línea) | `GlassWheelPicker`, `GlassSelectMenu`, `GlassListRow` + ✓ | |
| Date / time pickers | `GlassDatePicker(mode:)`, `GlassDateRangeFields`, `showGlassDatePicker` | Compacto con calendario flotante |
| Color wells | `GlassColorWell` | Selector de color del sistema |
| Progress indicators | `GlassProgressBar`, `GlassActivityIndicator` | |
| Page controls | `GlassPageControl` | |
| Gauges | `GlassGauge` | |
| Lists and tables / swipe actions | `GlassListSection`, `GlassListRow`, `GlassSwipeActions` | 26 pt de radio en iOS 26 |
| Disclosure controls | `GlassDisclosureGroup` | |
| Text fields / secure / editor | `GlassTextField`, `.secure`, `.multiline`, `GlassComposerBar` | |
| Token fields | `GlassTokenField` | Control de macOS; en iOS, réplica |
| Labels / badges | `GlassBadge` (los textos son `Text`) | |
| Scroll edge effects | `GlassScrollEdgeEffect`, `GlassTopEdge` | `.soft` / `.hard` |
| Materials (Liquid Glass sobre controles propios) | `GlassSurface`, `GlassBottomPanel` | `glassEffect` detrás de un control de Flutter |
| Morph (`glassEffectID`, `GlassEffectContainer`) | Solo dentro de `GlassMenuGroup` | Ver «Lo que no se puede replicar» |
| Help / tooltips | `tooltip` de cada botón (lo lee VoiceOver) | En iPhone no hay globos de ayuda |

### Lo que no se puede replicar en Flutter

- **Morph entre piezas** (`glassEffectID`, `glassEffectUnion` entre vistas
  distintas, un botón que se vuelve menú o popover): cada pieza nativa es
  una platform view separada, y el sistema solo funde o transforma vidrio
  dentro de un mismo `GlassEffectContainer`. El kit lo usa dentro de una
  vista (los botones que entran y salen de `GlassMenuGroup`, el grupo que se
  vuelve campo en `GlassExpandingSearch`), no entre widgets de Flutter.
- **Vidrio sobre contenido de Flutter en tiempo real**: el vidrio nativo
  refracta lo que hay detrás de la platform view; las piezas dibujadas en
  Flutter (popover, accesorio) ponen el vidrio como fondo, sin la lente que
  deforma los bordes de lo que pasa debajo.
- **Hojas nativas con widgets de Flutter**: `UISheetPresentationController`
  no puede alojar widgets de Flutter; `showGlassSheet` es una réplica con
  las medidas del sistema.
- **Campos de texto nativos**: un `UITextField` dentro de Flutter pelea con
  el teclado, el foco y el autocorrector; los campos son los de Flutter con
  las medidas de iOS.
- **Menús «Liquid Glass» en Android**: no existen; se usa Material 3.

## Piezas de Material 3

La mitad de Android (antes el paquete `material_expressive_kit`). Cada
pieza `Glass*` usa la suya en Android sin cambiar las llamadas de la app;
también se pueden usar solas. El `ColorScheme` y el `TextTheme` del tema
mandan, y lo demás se configura con `MaterialExpressiveThemeData`.

| Pieza | Qué es | Pieza `Glass*` que la usa en Android |
|---|---|---|
| `M3Support.isMaterial` | Si la pantalla usa Material (por la plataforma del tema) | — |
| `M3Theme.colorScheme` / `textTheme` | `ColorScheme.fromSeed` con la marca encima; escala tipográfica de M3 | — (tema de la app) |
| `M3SystemBars` | Edge-to-edge y barras del sistema transparentes | — (arranque de la app) |
| `M3WindowWidth` | Clases de ancho de ventana (600 / 840 / 1200 / 1600 dp) | — |
| `M3IconButton`, `M3Badge` | Botón de ícono con 48 dp, globo, estándar / tonal / lleno | `GlassBarButton`, `GlassIconButton`, `GlassBackButton`, botones de `GlassBarGroup` |
| `M3FloatingButton` | Botón redondo elevado de 48 dp | `GlassFloatingButton` |
| `M3TopAppBar` | Top app bar small con subtítulo | `GlassAppBar` |
| `M3ActionBar` | Barra de acciones de abajo | `GlassActionBar` |
| `M3SearchField` | `SearchBar` de M3 | `GlassSearchField` |
| `M3ComposerBar`, `M3ComposerAction` | Barra de escribir | `GlassComposerBar` |
| `M3NavigationBar`, `M3NavigationRail` | Barra de navegación y riel, con el ícono relleno al elegir | `GlassTabBar`, `GlassSidebar` |
| `M3LargeTitleScrollView` | Top app bar large o medium que se encoge al bajar | `GlassLargeTitleList` |
| `M3MenuButton`, `M3SelectMenu`, `m3MenuChildren` | Menús de M3 (`MenuAnchor`) con secciones, íconos de 24 y filas de 48 | menús de `GlassBarButton` y `GlassSelectMenu` |
| `M3Notice` | Snackbar abajo, con anuncio para TalkBack | — (avisos de la app) |
| `M3SelectionAppBar` | Barra contextual del modo selección | — (pantallas de la app) |

```dart
final scheme = M3Theme.colorScheme(
  seed: const Color(0xFF00A884),
  brightness: Brightness.light,
  brand: (s) => s.copyWith(primary: const Color(0xFF00A884)),
);
ThemeData(
  colorScheme: scheme,
  textTheme: M3Theme.textTheme(scheme),
  extensions: const [MaterialExpressiveThemeData()],
);

// Al arrancar, en Android:
await M3SystemBars.enableEdgeToEdge();
// Y en el builder de MaterialApp:
AnnotatedRegion(value: M3SystemBars.style(Theme.of(context).brightness), child: child);
```

## Uso

```yaml
dependencies:
  adaptive_native_kit:
    path: packages/adaptive_native_kit   # copia con git subtree, ver abajo
```

```dart
MaterialApp(
  builder: (context, child) => LiquidGlassTheme(
    data: const LiquidGlassThemeData(
      accentColor: Color(0xFF5B5BD6),   // vidrio teñido, globos, pestaña elegida
      // Los demás colores salen del ColorScheme si se dejan en null.
      // Respaldos propios de la app (opcional):
      // iconButtonFallbackBuilder: (context, b) => MyCircleButton(...),
      // searchFieldFallbackBuilder: (context, f) => MySearchField(...),
    ),
    child: child!,
  ),
  home: ...,
);
```

También se puede poner como extensión del tema, y así lo reciben todas las
rutas y las pruebas que usan el tema de la app (un `LiquidGlassTheme` encima
gana):

```dart
ThemeData(extensions: const [LiquidGlassThemeData(accentColor: Color(0xFF5B5BD6))])
```

La app de ejemplo (`example/`) muestra todas las piezas.

### Buscador que se abre

```dart
// Cerrado: el avatar al principio; «+» y la lupa en un grupo de vidrio al
// final. Al tocar la lupa el grupo se estira hasta ser el campo y la X sale
// de él; al cerrar vuelve a ser el botón y borra el texto.
GlassExpandingSearch(
  placeholder: 'Buscar',
  leading: const CircleAvatar(child: Icon(Icons.person)),
  actions: [
    GlassBarItem(icon: Icons.add, sfSymbol: 'plus', tooltip: 'Nuevo', onPressed: create),
  ],
  onChanged: filter,
  onSubmitted: search,
  onClose: () => filter(''),
  // Opcional: abrir o cerrar desde fuera.
  searchController: searchController,
)
```

Colores y tamaños: `color` (el vidrio del respaldo), `iconColor`,
`textStyle`, `placeholderStyle`, `cursorColor`, `height`, `gap`; íconos
`searchSfSymbol` / `searchIcon` / `materialSearchIcon` y `closeIcon` /
`materialCloseIcon`. Los botones de `actions` llevan `onPressed`, número y
punto, sin menús.

### Botones unidos con un menú con secciones dentro

```dart
GlassBarGroup(items: [
  GlassBarItem(icon: Icons.call, sfSymbol: 'phone', tooltip: 'Llamar', onPressed: call),
  GlassBarItem(
    icon: Icons.more_horiz,
    sfSymbol: 'ellipsis',
    tooltip: 'Más',
    onPressed: null,
    sections: const [
      GlassMenuSection(title: 'Elemento', items: [
        GlassMenuItem(value: 'pin', label: 'Fijar', sfSymbol: 'pin', icon: Icons.push_pin),
      ]),
      GlassMenuSection(items: [
        GlassMenuItem(value: 'delete', label: 'Borrar', sfSymbol: 'trash',
            icon: Icons.delete, destructive: true),
      ]),
    ],
    onSectionSelected: (value) => ...,
  ),
]);
```

`CNGlassButtonGroup` de `cupertino_native_better` une los botones pero sus
botones con menú solo aceptan una lista plana. Cuando algún `GlassBarItem`
trae `sections`, `GlassBarGroup` usa la vista propia del kit
(`ios/Classes/LGKMenuGroupView.swift`):

- `GlassEffectContainer` con un `HStack` de círculos de 44 pt; cada uno lleva
  `.glassEffect(.regular.interactive(), in: Circle())` y
  `.glassEffectUnion(id:namespace:)`, que funde los círculos en una cápsula.
  Cada botón pone su propio vidrio (y no uno detrás de toda la fila) para que
  el toque llegue al botón.
- Un botón con secciones es un `Menu` de SwiftUI con `Section`: la sección
  con título lo muestra en gris y las sin título se separan con una línea,
  como un `UIMenu` con hijos `.displayInline`. `destructive` usa
  `Button(role: .destructive)`.
- Canal `liquid_glass_kit/menu_group_<id>` (nombre histórico, se conserva): Dart manda `update`; la vista
  manda `pressed {index}` y `selected {index, value}`.

Los botones de esta cápsula llevan globo (`badge`, `badgeColor`,
`badgeTextColor`) o punto (`dot`) como los de `GlassBarGroup`. Límite de la
v0.1: los íconos del menú usan el color del sistema (sin color propio).

## Requisitos

- Flutter 3.38+ y Dart 3.10+.
- iOS: compilar con **Xcode 26** (SDK de iOS 26). El destino mínimo puede ser
  iOS 15: el vidrio aparece solo en iOS 26+.
- CocoaPods (el podspec está en `ios/`).

## Pruebas

```sh
flutter analyze && flutter test
cd example && flutter test
```

El CI (`.github/workflows/ci.yml`) corre lo anterior y además compila la app
de ejemplo para iOS en macOS con Xcode 26, así el Swift se verifica antes de
llevarlo a una app. Necesita GitHub Actions habilitado en la cuenta (hoy no
corre por la facturación): mientras tanto, el Swift lo compila el CI de la
app que lo usa (Xcode Cloud).

## Usarlo desde una app con git subtree

Las apps lo llevan copiado en `packages/adaptive_native_kit` con
[git subtree](https://git-scm.com/book/en/v2/Git-Tools-Advanced-Merging#_subtree_merge)
(sin credenciales en el CI de la app, porque el código queda dentro del repo):

```sh
# primera vez
git subtree add --prefix packages/adaptive_native_kit \
  https://github.com/irving2291/adaptive_native_kit.git v0.13.0 --squash

# actualizar a otra versión
git subtree pull --prefix packages/adaptive_native_kit \
  https://github.com/irving2291/adaptive_native_kit.git v0.13.0 --squash
```

Los cambios se hacen aquí (en este repo), con su versión y tag; la app solo
hace `subtree pull`.

## Documentación de Apple

- HIG, Materials (Liquid Glass): https://developer.apple.com/design/human-interface-guidelines/materials
- HIG, Toolbars: https://developer.apple.com/design/human-interface-guidelines/toolbars
- HIG, Tab bars: https://developer.apple.com/design/human-interface-guidelines/tab-bars
- HIG, Pull-down buttons y Menus: https://developer.apple.com/design/human-interface-guidelines/pull-down-buttons
- HIG, Sheets: https://developer.apple.com/design/human-interface-guidelines/sheets
- `glassEffect(_:in:)`: https://developer.apple.com/documentation/swiftui/view/glasseffect(_:in:)
- `GlassEffectContainer`: https://developer.apple.com/documentation/swiftui/glasseffectcontainer
- `glassEffectID(_:in:)`: https://developer.apple.com/documentation/swiftui/view/glasseffectid(_:in:)
- `Glass.interactive(_:)`: https://developer.apple.com/documentation/swiftui/glass/interactive(_:)
- Applying Liquid Glass to custom views: https://developer.apple.com/documentation/swiftui/applying-liquid-glass-to-custom-views
- `UIGlassEffect` / `UIGlassContainerEffect`: https://developer.apple.com/documentation/uikit/uiglasseffect, https://developer.apple.com/documentation/uikit/uiglasscontainereffect
- `searchToolbarBehavior(_:)`: https://developer.apple.com/documentation/swiftui/view/searchtoolbarbehavior(_:)
- HIG, Search fields: https://developer.apple.com/design/human-interface-guidelines/search-fields
- `UIScrollEdgeEffect`: https://developer.apple.com/documentation/uikit/uiscrolledgeeffect
- Adopting Liquid Glass: https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass
- HIG, Components: https://developer.apple.com/design/human-interface-guidelines/components

## Licencia

MIT (ver [LICENSE](LICENSE)). Las dependencias conservan las suyas:
`cupertino_native_better` (MIT) y Flutter (BSD-3-Clause).
