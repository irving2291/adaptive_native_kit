// GlassSelectMenu: el pop-up button nativo en iOS 26+ y el menú desplegable
// de Material 3 en el respaldo, con ✓ en la opción elegida.
import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';

const _options = [
  GlassSelectOption(
    value: 'system',
    label: 'Automática',
    sfSymbol: 'circle.lefthalf.filled',
    icon: Icons.brightness_auto,
  ),
  GlassSelectOption(
    value: 'light',
    label: 'Clara',
    sfSymbol: 'sun.max',
    icon: Icons.light_mode,
  ),
  GlassSelectOption(
    value: 'dark',
    label: 'Oscura',
    sfSymbol: 'moon',
    icon: Icons.dark_mode,
  ),
];

Widget _app(Widget child, {TargetPlatform platform = TargetPlatform.android}) =>
    MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  tearDown(() => GlassSupport.debugNativeOverride = null);

  testWidgets('Android: el menú de M3 muestra el valor, abre con ✓ y elige', (
    tester,
  ) async {
    String? picked;
    await tester.pumpWidget(
      _app(
        GlassSelectMenu<String>.options(
          value: 'light',
          options: _options,
          onChanged: (v) => picked = v,
          semanticLabel: 'Tema',
        ),
      ),
    );
    expect(find.text('Clara'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
    expect(find.byType(CNPopUpButton<String>), findsNothing);

    await tester.tap(find.byKey(const Key('m3-select-button')));
    await tester.pumpAndSettle();
    expect(find.text('Automática'), findsOneWidget);
    expect(find.text('Oscura'), findsOneWidget);
    // El ✓ va solo en la elegida.
    final selected = tester.widget<MenuItemButton>(
      find.byKey(const ValueKey('m3-menu-light')),
    );
    expect(selected.trailingIcon, isNotNull);
    final other = tester.widget<MenuItemButton>(
      find.byKey(const ValueKey('m3-menu-dark')),
    );
    expect(other.trailingIcon, isNull);

    await tester.tap(find.text('Oscura'));
    await tester.pumpAndSettle();
    expect(picked, 'dark');
  });

  testWidgets('respaldo de iOS: chevron doble de Cupertino', (tester) async {
    await tester.pumpWidget(
      _app(
        GlassSelectMenu<String>.options(
          value: 'dark',
          options: _options,
          onChanged: (_) {},
        ),
        platform: TargetPlatform.iOS,
      ),
    );
    expect(find.byIcon(CupertinoIcons.chevron_up_chevron_down), findsOneWidget);
    await tester.tap(find.byKey(const Key('glass-select-button')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<MenuItemButton>(
            find.byKey(const ValueKey('glass-select-dark')),
          )
          .trailingIcon,
      isNotNull,
    );
  });

  testWidgets('secciones: título y línea entre grupos', (tester) async {
    await tester.pumpWidget(
      _app(
        GlassSelectMenu<String>(
          value: 'a',
          sections: const [
            GlassSelectSection(
              title: 'Uno',
              options: [GlassSelectOption(value: 'a', label: 'A')],
            ),
            GlassSelectSection(
              title: 'Dos',
              options: [GlassSelectOption(value: 'b', label: 'B')],
            ),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('m3-select-button')));
    await tester.pumpAndSettle();
    expect(find.text('Uno'), findsOneWidget);
    expect(find.text('Dos'), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
  });

  testWidgets('sin onChanged: deshabilitado', (tester) async {
    await tester.pumpWidget(
      _app(
        GlassSelectMenu<String>.options(
          value: 'light',
          options: _options,
          onChanged: null,
        ),
      ),
    );
    final button = tester.widget<TextButton>(
      find.byKey(const Key('m3-select-button')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('iOS 26+: el pop-up button del sistema', (tester) async {
    GlassSupport.debugNativeOverride = true;
    await tester.pumpWidget(
      _app(
        GlassSelectMenu<String>.options(
          value: 'light',
          options: _options,
          onChanged: (_) {},
          semanticLabel: 'Tema',
        ),
        platform: TargetPlatform.iOS,
      ),
    );
    final native = tester.widget<CNPopUpButton<String>>(
      find.byType(CNPopUpButton<String>),
    );
    expect(native.value, 'light');
    expect(native.items, hasLength(3));
    expect(native.semanticLabel, 'Tema');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
