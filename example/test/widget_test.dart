import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_kit_example/main.dart';

void main() {
  testWidgets('la app de ejemplo arranca con las pestañas y el título', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.pump();
    expect(find.text('Inicio'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Piezas').last);
    await tester.pumpAndSettle();
    expect(find.text('Menú desplegable'), findsOneWidget);
    expect(find.byKey(const Key('glass-composer-action')), findsOneWidget);
  });
}
