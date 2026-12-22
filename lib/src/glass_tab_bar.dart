import 'dart:math' as math;

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';
import 'package:material_expressive_kit/material_expressive_kit.dart'
    show M3NavItem, M3NavigationBar, M3NavigationRail;

import 'glass_buttons.dart';
import 'glass_support.dart';
import 'glass_surface.dart';
import 'glass_theme.dart';

/// Una pestaña de [GlassTabBar] o [GlassSidebar].
class GlassTabItem {
  /// El ícono del respaldo (iOS anterior a 26, y Android sin
  /// [materialIcon]).
  final IconData icon;

  /// En Android (Material 3): el Material Symbol de la pestaña, y el de la
  /// elegida. Sin [selectedMaterialIcon], el mismo con relleno
  /// (`Icon.fill`), que los Material Symbols tienen como eje variable.
  final IconData? materialIcon;
  final IconData? selectedMaterialIcon;

  /// El SF Symbol de la pestaña sin elegir, y el de la elegida. Apple pide
  /// los rellenos para la elegida («Prefer filled symbols»).
  final String sfSymbol;
  final String activeSfSymbol;

  /// Una sola palabra, como pide Apple («Use single words whenever possible»).
  final String label;

  /// Cuántos esperan en la pestaña (0: sin globo).
  final int badge;

  const GlassTabItem({
    required this.icon,
    required this.sfSymbol,
    required this.activeSfSymbol,
    required this.label,
    this.materialIcon,
    this.selectedMaterialIcon,
    this.badge = 0,
  });
}

/// La pestaña de búsqueda de [GlassTabBar] (`UISearchTab`).
@immutable
class GlassTabSearch {
  final String label;
  final String placeholder;

  /// El SF Symbol del círculo (iOS 26+).
  final String sfSymbol;

  /// El ícono de la pestaña en el respaldo y en Android.
  final IconData icon;
  final IconData? materialIcon;

  /// Lo escrito en el buscador de la barra (iOS 26+), mientras se escribe.
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Se abrió (true) o se cerró (false) la búsqueda. Antes de iOS 26 y en
  /// Android, tocar la pestaña llama con true: la app abre su pantalla de
  /// búsqueda.
  final ValueChanged<bool>? onActiveChanged;

  const GlassTabSearch({
    required this.label,
    required this.placeholder,
    this.sfSymbol = 'magnifyingglass',
    this.icon = Icons.search,
    this.materialIcon,
    this.onChanged,
    this.onSubmitted,
    this.onActiveChanged,
  });
}

/// El lado de la cápsula de la barra recogida.
const double kGlassMinimizedTabSize = 48;

String _badgeText(int n) => n > 99 ? '99+' : '$n';

/// Los SF Symbols van sin tamaño propio (0): así el `UITabBar` los dibuja
/// en su escala estándar, la de las barras del sistema, en vez de a 24 pt.
List<CNTabBarItem> _nativeItems(List<GlassTabItem> items) => [
  for (final item in items)
    CNTabBarItem(
      label: item.label,
      icon: CNSymbol(item.sfSymbol, size: 0),
      activeIcon: CNSymbol(item.activeSfSymbol, size: 0),
      badge: item.badge > 0 ? _badgeText(item.badge) : null,
    ),
];

/// Las pestañas para Material 3: el mismo ícono, relleno en la elegida.
List<M3NavItem> _m3Items(List<GlassTabItem> items) => [
  for (final item in items)
    M3NavItem(
      icon: item.materialIcon ?? item.icon,
      selectedIcon: item.selectedMaterialIcon,
      label: item.label,
      badge: item.badge,
    ),
];

/// Cuántas pestañas puede tener la barra nativa: Apple pide pocas (y la de
/// iOS no pasa de cinco sin abrir «Más»); con una sola no hay barra.
bool _nativeFits(List<GlassTabItem> items) =>
    items.length >= 2 && items.length <= 5;

/// La barra de pestañas de abajo, en el teléfono.
///
/// En iOS 26+ es el `UITabBar` del sistema: la cápsula de vidrio que flota
/// separada del borde, con la pestaña elegida en una píldora de vidrio y el
/// globo rojo del sistema. Va en `Scaffold.bottomNavigationBar` con
/// `extendBody: true`, para que el contenido se vea pasar por detrás, y con
/// el efecto de borde de iOS 26 (`UIScrollEdgeEffect`) debajo, que difumina
/// lo que pasa por detrás para que la barra se siga leyendo.
///
/// Con [minimized] la barra se recoge, como con `tabBarMinimizeBehavior`
/// `.onScrollDown` (HIG, Tab bars; Adopting Liquid Glass: «Tab bars can help
/// elevate the underlying content by receding when a person scrolls»): baja
/// y queda una cápsula de vidrio con la pestaña abierta, abajo a la
/// izquierda; tocarla ([onExpand]) o subir la lista la trae de vuelta. Con
/// Reducir movimiento cambia sin animación.
///
/// [search] agrega la pestaña de búsqueda de iOS 26 (`UISearchTab`, `Tab(role:
/// .search)`): un círculo de vidrio aparte al final de la barra que, al
/// tocarlo, se vuelve el buscador del sistema en la misma barra.
///
/// [bottomAccessory] es el accesorio de abajo de iOS 26
/// (`tabViewBottomAccessory`, como el reproductor de Música): una cápsula de
/// vidrio de 48 pt encima de la barra; con la barra recogida se mete en
/// línea, al lado de la cápsula de la pestaña.
///
/// Antes de iOS 26 y en Android es la `NavigationBar` de Material 3 de
/// siempre, con la píldora del indicador y el globo del acento, y nunca se
/// recoge; la búsqueda es una pestaña más al final que llama a
/// [GlassTabSearch.onActiveChanged] y el accesorio, una franja encima.
class GlassTabBar extends StatelessWidget {
  final List<GlassTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// El color de lo que pasa por detrás, hacia el que el efecto de borde
  /// funde el contenido. Por defecto, la superficie de las listas.
  final Color? contentColor;

  /// Recogida (solo iOS 26+).
  final bool minimized;

  /// Tocar la cápsula de la barra recogida.
  final VoidCallback? onExpand;

  /// La pestaña de búsqueda (opcional).
  final GlassTabSearch? search;

  /// El accesorio de abajo (opcional): una fila corta y propia, como un
  /// reproductor o una llamada en curso.
  final Widget? bottomAccessory;

  const GlassTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.contentColor,
    this.minimized = false,
    this.onExpand,
    this.search,
    this.bottomAccessory,
  });

  /// Cuánto tarda en recogerse o volver.
  static const Duration minimizeDuration = Duration(milliseconds: 320);

  /// El alto de la cápsula de [bottomAccessory].
  static const double accessoryHeight = 48;

  /// Si esta barra flota sobre el contenido (y la pantalla debe usar
  /// `extendBody: true` y dejar sitio abajo en sus listas).
  static bool floats(BuildContext context, int itemCount) =>
      GlassSupport.isNative(context) && itemCount >= 2 && itemCount <= 5;

  @override
  Widget build(BuildContext context) {
    final accessory = bottomAccessory;
    final bar = _bar(context);
    if (accessory == null) return bar;
    if (GlassSupport.isNative(context) && _nativeFits(items)) {
      final duration = MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : minimizeDuration;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: duration,
            curve: Curves.easeOutCubic,
            child: minimized
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: SizedBox(
                      key: const Key('glass-tab-accessory'),
                      height: accessoryHeight,
                      child: GlassSurface(child: Center(child: accessory)),
                    ),
                  ),
          ),
          bar,
        ],
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          key: const Key('glass-tab-accessory'),
          color: GlassSupport.usesMaterial(context)
              ? scheme.surfaceContainer
              : context.glassColors.bar,
          child: SizedBox(
            height: accessoryHeight + 8,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(child: accessory),
            ),
          ),
        ),
        bar,
      ],
    );
  }

  void _onFallbackTap(int i) {
    if (i < items.length) {
      onTap(i);
    } else {
      search?.onActiveChanged?.call(true);
    }
  }

  Widget _bar(BuildContext context) {
    final search = this.search;
    if (GlassSupport.usesMaterial(context)) {
      return M3NavigationBar(
        items: [
          ..._m3Items(items),
          if (search != null)
            M3NavItem(
              icon: search.materialIcon ?? search.icon,
              label: search.label,
            ),
        ],
        currentIndex: currentIndex,
        onTap: _onFallbackTap,
      );
    }
    final colors = context.glassColors;
    if (GlassSupport.isNative(context) && _nativeFits(items)) {
      final selected = items[currentIndex.clamp(0, items.length - 1)];
      final duration = MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : minimizeDuration;
      return Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) => CNScrollEdgeEffect(
                edge: CNScrollEdge.bottom,
                // Suave, no la banda `.hard` que `.automatic` pone en
                // iOS 27: solo la cápsula flota, el contenido se ve detrás.
                style: CNScrollEdgeStyle.soft,
                height: constraints.maxHeight,
                // Con Reducir transparencia el efecto es una banda opaca:
                // solo bajo el indicador de inicio, para no tapar contenido.
                reduceTransparencyHeight: MediaQuery.paddingOf(context).bottom,
                backgroundColor: contentColor ?? colors.bar,
              ),
            ),
          ),
          AnimatedSlide(
            offset: minimized ? const Offset(0, 1.6) : Offset.zero,
            duration: duration,
            curve: Curves.easeOutCubic,
            child: IgnorePointer(
              ignoring: minimized,
              // Sin la zona segura de abajo: el `UITabBar` ya la deja dentro
              // de su propia altura (sus ~83 pt bajo la píldora son 49 de
              // barra y 34 del indicador de inicio), como en un
              // `UITabBarController`. Con las dos, la cápsula quedaba 34 pt
              // más arriba que la del sistema.
              child: SafeArea(
                top: false,
                bottom: false,
                child: CNTabBar(
                  items: _nativeItems(items),
                  currentIndex: currentIndex,
                  onTap: onTap,
                  tint: colors.accentInk,
                  searchItem: search == null
                      ? null
                      : CNTabBarSearchItem(
                          icon: CNSymbol(search.sfSymbol),
                          label: search.label,
                          placeholder: search.placeholder,
                          onSearchChanged: search.onChanged,
                          onSearchSubmit: search.onSubmitted,
                          onSearchActiveChanged: search.onActiveChanged,
                        ),
                ),
              ),
            ),
          ),
          // La cápsula solo existe recogida: una platform view menos el
          // resto del tiempo. Entra desde abajo mientras la barra baja.
          if (minimized)
            PositionedDirectional(
              start: 20,
              // A la altura de la cápsula de la barra: su borde de abajo
              // queda donde termina la zona segura.
              bottom: math.max(MediaQuery.paddingOf(context).bottom, 8),
              child: TweenAnimationBuilder<Offset>(
                tween: Tween(begin: const Offset(0, 3), end: Offset.zero),
                duration: duration,
                curve: Curves.easeOutCubic,
                builder: (context, offset, child) =>
                    FractionalTranslation(translation: offset, child: child),
                child: GlassFloatingButton(
                  key: const Key('glass-tab-minimized'),
                  icon: selected.icon,
                  sfSymbol: selected.activeSfSymbol,
                  tooltip: selected.label,
                  badge: selected.badge,
                  size: kGlassMinimizedTabSize,
                  onPressed: onExpand ?? () {},
                ),
              ),
            ),
          // Con la barra recogida, el accesorio va en línea, al lado de la
          // cápsula de la pestaña.
          if (minimized && bottomAccessory != null)
            PositionedDirectional(
              start: 20 + kGlassMinimizedTabSize + 12,
              end: 20,
              bottom: math.max(MediaQuery.paddingOf(context).bottom, 8),
              height: kGlassMinimizedTabSize,
              child: GlassSurface(
                key: const Key('glass-tab-accessory-inline'),
                child: Center(child: bottomAccessory),
              ),
            ),
        ],
      );
    }

    // La barra de Material 3: la píldora del indicador detrás del ícono elegido
    // (ver `navigationBarTheme`) y el globo de no leídos.
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.separator, width: 0.5)),
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: _onFallbackTap,
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: _FallbackBadge(count: item.badge, child: Icon(item.icon)),
              label: item.label,
            ),
          if (search != null)
            NavigationDestination(
              key: const Key('glass-tab-search'),
              icon: Icon(search.icon),
              label: search.label,
            ),
        ],
      ),
    );
  }
}

/// La barra lateral de la tableta (pantallas de 840 pt o más).
///
/// En iPadOS 26+ es la barra lateral de vidrio del sistema (íconos y nombres
/// en un panel de Liquid Glass): Apple sugiere una barra lateral para una app
/// con varias secciones en el iPad. Antes de iOS 26 y en Android es el
/// `NavigationRail` de siempre, con nombres en las pantallas más anchas.
class GlassSidebar extends StatelessWidget {
  final List<GlassTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Con nombres al lado del ícono (pantallas muy anchas), en el respaldo.
  final bool extended;

  const GlassSidebar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.extended = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    if (GlassSupport.usesMaterial(context)) {
      return M3NavigationRail(
        items: _m3Items(items),
        currentIndex: currentIndex,
        onTap: onTap,
        extended: extended,
      );
    }
    if (GlassSupport.isNative(context) && items.isNotEmpty) {
      return SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: SizedBox(
            width: CNTabRail.sidebarWidth,
            child: CNTabRail(
              items: _nativeItems(items),
              currentIndex: currentIndex,
              onTap: onTap,
              style: CNTabRailStyle.sidebar,
              tint: colors.accentInk,
            ),
          ),
        ),
      );
    }

    return Container(
      color: colors.bar,
      child: NavigationRail(
        backgroundColor: colors.bar,
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        labelType: extended
            ? NavigationRailLabelType.none
            : NavigationRailLabelType.all,
        extended: extended,
        minWidth: 72,
        minExtendedWidth: 200,
        indicatorColor: colors.selectedIndicator,
        selectedIconTheme: IconThemeData(color: colors.accentInk, size: 22),
        unselectedIconTheme: IconThemeData(
          color: colors.mutedForeground,
          size: 22,
        ),
        selectedLabelTextStyle: TextStyle(
          color: colors.foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: colors.mutedForeground,
          fontSize: 11,
        ),
        destinations: [
          for (final item in items)
            NavigationRailDestination(
              icon: _FallbackBadge(count: item.badge, child: Icon(item.icon)),
              label: Text(item.label),
            ),
        ],
      ),
    );
  }
}

/// El globo del acento de la barra de siempre. Queda también con la
/// pestaña abierta: dice cuántas cosas esperan.
class _FallbackBadge extends StatelessWidget {
  final int count;
  final Widget child;

  const _FallbackBadge({required this.count, required this.child});

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return child;
    return Badge(
      label: Text(
        _badgeText(count),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: context.glassColors.onAccent,
        ),
      ),
      backgroundColor: context.glassColors.accent,
      child: child,
    );
  }
}
