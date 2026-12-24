// GlassExpandingSearch (el buscador que se abre), GlassPressEffect (el
// brillo y el rebote del respaldo) y el puente de metaball del morph.
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';
import 'package:adaptive_native_kit/src/glass_expanding_search.dart'
    show GlassMorphGeometry;
import 'package:adaptive_native_kit/src/liquid_morph.dart';

Widget _app(
  Widget child, {
  TargetPlatform platform = TargetPlatform.iOS,
  bool reduceMotion = false,
}) => MaterialApp(
  theme: ThemeData(platform: platform),
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(400, 800),
      disableAnimations: reduceMotion,
    ),
    child: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  ),
);

void main() {
  tearDown(() => GlassSupport.debugNativeOverride = null);

  group('GlassExpandingSearch, respaldo', () {
    testWidgets('el grupo con «+» y la lupa se abre en el campo con la X', (
      tester,
    ) async {
      var added = 0;
      var opened = 0;
      var closed = 0;
      final changes = <String>[];
      String? submitted;
      await tester.pumpWidget(
        _app(
          GlassExpandingSearch(
            placeholder: 'Buscar',
            leading: const Text('Título'),
            actions: [
              GlassBarItem(
                key: const Key('add'),
                icon: Icons.add,
                sfSymbol: 'plus',
                tooltip: 'Nuevo',
                onPressed: () => added++,
              ),
            ],
            onOpen: () => opened++,
            onClose: () => closed++,
            onChanged: changes.add,
            onSubmitted: (v) => submitted = v,
          ),
        ),
      );
      // Cerrado: el título, el «+» y la lupa; sin campo.
      expect(find.text('Título'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.byKey(const Key('add')));
      expect(added, 1);

      await tester.tap(find.byKey(const Key('glass-expanding-search-open')));
      await tester.pump();
      // A mitad del morph: el pintor del vidrio que se estira.
      await tester.pump(const Duration(milliseconds: 120));
      expect(
        find.descendant(
          of: find.byType(GlassExpandingSearch),
          matching: find.byType(CustomPaint),
        ),
        findsWidgets,
      );
      await tester.pumpAndSettle();
      expect(opened, 1);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Buscar'), findsOneWidget);
      expect(
        find.byKey(const Key('glass-expanding-search-close')),
        findsOneWidget,
      );
      // El campo abierto ocupa la fila: casi todo el ancho menos la X.
      final field = tester.getRect(find.byType(TextField));
      expect(field.width, greaterThan(250));

      await tester.enterText(find.byType(TextField), 'hola');
      expect(changes, ['hola']);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      expect(submitted, 'hola');

      await tester.tap(find.byKey(const Key('glass-expanding-search-close')));
      await tester.pumpAndSettle();
      expect(closed, 1);
      expect(changes.last, '');
      expect(find.byType(TextField), findsNothing);
      expect(
        find.byKey(const Key('glass-expanding-search-open')),
        findsOneWidget,
      );
    });

    testWidgets('el controlador abre y cierra desde fuera', (tester) async {
      final search = GlassSearchController();
      final text = TextEditingController(text: 'x');
      await tester.pumpWidget(
        _app(
          GlassExpandingSearch(
            placeholder: 'Buscar',
            controller: text,
            searchController: search,
            clearOnClose: false,
          ),
        ),
      );
      search.open();
      await tester.pumpAndSettle();
      expect(search.isOpen, isTrue);
      expect(find.byType(TextField), findsOneWidget);
      search.close();
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      // Sin clearOnClose el texto se queda.
      expect(text.text, 'x');
    });

    testWidgets('con Reducir movimiento se abre sin animación', (tester) async {
      await tester.pumpWidget(
        _app(
          const GlassExpandingSearch(placeholder: 'Buscar'),
          reduceMotion: true,
        ),
      );
      await tester.tap(find.byKey(const Key('glass-expanding-search-open')));
      await tester.pump();
      await tester.pump();
      expect(
        find.byKey(const Key('glass-expanding-search-close')),
        findsOneWidget,
      );
    });

    testWidgets('Android: los íconos de Material', (tester) async {
      await tester.pumpWidget(
        _app(
          const GlassExpandingSearch(placeholder: 'Buscar'),
          platform: TargetPlatform.android,
        ),
      );
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.search), findsNothing);
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.close), findsOneWidget);
    });
  });

  group('GlassExpandingSearch, iOS 26+', () {
    testWidgets('la vista nativa del morph, y el texto de Flutter encima', (
      tester,
    ) async {
      GlassSupport.debugNativeOverride = true;
      final search = GlassSearchController();
      await tester.pumpWidget(
        _app(
          GlassExpandingSearch(
            placeholder: 'Buscar',
            searchController: search,
            actions: [
              GlassBarItem(
                icon: Icons.add,
                sfSymbol: 'plus',
                tooltip: 'Nuevo',
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      final view = tester.widget<UiKitView>(find.byType(UiKitView));
      expect(view.viewType, kGlassSearchGroupViewType);
      final params = view.creationParams as Map<String, Object?>;
      expect(params['expanded'], isFalse);
      expect(params['searchSymbol'], 'magnifyingglass');
      expect(
        (params['items'] as List).single,
        containsPair('sfSymbol', 'plus'),
      );
      // La vista es más grande que el widget para que el vidrio crezca.
      final size = tester.getSize(find.byType(GlassExpandingSearch));
      expect(tester.getSize(find.byType(UiKitView)), Size(size.width + 16, 60));
      expect(view.gestureRecognizers, isNotEmpty);

      search.open();
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
    });
  });

  group('morph del respaldo', () {
    const w = 360.0, h = 44.0, gw = 104.0, gap = 10.0;
    GlassMorphGeometry at(double t) =>
        GlassMorphGeometry(t: t, width: w, height: h, groupWidth: gw, gap: gap);

    test('cerrado es el grupo; abierto, el campo y la X en su lugar', () {
      expect(at(0).field, const Rect.fromLTWH(w - gw, 0, gw, h));
      expect(at(0).separation, 0);
      expect(at(1).field, const Rect.fromLTWH(0, 0, w - h - gap, h));
      expect(at(1).closeCenter.dx, closeTo(w - h / 2, 0.001));
      expect(at(1).closeRadius, h / 2);
      // El resorte se pasa de 1: la forma no.
      expect(at(1.08).field, at(1).field);
    });

    test('a mitad, la X sigue unida al campo por un cuello', () {
      final bridged = [
        for (var t = 0.4; t < 1; t += 0.05) at(t).bridge(),
      ].whereType<Path>();
      expect(bridged, isNotEmpty);
      // Ya separadas del todo no hay cuello.
      expect(at(1).bridge(), isNull);
    });

    test('liquidBridge: nada si un círculo está dentro o lejos', () {
      expect(liquidBridge(Offset.zero, 20, const Offset(5, 0), 10), isNull);
      expect(liquidBridge(Offset.zero, 20, const Offset(200, 0), 10), isNull);
      final p = liquidBridge(Offset.zero, 20, const Offset(35, 0), 18)!;
      final b = p.getBounds();
      expect(b.left, greaterThanOrEqualTo(0));
      expect(b.right, lessThanOrEqualTo(35));
    });
  });

  group('GlassPressEffect', () {
    double scaleOf(WidgetTester tester) {
      final t = tester.widget<Transform>(
        find.descendant(
          of: find.byType(GlassPressEffect),
          matching: find.byType(Transform),
        ),
      );
      return t.transform.getMaxScaleOnAxis();
    }

    Widget box() => const GlassPressEffect(
      child: ColoredBox(
        color: Color(0xFF000000),
        child: SizedBox(key: Key('b'), width: 80, height: 44),
      ),
    );

    testWidgets('crece al apoyar el dedo y vuelve con un resorte', (
      tester,
    ) async {
      await tester.pumpWidget(_app(box()));
      expect(scaleOf(tester), 1);
      final g = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('b'))),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(scaleOf(tester), greaterThan(1.05));
      await g.up();
      await tester.pumpAndSettle();
      expect(scaleOf(tester), closeTo(1, 0.002));
    });

    testWidgets('con Reducir movimiento no crece', (tester) async {
      await tester.pumpWidget(_app(box(), reduceMotion: true));
      final g = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('b'))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(scaleOf(tester), 1);
      await g.up();
    });

    testWidgets('el tema lo apaga', (tester) async {
      await tester.pumpWidget(
        LiquidGlassTheme(
          data: const LiquidGlassThemeData(pressEffect: false),
          child: _app(box()),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(GlassPressEffect),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );
    });

    testWidgets('los botones del kit lo llevan en el respaldo', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          GlassIconButton(
            icon: Icons.add,
            sfSymbol: 'plus',
            tooltip: 'Nuevo',
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.byType(GlassPressEffect), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add));
      expect(taps, 1);
    });
  });
}
