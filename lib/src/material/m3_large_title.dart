import 'package:flutter/material.dart';

/// Cómo es la barra de arriba de un [M3LargeTitleScrollView].
enum M3TopAppBarSize {
  /// *Medium*: título de 24 sp (headlineSmall) en una segunda fila.
  medium,

  /// *Large*: título de 28–32 sp (headlineMedium) en una segunda fila.
  large,
}

/// Una lista con la top app bar *large* (o *medium*) de Material 3 que
/// colapsa al bajar: el título grande se va con la lista y queda la barra
/// small con el título, fija arriba, que toma `surfaceContainer` cuando el
/// contenido pasa por debajo (*scrolled under*). Al volver arriba, el
/// título grande regresa.
///
/// Mismas partes que `GlassLargeTitleList`: [actions] a
/// la derecha, [leading] a la izquierda, [header] (el buscador y los
/// filtros) debajo del título, «tirar para actualizar» y las filas
/// ([itemBuilder]), un [placeholder] o [slivers] propios.
///
/// https://m3.material.io/components/top-app-bar
class M3LargeTitleScrollView extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final Widget? leading;
  final Widget? header;
  final Future<void> Function()? onRefresh;
  final int itemCount;
  final IndexedWidgetBuilder? itemBuilder;
  final EdgeInsets padding;
  final Widget? placeholder;
  final List<Widget>? slivers;
  final Color? backgroundColor;
  final M3TopAppBarSize size;

  const M3LargeTitleScrollView({
    super.key,
    required this.title,
    this.actions = const [],
    this.leading,
    this.header,
    this.onRefresh,
    this.itemCount = 0,
    this.itemBuilder,
    this.padding = EdgeInsets.zero,
    this.placeholder,
    this.slivers,
    this.backgroundColor,
    this.size = M3TopAppBarSize.large,
  }) : assert(placeholder != null || itemBuilder != null || slivers != null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = backgroundColor ?? theme.colorScheme.surface;
    final titleWidget = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final barActions = [
      ...actions,
      if (actions.isNotEmpty) const SizedBox(width: 4),
    ];
    final bar = switch (size) {
      M3TopAppBarSize.large => SliverAppBar.large(
        key: const Key('m3-large-top-app-bar'),
        pinned: true,
        backgroundColor: bg,
        automaticallyImplyLeading: leading == null,
        leading: leading,
        title: titleWidget,
        actions: barActions,
      ),
      M3TopAppBarSize.medium => SliverAppBar.medium(
        key: const Key('m3-medium-top-app-bar'),
        pinned: true,
        backgroundColor: bg,
        automaticallyImplyLeading: leading == null,
        leading: leading,
        title: titleWidget,
        actions: barActions,
      ),
    };
    final builder = itemBuilder;
    final scroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        bar,
        if (header != null) SliverToBoxAdapter(child: header),
        if (slivers != null)
          ...slivers!
        else if (placeholder != null)
          SliverFillRemaining(hasScrollBody: false, child: placeholder)
        else
          SliverPadding(
            padding: padding,
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                builder!,
                childCount: itemCount,
              ),
            ),
          ),
      ],
    );
    final refresh = onRefresh;
    if (refresh == null) return scroll;
    return RefreshIndicator(
      onRefresh: refresh,
      // Debajo de la barra fija, no detrás de ella.
      edgeOffset: MediaQuery.paddingOf(context).top + kToolbarHeight,
      child: scroll,
    );
  }
}
