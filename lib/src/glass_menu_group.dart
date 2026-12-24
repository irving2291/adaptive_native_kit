import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass_bar_group.dart';
import 'glass_buttons.dart';
import 'glass_menu.dart';
import 'glass_theme.dart';

/// El nombre de la vista nativa (ver `ios/Classes/LGKMenuGroupView.swift`).
const String kGlassMenuGroupViewType = 'liquid_glass_kit/menu_group';

/// Cuánto más grande que el widget es la vista nativa de vidrio por cada
/// lado: el vidrio interactivo de iOS 26 crece bajo el dedo y, sin este
/// margen, la platform view lo recortaría.
const double kGlassOutset = 8;

/// Los reconocedores de las vistas nativas de vidrio del kit: la vista toma
/// el toque en cuanto el dedo se apoya. Sin esto, dentro de algo que se
/// desplaza Flutter retiene el toque hasta saber si es un arrastre, y el
/// vidrio solo se enteraba al soltar: no se veía el brillo ni el rebote.
final Set<Factory<OneSequenceGestureRecognizer>> kGlassEagerGestures = {
  Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
};

/// Los botones de vidrio de la barra en iOS 26+: uno solo es un círculo de
/// 44 pt, y varios van en una sola cápsula de 44 pt de alto, donde cualquier
/// botón puede abrir un menú con secciones.
///
/// Es una sola capa de vidrio nativa: una `Capsule()` de SwiftUI (radio =
/// alto / 2) con `.glassEffect(.regular.interactive())`, detrás de los
/// botones. Antes cada botón era un círculo de vidrio y un
/// `GlassEffectContainer` los fundía (`CNGlassButtonGroup` hace lo mismo):
/// esa mezcla de formas dejaba el borde ondulado.
///
/// Medidas (las de la barra de iOS 26): cápsula de 44 pt de alto, 48 pt por
/// botón y 8 pt entre botones (dos botones: 104 × 44), SF Symbols de 22 pt,
/// peso regular y escala media, y 12 pt hasta el siguiente botón de la barra
/// ([GlassBarButton.gap]).
///
/// Un botón con menú es un `UIButton` con `showsMenuAsPrimaryAction` y el
/// `UIMenu` del sistema (secciones `.displayInline`: título en gris y
/// separadores). Mientras el menú está abierto el botón se oculta (su vidrio
/// y sus íconos): el menú sale de su lugar y al cerrarse vuelve el botón,
/// como los menús de una barra de iOS 26. Con [plain] es el mismo botón sin
/// vidrio propio ([GlassMenuButton.plain]).
///
/// [GlassBarGroup], [GlassBarButton] y [GlassMenuButton] la usan solos con
/// el vidrio nativo; no hace falta crearla a mano.
///
/// https://developer.apple.com/documentation/swiftui/view/glasseffect(_:in:)
/// https://developer.apple.com/design/human-interface-guidelines/toolbars
/// https://developer.apple.com/documentation/uikit/uicontrol/showsmenuasprimaryaction
class GlassMenuGroup extends StatefulWidget {
  final List<GlassBarItem> items;

  /// Sin vidrio propio: solo el ícono, de [size] × [size], para ir dentro de
  /// otra superficie. Un solo botón.
  final bool plain;

  /// El lado del botón [plain].
  final double size;

  /// El tamaño del glifo (SF Symbol, en puntos).
  final double iconSize;

  /// El color del ícono (nulo: el del sistema, o el de encima del acento en
  /// un botón `prominent`).
  final Color? foregroundColor;

  const GlassMenuGroup({
    super.key,
    required this.items,
    this.plain = false,
    this.size = kGlassButtonSize,
    this.iconSize = glyphSize,
    this.foregroundColor,
  });

  /// El ancho de un botón dentro de una cápsula de varios, el espacio entre
  /// dos, el margen de cada punta y el glifo. Iguales a los de
  /// `LGKGroupView` en Swift.
  static const double groupItemWidth = 48;
  static const double groupSpacing = 8;
  static const double groupInset = 0;
  static const double glyphSize = 22;

  /// El tamaño de la vista: 44 × 44 un botón solo; 48 pt por botón y 8 pt
  /// entre botones varios (dos botones: 104 × 44). La vista nativa dibuja
  /// exactamente eso, así no se estira ni se escala.
  static Size sizeFor(int count) => count <= 1
      ? const Size(kGlassButtonSize, kGlassButtonSize)
      : Size(
          groupItemWidth * count + groupSpacing * (count - 1) + groupInset * 2,
          kGlassButtonSize,
        );

  /// Lo que recibe la vista nativa: un mapa simple para el
  /// `StandardMessageCodec`.
  @visibleForTesting
  static Map<String, Object?> creationParams(
    BuildContext context,
    List<GlassBarItem> items, {
    bool plain = false,
    double size = kGlassButtonSize,
    double iconSize = glyphSize,
    Color? foregroundColor,
  }) {
    final colors = context.glassColors;
    return {
      'isDark': Theme.of(context).brightness == Brightness.dark,
      'plain': plain,
      'size': size,
      'iconSize': iconSize,
      'itemWidth': groupItemWidth,
      'spacing': groupSpacing,
      'items': [
        for (final item in items)
          {
            'sfSymbol': item.sfSymbol,
            'label': item.tooltip,
            'enabled':
                item.onPressed != null || item.hasSections || item.hasMenu,
            if (item.prominent) 'tint': colors.accent.toARGB32(),
            if (item.prominent)
              'iconColor': colors.onAccent.toARGB32()
            else if (foregroundColor != null)
              'iconColor': foregroundColor.toARGB32(),
            'badge': item.badge,
            'badgeColor': (item.badgeColor ?? colors.badge).toARGB32(),
            'badgeTextColor': (item.badgeTextColor ?? Colors.white).toARGB32(),
            if (item.dot != null && item.badge <= 0)
              'dot': item.dot!.toARGB32(),
            'sections': [
              // Un menú simple es una sección sin título; el valor es el índice.
              if (!item.hasSections && item.hasMenu)
                {
                  'title': null,
                  'items': [
                    for (var i = 0; i < item.menu!.length; i++)
                      {
                        'value': '$i',
                        'label': item.menu![i].label,
                        'sfSymbol': item.menu![i].sfSymbol,
                        'destructive': false,
                      },
                  ],
                },
              for (final s in item.sections ?? const <GlassMenuSection>[])
                if (s.items.isNotEmpty)
                  {
                    'title': s.title,
                    'items': [
                      for (final i in s.items)
                        {
                          'value': i.value,
                          'label': i.label,
                          'sfSymbol': i.sfSymbol,
                          'destructive': i.destructive,
                        },
                    ],
                  },
            ],
          },
      ],
    };
  }

  @override
  State<GlassMenuGroup> createState() => _GlassMenuGroupState();
}

class _GlassMenuGroupState extends State<GlassMenuGroup> {
  MethodChannel? _channel;
  Map<String, Object?>? _sent;

  void _created(int id) {
    final channel = MethodChannel('${kGlassMenuGroupViewType}_$id');
    channel.setMethodCallHandler(_onCall);
    _channel = channel;
  }

  Future<Object?> _onCall(MethodCall call) async {
    final args = (call.arguments as Map?) ?? const {};
    final index = args['index'] as int?;
    if (index == null || index < 0 || index >= widget.items.length) return null;
    final item = widget.items[index];
    switch (call.method) {
      case 'pressed':
        item.onPressed?.call();
      case 'selected':
        final value = args['value'] as String?;
        if (value == null) break;
        if (item.hasSections) {
          item.onSectionSelected?.call(value);
        } else {
          final i = int.tryParse(value);
          if (i != null) item.onSelected?.call(i);
        }
    }
    return null;
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final params = GlassMenuGroup.creationParams(
      context,
      w.items,
      plain: w.plain,
      size: w.size,
      iconSize: w.iconSize,
      foregroundColor: w.foregroundColor,
    );
    // Los cambios (otro botón, otro menú, modo oscuro) van a la vista viva.
    final channel = _channel;
    if (channel != null &&
        _sent != null &&
        !mapEquals(_deep(_sent), _deep(params))) {
      channel.invokeMethod('update', params);
    }
    _sent = params;
    final size = w.plain
        ? Size.square(w.size)
        : GlassMenuGroup.sizeFor(w.items.length);
    final view = UiKitView(
      viewType: kGlassMenuGroupViewType,
      creationParams: params,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: _created,
      gestureRecognizers: kGlassEagerGestures,
    );
    return Semantics(
      // La vista nativa no da nombres a VoiceOver desde Flutter: van aquí.
      label: widget.items.map((i) => i.tooltip).join(', '),
      // Si cambia el número de botones, el ancho va con una animación
      // mientras SwiftUI mueve la cápsula y los íconos con un resorte.
      child: TweenAnimationBuilder<Size?>(
        tween: SizeTween(end: size),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        builder: (context, s, child) =>
            SizedBox.fromSize(size: s ?? size, child: child),
        // La vista nativa es [kGlassOutset] más grande por cada lado que el
        // botón: el vidrio interactivo crece bajo el dedo sin recortarse.
        // El botón ocupa y toma toques solo en su tamaño.
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -kGlassOutset,
              top: -kGlassOutset,
              right: -kGlassOutset,
              bottom: -kGlassOutset,
              child: view,
            ),
          ],
        ),
      ),
    );
  }

  /// Compara mapas anidados por su texto: alcanza para saber si cambió algo.
  static Map<String, String> _deep(Map<String, Object?>? m) => {
    for (final e in (m ?? const {}).entries) e.key: '${e.value}',
  };
}

/// Lo mismo que [GlassMenuGroup.creationParams], para las otras vistas
/// nativas del kit que dibujan botones de barra (el buscador que se abre).
Map<String, Object?> glassMenuGroupParams(
  BuildContext context,
  List<GlassBarItem> items, {
  Color? foregroundColor,
}) => GlassMenuGroup.creationParams(
  context,
  items,
  foregroundColor: foregroundColor,
);
