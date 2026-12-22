// GlassAppBar y GlassActionBar: el respaldo es el AppBar y la barra de
// Material de siempre; en el camino nativo (iOS 26+) la barra no tiene
// fondo, lleva volver de vidrio, el efecto de borde y las acciones juntas.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';

Widget _pushed(
  Widget page, {
  TargetPlatform platform = TargetPlatform.android,
}) {
  return MaterialApp(
    theme: ThemeData(platform: platform),
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => page)),
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(
  WidgetTester tester,
  Widget page, {
  TargetPlatform platform = TargetPlatform.android,
}) async {
  await tester.pumpWidget(_pushed(page, platform: platform));
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

Future<void> _flush(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

final _items = [
  GlassBarItem(
    key: const Key('test-btn'),
    icon: Icons.science,
    sfSymbol: 'flask',
    tooltip: 'Probar',
    onPressed: () {},
  ),
];

void main() {
  tearDown(() => GlassSupport.debugNativeOverride = null);

  testWidgets('respaldo: el AppBar de siempre, con su fondo y volver', (
    tester,
  ) async {
    await _open(
      tester,
      Scaffold(
        appBar: GlassAppBar(
          title: const Text('Agente'),
          subtitle: 'Publicado · v6',
          backgroundColor: Colors.amber,
          items: _items,
        ),
      ),
    );
    final bar = tester.widget<AppBar>(find.byType(AppBar));
    expect(bar.backgroundColor, Colors.amber);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Agente'), findsOneWidget);
    expect(find.text('Publicado · v6'), findsOneWidget);
    expect(find.byKey(const Key('test-btn')), findsOneWidget);
    expect(find.byType(GlassTopEdge), findsNothing);
  });

  testWidgets(
    'nativo: sin fondo, volver de vidrio, efecto de borde y título centrado',
    (tester) async {
      GlassSupport.debugNativeOverride = true;
      await _open(
        tester,
        Scaffold(
          appBar: GlassAppBar(
            title: const Text('Agente'),
            subtitle: 'Publicado · v6',
            backgroundColor: Colors.amber,
            items: _items,
          ),
        ),
        platform: TargetPlatform.iOS,
      );
      final bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(bar.backgroundColor, Colors.transparent);
      expect(bar.scrolledUnderElevation, 0);
      expect(bar.centerTitle, isTrue);
      expect(find.byType(GlassTopEdge), findsOneWidget);
      expect(find.byType(GlassBackButton), findsOneWidget);
      expect(find.byType(GlassBarGroup), findsOneWidget);
      expect(find.text('Publicado · v6'), findsOneWidget);
      await _flush(tester);
    },
  );

  testWidgets('nativo: centerTitle false deja el título a la izquierda', (
    tester,
  ) async {
    GlassSupport.debugNativeOverride = true;
    await _open(
      tester,
      const Scaffold(
        appBar: GlassAppBar(title: Text('Ana'), centerTitle: false),
      ),
      platform: TargetPlatform.iOS,
    );
    expect(tester.widget<AppBar>(find.byType(AppBar)).centerTitle, isFalse);
    await _flush(tester);
  });

  testWidgets('nativo: un botón propio a la izquierda reemplaza a volver', (
    tester,
  ) async {
    GlassSupport.debugNativeOverride = true;
    var closed = false;
    await _open(
      tester,
      Scaffold(
        appBar: GlassAppBar(
          title: const Text('Nueva plantilla'),
          leadingItem: GlassBarItem(
            icon: Icons.close,
            sfSymbol: 'xmark',
            tooltip: 'Cerrar',
            onPressed: () => closed = true,
          ),
        ),
      ),
      platform: TargetPlatform.iOS,
    );
    expect(find.byType(GlassBackButton), findsNothing);
    expect(find.byType(GlassBarButton), findsOneWidget);
    expect(closed, isFalse);
    await _flush(tester);
  });

  testWidgets(
    'GlassActionBar respaldo: botones de Material, el principal relleno',
    (tester) async {
      var published = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: GlassActionBar(
              status: const Text('Guardado'),
              actions: [
                GlassActionBarButton(label: 'Guardar', onPressed: () {}),
                GlassActionBarButton(
                  label: 'Publicar',
                  prominent: true,
                  onPressed: () => published = true,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Guardado'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Guardar'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Publicar'));
      expect(published, isTrue);
    },
  );

  testWidgets('GlassActionBar respaldo propio: se usa tal cual', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: GlassActionBar(
            actions: const [
              GlassActionBarButton(label: 'Guardar', onPressed: null),
            ],
            fallback: const Text('barra de la app'),
          ),
        ),
      ),
    );
    expect(find.text('barra de la app'), findsOneWidget);
    expect(find.text('Guardar'), findsNothing);
  });

  testWidgets('GlassActionBar nativo: cápsulas de vidrio, sin franja', (
    tester,
  ) async {
    GlassSupport.debugNativeOverride = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(
          bottomNavigationBar: GlassActionBar(
            status: const Text('Guardado'),
            actions: [
              GlassActionBarButton(label: 'Guardar', onPressed: () {}),
              GlassActionBarButton(
                label: 'Publicar',
                prominent: true,
                onPressed: () {},
              ),
            ],
            fallback: const Text('barra de la app'),
          ),
        ),
      ),
    );
    expect(find.byType(GlassTextButton), findsNWidgets(2));
    final prominent = tester
        .widgetList<GlassTextButton>(find.byType(GlassTextButton))
        .where((b) => b.prominent);
    expect(prominent.single.label, 'Publicar');
    expect(find.text('barra de la app'), findsNothing);
    expect(
      find.byType(Material).evaluate().where((e) {
        final m = e.widget as Material;
        return m.color != null &&
            m.color != Colors.transparent &&
            m.type == MaterialType.canvas;
      }).length,
      1,
      reason: 'solo el Material del Scaffold, sin franja propia',
    );
    await _flush(tester);
  });

  // Un bug real (visto en una app): el estado iba en un `Align`, que
  // dentro de `bottomNavigationBar` (alto suelto hasta toda la pantalla) se
  // estiraba a la pantalla entera. La barra se comía el cuerpo, que quedaba
  // vacío, y los botones flotaban a media pantalla.
  Future<void> expectBarAtBottom(
    WidgetTester tester, {
    required bool native,
    Widget? status,
  }) async {
    GlassSupport.debugNativeOverride = native;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(
          body: const SizedBox.expand(key: Key('cuerpo')),
          bottomNavigationBar: GlassActionBar(
            key: const Key('barra'),
            status: status,
            actions: [
              GlassActionBarButton(label: 'Guardar', onPressed: () {}),
              GlassActionBarButton(
                label: 'Publicar',
                prominent: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
    final body = tester.getRect(find.byKey(const Key('cuerpo')));
    final bar = tester.getRect(find.byKey(const Key('barra')));
    expect(bar.bottom, 844, reason: 'la barra va pegada abajo');
    expect(
      bar.height,
      lessThan(100),
      reason: 'la barra es del alto de sus botones',
    );
    expect(body.height, greaterThan(700), reason: 'el cuerpo no queda vacío');
    expect(body.bottom, bar.top);
    final button = tester.getRect(
      find.byType(native ? GlassTextButton : FilledButton).last,
    );
    expect(button.top, greaterThan(bar.top));
    expect(button.bottom, lessThanOrEqualTo(844));
    await _flush(tester);
  }

  testWidgets(
    'GlassActionBar nativo con estado: abajo y del alto de los botones',
    (tester) async {
      await expectBarAtBottom(
        tester,
        native: true,
        status: const Text('Guardado'),
      );
    },
  );

  testWidgets('GlassActionBar nativo con un Align de estado: abajo igual', (
    tester,
  ) async {
    await expectBarAtBottom(
      tester,
      native: true,
      status: const Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text('…'),
      ),
    );
  });

  testWidgets('GlassActionBar respaldo con un Align de estado: abajo igual', (
    tester,
  ) async {
    await expectBarAtBottom(
      tester,
      native: false,
      status: const Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text('…'),
      ),
    );
  });

  testWidgets(
    'contentTop: zona segura más la barra en iOS 26+, 0 en el respaldo',
    (tester) async {
      late double native;
      late double fallback;
      late bool extends_;
      Widget probe(void Function(BuildContext) read) => MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(top: 47)),
        child: Builder(
          builder: (c) {
            read(c);
            return const SizedBox();
          },
        ),
      );
      await tester.pumpWidget(
        MaterialApp(home: probe((c) => fallback = GlassAppBar.contentTop(c))),
      );
      expect(fallback, 0);
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: probe((c) {
            native = GlassAppBar.contentTop(c);
            extends_ = GlassAppBar.extendsBody(c);
          }),
        ),
      );
      expect(extends_, isTrue);
      expect(native, 47 + kToolbarHeight);
    },
  );
}
