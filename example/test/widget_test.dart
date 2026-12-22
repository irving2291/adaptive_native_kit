import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';
import 'package:adaptive_native_kit_example/main.dart';

void main() {
  testWidgets('la app de ejemplo arranca con las pestañas y el título', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.pump();
    expect(find.text('Inicio'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Piezas').last);
    await tester.pumpAndSettle();
    expect(find.text('Menú desplegable'), findsOneWidget);
    expect(find.byKey(const Key('glass-composer-action')), findsOneWidget);
  });

  testWidgets('el catálogo muestra los controles de iOS 26', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ExampleApp());
    await tester.pump();
    await tester.tap(find.text('Piezas').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('example-catalog')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // La barra de escribir flota encima de las últimas filas.
    tester.widget<ListTile>(find.byKey(const Key('example-catalog'))).onTap!();
    await tester.pumpAndSettle();
    expect(find.byType(GlassSegmentedControl<String>), findsOneWidget);
    expect(find.byType(GlassSlider), findsOneWidget);
    expect(find.byType(GlassStepper), findsOneWidget);
  });
}
