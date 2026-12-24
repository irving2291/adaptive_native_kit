// Las vistas nativas de iOS 26+ (UITabBar, UIButton .glass(), glassEffect,
// la cápsula con menús) no existen en `flutter test`: aquí no hay UIKit.
// Estas pruebas cubren el tema, los respaldos y que el camino nativo se arma
// con lo que necesita. Cómo se ve el vidrio se revisa en un iPhone.
import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';

const _accent = Color(0xFF7C3AED);

Widget _host(
  Widget child, {
  TargetPlatform platform = TargetPlatform.android,
  LiquidGlassThemeData? theme,
}) {
  Widget home = Scaffold(body: Center(child: child));
  if (theme != null) home = LiquidGlassTheme(data: theme, child: home);
  return MaterialApp(
    theme: ThemeData(platform: platform, colorSchemeSeed: Colors.teal),
    home: home,
  );
}

Future<void> _flush(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

const _sections = [
  GlassMenuSection(
    title: 'Conversación',
    items: [
      GlassMenuItem(
        value: 'assign',
        label: 'Asignar',
        sfSymbol: 'person.badge.plus',
        icon: Icons.person_add,
      ),
    ],
  ),
  GlassMenuSection(
    items: [
      GlassMenuItem(
        value: 'delete',
        label: 'Borrar',
        sfSymbol: 'trash',
        icon: Icons.delete,
        destructive: true,
      ),
    ],
  ),
];

void main() {
  tearDown(() => GlassSupport.debugNativeOverride = null);

  group('tema', () {
    testWidgets('sin LiquidGlassTheme los colores salen del ColorScheme', (
      tester,
    ) async {
      late GlassColors colors;
      late ColorScheme scheme;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (c) {
              colors = c.glassColors;
              scheme = Theme.of(c).colorScheme;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(colors.accent, scheme.primary);
      expect(colors.badge, scheme.error);
      expect(colors.foreground, scheme.onSurface);
    });

    testWidgets('el tema manda: acento, globo y ancho de tableta', (
      tester,
    ) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
          theme: const LiquidGlassThemeData(
            accentColor: _accent,
            badgeColor: Colors.orange,
            wideLayoutMinWidth: 300,
          ),
        ),
      );
      expect(ctx.glassColors.accent, _accent);
      // Sin tinta propia, la tinta es el acento.
      expect(ctx.glassColors.accentInk, _accent);
      expect(ctx.glassColors.badge, Colors.orange);
      expect(LiquidGlassTheme.isWide(ctx), isTrue);
    });

    testWidgets('también como extensión del ThemeData, y el widget gana', (
      tester,
    ) async {
      late BuildContext inner;
      late BuildContext outer;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [LiquidGlassThemeData(accentColor: _accent)],
          ),
          home: Builder(
            builder: (c) {
              outer = c;
              return LiquidGlassTheme(
                data: const LiquidGlassThemeData(accentColor: Colors.green),
                child: Builder(
                  builder: (c2) {
                    inner = c2;
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      );
      expect(outer.glassColors.accent, _accent);
      expect(inner.glassColors.accent, Colors.green);
      final mid = const LiquidGlassThemeData(
        accentColor: Colors.black,
      ).lerp(const LiquidGlassThemeData(accentColor: Colors.white), 0.5);
      expect(mid.accentColor, Color.lerp(Colors.black, Colors.white, 0.5));
    });

    testWidgets(
      'los respaldos propios de la app se usan en lugar de los del paquete',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _host(
            Column(
              children: [
                GlassIconButton(
                  icon: Icons.add,
                  sfSymbol: 'plus',
                  tooltip: 'Nuevo',
                  onPressed: () {},
                ),
                GlassSearchField(controller: controller, hint: 'Buscar'),
              ],
            ),
            theme: LiquidGlassThemeData(
              iconButtonFallbackBuilder: (c, b) => Text('botón ${b.tooltip}'),
              searchFieldFallbackBuilder: (c, f) =>
                  Text('campo ${f.hint} ${f.capsule}'),
            ),
            // Los respaldos de la app son los de iOS anterior a 26; en Android
            // manda Material 3 (ver abajo).
            platform: TargetPlatform.iOS,
          ),
        );
        expect(find.text('botón Nuevo'), findsOneWidget);
        expect(find.text('campo Buscar false'), findsOneWidget);
      },
    );
  });

  group('respaldo (Android, iOS anterior a 26)', () {
    testWidgets('fuera de un iPhone real no hay vidrio nativo', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(GlassSupport.isNative(ctx), isFalse);
    });

    testWidgets(
      'grupo con secciones: el botón abre el menú de Material con las opciones',
      (tester) async {
        String? picked;
        await tester.pumpWidget(
          _host(
            GlassBarGroup(
              items: [
                GlassBarItem(
                  icon: Icons.call,
                  sfSymbol: 'phone',
                  tooltip: 'Llamar',
                  onPressed: () {},
                ),
                GlassBarItem(
                  key: const Key('more'),
                  icon: Icons.more_horiz,
                  sfSymbol: 'ellipsis',
                  tooltip: 'Más',
                  onPressed: null,
                  sections: _sections,
                  onSectionSelected: (v) => picked = v,
                ),
              ],
            ),
          ),
        );
        expect(find.byType(UiKitView), findsNothing);
        await tester.tap(find.byTooltip('Más'));
        await tester.pumpAndSettle();
        expect(find.text('Asignar'), findsOneWidget);
        await tester.tap(find.text('Borrar'));
        await tester.pumpAndSettle();
        expect(picked, 'delete');
      },
    );

    testWidgets(
      'barra de escribir: cápsula y acción redonda del acento, sin franja',
      (tester) async {
        var sent = 0;
        await tester.pumpWidget(
          _host(
            GlassComposerBar(
              field: const TextField(
                decoration: InputDecoration(border: InputBorder.none),
              ),
              leadingIcon: Icons.add,
              leadingTooltip: 'Adjuntar',
              onLeading: () {},
              actionIcon: Icons.send,
              actionTooltip: 'Enviar',
              onAction: () => sent++,
            ),
            theme: const LiquidGlassThemeData(accentColor: _accent),
            platform: TargetPlatform.iOS,
          ),
        );
        final circle = tester.widget<Container>(
          find.descendant(
            of: find.byKey(const Key('glass-composer-action')),
            matching: find.byType(Container),
          ),
        );
        expect((circle.decoration! as BoxDecoration).color, _accent);
        expect(find.byType(LiquidGlassContainer), findsNothing);
        await tester.tap(find.byKey(const Key('glass-composer-action')));
        expect(sent, 1);
      },
    );

    testWidgets('MeasureHeight avisa el alto y solo cuando cambia', (
      tester,
    ) async {
      final heights = <double>[];
      Widget layer(double h) => _host(
        MeasureHeight(
          onChange: heights.add,
          child: SizedBox(height: h, width: 10),
        ),
      );
      await tester.pumpWidget(layer(40));
      await tester.pump();
      await tester.pumpWidget(layer(40));
      await tester.pump();
      await tester.pumpWidget(layer(90));
      await tester.pump();
      expect(heights, [40, 90]);
    });
  });

  group('Android: las piezas de Material 3 (lib/src/material)', () {
    const tabs = [
      GlassTabItem(
        icon: Icons.chat_bubble_outline,
        sfSymbol: 'bubble',
        activeSfSymbol: 'bubble.fill',
        label: 'Chats',
        badge: 4,
      ),
      GlassTabItem(
        icon: Icons.settings_outlined,
        sfSymbol: 'gear',
        activeSfSymbol: 'gear',
        label: 'Ajustes',
      ),
    ];

    testWidgets('menús de la barra: MenuAnchor de M3 con filas de 48 dp', (
      tester,
    ) async {
      int? action;
      String? section;
      await tester.pumpWidget(
        _host(
          GlassBarGroup(
            items: [
              GlassBarItem(
                icon: Icons.more_horiz,
                materialIcon: Icons.more_vert,
                sfSymbol: 'ellipsis',
                tooltip: 'Más',
                onPressed: null,
                menu: const [
                  GlassMenuAction(
                    label: 'Notas',
                    sfSymbol: 'note',
                    icon: Icons.note,
                  ),
                ],
                onSelected: (i) => action = i,
              ),
              GlassBarItem(
                icon: Icons.add,
                sfSymbol: 'plus',
                tooltip: 'Crear',
                onPressed: null,
                sections: const [
                  GlassMenuSection(
                    title: 'Nuevo',
                    items: [
                      GlassMenuItem(
                        value: 'agent',
                        label: 'Agente',
                        sfSymbol: 'person',
                        icon: Icons.person,
                      ),
                    ],
                  ),
                ],
                onSectionSelected: (v) => section = v,
              ),
            ],
          ),
        ),
      );
      expect(find.byType(M3MenuButton<int>), findsOneWidget);
      expect(find.byType(M3MenuButton<String>), findsOneWidget);
      // El Material Symbol va en Android en lugar del ícono del respaldo.
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
      expect(find.byIcon(Icons.more_horiz), findsNothing);

      await tester.tap(find.byTooltip('Más'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const ValueKey('m3-menu-0'))).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.text('Notas'));
      await tester.pumpAndSettle();
      expect(action, 0);

      await tester.tap(find.byTooltip('Crear'));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo'), findsOneWidget);
      await tester.tap(find.text('Agente'));
      await tester.pumpAndSettle();
      expect(section, 'agent');
    });

    testWidgets('pestaña elegida con su Material Symbol relleno', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          GlassTabBar(
            items: const [
              GlassTabItem(
                icon: Icons.chat_bubble_outline,
                materialIcon: Icons.forum_outlined,
                selectedMaterialIcon: Icons.forum,
                sfSymbol: 'bubble',
                activeSfSymbol: 'bubble.fill',
                label: 'Chats',
              ),
              GlassTabItem(
                icon: Icons.settings_outlined,
                sfSymbol: 'gear',
                activeSfSymbol: 'gear',
                label: 'Ajustes',
              ),
            ],
            currentIndex: 0,
            onTap: (_) {},
          ),
        ),
      );
      expect(find.byIcon(Icons.forum), findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble_outline), findsNothing);
    });

    testWidgets('iOS anterior a 26 no usa el Material Symbol', (tester) async {
      await tester.pumpWidget(
        _host(
          GlassBarButton(
            icon: Icons.notifications_none,
            materialIcon: Icons.notifications,
            sfSymbol: 'bell',
            tooltip: 'Avisos',
            onPressed: () {},
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(find.byIcon(Icons.notifications_none), findsOneWidget);
      expect(find.byIcon(Icons.notifications), findsNothing);
    });

    testWidgets('barra de pestañas y barra lateral de M3', (tester) async {
      await tester.pumpWidget(
        _host(
          Column(
            children: [
              GlassTabBar(items: tabs, currentIndex: 0, onTap: (_) {}),
              SizedBox(
                height: 300,
                child: GlassSidebar(
                  items: tabs,
                  currentIndex: 1,
                  onTap: (_) {},
                ),
              ),
            ],
          ),
        ),
      );
      expect(find.byType(M3NavigationBar), findsOneWidget);
      expect(find.byType(M3NavigationRail), findsOneWidget);
      expect(find.text('4'), findsNWidgets(2));
    });

    testWidgets('título grande: top app bar large de M3 en el teléfono', (
      tester,
    ) async {
      late bool enabled;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          home: Builder(
            builder: (c) {
              enabled = GlassLargeTitleList.enabledFor(c);
              return Scaffold(
                body: GlassLargeTitleList(
                  title: 'Chats',
                  itemCount: 3,
                  itemBuilder: (c, i) => Text('fila $i'),
                ),
              );
            },
          ),
        ),
      );
      expect(enabled, isTrue);
      expect(find.byType(M3LargeTitleScrollView), findsOneWidget);
      expect(find.byKey(const Key('m3-large-top-app-bar')), findsOneWidget);
    });

    testWidgets(
      'botones de 48 dp, buscador de M3, sin los respaldos de la app',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _host(
            Column(
              children: [
                GlassIconButton(
                  icon: Icons.add,
                  sfSymbol: 'plus',
                  tooltip: 'Nuevo',
                  onPressed: () {},
                ),
                GlassBarButton(
                  icon: Icons.notifications_none,
                  sfSymbol: 'bell',
                  tooltip: 'Avisos',
                  badge: 2,
                  onPressed: () {},
                ),
                GlassFloatingButton(
                  icon: Icons.arrow_downward,
                  sfSymbol: 'chevron.down',
                  tooltip: 'Bajar',
                  onPressed: () {},
                ),
                GlassBarGroup(
                  items: [
                    GlassBarItem(
                      icon: Icons.call,
                      sfSymbol: 'phone',
                      tooltip: 'Llamar',
                      onPressed: () {},
                    ),
                  ],
                ),
                GlassSearchField(controller: controller, hint: 'Buscar'),
              ],
            ),
            theme: LiquidGlassThemeData(
              iconButtonFallbackBuilder: (c, b) => Text('botón ${b.tooltip}'),
              searchFieldFallbackBuilder: (c, f) => Text('campo ${f.hint}'),
            ),
          ),
        );
        expect(find.text('botón Nuevo'), findsNothing);
        expect(find.text('campo Buscar'), findsNothing);
        expect(find.byType(M3IconButton), findsNWidgets(3));
        expect(find.byType(M3FloatingButton), findsOneWidget);
        expect(find.byType(M3SearchField), findsOneWidget);
        for (final b in tester.widgetList<M3IconButton>(
          find.byType(M3IconButton),
        )) {
          final size = tester.getSize(find.byWidget(b));
          expect(size.width, greaterThanOrEqualTo(48), reason: b.tooltip);
          expect(size.height, greaterThanOrEqualTo(48), reason: b.tooltip);
        }
        expect(find.text('2'), findsOneWidget);
      },
    );

    testWidgets(
      'barra de arriba: la small de M3 con subtítulo, a la izquierda',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(colorSchemeSeed: Colors.teal),
            home: Scaffold(
              appBar: GlassAppBar(
                title: const Text('Ana'),
                subtitle: '+52 55',
                items: [
                  GlassBarItem(
                    icon: Icons.call,
                    sfSymbol: 'phone',
                    tooltip: 'Llamar',
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        expect(find.byType(M3TopAppBar), findsOneWidget);
        expect(find.text('+52 55'), findsOneWidget);
        expect(find.byTooltip('Llamar'), findsOneWidget);
      },
    );

    testWidgets('barra de acciones: la de M3, sin línea', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(colorSchemeSeed: Colors.teal),
          home: Scaffold(
            bottomNavigationBar: GlassActionBar(
              actions: [
                GlassActionBarButton(
                  label: 'Guardar',
                  onPressed: () {},
                  prominent: true,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(M3ActionBar), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Guardar'), findsOneWidget);
    });

    testWidgets('barra de escribir: 48 dp, onda, nombre y acento', (
      tester,
    ) async {
      var sent = 0;
      await tester.pumpWidget(
        _host(
          GlassComposerBar(
            field: const TextField(
              decoration: InputDecoration(border: InputBorder.none),
            ),
            leadingIcon: Icons.add,
            leadingTooltip: 'Adjuntar',
            onLeading: () {},
            actionIcon: Icons.send,
            actionTooltip: 'Enviar',
            onAction: () => sent++,
          ),
          theme: const LiquidGlassThemeData(accentColor: _accent),
        ),
      );
      expect(find.byType(M3ComposerBar), findsOneWidget);
      final action = find.byKey(const Key('glass-composer-action'));
      expect(tester.getSize(action), const Size(48, 48));
      final material = tester.widget<Material>(
        find.descendant(of: action, matching: find.byType(Material)),
      );
      expect(material.color, _accent);
      expect(find.bySemanticsLabel('Enviar'), findsOneWidget);
      await tester.tap(action);
      expect(sent, 1);
    });

    testWidgets('iOS anterior a 26 no usa Material', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(GlassSupport.usesMaterial(ctx), isFalse);
    });
  });

  group('camino nativo (iOS 26+)', () {
    testWidgets(
      'un grupo con secciones usa la cápsula propia con todo lo que necesita',
      (tester) async {
        GlassSupport.debugNativeOverride = true;
        await tester.pumpWidget(
          _host(
            GlassBarGroup(
              items: [
                GlassBarItem(
                  icon: Icons.call,
                  sfSymbol: 'phone',
                  tooltip: 'Llamar',
                  onPressed: () {},
                  badge: 3,
                  badgeColor: Colors.amber,
                ),
                GlassBarItem(
                  icon: Icons.more_horiz,
                  sfSymbol: 'ellipsis',
                  tooltip: 'Más',
                  onPressed: null,
                  sections: _sections,
                  onSectionSelected: (_) {},
                  prominent: true,
                  dot: Colors.blue,
                ),
              ],
            ),
            platform: TargetPlatform.iOS,
            theme: const LiquidGlassThemeData(accentColor: _accent),
          ),
        );
        final view = tester.widget<UiKitView>(find.byType(UiKitView));
        expect(view.viewType, kGlassMenuGroupViewType);
        expect(find.byType(CNGlassButtonGroup), findsNothing);
        // Una sola cápsula de 44 pt: 48 pt por botón y 8 pt entre dos (las
        // medidas de la barra de iOS 26), con glifos de 22 pt.
        expect(
          tester.getSize(find.byType(GlassMenuGroup)),
          const Size(104, 44),
        );
        expect(
          tester.getSize(find.byType(UiKitView)),
          const Size(104 + 16, 44 + 16),
        );
        expect(view.creationParams, containsPair('itemWidth', 48.0));
        expect(view.creationParams, containsPair('spacing', 8.0));
        expect(view.creationParams, containsPair('iconSize', 22.0));
        expect(view.creationParams, containsPair('plain', false));

        final params = view.creationParams! as Map;
        final items = params['items'] as List;
        expect(items, hasLength(2));
        expect((items[0] as Map)['sections'], isEmpty);
        // Globo con su color, y punto cuando no hay número.
        expect(items[0], containsPair('badge', 3));
        expect(items[0], containsPair('badgeColor', Colors.amber.toARGB32()));
        expect(items[1], containsPair('dot', Colors.blue.toARGB32()));
        final more = items[1] as Map;
        expect(more['tint'], _accent.toARGB32());
        final sections = more['sections'] as List;
        expect((sections[0] as Map)['title'], 'Conversación');
        expect((sections[1] as Map)['title'], isNull);
        expect(
          ((sections[1] as Map)['items'] as List).single,
          containsPair('destructive', true),
        );
        await _flush(tester);
      },
    );

    testWidgets(
      'sin secciones también es la cápsula propia, no el grupo que funde círculos',
      (tester) async {
        GlassSupport.debugNativeOverride = true;
        await tester.pumpWidget(
          _host(
            GlassBarGroup(
              items: [
                GlassBarItem(
                  icon: Icons.call,
                  sfSymbol: 'phone',
                  tooltip: 'Llamar',
                  onPressed: () {},
                ),
                GlassBarItem(
                  icon: Icons.notes,
                  sfSymbol: 'note.text',
                  tooltip: 'Notas',
                  onPressed: () {},
                ),
                GlassBarItem(
                  icon: Icons.notifications,
                  sfSymbol: 'bell',
                  tooltip: 'Avisos',
                  onPressed: () {},
                ),
              ],
            ),
            platform: TargetPlatform.iOS,
          ),
        );
        expect(find.byType(CNGlassButtonGroup), findsNothing);
        final view = tester.widget<UiKitView>(find.byType(UiKitView));
        expect(view.viewType, kGlassMenuGroupViewType);
        expect(
          tester.getSize(find.byType(GlassMenuGroup)),
          const Size(160, 44),
        );
        expect(
          tester.getSize(find.byType(UiKitView)),
          const Size(160 + 16, 44 + 16),
        );
        await _flush(tester);
      },
    );

    testWidgets(
      'un botón de barra solo es un círculo de 44 pt de la misma vista',
      (tester) async {
        GlassSupport.debugNativeOverride = true;
        await tester.pumpWidget(
          _host(
            GlassBarButton(
              icon: Icons.add,
              sfSymbol: 'plus',
              tooltip: 'Nuevo',
              prominent: true,
              onPressed: () {},
            ),
            platform: TargetPlatform.iOS,
            theme: const LiquidGlassThemeData(accentColor: _accent),
          ),
        );
        final view = tester.widget<UiKitView>(find.byType(UiKitView));
        expect(view.viewType, kGlassMenuGroupViewType);
        expect(tester.getSize(find.byType(GlassMenuGroup)), const Size(44, 44));
        expect(
          tester.getSize(find.byType(UiKitView)),
          const Size(44 + 16, 44 + 16),
        );
        final item =
            ((view.creationParams! as Map)['items'] as List).single as Map;
        expect(item['sfSymbol'], 'plus');
        expect(item['tint'], _accent.toARGB32());
        await _flush(tester);
      },
    );

    testWidgets(
      'un menú simple va como una sección sin título y devuelve el índice',
      (tester) async {
        GlassSupport.debugNativeOverride = true;
        await tester.pumpWidget(
          _host(
            GlassBarGroup(
              items: [
                GlassBarItem(
                  icon: Icons.sort,
                  sfSymbol: 'arrow.up.arrow.down',
                  tooltip: 'Ordenar',
                  onPressed: null,
                  menu: const [
                    GlassMenuAction(
                      label: 'Fecha',
                      sfSymbol: 'calendar',
                      icon: Icons.calendar_today,
                    ),
                    GlassMenuAction(
                      label: 'Nombre',
                      sfSymbol: 'textformat',
                      icon: Icons.sort_by_alpha,
                    ),
                  ],
                  onSelected: (_) {},
                ),
              ],
            ),
            platform: TargetPlatform.iOS,
          ),
        );
        final view = tester.widget<UiKitView>(find.byType(UiKitView));
        final item =
            ((view.creationParams! as Map)['items'] as List).single as Map;
        expect(item['enabled'], isTrue);
        final section = (item['sections'] as List).single as Map;
        expect(section['title'], isNull);
        expect(((section['items'] as List)[1] as Map)['value'], '1');
        await _flush(tester);
      },
    );

    testWidgets(
      'efecto de borde suave, «Listo» del ancho del texto, barra de escribir de vidrio',
      (tester) async {
        GlassSupport.debugNativeOverride = true;
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 60,
                  child: GlassTopEdge(color: Colors.white),
                ),
                const GlassSheetBar(title: 'Hoja', doneLabel: 'Listo'),
                GlassComposerBar(
                  field: const SizedBox(height: 48),
                  actionIcon: Icons.send,
                  actionTooltip: 'Enviar',
                  onAction: () {},
                ),
              ],
            ),
            platform: TargetPlatform.iOS,
          ),
        );
        expect(
          tester
              .widget<CNScrollEdgeEffect>(find.byType(CNScrollEdgeEffect))
              .style,
          CNScrollEdgeStyle.soft,
        );
        expect(
          tester.getSize(find.byKey(const Key('glass-sheet-done'))).width,
          lessThan(150),
        );
        // La cápsula del campo y la acción teñida.
        expect(find.byType(LiquidGlassContainer), findsNWidgets(2));
        await _flush(tester);
      },
    );

    testWidgets('título grande: el pequeño entra cuando el grande se fue', (
      tester,
    ) async {
      GlassSupport.debugNativeOverride = true;
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          GlassLargeTitleList(
            title: 'Inicio',
            itemCount: 50,
            itemBuilder: (_, i) => SizedBox(height: 60, child: Text('fila $i')),
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      double compact() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.byKey(const Key('glass-compact-title')),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;
      expect(compact(), 0);
      await tester.drag(find.text('fila 2'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(compact(), 1);
      await _flush(tester);
    });
  });
}
