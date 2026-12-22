// Las hojas: en iOS 26+ flotan con vidrio a una altura parcial y son opacas a
// altura completa; antes y en Android, la réplica de siempre.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';

Widget _host(Widget child, {double bottom = 34}) => MaterialApp(
  theme: ThemeData(platform: TargetPlatform.iOS),
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(400, 800),
      padding: EdgeInsets.only(bottom: bottom),
    ),
    child: Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(width: 400, height: 300, child: child),
    ),
  ),
);

Future<void> _flush(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  tearDown(() => GlassSupport.debugNativeOverride = null);

  test('expansionFor: 0 hasta fullFrom, 1 arriba del todo', () {
    expect(GlassSheetMetrics.expansionFor(0.5), 0);
    expect(GlassSheetMetrics.expansionFor(GlassSheetMetrics.fullFrom), 0);
    expect(GlassSheetMetrics.expansionFor(0.96), closeTo(0.5, 0.001));
    expect(GlassSheetMetrics.expansionFor(1), 1);
  });

  testWidgets('respaldo: el color con las esquinas de arriba, sin vidrio', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const GlassSheetBackground(color: Colors.red, child: SizedBox.expand()),
      ),
    );
    expect(find.byType(GlassSurface), findsNothing);
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(GlassSheetBackground),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.color!.toARGB32(), Colors.red.toARGB32());
  });

  testWidgets('iOS 26+ a media altura: flota con margen y vidrio', (
    tester,
  ) async {
    GlassSupport.debugNativeOverride = true;
    late EdgeInsets innerPadding;
    await tester.pumpWidget(
      _host(
        GlassSheetBackground(
          color: Colors.red,
          child: Builder(
            builder: (c) {
              innerPadding = MediaQuery.paddingOf(c);
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    expect(find.byType(GlassSurface), findsOneWidget);
    final outer = tester.getRect(find.byType(GlassSheetBackground));
    final glass = tester.getRect(find.byType(GlassSurface));
    const inset = GlassSheetMetrics.floatingInset;
    expect(glass.left - outer.left, inset);
    expect(outer.right - glass.right, inset);
    expect(outer.bottom - glass.bottom, inset);
    // La zona segura de abajo ya la tapa en parte el margen.
    expect(innerPadding.bottom, 34 - inset);
    // Sin capa opaca a media altura.
    expect(
      find.descendant(
        of: find.byType(GlassSheetBackground),
        matching: find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color.r == 1 && w.color.a > 0,
        ),
      ),
      findsNothing,
    );
    await _flush(tester);
  });

  testWidgets('iOS 26+ a altura completa: pegada a los bordes y opaca', (
    tester,
  ) async {
    GlassSupport.debugNativeOverride = true;
    await tester.pumpWidget(
      _host(
        const GlassSheetBackground(
          expansion: 1,
          color: Colors.red,
          child: SizedBox.expand(),
        ),
      ),
    );
    final outer = tester.getRect(find.byType(GlassSheetBackground));
    final glass = tester.getRect(find.byType(GlassSurface));
    expect(glass, outer);
    final opaque = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(GlassSheetBackground),
        matching: find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color.a == 1,
        ),
      ),
    );
    expect(opaque.color.toARGB32(), Colors.red.toARGB32());
    await _flush(tester);
  });

  testWidgets(
    'showGlassModalSheet: vidrio y agarradera del sistema en iOS 26+',
    (tester) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showGlassModalSheet<void>(
                context: context,
                builder: (_) =>
                    const SizedBox(height: 120, child: Text('hoja')),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('hoja'), findsOneWidget);
      expect(find.byType(GlassSheetBackground), findsOneWidget);
      expect(find.byType(GlassSheetGrabber), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets('showGlassModalSheet: la hoja de Material en el respaldo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showGlassModalSheet<void>(
              context: context,
              builder: (_) => const SizedBox(height: 120, child: Text('hoja')),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('hoja'), findsOneWidget);
    expect(find.byType(GlassSheetBackground), findsNothing);
    expect(find.byType(GlassSheetGrabber), findsNothing);
  });
}
