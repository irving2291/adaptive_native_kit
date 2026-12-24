# Changelog

## 0.13.0

Buscador que se abre, transición líquida y brillo con rebote al tocar. La
API sube de versión menor porque suma piezas y un valor al tema; lo que ya
existía se usa igual.

- **`GlassExpandingSearch`** (nuevo) y **`GlassSearchController`**: un botón
  de búsqueda, solo o en un grupo de vidrio con otros (`actions`, como
  «+»), que al tocarlo se convierte en un campo a lo ancho con la X de
  cerrar al lado, y al cerrar vuelve a ser el botón. `controller`,
  `placeholder`, `onChanged`, `onSubmitted`, `onOpen`, `onClose`,
  `leading`, `autofocus`, `clearOnClose`, colores, tamaños e íconos.
  - iOS 26+: una vista propia de SwiftUI
    (`ios/Classes/LGKSearchGroupView.swift`, tipo
    `liquid_glass_kit/search_group`) con `GlassEffectContainer` y
    `glassEffectID`: el grupo y el campo son la misma forma de vidrio y la X
    sale del campo como una gota que se separa. Vidrio `.interactive()`.
    El texto es un campo de Flutter sobre el vidrio.
  - iOS anterior y Android: el mismo movimiento en Flutter con un resorte y
    un cuello de metaball entre el campo y la X (un `Path`, sin shaders).
    En Android, íconos y colores de Material 3, y el botón atrás cierra el
    buscador.
- **`GlassPressEffect`** (nuevo): el brillo que sigue al dedo y el rebote
  con resorte del vidrio interactivo de iOS 26, dibujados en Flutter. Lo
  llevan los respaldos de `GlassIconButton`, `GlassBarButton`, los botones
  de `GlassBarGroup`, `GlassFloatingButton`, `GlassButton` y
  `GlassCloseButton` (en Android solo el rebote: la onda de Material ya es
  el brillo). Con Reducir movimiento no crece.
- **`LiquidGlassThemeData.pressEffect`** (nuevo, `true` por defecto): en
  `false` quita el brillo y el rebote del respaldo en toda la app.
- **`GlassMenuGroup`** (los botones de barra en iOS 26+):
  - el vidrio `.interactive()` envuelve los botones en vez de ir de fondo
    detrás de ellos, para que el toque llegue al vidrio (brillo y rebote);
    con un menú abierto el vidrio pasa a `.identity`;
  - la vista nativa es 8 pt más grande por lado que el widget, para que el
    vidrio crezca sin recortarse (el widget ocupa lo mismo que antes);
  - toma el toque al apoyar el dedo (`EagerGestureRecognizer`): dentro de
    algo que se desplaza, Flutter retenía el toque hasta soltar y el vidrio
    no llegaba a reaccionar;
  - los botones que entran o salen se funden con un resorte y el ancho de
    la cápsula cambia con una animación.
- Example: «Buscador que se abre» en Piezas.
- El Swift nuevo y el cambiado no se pudieron compilar en esta máquina
  (Windows, sin Xcode): se verifican en Xcode Cloud / TestFlight.

## 0.12.1

Sube `cupertino_native_better` a 2.25.x (`>=2.25.1 <2.26.0`, antes
`>=2.24.2 <2.25.0`). La API del kit no cambia. El podspec pasa a 0.12.1.

Lo que trae 2.25.0 y 2.25.1 y toca piezas del kit:

- Un menú que sigue abierto mientras su widget se reconstruye con otras
  entradas ejecuta la acción de la entrada que se eligió, no la de la versión
  nueva (#259). En el kit, eso cubre `GlassContextMenu`.
- En iOS 26 la barra de pestañas (`GlassTabBar`) aparece ya sobre la
  pestaña elegida, en vez de deslizar la selección desde la primera al
  arrancar o al volver a crearse (#261).
- Una imagen a varios colores en una pestaña conserva sus colores (#258).
- `CNTabBar.onItemFrames` es nuevo en el paquete de base; el kit no lo
  expone todavía.

## 0.12.0

El paquete pasa a llamarse **adaptive_native_kit** y une los dos que había:
`liquid_glass_kit` (iOS) y `material_expressive_kit` (Android, 0.1.0,
commit `8b9da07` de su repo).

- Nuevo nombre e import: `package:adaptive_native_kit/adaptive_native_kit.dart`
  (antes `package:liquid_glass_kit/liquid_glass_kit.dart` y
  `package:material_expressive_kit/material_expressive_kit.dart`). Las APIs
  públicas no cambian: los mismos `Glass*`, `showGlass*` y `M3*`.
- Las piezas de Material 3 viven en `lib/src/material/` y salen por el
  mismo import. Ya no hay dependencia por git (pub.dev no las admite) ni
  hace falta `dependency_overrides` en las apps.
- El podspec es `ios/adaptive_native_kit.podspec`. Se conservan a propósito
  la clase `LiquidGlassKitPlugin`, el tipo de vista
  `liquid_glass_kit/menu_group` y su canal (cambiarlos pide Swift y Dart a
  la vez, verificados en un iPhone).
- Repo: `irving2291/adaptive_native_kit` (GitHub redirige el nombre viejo).
- Guía para agentes de IA: `AGENTS.md` (y `CLAUDE.md`, que lo importa),
  la skill `skills/adaptive-native-kit/SKILL.md` con su referencia de API
  (`references/api.md`, generada con `tool/api_reference.sh`) y `llms.txt`.
  El README la enlaza.
- Las pruebas de `material_expressive_kit` pasan a `test/material/`.
- Licencia MIT (antes privada) y listo para `dart pub publish`: ya no lleva
  `publish_to: none`. Publicarlo lo hace el dueño (ver PUBLISHING.md).
- Sin cambios de comportamiento.

## 0.11.0

Los componentes de iOS 26 que faltaban, según la HIG (Components) y
«Adopting Liquid Glass». Cada uno es la vista nativa en iOS 26+ (cuando el
sistema la dibuja de Liquid Glass) con respaldo de Cupertino antes de iOS 26
y de Material 3 en Android.

- `GlassSegmentedControl` / `GlassSegment`: `UISegmentedControl` (32 pt),
  `CupertinoSlidingSegmentedControl`, `SegmentedButton` de M3.
- `GlassSlider`: `UISlider` con el pulgar de vidrio, pasos, marcas y
  `neutralValue` de iOS 26; íconos en los extremos. `CupertinoSlider` (con
  vibración en cada paso) y `Slider` de M3.
- `GlassStepper`: `UIStepper`; réplica de 94 × 32 pt con repetición al
  mantener pulsado; en Android, − y + tonales.
- `GlassPageControl`: `UIPageControl` (sigue y mueve un `PageController`);
  réplica de puntos de 7 pt; en Android, la píldora del acento.
- `GlassProgressBar` y `GlassActivityIndicator`: la barra de 4 pt de
  `UIProgressView` (animada) y la ruedita de 20 / 37 pt, dibujadas en Flutter
  (no llevan vidrio); `LinearProgressIndicator` / `CircularProgressIndicator`
  en Android.
- `GlassGauge` / `GlassGaugeStyle`: el `Gauge` de SwiftUI (anillo, anillo
  de capacidad, barra y línea) con sus etiquetas; réplica en Flutter.
- `showGlassAlert` / `GlassAlertAction` / `GlassAlertTextField` /
  `GlassAlertResult`: `UIAlertController` `.alert` de vidrio con campos de
  texto; `CupertinoAlertDialog`; `AlertDialog` de M3.
- `showGlassPopover`: contenido propio en un globo de Liquid Glass anclado a
  un control, arriba o abajo según el espacio.
- `GlassContextMenu`: el menú contextual del sistema con la vista previa
  levantada (`UIContextMenuInteraction`), con las mismas `GlassMenuSection`
  de los menús; `CupertinoContextMenu`; menú de M3 en el punto pulsado.
- `GlassTextField` (`.secure`, `.multiline`) y `GlassTokenField`: campo de
  12 pt de radio con borrar, campo seguro, editor de varias líneas y fichas
  del acento; `TextField` relleno e `InputChip` de M3.
- `GlassListSection`, `GlassListRow`, `GlassListAccessory` y
  `GlassDisclosureGroup`: la lista agrupada (26 pt de radio en iOS 26, 10 pt
  antes), filas con valor, `>` o ✓, y el grupo que se despliega con el
  chevrón que gira; tarjetas, `ListTile` y `ExpansionTile` de M3.
- `GlassWheelPicker`: la rueda de `UIPickerView` (216 pt, filas de 32 pt);
  `DropdownMenu` de M3.
- `GlassColorWell` / `showGlassColorGrid`: `UIColorWell` con el selector de
  color del sistema; respaldo con la cuadrícula de colores.
- `GlassDatePicker(mode:)` / `GlassDatePickerMode`: también hora, y día y
  hora (`showTimePicker` en Android).
- `GlassButton` / `GlassButtonStyle`: botón con texto y SF Symbol en
  `.glass()`, `.prominentGlass()` o `.clearGlass()`.
- `GlassCloseButton`: la ✕ de vidrio de iOS 26 (`Button(role: .close)`).
- `GlassBadge`: el globo con número o punto.
- `GlassScrollEdgeEffect` / `GlassScrollEdge`: `UIScrollEdgeEffect`
  (`.soft` o `.hard`, arriba o abajo) para barras propias.
- `GlassTabBar`: `search` (`GlassTabSearch`, la pestaña de búsqueda de
  iOS 26, `UISearchTab`) y `bottomAccessory` (el accesorio de abajo,
  `tabViewBottomAccessory`, que se mete en línea al recogerse la barra).
- `showGlassSheet(detents:)`: las alturas de la hoja (`.medium()`,
  `.large()` o fracciones); `GlassSheetMetrics.large`.
- Preparación para pub.dev: `pubspec` con `homepage`, `repository`,
  `issue_tracker`, `topics` y `platforms`; `cupertino_native_better`
  acepta los parches de 2.24.x. Sigue `publish_to: none` (ver
  `PUBLISHING.md`).

## 0.10.0

- `GlassSwitch`: el interruptor de iOS 26. En iOS 26+ es el `UISwitch` del
  sistema (`CNSwitch`): el pulgar se estira y se vuelve de Liquid Glass
  mientras se toca o arrastra, del acento encendido y gris apagado. Antes de
  iOS 26 es `CupertinoSwitch`; en Android, el `Switch` de Material 3 con ✓
  en el pulgar.
- `showGlassConfirmation` / `GlassConfirmAction` / `showGlassConfirm`:
  confirmar una acción con un globo anclado al botón que la abrió
  (`anchor`). En iOS 26+ es la hoja de acciones del sistema presentada
  desde el botón (popover de Liquid Glass con flecha, arriba o abajo según
  el espacio), con título, mensaje y la acción destructiva en rojo. Tocar
  fuera cancela. Antes de iOS 26, la hoja de acciones de Cupertino; en
  Android, el diálogo de Material 3. `glassAnchorRect(context)` da el
  rectángulo en pantalla de un widget.
- `GlassDatePicker`: la cápsula de fecha de iOS 26 (`UIDatePicker`
  compacto, `CNDatePicker`). Al tocarla, el calendario sale en una tarjeta
  flotante de Liquid Glass anclada a ella, con mes y año, chevrón al
  selector de mes y año, flechas de mes y los días en el idioma de la app.
  En Android, una cápsula tonal que abre el calendario de Material.
- `showGlassDatePicker`: elegir un día desde una fila o un botón. En iOS 26+
  es el calendario del sistema en una tarjeta flotante (no una hoja) arriba
  o abajo del ancla; tocar un día lo elige. Antes de iOS 26, la rueda en la
  misma tarjeta con «Listo»; en Android, el calendario de Material.
- `GlassDateRangeFields`: un rango con dos filas («Desde» / «Hasta»); cada
  cápsula limita a la otra.

## 0.9.0

- `GlassSwipeActions` / `GlassSwipeAction`: deslizar una fila para ver sus
  acciones a los dos lados, como Mail y Mensajes de iOS 26. Deslizar a la
  izquierda muestra `trailingActions` y a la derecha `leadingActions` (la
  primera de cada lista va en el borde). En iOS son botones redondos con su
  nombre debajo que crecen mientras se desliza, y la fila se redondea y se
  queda abierta. Hasta el fondo (`trailingFullSwipe` / `leadingFullSwipe`),
  el primer botón se estira en una pastilla, vibra al cruzar el umbral y al
  soltar hace la acción. Cada acción admite `confirm`. Con `dismissesRow`
  (por defecto en las `destructive`) la fila se va de lado y se cierra su
  alto antes de `onPressed` y `onDismissed`. Tocar un botón hace la acción.
  Tocar fuera, tocar la fila, desplazar la lista o deslizar de vuelta la
  cierra. `borderRadius` para filas dentro de tarjetas redondeadas. Las
  acciones también van para VoiceOver y TalkBack. En Android es el gesto de
  Material: la fila entera sobre el color de la primera acción de ese lado,
  con vibración en el umbral.
- Un solo menú de acciones: `GlassMenuButton`, `GlassMenuButton.plain` y los
  botones con menú de `GlassBarGroup` usan la misma vista nativa
  (`GlassMenuGroup`). Es un `UIButton` con el `UIMenu` del sistema que avisa
  cuándo se abre y se cierra el menú. Mientras el menú está abierto, el
  botón (su vidrio y sus íconos) se oculta: el menú sale de su lugar y al
  cerrarse vuelve el botón. Antes el círculo de vidrio seguía visible detrás
  del menú. `.plain` ya no usa `CNPopupMenuButton`
  (`GlassMenuGroup(plain: true)`).
- Medidas de la barra de iOS 26 en `GlassBarGroup` / `GlassMenuGroup`: 48 pt
  por botón y 8 pt entre botones (dos botones: 104 × 44; antes 36 pt y
  80 × 44), SF Symbols de 22 pt (antes 17), y 12 pt entre los botones de la
  barra (`GlassBarButton.gap`, antes 8) en `GlassAppBar` y
  `GlassLargeTitleList`.

## 0.8.0

- Menús en Android con Material 3 (`MenuAnchor` de `material_expressive_kit`):
  `GlassMenuButton`, los menús de `GlassBarGroup` (con `menu` o con
  `sections`) y `GlassSelectMenu`, con títulos de sección, íconos de 24 dp
  y filas de 48 dp. iOS anterior a 26 sigue con el desplegable de siempre.
- `materialIcon` (opcional) en `GlassTabItem` (más `selectedMaterialIcon`),
  `GlassBarItem`, `GlassMenuAction`, `GlassMenuItem`, `GlassSelectOption`,
  `GlassBarButton`, `GlassIconButton` y `GlassFloatingButton`: en Android va
  en lugar de `icon`, para usar Material Symbols. Sin `selectedMaterialIcon`
  la pestaña elegida lleva el mismo símbolo relleno (`Icon.fill`).

## 0.7.0

- Android usa las piezas de Material 3 de `material_expressive_kit` 0.1.0
  (nueva dependencia por git, con tag) en lugar del respaldo propio. iOS
  anterior a 26 sigue con el respaldo de siempre.
- `GlassSupport.usesMaterial(context)`: Android (la plataforma del tema).
- `GlassAppBar` → `M3TopAppBar` (título a la izquierda, subtítulo, superficie
  al pasar contenido por debajo); `GlassActionBar` → `M3ActionBar`, sin
  línea.
- `GlassBarButton`, `GlassIconButton` (tonal; lleno si `prominent`),
  `GlassFloatingButton` y los botones sin menú de `GlassBarGroup` →
  `M3IconButton` / `M3FloatingButton`, siempre con 48 dp de área táctil.
- `GlassSearchField` → `M3SearchField` (`SearchBar` de M3).
- `GlassTabBar` → `M3NavigationBar` y `GlassSidebar` → `M3NavigationRail`,
  con el ícono relleno en el destino elegido.
- `GlassLargeTitleList` → `M3LargeTitleScrollView` (top app bar large de M3
  que se encoge), y `GlassLargeTitleList.enabledFor` también es verdadero
  en un teléfono Android.
- `GlassComposerBar` → `M3ComposerBar`: 48 dp, onda y nombre para TalkBack
  en la acción.
- En Android ya no se usan `iconButtonFallbackBuilder` ni
  `searchFieldFallbackBuilder`: quedan para iOS anterior a 26.

## 0.6.0

- `GlassMenuButton.plain`: el mismo menú de acciones (pull-down) sobre un
  ícono sin vidrio propio, para ir dentro de otra superficie, como el clip
  de una barra de escribir. En iOS 26+ es un `UIButton` simple con el
  `UIMenu` del sistema (`CNPopupMenuButton.icon` con estilo `.plain` y
  `showsMenuAsPrimaryAction`): el menú de vidrio crece desde el ícono, con
  el SF Symbol de cada opción, las opciones destructivas en rojo y las
  secciones con título como submenús `.inline`. `size`, `iconSize`,
  `foregroundColor` y `enabled`.
- `GlassMenuButton(enabled: false)` también en el círculo de la barra.
- El respaldo de los menús de acciones (`GlassMenuButton` y
  `GlassBarItem.menu`) es el menú desplegable de Material anclado al botón
  también en iOS anterior a 26, como el de `GlassSelectMenu`. Antes era la
  hoja de acciones de Cupertino, que sale desde abajo y no se ancla al botón.
- `GlassMenuButton.nativeEntries` y `GlassMenuButton.valueAtPath`, públicos,
  para probar el menú nativo.

## 0.5.1

- `GlassActionBar`: la barra es del alto de sus botones. El estado iba en un
  `Align`, que dentro de `Scaffold.bottomNavigationBar` (alto suelto hasta
  toda la pantalla) se estiraba a la pantalla entera: la barra se comía el
  cuerpo, que quedaba vacío, y los botones flotaban a media pantalla. Pasaba
  con cualquier `status` en iOS 26+, y en el respaldo con un `status` que
  trajera su propio `Align`.

## 0.5.0

- `GlassSelectMenu`: elegir un valor entre pocas opciones. En iOS 26+ es el
  pop-up button del sistema (`CNPopUpButton`: `UIButton` con `UIMenu` y
  `changesSelectionAsPrimaryAction`): el valor con ⌃⌄ en el acento abre un
  menú de vidrio anclado al botón, con ícono por opción, ✓ en la elegida y
  secciones con título. En el respaldo, el menú desplegable de Material 3
  (`MenuAnchor`) con ✓. Con ejemplo en la app del paquete.

## 0.4.0

- Las hojas con el vidrio de iOS 26: `showGlassSheet` flota con 8 pt de
  margen y el vidrio del sistema a media altura, y a altura completa se pega a
  los bordes y es opaca, como `UISheetPresentationController`. La hoja
  flotante del iPad también es de vidrio.
- `showGlassModalSheet`: la hoja del alto de su contenido, de vidrio en
  iOS 26+ y la de Material 3 en el respaldo.
- `GlassSheetBackground` y `GlassSheetGrabber`, públicos, para hojas
  propias; `GlassSheetMetrics.floatingInset`, `fullFrom` y `expansionFor`.
- `GlassTabBar`: la cápsula baja a la altura de la del sistema. El
  `UITabBar` ya deja la zona segura de abajo dentro de su altura y la barra
  la sumaba otra vez.

## 0.3.3

- `GlassAppBar.extendsBody` y `GlassAppBar.contentTop`: en iOS 26+ el
  contenido de la pantalla pasa por detrás de la barra, como en las pestañas.

## 0.3.2

- El menú de Material de `GlassMenuButton` corta las opciones largas con
  «…» en vez de desbordarse.

## 0.3.1

- `GlassAppBar(centerTitle: false)` deja el título a la izquierda también en
  iOS 26+ (una cápsula al lado de volver).

## 0.3.0

- Los botones de la barra (`GlassBarGroup`, `GlassBarButton`,
  `GlassMenuButton`) usan todos la vista propia `GlassMenuGroup`: una sola
  capa de vidrio con forma `Capsule()` (radio = alto / 2) detrás de los
  botones. Antes cada botón era un círculo de vidrio y un
  `GlassEffectContainer` los fundía; esa mezcla dejaba el borde ondulado.
- Medidas de la barra: 44 pt de alto, un botón solo es un círculo de 44 pt y
  en una cápsula cada botón mide 36 pt con 4 pt en las puntas (dos botones:
  80 × 44). La vista de Flutter tiene exactamente ese tamaño, así nada se
  estira.
- Íconos: SF Symbols de 17 pt, peso regular y escala media.
- El material no cambia: `.regular`, interactivo.
- Un menú simple (`GlassBarItem.menu`) va como una sección sin título.

## 0.2.0

- `GlassAppBar`: la barra de arriba de una pantalla en lugar del `AppBar` de
  Material. En iOS 26+ no tiene fondo, lleva volver de vidrio, título y
  subtítulo centrados, las acciones juntas en una cápsula y el efecto de
  borde `.soft` detrás.
- `GlassActionBar`: la barra de acciones de abajo (guardar, publicar). En
  iOS 26+ son cápsulas de vidrio sin franja, con la acción principal teñida.
- Solo Dart: el código nativo no cambia.

## 0.1.1

- `GlassMenuGroup`: los botones llevan globo con su color o punto, como en
  `GlassBarGroup`, también los que abren un menú con secciones.

## 0.1.0

Primera versión, a partir de los componentes de vidrio de una app en
producción, sin nada propio de esa app.

- `LiquidGlassTheme` / `LiquidGlassThemeData` (también como `ThemeExtension`): color de acento, globos,
  colores de los respaldos y ancho de tableta; respaldos propios con
  `iconButtonFallbackBuilder` y `searchFieldFallbackBuilder`.
- Tab bar flotante que se recoge, barra lateral, botones de vidrio (sueltos,
  prominentes, flotantes, volver), grupo de botones unidos, menú desplegable
  con secciones, efecto de borde `.soft`, lista con título grande, buscador,
  hoja (page sheet / form sheet) con «Listo» en cápsula, superficie de vidrio,
  panel inferior flotante, barra de escribir flotante y `MeasureHeight`.
- Nuevo en Swift: `GlassMenuGroup`, la cápsula de botones unidos con menús con
  secciones dentro (`GlassEffectContainer` + `glassEffectUnion` + `Menu` con
  `Section`).

## material_expressive_kit 0.1.0

- Primera versión: la mitad de Android de `liquid_glass_kit`.
- `M3Support.isMaterial`: Material 3 en Android (y Fuchsia, Linux,
  Windows); en iOS y macOS cada pieza deja el lugar a quien la usa.
- `MaterialExpressiveThemeData` / `MaterialExpressiveTheme`: cortes de las
  clases de ventana y colores de marca, como extensión del tema o widget.
- `M3Theme.colorScheme` (`ColorScheme.fromSeed` con todos los roles
  tonales, más los colores de marca encima) y `M3Theme.textTheme` (la
  escala de M3). `TextStyle.emphasized` y los resortes de `M3Motion`.
- `M3SystemBars`: edge-to-edge en Android 14 y anteriores y las dos barras
  del sistema transparentes, sin velo.
- `M3WindowWidth`: compact, medium, expanded, large y extraLarge.
- `M3IconButton` (estándar, tonal y lleno, siempre con 48 dp), `M3Badge` y
  `M3FloatingButton`.
- `M3TopAppBar` (small, con subtítulo) y `M3ActionBar`.
- `M3SearchField` (`SearchBar` de M3 en el contenido).
- `M3ComposerBar` y `M3ComposerAction`: barra de escribir con 48 dp, onda y
  nombre para TalkBack.
- `M3NavigationBar` y `M3NavigationRail`, con el ícono relleno en el
  destino elegido.
- `M3LargeTitleScrollView`: top app bar large o medium que se encoge.
- `M3MenuButton`, `M3SelectMenu` y `m3MenuChildren`: menús de M3 con
  títulos de sección, íconos de 24 dp y filas de 48 dp.
- `M3Notice`: snackbar abajo y anuncio para TalkBack.
- `M3SelectionAppBar`: barra contextual del modo selección.
