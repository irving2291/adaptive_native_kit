# Changelog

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
