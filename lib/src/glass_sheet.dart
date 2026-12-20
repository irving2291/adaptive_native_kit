import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'glass_buttons.dart';
import 'glass_support.dart';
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
          style: prominent ? CNButtonStyle.prominentGlass : CNButtonStyle.glass,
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

  /// La barra de la hoja: 44 pt de botones con 16 pt a los lados, como la
  /// barra de navegación de una hoja.
  static const double barHeight = 56;
  static const double barSide = 16;

  /// El radio de las esquinas de la hoja.
  static const double cornerRadius = 38;

  /// La altura «medium» (`.medium()`): la mitad de la pantalla.
  static const double medium = 0.5;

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
}) {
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
        final curved =
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero)
              .animate(curved),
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
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: GlassSheetMetrics.medium,
      minChildSize: 0.25,
      maxChildSize: 1,
      snap: true,
      snapSizes: const [GlassSheetMetrics.medium],
      builder: (ctx, controller) => ios
          ? _PageSheet(
              title: title,
              doneLabel: doneLabel,
              trailing: trailing,
              controller: controller,
              builder: builder,
            )
          : _MaterialSheet(
              title: title,
              trailing: trailing,
              controller: controller,
              builder: builder,
            ),
    ),
  );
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
            horizontal: GlassSheetMetrics.barSide),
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

class _Grabber extends StatelessWidget {
  const _Grabber();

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
          color: (dark ? Colors.white : const Color(0xFF3C3C43))
              .withValues(alpha: dark ? 0.3 : 0.3),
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
  final Widget Function(BuildContext, ScrollController) builder;

  const _PageSheet({
    required this.title,
    required this.doneLabel,
    required this.trailing,
    required this.controller,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
          top: Radius.circular(GlassSheetMetrics.cornerRadius)),
      child: ColoredBox(
        color: context.glassColors.background,
        child: Column(
          children: [
            const _Grabber(),
            GlassSheetBar(
                title: title, doneLabel: doneLabel, trailing: trailing),
            Expanded(child: builder(context, controller)),
          ],
        ),
      ),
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
        height: (size.height - padding.vertical - 40)
            .clamp(0.0, GlassSheetMetrics.formSheet.height),
        child: Material(
          type: MaterialType.transparency,
          child: ClipRRect(
            borderRadius:
                BorderRadius.circular(GlassSheetMetrics.cornerRadius),
            child: ColoredBox(
              color: context.glassColors.background,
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
      ),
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
