import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';

Widget _host(
  Widget child, {
  TargetPlatform platform = TargetPlatform.android,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: (theme ?? ThemeData()).copyWith(platform: platform),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('M3Support', () {
    testWidgets('Material en Android, no en iOS', (tester) async {
      late bool android, ios;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (c) {
              android = M3Support.isMaterial(c);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (c) {
              ios = M3Support.isMaterial(c);
              return const SizedBox();
            },
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      // El tema cambia con animación: hasta que termina sigue el anterior.
      await tester.pumpAndSettle();
      expect(android, isTrue);
      expect(ios, isFalse);
    });
  });

  group('M3Theme', () {
    test('el esquema sale del seed y conserva la marca', () {
      const brand = Color(0xFF00A884);
      final s = M3Theme.colorScheme(
        seed: brand,
        brightness: Brightness.light,
        brand: (g) => g.copyWith(primary: brand),
      );
      expect(s.primary, brand);
      // Los roles tonales existen y no son copias de surface/primary.
      expect(s.surfaceContainer, isNot(s.surface));
      expect(s.primaryContainer, isNot(s.primary));
      expect(s.outlineVariant, isNot(s.outline));
    });

    test('la escala tipográfica es la de Material 3', () {
      final t = M3Theme.textTheme(
        ColorScheme.fromSeed(seedColor: Colors.green),
      );
      expect(t.titleLarge!.fontSize, 22);
      expect(t.bodyLarge!.fontSize, 16);
      expect(t.labelLarge!.fontSize, 14);
      expect(t.labelMedium!.fontSize, 12);
    });

    test('emphasized sube el peso', () {
      const s = TextStyle(fontSize: 16, fontWeight: FontWeight.w400);
      expect(s.emphasized.fontWeight, FontWeight.w600);
      expect(s.emphasized.fontSize, 16);
    });
  });

  group('M3SystemBars', () {
    test('barras transparentes y sin velo', () {
      final s = M3SystemBars.style(Brightness.light);
      expect(s.systemNavigationBarColor, Colors.transparent);
      expect(s.statusBarColor, Colors.transparent);
      expect(s.systemNavigationBarContrastEnforced, isFalse);
      expect(s.systemNavigationBarIconBrightness, Brightness.dark);
      expect(
        M3SystemBars.style(Brightness.dark).systemNavigationBarIconBrightness,
        Brightness.light,
      );
    });

    testWidgets('pide edge-to-edge', (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      await M3SystemBars.enableEdgeToEdge();
      expect(
        calls.any(
          (c) =>
              c.method == 'SystemChrome.setEnabledSystemUIMode' &&
              c.arguments == 'SystemUiMode.edgeToEdge',
        ),
        isTrue,
      );
    });
  });

  group('M3WindowWidth', () {
    test('cortes de Material 3', () {
      expect(M3WindowWidth.forWidth(599), M3WindowWidth.compact);
      expect(M3WindowWidth.forWidth(600), M3WindowWidth.medium);
      expect(M3WindowWidth.forWidth(840), M3WindowWidth.expanded);
      expect(M3WindowWidth.forWidth(1200), M3WindowWidth.large);
      expect(M3WindowWidth.forWidth(1600), M3WindowWidth.extraLarge);
      expect(M3WindowWidth.medium.usesRail, isTrue);
      expect(M3WindowWidth.medium.showsListDetail, isFalse);
      expect(M3WindowWidth.expanded.showsListDetail, isTrue);
      expect(M3WindowWidth.expanded.extendsRail, isFalse);
      expect(M3WindowWidth.large.extendsRail, isTrue);
    });
  });

  group('botones', () {
    testWidgets('M3IconButton tiene 48 dp aunque se vea de 36', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          M3IconButton(
            icon: Icons.add,
            tooltip: 'Agregar',
            size: 36,
            badge: 3,
            onPressed: () => taps++,
          ),
        ),
      );
      final box = tester.getSize(find.byType(M3IconButton));
      expect(box.width, greaterThanOrEqualTo(48));
      expect(box.height, greaterThanOrEqualTo(48));
      expect(find.byTooltip('Agregar'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.byType(M3IconButton));
      expect(taps, 1);
    });

    testWidgets('M3FloatingButton: 48 dp, onda y nombre', (tester) async {
      await tester.pumpWidget(
        _host(
          M3FloatingButton(
            icon: Icons.arrow_downward,
            tooltip: 'Bajar',
            onPressed: () {},
            size: 40,
          ),
        ),
      );
      expect(tester.getSize(find.byType(InkWell)).width, 48);
      expect(find.bySemanticsLabel('Bajar'), findsWidgets);
    });
  });

  group('barras', () {
    testWidgets('M3TopAppBar: título a la izquierda con subtítulo', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: M3TopAppBar(
              title: const Text('Ana'),
              subtitle: '+52 55',
              actions: [
                IconButton(onPressed: () {}, icon: const Icon(Icons.call)),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('+52 55'), findsOneWidget);
      expect(tester.widget<AppBar>(find.byType(AppBar)).centerTitle, isFalse);
    });

    testWidgets('M3ActionBar: lleno el principal, con borde los demás', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: M3ActionBar(
              status: const Align(child: Text('2 de 3')),
              actions: [
                M3ActionBarButton(label: 'Cancelar', onPressed: () {}),
                M3ActionBarButton(
                  label: 'Guardar',
                  onPressed: () {},
                  prominent: true,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.widgetWithText(FilledButton, 'Guardar'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Cancelar'), findsOneWidget);
      // Del alto de los botones, no de toda la pantalla.
      expect(tester.getSize(find.byType(M3ActionBar)).height, lessThan(120));
    });

    testWidgets('M3SearchField: SearchBar con X para borrar', (tester) async {
      final c = TextEditingController();
      String? last;
      await tester.pumpWidget(
        _host(
          M3SearchField(
            controller: c,
            hint: 'Buscar',
            onChanged: (v) => last = v,
          ),
        ),
      );
      expect(find.byType(SearchBar), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
      await tester.enterText(find.byType(TextField), 'ana');
      await tester.pump();
      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      expect(c.text, isEmpty);
      expect(last, '');
    });
  });

  group('compositor', () {
    testWidgets('48 dp, onda y nombre en la acción', (tester) async {
      var sent = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: M3ComposerBar(
              field: const TextField(),
              leadingIcon: Icons.add,
              leadingTooltip: 'Adjuntar',
              onLeading: () {},
              actionIcon: Icons.send,
              actionTooltip: 'Enviar',
              onAction: () => sent++,
            ),
          ),
        ),
      );
      final action = find.byKey(const Key('glass-composer-action'));
      expect(tester.getSize(action), const Size(48, 48));
      expect(
        find.descendant(of: action, matching: find.byType(InkWell)),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Enviar'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('glass-composer-leading'))).width,
        48,
      );
      await tester.tap(action);
      expect(sent, 1);
    });
  });

  group('Navegación', () {
    const items = [
      M3NavItem(icon: Icons.chat_bubble_outline, label: 'Chats', badge: 3),
      M3NavItem(icon: Icons.settings_outlined, label: 'Ajustes'),
    ];

    testWidgets('NavigationBar con ícono relleno al elegir', (tester) async {
      var tapped = -1;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: M3NavigationBar(
              items: items,
              currentIndex: 0,
              onTap: (i) => tapped = i,
            ),
          ),
        ),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      final selected = tester
          .widgetList<Icon>(find.byIcon(Icons.chat_bubble_outline))
          .where((i) => i.fill == 1);
      expect(selected, isNotEmpty);
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.text('Ajustes'));
      expect(tapped, 1);
    });

    testWidgets('NavigationRail', (tester) async {
      var tapped = -1;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                M3NavigationRail(
                  items: items,
                  currentIndex: 0,
                  onTap: (i) => tapped = i,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(NavigationRail), findsOneWidget);
      await tester.tap(find.text('Ajustes'));
      expect(tapped, 1);
    });
  });

  group('Título grande', () {
    testWidgets('SliverAppBar.large que se encoge', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: M3LargeTitleScrollView(
              title: 'Chats',
              itemCount: 50,
              itemBuilder: (c, i) => ListTile(title: Text('fila $i')),
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('m3-large-top-app-bar')), findsOneWidget);
      final bar = find
          .descendant(
            of: find.byKey(const Key('m3-large-top-app-bar')),
            matching: find.byType(Material),
          )
          .first;
      final before = tester.getSize(bar).height;
      await tester.drag(find.text('fila 2'), const Offset(0, -300));
      await tester.pumpAndSettle();
      final after = tester.getSize(bar).height;
      expect(after, lessThan(before));
    });

    testWidgets('mediano', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: M3LargeTitleScrollView(
              title: 'Ajustes',
              size: M3TopAppBarSize.medium,
              itemCount: 3,
              itemBuilder: (c, i) => Text('fila $i'),
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('m3-medium-top-app-bar')), findsOneWidget);
    });
  });

  group('Menús', () {
    testWidgets('secciones, filas de 48 y destructivo', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        _host(
          M3MenuButton<String>(
            icon: Icons.more_vert,
            tooltip: 'Más',
            sections: const [
              M3MenuSection(
                title: 'Chat',
                items: [
                  M3MenuItem(
                    value: 'pin',
                    label: 'Fijar',
                    icon: Icons.push_pin,
                  ),
                ],
              ),
              M3MenuSection(
                items: [
                  M3MenuItem(
                    value: 'del',
                    label: 'Borrar',
                    icon: Icons.delete_outline,
                    destructive: true,
                  ),
                ],
              ),
            ],
            onSelected: (v) => chosen = v,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Más'));
      await tester.pumpAndSettle();
      expect(find.text('Chat'), findsOneWidget);
      expect(find.byType(Divider), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('m3-menu-pin'))).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.text('Borrar'));
      await tester.pumpAndSettle();
      expect(chosen, 'del');
    });

    testWidgets('selector con valor y ✓', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        _host(
          M3SelectMenu<String>(
            semanticLabel: 'Orden',
            value: 'r',
            sections: const [
              M3MenuSection(
                items: [
                  M3MenuItem(value: 'r', label: 'Recientes'),
                  M3MenuItem(value: 'a', label: 'Alfabético'),
                ],
              ),
            ],
            onChanged: (v) => chosen = v,
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(const Key('m3-select-button'))).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.byKey(const Key('m3-select-button')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.tap(find.text('Alfabético'));
      await tester.pumpAndSettle();
      expect(chosen, 'a');
    });
  });

  group('Avisos', () {
    testWidgets('snackbar flotante abajo y anuncio', (tester) async {
      final announced = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(
        SystemChannels.accessibility,
        (msg) async {
          announced.add(msg);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler(SystemChannels.accessibility, null),
      );
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (c) => TextButton(
              onPressed: () =>
                  M3Notice.show(c, message: 'Copiado', actionLabel: 'Deshacer'),
              child: const Text('ir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ir'));
      await tester.pumpAndSettle();
      final bar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(bar.behavior, SnackBarBehavior.floating);
      expect(find.text('Deshacer'), findsOneWidget);
      expect(tester.getCenter(find.text('Copiado')).dy, greaterThan(400));
      expect(announced.toString(), contains('Copiado'));
    });
  });

  group('Selección', () {
    testWidgets('barra contextual con cerrar, número y acciones', (
      tester,
    ) async {
      var closed = false, copied = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: M3SelectionAppBar(
              count: 2,
              countLabel: '2 elegidos',
              closeTooltip: 'Cerrar',
              onClose: () => closed = true,
              actions: [
                M3SelectionAction(
                  icon: Icons.copy,
                  tooltip: 'Copiar',
                  onPressed: () => copied = true,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('2 elegidos'), findsOneWidget);
      await tester.tap(find.byTooltip('Copiar'));
      await tester.tap(find.byTooltip('Cerrar'));
      expect(copied, isTrue);
      expect(closed, isTrue);
    });
  });
}
