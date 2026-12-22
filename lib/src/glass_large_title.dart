import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:material_expressive_kit/material_expressive_kit.dart'
    show M3LargeTitleScrollView;

import 'glass_bar_group.dart';
import 'glass_buttons.dart';
import 'glass_support.dart';
import 'glass_theme.dart';

/// Los botones de la barra de arriba que una pantalla con título grande
/// pone a la derecha de su barra. Quien arma las pestañas los pone aquí
/// (por ejemplo, notificaciones) y la pestaña los lee, porque con título
/// grande la barra es parte de la lista de la pestaña y no del contenedor.
class GlassBarActions extends InheritedWidget {
  final List<Widget> actions;

  const GlassBarActions({
    super.key,
    required this.actions,
    required super.child,
  });

  static List<Widget> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassBarActions>()?.actions ??
      const [];

  @override
  bool updateShouldNotify(GlassBarActions oldWidget) =>
      oldWidget.actions != actions;
}

/// Arma una lista con título grande alrededor de las filas de una pantalla:
/// la pantalla da sus filas (o lo que va en su lugar) y quien la contiene
/// pone el título, los botones y el encabezado. Ver [GlassLargeTitleList].
typedef GlassListFrame =
    Widget Function({
      Widget? placeholder,
      int itemCount,
      IndexedWidgetBuilder? itemBuilder,
      Future<void> Function()? onRefresh,
    });

/// Dónde va el título pequeño de la barra compacta.
enum GlassCompactTitleAlignment {
  /// A la izquierda, donde estaba el título grande; centrado si la barra
  /// tiene un botón a la izquierda (volver), como en iOS.
  auto,

  /// Siempre a la izquierda.
  leading,

  /// Siempre centrado.
  center,
}

/// Una lista con el título grande de iOS, que se encoge al hacer scroll.
///
/// Sigue a la barra de navegación de UIKit con `prefersLargeTitles`
/// (HIG, Toolbars: «Use a large title to help people stay oriented as they
/// navigate and scroll. By default, a large title transitions to a standard
/// title as people begin scrolling the content, and transitions back to large
/// when people scroll to the top»):
///
/// - Arriba, la fila de la barra (52 pt): [leading] a la izquierda y
///   [actions] a la derecha, en vidrio. No tiene fondo: el contenido pasa por
///   detrás y, en cuanto pasa, el efecto de borde del sistema
///   ([GlassTopEdge], `UIScrollEdgeEffect`) lo difumina bajo los botones
///   (Apple pide no poner fondos en las barras de iOS 26).
/// - Debajo, el título grande (34 pt en negrita, a 16 pt del borde), que sube
///   con la lista.
/// - El título pequeño (17 pt seminegrita) entra en la barra recién cuando el
///   grande terminó de pasar por detrás de ella, como en UIKit, y sale al
///   volver. Va a la izquierda, alineado con el grande; con un botón a la
///   izquierda, centrado ([compactTitleAlignment]).
/// - [header] (el buscador y los filtros) va debajo del título y sube con la
///   lista; el «tirar para actualizar» queda entre la barra y el título.
///
/// La barra nativa de UIKit solo se encoge con un `UIScrollView` nativo, y
/// esta lista es de Flutter: la barra está hecha aquí, con esas medidas.
///
/// Solo en el teléfono con iOS 26+ ([enabledFor]); en lo demás la pantalla
/// sigue con su barra de siempre.
///
/// https://developer.apple.com/design/human-interface-guidelines/toolbars
/// https://developer.apple.com/documentation/uikit/uinavigationbar/preferslargetitles
class GlassLargeTitleList extends StatefulWidget {
  final String title;
  final List<Widget> actions;

  /// Un botón a la izquierda de la barra (volver).
  final Widget? leading;
  final GlassCompactTitleAlignment compactTitleAlignment;
  final Widget? header;

  /// Tirar para actualizar; nulo, sin él.
  final Future<void> Function()? onRefresh;

  /// Las filas. Sin [placeholder] ni [slivers], la lista de [itemCount]
  /// filas.
  final int itemCount;
  final IndexedWidgetBuilder? itemBuilder;
  final EdgeInsets padding;

  /// Lo que ocupa el resto de la pantalla en vez de las filas: cargando,
  /// vacía o con error.
  final Widget? placeholder;

  /// Contenido propio en vez de las filas (una pantalla que no es una lista
  /// de filas iguales, como Ajustes).
  final List<Widget>? slivers;

  /// El color de lo que pasa por detrás de la barra, hacia el que el efecto
  /// de borde funde el contenido. Por defecto, la superficie de las listas.
  final Color? backgroundColor;

  const GlassLargeTitleList({
    super.key,
    required this.title,
    this.onRefresh,
    this.actions = const [],
    this.leading,
    this.compactTitleAlignment = GlassCompactTitleAlignment.auto,
    this.header,
    this.itemCount = 0,
    this.itemBuilder,
    this.padding = EdgeInsets.zero,
    this.placeholder,
    this.slivers,
    this.backgroundColor,
  }) : assert(placeholder != null || itemBuilder != null || slivers != null);

  /// La fila de la barra: los botones de vidrio de 44 pt con aire.
  static const double barHeight = 52;

  /// El alto del título grande debajo de la barra.
  static const double largeTitleHeight = 52;

  /// El margen del título (grande y pequeño) y de los botones.
  static const double sideMargin = 16;

  /// Si esta pantalla lleva título grande: teléfono con iOS 26+, en
  /// vertical. En la tableta las listas van al lado del detalle y conservan
  /// su barra; en horizontal UIKit tampoco muestra el título grande.
  ///
  /// En Android (Material 3) también, con la top app bar large de M3 que se
  /// encoge al bajar (`M3LargeTitleScrollView`).
  static bool enabledFor(BuildContext context) =>
      (GlassSupport.isNative(context) || GlassSupport.usesMaterial(context)) &&
      !LiquidGlassTheme.isWide(context);

  @override
  State<GlassLargeTitleList> createState() => _GlassLargeTitleListState();
}

class _GlassLargeTitleListState extends State<GlassLargeTitleList> {
  /// El contenido ya pasa por detrás de la barra (aparece el efecto de borde).
  final _scrolledUnder = ValueNotifier(false);

  /// El título grande terminó de pasar por detrás (entra el pequeño).
  final _compact = ValueNotifier(false);

  /// La opacidad del título grande: se va mientras sube, y ya no está
  /// cuando llega a la barra. Así no se ve borroso detrás del pequeño (en
  /// UIKit el título grande es parte de la barra, no pasa por detrás).
  final _largeOpacity = ValueNotifier(1.0);

  @override
  void dispose() {
    _scrolledUnder.dispose();
    _compact.dispose();
    _largeOpacity.dispose();
    super.dispose();
  }

  /// En qué parte del alto del título grande termina de irse.
  static const fadeFraction = 0.6;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final pixels = n.metrics.pixels;
    _scrolledUnder.value = pixels > 0;
    _compact.value = pixels >= GlassLargeTitleList.largeTitleHeight;
    _largeOpacity.value =
        (1 - pixels / (GlassLargeTitleList.largeTitleHeight * fadeFraction))
            .clamp(0.0, 1.0);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    if (GlassSupport.usesMaterial(context)) {
      return M3LargeTitleScrollView(
        title: w.title,
        actions: w.actions,
        leading: w.leading,
        header: w.header,
        onRefresh: w.onRefresh,
        itemCount: w.itemCount,
        itemBuilder: w.itemBuilder,
        padding: w.padding,
        placeholder: w.placeholder,
        slivers: w.slivers,
        backgroundColor: w.backgroundColor,
      );
    }
    final colors = context.glassColors;
    final top = MediaQuery.paddingOf(context).top;
    final barTop = top + GlassLargeTitleList.barHeight;
    final background = w.backgroundColor ?? colors.bar;
    final center = switch (w.compactTitleAlignment) {
      GlassCompactTitleAlignment.auto => w.leading != null,
      GlassCompactTitleAlignment.leading => false,
      GlassCompactTitleAlignment.center => true,
    };
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final fade = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 150);

    final builder = w.itemBuilder;
    final scroll = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          // El lugar de la barra: el contenido arranca debajo y pasa por
          // detrás al subir.
          SliverToBoxAdapter(child: SizedBox(height: barTop)),
          if (w.onRefresh != null)
            CupertinoSliverRefreshControl(onRefresh: w.onRefresh),
          SliverToBoxAdapter(
            child: SizedBox(
              key: const Key('glass-large-title'),
              height: GlassLargeTitleList.largeTitleHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: GlassLargeTitleList.sideMargin,
                ),
                child: Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: ValueListenableBuilder<double>(
                    valueListenable: _largeOpacity,
                    builder: (context, opacity, child) =>
                        Opacity(opacity: opacity, child: child),
                    child: Semantics(
                      header: true,
                      child: Text(
                        w.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.foreground,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (w.header != null) SliverToBoxAdapter(child: w.header),
          if (w.slivers != null)
            ...w.slivers!
          else if (w.placeholder != null)
            SliverFillRemaining(hasScrollBody: false, child: w.placeholder)
          else
            SliverPadding(
              padding: w.padding,
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  builder!,
                  childCount: w.itemCount,
                ),
              ),
            ),
        ],
      ),
    );

    final bar = SizedBox(
      height: barTop,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Sin fondo: el efecto de borde aparece solo con contenido detrás.
          ValueListenableBuilder<bool>(
            valueListenable: _scrolledUnder,
            builder: (context, under, _) => under
                ? GlassTopEdge(color: background)
                : const SizedBox.shrink(),
          ),
          Padding(
            padding: EdgeInsets.only(top: top),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: GlassLargeTitleList.sideMargin,
              ),
              child: NavigationToolbar(
                centerMiddle: center,
                middleSpacing: center ? 16 : 0,
                leading: w.leading == null
                    ? null
                    : Center(widthFactor: 1, child: w.leading),
                middle: ValueListenableBuilder<bool>(
                  valueListenable: _compact,
                  builder: (context, compact, child) => AnimatedOpacity(
                    opacity: compact ? 1 : 0,
                    duration: fade,
                    child: ExcludeSemantics(excluding: !compact, child: child),
                  ),
                  child: Text(
                    w.title,
                    key: const Key('glass-compact-title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.foreground,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                trailing: w.actions.isEmpty
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < w.actions.length; i++) ...[
                            if (i > 0)
                              SizedBox(
                                width: GlassSupport.isNative(context)
                                    ? GlassBarButton.gap(context)
                                    : 8,
                              ),
                            w.actions[i],
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );

    return Stack(
      children: [
        Positioned.fill(child: scroll),
        Positioned(top: 0, left: 0, right: 0, child: bar),
      ],
    );
  }
}

/// Cuándo se recoge la barra de pestañas, como `tabBarMinimizeBehavior`
/// `.onScrollDown`: al bajar por la lista se recoge, y vuelve al subir o al
/// llegar arriba. Envuelve la pestaña y avisa con [onChanged] solo cuando
/// cambia; mira solo el scroll vertical (no la fila de filtros).
class GlassMinimizeOnScroll extends StatelessWidget {
  final bool minimized;
  final ValueChanged<bool> onChanged;
  final Widget child;

  const GlassMinimizeOnScroll({
    super.key,
    required this.minimized,
    required this.onChanged,
    required this.child,
  });

  /// Lo que pide [notification] (o nulo si no cambia nada).
  @visibleForTesting
  static bool? decide(ScrollNotification notification, bool minimized) {
    if (notification.metrics.axis != Axis.vertical) return null;
    // Arriba de todo (o tirando para actualizar) la barra siempre se ve.
    if (notification.metrics.pixels <= notification.metrics.minScrollExtent) {
      return minimized ? false : null;
    }
    if (notification is UserScrollNotification) {
      switch (notification.direction) {
        case ScrollDirection.reverse:
          return minimized ? null : true;
        case ScrollDirection.forward:
          return minimized ? false : null;
        case ScrollDirection.idle:
          return null;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        final next = decide(n, minimized);
        if (next != null) onChanged(next);
        return false;
      },
      child: child,
    );
  }
}
