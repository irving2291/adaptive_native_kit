import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass_bar_group.dart';
import 'glass_buttons.dart';
import 'glass_menu.dart';
import 'glass_theme.dart';

/// El nombre de la vista nativa (ver `ios/Classes/LGKMenuGroupView.swift`).
const String kGlassMenuGroupViewType = 'liquid_glass_kit/menu_group';

/// Los botones de un [GlassBarGroup] en una sola cápsula de vidrio nativa
/// (iOS 26+), donde uno o más botones abren un menú con secciones.
///
/// `cupertino_native_better` ya une los botones en una cápsula
/// (`CNGlassButtonGroup`, un `GlassEffectContainer`), pero sus botones con
/// menú solo admiten una lista plana. Esta vista propia, en SwiftUI, arma la
/// misma cápsula (cada botón con `.glassEffect(.regular.interactive())` y
/// `.glassEffectUnion`, que funde los círculos en una pieza) y para los
/// botones con menú usa un `Menu` con `Section`: el título de cada sección en
/// gris y separadores entre secciones, como `UIMenu` con `.displayInline`.
///
/// [GlassBarGroup] la usa sola cuando algún [GlassBarItem] trae
/// [GlassBarItem.sections] y se ve el vidrio nativo; no hace falta crearla
/// a mano.
///
/// https://developer.apple.com/documentation/swiftui/glasseffectcontainer
/// https://developer.apple.com/documentation/swiftui/menu
class GlassMenuGroup extends StatefulWidget {
  final List<GlassBarItem> items;

  const GlassMenuGroup({super.key, required this.items});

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
            'enabled': item.onPressed != null || item.hasSections,
            if (item.prominent) 'tint': colors.accent.toARGB32(),
            if (item.prominent) 'iconColor': colors.onAccent.toARGB32(),
            'badge': item.badge,
            'badgeColor': (item.badgeColor ?? colors.badge).toARGB32(),
            'badgeTextColor': (item.badgeTextColor ?? Colors.white).toARGB32(),
            if (item.dot != null && item.badge <= 0) 'dot': item.dot!.toARGB32(),
            'sections': [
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
        if (value != null) item.onSectionSelected?.call(value);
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
    if (channel != null && _sent != null && !mapEquals(_deep(_sent), _deep(params))) {
      channel.invokeMethod('update', params);
    }
    _sent = params;
    return Semantics(
      // La vista nativa no da nombres a VoiceOver desde Flutter: van aquí.
      label: widget.items.map((i) => i.tooltip).join(', '),
      child: SizedBox(
        width: kGlassButtonSize * widget.items.length,
        height: kGlassButtonSize,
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
  static Map<String, String> _deep(Map<String, Object?>? m) =>
      {for (final e in (m ?? const {}).entries) e.key: '${e.value}'};
}
