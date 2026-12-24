import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'glass_bar_group.dart';
import 'glass_buttons.dart';
import 'glass_menu_group.dart';
import 'glass_press_effect.dart';
import 'glass_support.dart';
import 'glass_theme.dart';
import 'liquid_morph.dart';

/// El nombre de la vista nativa (ver `ios/Classes/LGKSearchGroupView.swift`).
const String kGlassSearchGroupViewType = 'liquid_glass_kit/search_group';

/// Abre y cierra un [GlassExpandingSearch] desde fuera (por ejemplo, abrir
/// la búsqueda con un atajo, o cerrarla al elegir un resultado).
class GlassSearchController extends ChangeNotifier {
  GlassSearchController({bool open = false}) : _open = open;

  bool _open;

  /// Si el buscador está abierto (el campo a lo ancho con la X).
  bool get isOpen => _open;

  void open() => _set(true);
  void close() => _set(false);
  void toggle() => _set(!_open);

  void _set(bool value) {
    if (_open == value) return;
    _open = value;
    notifyListeners();
  }
}

/// El buscador que se abre: un botón de búsqueda (solo o en un grupo de
/// vidrio con otros, como «+» y la lupa) que al tocarlo se convierte en un
/// campo de búsqueda a lo ancho con un botón de cerrar (X) al lado, y al
/// cerrar vuelve a ser el botón.
///
/// - **iOS 26+**: vidrio nativo en SwiftUI. El grupo y el campo son la misma
///   forma de vidrio (`glassEffectID` en un `GlassEffectContainer`), así que
///   el grupo se estira hasta ser el campo; la X sale del campo como una gota
///   que se separa y al cerrar se funde de vuelta. Todo el vidrio es
///   `.interactive()`: brilla y rebota bajo el dedo. El texto lo escribe un
///   campo de Flutter encima del vidrio (teclado, foco y autocorrector de
///   siempre).
/// - **iOS anterior y Android**: el mismo movimiento dibujado en Flutter
///   con un resorte; el cuello entre el campo y la X es un puente de
///   metaball (un `Path`, sin shaders), y los botones brillan y rebotan con
///   [GlassPressEffect]. En Android toma los íconos de Material
///   ([materialSearchIcon], [GlassBarItem.materialIcon]) y el color de
///   superficie de Material 3.
///
/// Ocupa todo el ancho que le den (va en una fila de la barra, con
/// [Expanded] si hace falta). Cerrado, el grupo va al final y [leading] (el
/// título, un avatar) al principio; abierto, [leading] se desvanece y el
/// campo ocupa la fila. Abierto, el botón atrás de Android cierra el
/// buscador antes de salir de la pantalla.
///
/// Apple: la búsqueda que no es lo principal de la pantalla puede ir
/// minimizada en un botón que se expande al tocarlo
/// (`searchToolbarBehavior(.minimize)`); los controles de vidrio cercanos se
/// funden y se separan al cambiar («GlassEffectContainer … morph into each
/// other»).
///
/// https://developer.apple.com/documentation/swiftui/view/searchtoolbarbehavior(_:)
/// https://developer.apple.com/documentation/swiftui/glasseffectcontainer
/// https://developer.apple.com/documentation/swiftui/view/glasseffectid(_:in:)
/// https://developer.apple.com/design/human-interface-guidelines/search-fields
class GlassExpandingSearch extends StatefulWidget {
  /// El texto del campo (nulo: uno propio).
  final TextEditingController? controller;

  /// Para abrir o cerrar desde fuera (nulo: uno propio).
  final GlassSearchController? searchController;

  /// El texto gris del campo vacío («Buscar»).
  final String placeholder;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Se abrió el campo.
  final VoidCallback? onOpen;

  /// Se cerró el campo (con la X, el botón atrás o [GlassSearchController]).
  final VoidCallback? onClose;

  /// Los otros botones del grupo, antes de la lupa (por ejemplo, «+»). Solo
  /// [GlassBarItem.onPressed], el número y el punto: sin menús.
  final List<GlassBarItem> actions;

  /// Lo que va al principio de la fila con el buscador cerrado.
  final Widget? leading;

  /// El nombre del botón de búsqueda (nulo: «Buscar» del idioma de la app).
  final String? searchTooltip;

  /// El nombre del botón de cerrar (nulo: «Cerrar» del idioma de la app).
  final String? closeTooltip;

  final FocusNode? focusNode;

  /// Al abrir, el teclado sale solo.
  final bool autofocus;

  /// Al cerrar se borra el texto (y [onChanged] recibe '').
  final bool clearOnClose;

  /// La lupa: SF Symbol del nativo, ícono del respaldo y de Android.
  final String searchSfSymbol;
  final IconData searchIcon;
  final IconData? materialSearchIcon;

  /// La X del respaldo y de Android (en iOS 26+, `xmark`).
  final IconData closeIcon;
  final IconData? materialCloseIcon;

  /// El alto del grupo, del campo y de la X (44 pt, el mínimo táctil).
  final double height;

  /// El espacio entre el campo abierto y la X.
  final double gap;

  /// El color del vidrio del respaldo (nulo: el del botón flotante del tema).
  /// En iOS 26+ el vidrio es del sistema.
  final Color? color;

  /// El color de los íconos (nulo: el del tema; en iOS 26+, el del sistema).
  final Color? iconColor;

  final TextStyle? textStyle;
  final TextStyle? placeholderStyle;
  final Color? cursorColor;

  const GlassExpandingSearch({
    super.key,
    required this.placeholder,
    this.controller,
    this.searchController,
    this.onChanged,
    this.onSubmitted,
    this.onOpen,
    this.onClose,
    this.actions = const [],
    this.leading,
    this.searchTooltip,
    this.closeTooltip,
    this.focusNode,
    this.autofocus = true,
    this.clearOnClose = true,
    this.searchSfSymbol = 'magnifyingglass',
    this.searchIcon = CupertinoIcons.search,
    this.materialSearchIcon = Icons.search,
    this.closeIcon = CupertinoIcons.xmark,
    this.materialCloseIcon = Icons.close,
    this.height = kGlassButtonSize,
    this.gap = 10,
    this.color,
    this.iconColor,
    this.textStyle,
    this.placeholderStyle,
    this.cursorColor,
  });

  /// El ancho del grupo cerrado: un círculo con solo la lupa; con otros
  /// botones, las medidas de [GlassMenuGroup] (48 pt por botón, 8 entre dos).
  static double groupWidth(int actions, {double height = kGlassButtonSize}) {
    final n = actions + 1;
    if (n == 1) return height;
    return GlassMenuGroup.groupItemWidth * n +
        GlassMenuGroup.groupSpacing * (n - 1);
  }

  /// Lo que recibe la vista nativa.
  @visibleForTesting
  static Map<String, Object?> creationParams(
    BuildContext context, {
    required List<GlassBarItem> actions,
    required bool expanded,
    required String searchLabel,
    required String closeLabel,
    String searchSfSymbol = 'magnifyingglass',
    double height = kGlassButtonSize,
    double gap = 10,
    Color? iconColor,
  }) {
    final group = glassMenuGroupParams(
      context,
      actions,
      foregroundColor: iconColor,
    );
    return {
      'isDark': Theme.of(context).brightness == Brightness.dark,
      'rtl': Directionality.of(context) == TextDirection.rtl,
      'expanded': expanded,
      'height': height,
      'itemWidth': GlassMenuGroup.groupItemWidth,
      'itemSpacing': GlassMenuGroup.groupSpacing,
      'gap': gap,
      'iconSize': GlassMenuGroup.glyphSize,
      'outset': kGlassOutset,
      'searchSymbol': searchSfSymbol,
      'searchLabel': searchLabel,
      'closeLabel': closeLabel,
      if (iconColor != null) 'iconColor': iconColor.toARGB32(),
      'items': group['items'],
    };
  }

  @override
  State<GlassExpandingSearch> createState() => _GlassExpandingSearchState();
}

class _GlassExpandingSearchState extends State<GlassExpandingSearch>
    with TickerProviderStateMixin {
  /// El resorte del morph del respaldo: rápido, con un poco de rebote.
  static const SpringDescription _spring = SpringDescription(
    mass: 1,
    stiffness: 170,
    damping: 21,
  );

  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  GlassSearchController? _ownSearch;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  GlassSearchController get _search =>
      widget.searchController ?? (_ownSearch ??= GlassSearchController());

  late bool _open = _search.isOpen;

  // Respaldo: 0 cerrado, 1 abierto (sin límites: el resorte se pasa).
  late final AnimationController _morph = AnimationController.unbounded(
    vsync: this,
    value: _open ? 1 : 0,
  );

  // Nativo: la aparición del texto de Flutter sobre el vidrio que se abre.
  late final AnimationController _textFade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: _open ? 1 : 0,
  );

  MethodChannel? _channel;
  Map<String, Object?>? _sent;

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearchController);
  }

  @override
  void didUpdateWidget(GlassExpandingSearch old) {
    super.didUpdateWidget(old);
    if (old.searchController != widget.searchController) {
      (old.searchController ?? _ownSearch)?.removeListener(_onSearchController);
      _search.addListener(_onSearchController);
      if (_search.isOpen != _open) _setOpen(_search.isOpen);
    }
  }

  @override
  void dispose() {
    _search.removeListener(_onSearchController);
    _channel?.setMethodCallHandler(null);
    _morph.dispose();
    _textFade.dispose();
    _ownText?.dispose();
    _ownFocus?.dispose();
    _ownSearch?.dispose();
    super.dispose();
  }

  void _onSearchController() {
    if (_search.isOpen != _open) _setOpen(_search.isOpen);
  }

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _setOpen(bool open) {
    if (!mounted || open == _open) return;
    setState(() => _open = open);
    if (open) {
      _search.open();
    } else {
      _search.close();
    }
    if (_reduceMotion) {
      _morph.value = open ? 1 : 0;
    } else {
      _morph.animateWith(
        SpringSimulation(_spring, _morph.value, open ? 1 : 0, _morph.velocity),
      );
    }
    if (open) {
      _textFade.forward(from: 0);
      if (widget.autofocus) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _open) _focus.requestFocus();
        });
      }
      widget.onOpen?.call();
    } else {
      _textFade.value = 0;
      _focus.unfocus();
      if (widget.clearOnClose && _text.text.isNotEmpty) {
        _text.clear();
        widget.onChanged?.call('');
      }
      widget.onClose?.call();
    }
  }

  // MARK: nativo

  void _created(int id) {
    final channel = MethodChannel('${kGlassSearchGroupViewType}_$id');
    channel.setMethodCallHandler(_onCall);
    _channel = channel;
  }

  Future<Object?> _onCall(MethodCall call) async {
    switch (call.method) {
      case 'open':
        _setOpen(true);
      case 'close':
        _setOpen(false);
      case 'pressed':
        final index = ((call.arguments as Map?) ?? const {})['index'] as int?;
        if (index != null && index >= 0 && index < widget.actions.length) {
          widget.actions[index].onPressed?.call();
        }
    }
    return null;
  }

  String _searchLabel(BuildContext context) =>
      widget.searchTooltip ??
      MaterialLocalizations.of(context).searchFieldLabel;

  String _closeLabel(BuildContext context) =>
      widget.closeTooltip ??
      MaterialLocalizations.of(context).closeButtonTooltip;

  @override
  Widget build(BuildContext context) {
    assert(
      widget.actions.every((a) => !a.hasMenu && !a.hasSections),
      'GlassExpandingSearch: los botones del grupo no llevan menú.',
    );
    final native = GlassSupport.isNative(context);
    final groupWidth = GlassExpandingSearch.groupWidth(
      widget.actions.length,
      height: widget.height,
    );
    return PopScope(
      canPop: !_open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _open) _setOpen(false);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          return SizedBox(
            width: width,
            height: widget.height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (native)
                  _nativeLayer(context)
                else
                  _fallbackLayer(context, width, groupWidth),
                if (widget.leading != null)
                  PositionedDirectional(
                    start: 0,
                    end: groupWidth + 12,
                    top: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      ignoring: _open,
                      child: AnimatedOpacity(
                        opacity: _open ? 0 : 1,
                        duration: const Duration(milliseconds: 180),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: widget.leading,
                        ),
                      ),
                    ),
                  ),
                if (_open) _textLayer(context, native),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _nativeLayer(BuildContext context) {
    final params = GlassExpandingSearch.creationParams(
      context,
      actions: widget.actions,
      expanded: _open,
      searchLabel: _searchLabel(context),
      closeLabel: _closeLabel(context),
      searchSfSymbol: widget.searchSfSymbol,
      height: widget.height,
      gap: widget.gap,
      iconColor: widget.iconColor,
    );
    final channel = _channel;
    if (channel != null && _sent != null && '$_sent' != '$params') {
      channel.invokeMethod('update', params);
    }
    _sent = params;
    return Positioned(
      left: -kGlassOutset,
      top: -kGlassOutset,
      right: -kGlassOutset,
      bottom: -kGlassOutset,
      child: Semantics(
        label: _open
            ? _closeLabel(context)
            : [
                ...widget.actions.map((a) => a.tooltip),
                _searchLabel(context),
              ].join(', '),
        child: UiKitView(
          viewType: kGlassSearchGroupViewType,
          creationParams: params,
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: _created,
          gestureRecognizers: kGlassEagerGestures,
        ),
      ),
    );
  }

  /// El campo de texto de Flutter, encima del vidrio del campo abierto.
  Widget _textLayer(BuildContext context, bool native) {
    final theme = Theme.of(context);
    final colors = context.glassColors;
    final field = Material(
      type: MaterialType.transparency,
      child: TextField(
        key: const Key('glass-expanding-search-field'),
        controller: _text,
        focusNode: _focus,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        textInputAction: TextInputAction.search,
        cursorColor: widget.cursorColor ?? colors.accent,
        style:
            widget.textStyle ??
            theme.textTheme.bodyLarge?.copyWith(color: colors.foreground) ??
            TextStyle(color: colors.foreground, fontSize: 17),
        decoration: InputDecoration.collapsed(
          hintText: widget.placeholder,
          hintStyle:
              widget.placeholderStyle ??
              theme.textTheme.bodyLarge?.copyWith(
                color: colors.mutedForeground,
              ),
        ),
      ),
    );
    final Animation<double> opacity = native
        ? CurvedAnimation(
            parent: _textFade,
            curve: const Interval(0.4, 1, curve: Curves.easeOut),
          )
        : _morph.drive(_FadeIn(from: 0.85));
    return PositionedDirectional(
      start: 44,
      end: widget.height + widget.gap + 12,
      top: 0,
      bottom: 0,
      child: FadeTransition(
        opacity: opacity,
        child: Align(alignment: AlignmentDirectional.centerStart, child: field),
      ),
    );
  }

  // MARK: respaldo

  Widget _fallbackLayer(BuildContext context, double width, double gw) {
    final material = GlassSupport.usesMaterial(context);
    final colors = context.glassColors;
    final fill = widget.color ?? colors.floatingButton;
    final ink = widget.iconColor ?? colors.secondaryForeground;
    final searchIcon = material
        ? widget.materialSearchIcon ?? widget.searchIcon
        : widget.searchIcon;
    final closeIcon = material
        ? widget.materialCloseIcon ?? widget.closeIcon
        : widget.closeIcon;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final h = widget.height;

    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _morph,
        builder: (context, _) {
          final resting = !_morph.isAnimating;
          if (resting && !_open) {
            return _collapsed(context, gw, fill, ink, searchIcon, material);
          }
          if (resting && _open) {
            return _expanded(context, fill, ink, searchIcon, closeIcon);
          }
          final g = GlassMorphGeometry(
            t: _morph.value,
            width: width,
            height: h,
            groupWidth: gw,
            gap: widget.gap,
          );
          double x(double v) => rtl ? width - v : v;
          final t = g.t;
          final cells = widget.actions.length + 1;
          final cellW = cells == 1 ? h : GlassMenuGroup.groupItemWidth;
          final step = cellW + (cells == 1 ? 0 : GlassMenuGroup.groupSpacing);
          // Dónde estaba cada ícono del grupo cerrado.
          double cellCenter(int i) => width - gw + cellW / 2 + step * i;
          final searchFrom = cellCenter(cells - 1);
          final searchTo = 14.0 + 10;
          final searchX = searchFrom + (searchTo - searchFrom) * t;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _MorphPainter(geometry: g, color: fill, rtl: rtl),
                ),
              ),
              for (var i = 0; i < widget.actions.length; i++)
                _iconAt(
                  x(cellCenter(i)),
                  h / 2,
                  material
                      ? widget.actions[i].materialIcon ?? widget.actions[i].icon
                      : widget.actions[i].icon,
                  ink,
                  opacity: (1 - t / 0.35).clamp(0.0, 1.0),
                  size: 22 * (1 - 0.3 * t.clamp(0.0, 1.0)),
                ),
              _iconAt(x(searchX), h / 2, searchIcon, ink, size: 22 - 4 * t),
              _iconAt(
                x(g.closeCenter.dx),
                h / 2,
                closeIcon,
                ink,
                opacity: g.separation,
                size: 18,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _iconAt(
    double cx,
    double cy,
    IconData icon,
    Color color, {
    double opacity = 1,
    double size = 22,
  }) {
    const box = 32.0;
    return Positioned(
      left: cx - box / 2,
      top: cy - box / 2,
      width: box,
      height: box,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Icon(icon, size: size.clamp(1.0, 40.0), color: color),
        ),
      ),
    );
  }

  Widget _collapsed(
    BuildContext context,
    double gw,
    Color fill,
    Color ink,
    IconData searchIcon,
    bool material,
  ) {
    final h = widget.height;
    final cells = widget.actions.length + 1;
    final cellW = cells == 1 ? h : GlassMenuGroup.groupItemWidth;
    Widget cell({
      Key? key,
      required IconData icon,
      required String tooltip,
      required VoidCallback? onTap,
      int badge = 0,
      Color? dot,
      Color? badgeColor,
    }) {
      Widget glyph = Icon(icon, size: material ? 24 : 22, color: ink);
      if (badge > 0 || dot != null) {
        glyph = GlassBadge(
          count: badge,
          dot: badge <= 0 && dot != null,
          color: badge > 0 ? badgeColor : dot,
          child: glyph,
        );
      }
      return Semantics(
        button: true,
        enabled: onTap != null,
        label: tooltip,
        child: Tooltip(
          message: tooltip,
          excludeFromSemantics: true,
          child: GestureDetector(
            key: key,
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: cellW,
              height: h,
              child: Center(child: glyph),
            ),
          ),
        ),
      );
    }

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.actions.length; i++) ...[
          cell(
            key: widget.actions[i].key,
            icon: material
                ? widget.actions[i].materialIcon ?? widget.actions[i].icon
                : widget.actions[i].icon,
            tooltip: widget.actions[i].tooltip,
            onTap: widget.actions[i].onPressed,
            badge: widget.actions[i].badge,
            dot: widget.actions[i].dot,
            badgeColor: widget.actions[i].badgeColor,
          ),
          const SizedBox(width: GlassMenuGroup.groupSpacing),
        ],
        cell(
          key: const Key('glass-expanding-search-open'),
          icon: searchIcon,
          tooltip: _searchLabel(context),
          onTap: () => _setOpen(true),
        ),
      ],
    );
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: GlassPressEffect(
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: fill,
            shape: const StadiumBorder(),
          ),
          child: SizedBox(width: gw, height: h, child: row),
        ),
      ),
    );
  }

  Widget _expanded(
    BuildContext context,
    Color fill,
    Color ink,
    IconData searchIcon,
    IconData closeIcon,
  ) {
    final h = widget.height;
    final label = _closeLabel(context);
    return Stack(
      children: [
        PositionedDirectional(
          start: 0,
          end: h + widget.gap,
          top: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: fill,
              shape: const StadiumBorder(),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 14),
                child: Icon(searchIcon, size: 18, color: ink),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          end: 0,
          top: 0,
          width: h,
          height: h,
          child: GlassPressEffect(
            shape: const CircleBorder(),
            scale: 1.12,
            child: Semantics(
              button: true,
              label: label,
              child: Tooltip(
                message: label,
                excludeFromSemantics: true,
                child: GestureDetector(
                  key: const Key('glass-expanding-search-close'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _setOpen(false),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: fill,
                      shape: const CircleBorder(),
                    ),
                    child: Center(child: Icon(closeIcon, size: 18, color: ink)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// La opacidad del texto del respaldo: aparece al final del morph.
class _FadeIn extends Animatable<double> {
  final double from;

  const _FadeIn({required this.from});

  @override
  double transform(double t) => ((t - from) / (1 - from)).clamp(0.0, 1.0);
}

/// Dónde está cada forma en el instante [t] del morph (de izquierda a
/// derecha; el pintor lo refleja en RTL).
@visibleForTesting
class GlassMorphGeometry {
  /// 0 cerrado, 1 abierto (recortado a ese rango).
  final double t;

  /// La forma que va del grupo cerrado al campo abierto.
  final Rect field;

  /// La X: nace dentro del extremo del campo y se separa hacia su lugar.
  final Offset closeCenter;
  final double closeRadius;

  /// 0 la X sigue dentro del campo, 1 ya está en su lugar.
  final double separation;

  /// El espacio entre el campo y la X abiertos.
  final double gap;

  GlassMorphGeometry._(
    this.t,
    this.field,
    this.closeCenter,
    this.closeRadius,
    this.separation,
    this.gap,
  );

  factory GlassMorphGeometry({
    required double t,
    required double width,
    required double height,
    required double groupWidth,
    required double gap,
  }) {
    final k = t.clamp(0.0, 1.0);
    final h = height;
    final group = Rect.fromLTWH(width - groupWidth, 0, groupWidth, h);
    final open = Rect.fromLTWH(0, 0, width - h - gap, h);
    final field = Rect.lerp(group, open, k)!;
    final s = Curves.easeOutCubic.transform(((k - 0.3) / 0.7).clamp(0.0, 1.0));
    final cx = field.right - h / 2 + (h + gap) * s;
    return GlassMorphGeometry._(
      k,
      field,
      Offset(cx, h / 2),
      h / 2 * (0.7 + 0.3 * s),
      s,
      gap,
    );
  }

  /// El cuello entre el campo y la X (nulo: unidas del todo o ya separadas).
  ///
  /// El cuello se adelgaza a medida que se abre el hueco entre las dos
  /// formas y se corta antes de que la X llegue a su lugar, para que en
  /// reposo queden separadas del todo.
  Path? bridge() {
    final r = field.height / 2;
    final c1 = Offset(field.right - r, r);
    final edgeGap = (closeCenter - c1).distance - r - closeRadius;
    final maxGap = (gap * 0.8).clamp(4.0, double.infinity);
    if (edgeGap >= maxGap) return null;
    final spread = edgeGap <= 0 ? 0.5 : 0.5 * (1 - edgeGap / maxGap);
    return liquidBridge(
      c1,
      r,
      closeCenter,
      closeRadius,
      spread: spread,
      maxDistance: r + closeRadius + maxGap,
    );
  }
}

/// Pinta el campo, la X y el cuello que los une como una sola forma.
class _MorphPainter extends CustomPainter {
  final GlassMorphGeometry geometry;
  final Color color;
  final bool rtl;

  _MorphPainter({
    required this.geometry,
    required this.color,
    required this.rtl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final g = geometry;
    final opaque = color.withValues(alpha: 1);
    final paint = Paint()..color = opaque;
    // Una capa con la transparencia del color: las formas que se solapan no
    // se ven más oscuras donde se cruzan.
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = Color.fromRGBO(0, 0, 0, color.a),
    );
    final r = g.field.height / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(g.field, Radius.circular(r)),
      paint,
    );
    if (g.separation > 0) {
      canvas.drawCircle(g.closeCenter, g.closeRadius, paint);
      final bridge = g.bridge();
      if (bridge != null) canvas.drawPath(bridge, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MorphPainter old) =>
      old.geometry.t != geometry.t ||
      old.geometry.field != geometry.field ||
      old.color != color ||
      old.rtl != rtl;
}
