import 'package:flutter/material.dart';
import 'package:material_expressive_kit/material_expressive_kit.dart';

import 'glass_bar_group.dart';
import 'glass_buttons.dart';
import 'glass_sheet.dart';
import 'glass_support.dart';
import 'glass_theme.dart';

/// La barra de arriba de una pantalla, en lugar del `AppBar` de Material.
///
/// En iOS 26+ la barra no tiene fondo ni sombra. Volver es un botón
/// redondo de vidrio, el título y el subtítulo van centrados, y las
/// acciones van juntas en una cápsula de vidrio ([GlassBarGroup]), con su
/// menú nativo si un botón tiene `sections`. Detrás de la barra va el
/// efecto de borde `.soft` ([GlassTopEdge]) en vez de un fondo (HIG,
/// Toolbars: «a scroll edge effect … replaces the bar background»).
///
/// Antes de iOS 26 y en Android es el `AppBar` de siempre, con [backgroundColor].
/// Allí las acciones de [items] son los `IconButton` de siempre.
///
/// https://developer.apple.com/design/human-interface-guidelines/toolbars
/// https://developer.apple.com/documentation/uikit/uinavigationbar
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// El título. Con [subtitle], una línea más pequeña debajo.
  final Widget? title;
  final String? subtitle;

  /// Un botón propio a la izquierda (cerrar, un paso atrás). En iOS 26+ es
  /// un botón redondo de vidrio.
  final GlassBarItem? leadingItem;

  /// Un widget propio a la izquierda, tal cual en todas las plataformas.
  final Widget? leading;

  /// Si no hay [leading] ni [leadingItem], pone volver (o cerrar, en una
  /// pantalla que se abrió como diálogo) cuando hay a dónde volver.
  final bool automaticallyImplyLeading;

  /// Las acciones, juntas en una cápsula de vidrio en iOS 26+.
  final List<GlassBarItem> items;

  /// Widgets propios antes de la cápsula, como un [GlassTextButton]
  /// («Guardar») o un selector. Van tal cual.
  final List<Widget> actions;

  final PreferredSizeWidget? bottom;

  /// El fondo del respaldo (antes de iOS 26 y en Android).
  final Color? backgroundColor;

  /// El color del efecto de borde en iOS 26+: el del fondo de la pantalla.
  final Color? edgeColor;

  final double? titleSpacing;

  /// Centrar el título. En iOS 26+ va centrado salvo `false` (un título
  /// que es una cápsula al lado de volver, como el contacto de un chat).
  final bool? centerTitle;

  const GlassAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.leadingItem,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.items = const [],
    this.actions = const [],
    this.bottom,
    this.backgroundColor,
    this.edgeColor,
    this.titleSpacing,
    this.centerTitle,
  });

  /// Si el contenido de la pantalla pasa por detrás de la barra: en iOS 26+
  /// sí, como en las pestañas, y el efecto de borde lo difumina bajo los
  /// botones. Va en `Scaffold.extendBodyBehindAppBar`.
  static bool extendsBody(BuildContext context) =>
      GlassSupport.isNative(context);

  /// Lo que el contenido deja arriba para empezar debajo de la barra cuando
  /// pasa por detrás: la zona segura de arriba más el alto de la barra (y
  /// de su [bottom]). Es 0 cuando no pasa por detrás. Se pide con el
  /// contexto de la pantalla (el de afuera del `Scaffold`) y se suma al
  /// relleno de arriba de la lista. Una lista sin relleno propio ya lo toma
  /// sola de `MediaQuery`.
  static double contentTop(
    BuildContext context, {
    PreferredSizeWidget? bottom,
  }) {
    if (!extendsBody(context)) return 0;
    return MediaQuery.paddingOf(context).top +
        kToolbarHeight +
        (bottom?.preferredSize.height ?? 0);
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final native = GlassSupport.isNative(context);
    final colors = context.glassColors;
    final titleWidget = _title(context, native);
    final group = items.isEmpty ? null : GlassBarGroup(items: items);
    if (GlassSupport.usesMaterial(context)) {
      // Android: la top app bar small de Material 3 (título a la izquierda,
      // subtítulo debajo, superficie al pasar contenido por debajo).
      return M3TopAppBar(
        backgroundColor: backgroundColor,
        automaticallyImplyLeading: automaticallyImplyLeading,
        leading: leading ?? _fallbackLeading(context),
        title: title,
        subtitle: subtitle,
        titleSpacing: titleSpacing,
        centerTitle: centerTitle,
        actions: [...actions, ?group],
        bottom: bottom,
      );
    }
    if (!native) {
      return AppBar(
        backgroundColor: backgroundColor,
        automaticallyImplyLeading: automaticallyImplyLeading,
        leading: leading ?? _fallbackLeading(context),
        title: titleWidget,
        titleSpacing: titleSpacing,
        centerTitle: centerTitle,
        actions: [
          ...actions,
          ?group,
          if (actions.isNotEmpty || group != null)
            SizedBox(width: GlassBarButton.trailing(context)),
        ],
        bottom: bottom,
      );
    }
    final lead = leading ?? _nativeLeading(context);
    return AppBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: GlassTopEdge(
        color: edgeColor ?? Theme.of(context).scaffoldBackgroundColor,
      ),
      automaticallyImplyLeading: false,
      leadingWidth: lead == null ? null : 60,
      leading: lead == null
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Center(child: lead),
            ),
      title: titleWidget,
      titleSpacing: titleSpacing,
      centerTitle: centerTitle ?? true,
      titleTextStyle: TextStyle(
        color: colors.foreground,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
      actions: [
        for (final a in actions) ...[
          a,
          SizedBox(width: GlassBarButton.gap(context)),
        ],
        ?group,
        SizedBox(width: GlassBarButton.trailing(context)),
      ],
      bottom: bottom,
    );
  }

  Widget? _title(BuildContext context, bool native) {
    if (title == null) return null;
    if (subtitle == null || subtitle!.isEmpty) return title;
    final colors = context.glassColors;
    final center = centerTitle ?? native;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        DefaultTextStyle.merge(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: title!,
        ),
        Text(
          subtitle!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colors.mutedForeground,
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget? _fallbackLeading(BuildContext context) {
    final item = leadingItem;
    if (item == null) return null;
    return IconButton(
      key: item.key,
      tooltip: item.tooltip,
      onPressed: item.onPressed,
      icon: Icon(item.icon),
    );
  }

  Widget? _nativeLeading(BuildContext context) {
    final item = leadingItem;
    if (item != null) {
      return GlassBarButton(
        key: item.key,
        icon: item.icon,
        sfSymbol: item.sfSymbol,
        tooltip: item.tooltip,
        onPressed: item.onPressed,
      );
    }
    if (!automaticallyImplyLeading) return null;
    final route = ModalRoute.of(context);
    if (route == null || !route.impliesAppBarDismissal) return null;
    if (route is PageRoute && route.fullscreenDialog) {
      return GlassBarButton(
        icon: Icons.close,
        sfSymbol: 'xmark',
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        onPressed: () => Navigator.of(context).maybePop(),
      );
    }
    return const GlassBackButton(fallbackIcon: Icons.arrow_back);
  }
}

/// Un botón de [GlassActionBar].
class GlassActionBarButton {
  final String label;
  final VoidCallback? onPressed;

  /// La acción principal (publicar, enviar): `.prominentGlass()` teñido del
  /// acento en iOS 26+. Una por barra, al final.
  final bool prominent;

  final Key? key;

  const GlassActionBarButton({
    required this.label,
    required this.onPressed,
    this.prominent = false,
    this.key,
  });
}

/// La barra de acciones de abajo de una pantalla (guardar, publicar), en
/// `Scaffold.bottomNavigationBar`.
///
/// En iOS 26+ no hay franja: los botones son cápsulas de vidrio que flotan
/// sobre el contenido, con la acción principal teñida a la derecha y
/// [status] (un estado corto, como «Guardado») a la izquierda. Antes de
/// iOS 26 y en Android es [fallback], la barra de siempre de la app, o una
/// barra con botones de Material si no se da.
///
/// https://developer.apple.com/design/human-interface-guidelines/toolbars
/// https://developer.apple.com/design/human-interface-guidelines/buttons
class GlassActionBar extends StatelessWidget {
  final Widget? status;
  final List<GlassActionBarButton> actions;
  final Widget? fallback;

  const GlassActionBar({
    super.key,
    this.status,
    required this.actions,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context).bottom;
    if (GlassSupport.usesMaterial(context)) {
      return fallback ??
          M3ActionBar(
            status: status,
            actions: [
              for (final a in actions)
                M3ActionBarButton(
                  key: a.key,
                  label: a.label,
                  onPressed: a.onPressed,
                  prominent: a.prominent,
                ),
            ],
          );
    }
    if (!GlassSupport.isNative(context)) {
      return fallback ?? _MaterialActionBar(status: status, actions: actions);
    }
    // Del alto de los botones, nunca más: `bottomNavigationBar` recibe un
    // alto suelto hasta toda la pantalla, y un `Align` (el del estado, o uno
    // que traiga el propio [status]) se estira a todo lo que le dejan. Sin
    // este límite la barra ocupaba la pantalla entera, el cuerpo quedaba con
    // alto 0 (vacío) y los botones flotaban a media pantalla.
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, (safe > 0 ? safe : 8) + 4),
      child: SizedBox(
        height: kGlassButtonSize,
        child: Row(
          children: [
            Expanded(
              child: status == null
                  ? const SizedBox.shrink()
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: status,
                    ),
            ),
            for (final a in actions) ...[
              const SizedBox(width: 8),
              GlassTextButton(
                key: a.key,
                label: a.label,
                onPressed: a.onPressed,
                prominent: a.prominent,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MaterialActionBar extends StatelessWidget {
  final Widget? status;
  final List<GlassActionBarButton> actions;

  const _MaterialActionBar({required this.status, required this.actions});

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    return Material(
      color: colors.bar,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: colors.separator, width: 0.5),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          // Del alto de los botones: un [status] con `Align` se estiraría a
          // toda la pantalla (ver [GlassActionBar.build]).
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(child: status ?? const SizedBox.shrink()),
                for (final a in actions) ...[
                  const SizedBox(width: 8),
                  if (a.prominent)
                    FilledButton(
                      key: a.key,
                      onPressed: a.onPressed,
                      child: Text(a.label),
                    )
                  else
                    OutlinedButton(
                      key: a.key,
                      onPressed: a.onPressed,
                      child: Text(a.label),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
