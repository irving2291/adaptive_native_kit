# Changelog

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
