import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import 'glass_buttons.dart';
import 'glass_support.dart';
import 'glass_surface.dart';
import 'glass_theme.dart';

/// Un botón de texto de la capa de controles, como «Listo».
///
/// En iOS 26+ es un `UIButton` de vidrio con su texto (una cápsula, del
/// ancho del texto), como los botones de texto de la barra de una hoja del
/// sistema. Antes de iOS 26 es el botón de texto de Cupertino, y en Android
/// un `TextButton`.
class GlassTextButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  /// La acción que confirma (vidrio teñido en iOS 26+, texto en negrita en
  /// el respaldo de iOS).
  final bool prominent;

  const GlassTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.prominent = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    if (GlassSupport.isNative(context)) {
      // La vista nativa toma todo el ancho que le dejan: sin un ancho propio
      // «Listo» era una barra de vidrio de lado a lado. Del ancho del texto
      // (17 pt, como UIKit) más 16 pt a cada lado, una cápsula pequeña.
      final text = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: prominent ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final width = (text.width + 32).ceilToDouble().clamp(
        kGlassButtonSize,
        double.infinity,
      );
      text.dispose();
      return SizedBox(
        width: width,
        height: kGlassButtonSize,
        child: CNButton(
          label: label,
          onPressed: onPressed,
          enabled: onPressed != null,
          semanticLabel: label,
          tint: prominent ? colors.accent : null,
          config: CNButtonConfig(
            style: prominent
                ? CNButtonStyle.prominentGlass
                : CNButtonStyle.glass,
            width: width,
            minHeight: kGlassButtonSize,
          ),
        ),
      );
    }
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        onPressed: onPressed,
        child: Text(
          label,
          style: TextStyle(
            color: colors.accentInk,
            fontSize: 17,
            fontWeight: prominent ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      );
    }
    return TextButton(onPressed: onPressed, child: Text(label));
  }
}

/// Las medidas de la hoja de iOS (UIKit): la agarradera, la barra de la hoja
/// y la hoja flotante del iPad.
abstract final class GlassSheetMetrics {
  /// La agarradera: 36 × 5 pt, a 5 pt del borde (`prefersGrabberVisible`).
  static const Size grabber = Size(36, 5);
  static const double grabberTop = 5;

  /// El alto de la agarradera con el aire hasta el contenido, en las hojas
  /// sin barra ([showGlassModalSheet]).
  static const double grabberArea = 24;

  /// La barra de la hoja: 44 pt de botones con 16 pt a los lados, como la
  /// barra de navegación de una hoja.
  static const double barHeight = 56;
  static const double barSide = 16;

  /// El radio de las esquinas de la hoja.
  static const double cornerRadius = 38;

  /// El margen de la hoja flotante de iOS 26 a una altura parcial: se separa
  /// de los lados y de abajo de la pantalla y deja ver el contenido de
  /// atrás. A altura completa el margen es 0 y la hoja es opaca.
  static const double floatingInset = 8;

  /// Desde qué fracción de la pantalla la hoja cuenta como de altura
  /// completa (`.large()`): de ahí a arriba pasa de vidrio a opaca.
  static const double fullFrom = 0.92;

  /// Cuánto se parece una hoja de [size] (fracción de la pantalla) a una de
  /// altura completa: 0 hasta [fullFrom], 1 arriba del todo.
  static double expansionFor(double size) =>
      ((size - fullFrom) / (1 - fullFrom)).clamp(0.0, 1.0);

  /// La altura «medium» (`.medium()`): la mitad de la pantalla.
  static const double medium = 0.5;

  /// La altura «large» (`.large()`): la pantalla completa (menos la barra
  /// de estado).
  static const double large = 1.0;

  /// La hoja flotante del iPad (`.formSheet`): 540 × 620 pt.
  static const Size formSheet = Size(540, 620);

  /// Desde qué ancho la hoja es la flotante del iPad (clase de tamaño
  /// regular).
  static const double regularWidth = 600;
}

/// Abre una hoja con [title] arriba y el contenido de [builder] debajo.
///
/// iPhone: la hoja de página de iOS (`UISheetPresentationController` con
/// `.medium()` y `.large()`): abre a media pantalla, se arrastra hasta casi
/// arriba o hacia abajo para cerrarla, con la agarradera arriba, «Listo» de
/// vidrio a la izquierda, el título centrado y [trailing] (un
/// [GlassBarGroup] o un [GlassMenuButton]) a la derecha.
/// iPad: la hoja flotante (`.formSheet`), centrada, de 540 × 620 pt, sin
/// alturas que arrastrar, como la del sistema en una pantalla de clase de
/// tamaño regular. Android: la hoja de abajo de Material 3 con su
/// agarradera, que también se arrastra.
///
/// [detents] son las alturas (fracción de la pantalla, como los `detents`
/// de `UISheetPresentationController`): abre en la primera y se pega a las
/// demás al soltar; por defecto `.medium()` y `.large()`. Solo `.large()`:
/// `[GlassSheetMetrics.large]`. En el iPad (hoja flotante) no aplican.
///
/// [builder] recibe el `ScrollController` que tiene que usar la lista de la
/// hoja: así arrastrar la lista hacia abajo desde arriba baja la hoja, como
/// en iOS.
///
/// Es una réplica en Flutter: la hoja nativa (`CNNativeSheet`) solo muestra
/// filas nativas, sin widgets de Flutter adentro.
///
/// https://developer.apple.com/design/human-interface-guidelines/sheets
/// https://developer.apple.com/documentation/uikit/uisheetpresentationcontroller
/// https://m3.material.io/components/bottom-sheets/overview
Future<T?> showGlassSheet<T>({
  required BuildContext context,
  required String title,
  required String doneLabel,
  required Widget Function(BuildContext context, ScrollController controller)
  builder,
  Widget? trailing,
  List<double> detents = const [
    GlassSheetMetrics.medium,
    GlassSheetMetrics.large,
  ],
}) {
  assert(detents.isNotEmpty);
  assert(detents.every((d) => d > 0.25 && d <= 1));
  final top = detents.reduce(math.max);
  final snaps = [
    for (final d in detents)
      if (d < top) d,
  ]..sort();
  final platform = Theme.of(context).platform;
  final regular =
      MediaQuery.sizeOf(context).shortestSide >= GlassSheetMetrics.regularWidth;

  if (platform == TargetPlatform.iOS && regular) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.2),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (ctx, _, _) => _FormSheet(
        title: title,
        doneLabel: doneLabel,
        trailing: trailing,
        builder: builder,
      ),
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );
  }

  final ios = platform == TargetPlatform.iOS;
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: !ios,
    backgroundColor: ios ? Colors.transparent : null,
    elevation: ios ? 0 : null,
    builder: (ctx) => _SheetSize(
      builder: (size) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: detents.first,
        minChildSize: 0.25,
        maxChildSize: top,
        snap: true,
        snapSizes: snaps,
        builder: (ctx, controller) => ios
            ? _PageSheet(
                title: title,
                doneLabel: doneLabel,
                trailing: trailing,
                controller: controller,
                size: size,
                builder: builder,
              )
            : _MaterialSheet(
                title: title,
                trailing: trailing,
                controller: controller,
                builder: builder,
              ),
      ),
    ),
  );
}

/// Abre una hoja del alto de su contenido (`.custom` con la altura que pide
/// el contenido), para las hojas cortas: elegir una opción, un formulario
/// pequeño.
///
/// iOS 26+: la hoja flotante de vidrio (ver [GlassSheetBackground]) con la
/// agarradera del sistema. Antes de iOS 26 y en Android: la hoja de abajo de
/// Material 3 de siempre, con su agarradera y [color] de fondo.
///
/// [builder] arma el contenido; si tiene que crecer con el teclado, lo suma
/// él (`MediaQuery.viewInsetsOf`), como con `showModalBottomSheet`.
///
/// https://developer.apple.com/documentation/uikit/uisheetpresentationcontroller/detent/custom(identifier:resolver:)
Future<T?> showGlassModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? color,
  bool useRootNavigator = false,
}) {
  if (!GlassSupport.isNative(context)) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: color,
      builder: builder,
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    isScrollControlled: true,
    showDragHandle: false,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (ctx) => GlassSheetBackground(
      color: color,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // La agarradera y el aire de arriba, en el lugar de la de Material.
          const SizedBox(
            height: GlassSheetMetrics.grabberArea,
            child: Align(
              alignment: Alignment.topCenter,
              child: GlassSheetGrabber(),
            ),
          ),
          Flexible(child: Builder(builder: builder)),
        ],
      ),
    ),
  );
}

/// El fondo de una hoja.
///
/// iOS 26+, como `UISheetPresentationController`: a una altura parcial la
/// hoja flota, separada [GlassSheetMetrics.floatingInset] de los lados y de
/// abajo, con las cuatro esquinas redondas y el vidrio del sistema
/// (`glassEffect`) de fondo; a altura completa ([expansion] 1) se pega a los
/// bordes y es opaca, de [color]. Entre las dos, el margen se cierra y el
/// color sube a la vez.
///
/// Antes de iOS 26 y en Android es la réplica de siempre: [color] con las
/// esquinas de arriba de [fallbackRadius].
///
/// https://developer.apple.com/design/human-interface-guidelines/sheets
class GlassSheetBackground extends StatelessWidget {
  final Widget child;

  /// 0 a una altura parcial, 1 a altura completa
  /// ([GlassSheetMetrics.expansionFor]).
  final double expansion;

  /// El color opaco (altura completa y respaldo); nulo, el fondo del tema.
  final Color? color;

  /// El radio de las esquinas de arriba en el respaldo.
  final double fallbackRadius;

  /// El radio de las esquinas de arriba a altura completa en iOS 26+.
  final double fullRadius;

  const GlassSheetBackground({
    super.key,
    required this.child,
    this.expansion = 0,
    this.color,
    this.fallbackRadius = GlassSheetMetrics.cornerRadius,
    this.fullRadius = GlassSheetMetrics.cornerRadius,
  });

  @override
  Widget build(BuildContext context) {
    final opaque = color ?? context.glassColors.background;
    if (!GlassSupport.isNative(context)) {
      return Material(
        color: opaque,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(fallbackRadius),
          ),
        ),
        child: child,
      );
    }
    final e = expansion.clamp(0.0, 1.0);
    final inset = GlassSheetMetrics.floatingInset * (1 - e);
    final top = lerpDouble(GlassSheetMetrics.cornerRadius, fullRadius, e)!;
    final bottom = GlassSheetMetrics.cornerRadius * (1 - e);
    final radius = BorderRadius.vertical(
      top: Radius.circular(top),
      bottom: Radius.circular(bottom),
    );
    // Lo de adentro ya no llega al borde de abajo: le sobra el margen de la
    // zona segura que tapa la hoja flotante.
    final media = MediaQuery.of(context);
    final safeBottom = math.max(0.0, media.padding.bottom - inset);
    return Padding(
      padding: EdgeInsets.fromLTRB(inset, 0, inset, inset),
      child: Stack(
        children: [
          // El vidrio con las esquinas de la hoja flotante; a altura completa
          // lo tapa el color opaco.
          const Positioned.fill(
            child: GlassSurface(
              radius: GlassSheetMetrics.cornerRadius,
              child: SizedBox.expand(),
            ),
          ),
          if (e > 0)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: radius,
                child: ColoredBox(color: opaque.withValues(alpha: e)),
              ),
            ),
          ClipRRect(
            borderRadius: radius,
            child: Material(
              type: MaterialType.transparency,
              child: MediaQuery(
                data: media.copyWith(
                  padding: media.padding.copyWith(bottom: safeBottom),
                  viewPadding: media.viewPadding.copyWith(
                    bottom: math.max(0.0, media.viewPadding.bottom - inset),
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lee la altura de la `DraggableScrollableSheet` de adentro, sin rearmar el
/// contenido con cada píxel del arrastre.
class _SheetSize extends StatefulWidget {
  final Widget Function(ValueListenable<double> size) builder;

  const _SheetSize({required this.builder});

  @override
  State<_SheetSize> createState() => _SheetSizeState();
}

class _SheetSizeState extends State<_SheetSize> {
  final _size = ValueNotifier<double>(GlassSheetMetrics.medium);

  @override
  void dispose() {
    _size.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (n) {
        _size.value = n.extent;
        return false; // la hoja de Material también la necesita
      },
      child: widget.builder(_size),
    );
  }
}

/// La barra de la hoja de iOS: «Listo», el título centrado y [trailing].
class GlassSheetBar extends StatelessWidget {
  final String title;
  final String doneLabel;
  final Widget? trailing;

  const GlassSheetBar({
    super.key,
    required this.title,
    required this.doneLabel,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.glassColors;
    return SizedBox(
      height: GlassSheetMetrics.barHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: GlassSheetMetrics.barSide,
        ),
        child: NavigationToolbar(
          centerMiddle: true,
          middleSpacing: 8,
          // Center con widthFactor: del ancho del botón, no de toda la barra.
          leading: Center(
            widthFactor: 1,
            child: GlassTextButton(
              key: const Key('glass-sheet-done'),
              label: doneLabel,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          middle: Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.foreground,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          trailing: trailing == null
              ? null
              : Center(widthFactor: 1, child: trailing),
        ),
      ),
    );
  }
}

/// La agarradera de la hoja de iOS (`prefersGrabberVisible`): 36 × 5 pt, a
/// 5 pt del borde.
class GlassSheetGrabber extends StatelessWidget {
  const GlassSheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: GlassSheetMetrics.grabberTop),
      child: Container(
        width: GlassSheetMetrics.grabber.width,
        height: GlassSheetMetrics.grabber.height,
        decoration: BoxDecoration(
          // El gris de la agarradera del sistema (tertiaryLabel).
          color: (dark ? Colors.white : const Color(0xFF3C3C43)).withValues(
            alpha: dark ? 0.3 : 0.3,
          ),
          borderRadius: BorderRadius.circular(2.5),
        ),
      ),
    );
  }
}

class _PageSheet extends StatelessWidget {
  final String title;
  final String doneLabel;
  final Widget? trailing;
  final ScrollController controller;
  final ValueListenable<double> size;
  final Widget Function(BuildContext, ScrollController) builder;

  const _PageSheet({
    required this.title,
    required this.doneLabel,
    required this.trailing,
    required this.controller,
    required this.size,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        const GlassSheetGrabber(),
        GlassSheetBar(title: title, doneLabel: doneLabel, trailing: trailing),
        Expanded(child: builder(context, controller)),
      ],
    );
    return ValueListenableBuilder<double>(
      valueListenable: size,
      builder: (context, size, child) => GlassSheetBackground(
        expansion: GlassSheetMetrics.expansionFor(size),
        child: child!,
      ),
      child: content,
    );
  }
}

class _FormSheet extends StatefulWidget {
  final String title;
  final String doneLabel;
  final Widget? trailing;
  final Widget Function(BuildContext, ScrollController) builder;

  const _FormSheet({
    required this.title,
    required this.doneLabel,
    required this.trailing,
    required this.builder,
  });

  @override
  State<_FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<_FormSheet> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    return Center(
      child: SizedBox(
        width: GlassSheetMetrics.formSheet.width,
        height: (size.height - padding.vertical - 40).clamp(
          0.0,
          GlassSheetMetrics.formSheet.height,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: _FormSheetBackground(
            child: Column(
              children: [
                const SizedBox(height: 8),
                GlassSheetBar(
                  title: widget.title,
                  doneLabel: widget.doneLabel,
                  trailing: widget.trailing,
                ),
                Expanded(child: widget.builder(context, _controller)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// El fondo de la hoja flotante del iPad: el vidrio del sistema en iOS 26+,
/// el fondo del tema antes; las cuatro esquinas redondas.
class _FormSheetBackground extends StatelessWidget {
  final Widget child;

  const _FormSheetBackground({required this.child});

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(
      Radius.circular(GlassSheetMetrics.cornerRadius),
    );
    if (!GlassSupport.isNative(context)) {
      return ClipRRect(
        borderRadius: radius,
        child: ColoredBox(color: context.glassColors.background, child: child),
      );
    }
    return Stack(
      children: [
        const Positioned.fill(
          child: GlassSurface(
            radius: GlassSheetMetrics.cornerRadius,
            child: SizedBox.expand(),
          ),
        ),
        ClipRRect(borderRadius: radius, child: child),
      ],
    );
  }
}

/// La hoja de Material 3: la agarradera la pone `showModalBottomSheet`; el
/// título va al principio y las acciones al final, sin «Listo» (se cierra
/// arrastrando, tocando afuera o con el botón atrás).
class _MaterialSheet extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final ScrollController controller;
  final Widget Function(BuildContext, ScrollController) builder;

  const _MaterialSheet({
    required this.title,
    required this.trailing,
    required this.controller,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        Expanded(child: builder(context, controller)),
      ],
    );
  }
}
