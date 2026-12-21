import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass_bar_group.dart';
import 'glass_buttons.dart';
import 'glass_menu.dart';
import 'glass_theme.dart';

/// El nombre de la vista nativa (ver `ios/Classes/LGKMenuGroupView.swift`).
const String kGlassMenuGroupViewType = 'liquid_glass_kit/menu_group';

/// Los botones de vidrio de la barra en iOS 26+: uno solo es un círculo de
/// 44 pt, y varios van en una sola cápsula de 44 pt de alto, donde cualquier
/// botón puede abrir un menú con secciones.
///
/// Es una sola capa de vidrio nativa: una `Capsule()` de SwiftUI (radio =
/// alto / 2) con `.glassEffect(.regular.interactive())`, detrás de los
/// botones. Antes cada botón era un círculo de vidrio y un
/// `GlassEffectContainer` los fundía (`CNGlassButtonGroup` hace lo mismo):
/// esa mezcla de formas dejaba el borde ondulado. Los íconos son SF Symbols
/// de 17 pt, peso regular y escala media, como los de la barra. Los botones
/// con menú usan un `Menu` con `Section`: el título de cada sección en gris
/// y separadores entre secciones, como `UIMenu` con `.displayInline`.
///
/// [GlassBarGroup] y [GlassBarButton] la usan solos con el vidrio nativo; no
/// hace falta crearla a mano.
///
/// https://developer.apple.com/documentation/swiftui/view/glasseffect(_:in:)
/// https://developer.apple.com/design/human-interface-guidelines/toolbars
/// https://developer.apple.com/documentation/swiftui/menu
class GlassMenuGroup extends StatefulWidget {
  final List<GlassBarItem> items;

  const GlassMenuGroup({super.key, required this.items});

  /// El ancho de un botón dentro de una cápsula de varios, y el margen de
  /// cada punta. Iguales a los de `LGKGroupView` en Swift.
  static const double groupItemWidth = 36;
  static const double groupInset = 4;

  /// El tamaño de la vista: 44 × 44 un botón solo; 36 pt por botón más 4 pt
  /// en cada punta varios (dos botones: 80 × 44). La vista nativa dibuja
  /// exactamente eso, así no se estira ni se escala.
  static Size sizeFor(int count) => count <= 1
      ? const Size(kGlassButtonSize, kGlassButtonSize)
      : Size(groupItemWidth * count + groupInset * 2, kGlassButtonSize);

  /// Lo que recibe la vista nativa: un mapa simple para el
  /// `StandardMessageCodec`.
  @visibleForTesting
  static Map<String, Object?> creationParams(
    BuildContext context,
    List<GlassBarItem> items,
  ) {
    final colors = context.glassColors;
    return {
      'isDark': Theme.of(context).brightness == Brightness.dark,
      'items': [
        for (final item in items)
          {
            'sfSymbol': item.sfSymbol,
            'label': item.tooltip,
            'enabled':
                item.onPressed != null || item.hasSections || item.hasMenu,
            if (item.prominent) 'tint': colors.accent.toARGB32(),
            if (item.prominent) 'iconColor': colors.onAccent.toARGB32(),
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
    final params = GlassMenuGroup.creationParams(context, widget.items);
    // Los cambios (otro botón, otro menú, modo oscuro) van a la vista viva.
    final channel = _channel;
    if (channel != null &&
        _sent != null &&
        !mapEquals(_deep(_sent), _deep(params))) {
      channel.invokeMethod('update', params);
    }
    _sent = params;
    return Semantics(
      // La vista nativa no da nombres a VoiceOver desde Flutter: van aquí.
      label: widget.items.map((i) => i.tooltip).join(', '),
      child: SizedBox.fromSize(
        size: GlassMenuGroup.sizeFor(widget.items.length),
        child: UiKitView(
          viewType: kGlassMenuGroupViewType,
          creationParams: params,
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: _created,
        ),
      ),
    );
  }

  /// Compara mapas anidados por su texto: alcanza para saber si cambió algo.
  static Map<String, String> _deep(Map<String, Object?>? m) => {
    for (final e in (m ?? const {}).entries) e.key: '${e.value}',
  };
}
