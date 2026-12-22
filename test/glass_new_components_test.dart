// Los componentes de 0.11.0: control segmentado, slider, stepper, control
// de página, progreso, medidor, alerta, popover, menú contextual, campos de
// texto y fichas, listas agrupadas, grupo desplegable, rueda, pozo de color,
// botón con texto, cerrar, globo, efecto de borde y la pestaña de búsqueda y
// el accesorio de la barra de pestañas. Cada uno en sus tres caminos: iOS 26+
// (la vista nativa), iOS anterior (Cupertino) y Android (Material 3).
import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';

const _accent = Color(0xFFD81B87);

Widget _app(Widget child, {TargetPlatform platform = TargetPlatform.android}) =>
    MaterialApp(
      theme: ThemeData(
        platform: platform,
        extensions: const [LiquidGlassThemeData(accentColor: _accent)],
      ),
      home: Scaffold(
        body: Center(
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );

/// Desmonta las vistas nativas (sus canales esperan un cuadro).
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

const _segments = [
  GlassSegment(value: 'a', label: 'Uno'),
  GlassSegment(value: 'b', label: 'Dos'),
  GlassSegment(value: 'c', label: 'Tres'),
];

void main() {
  tearDown(() => GlassSupport.debugNativeOverride = null);

  group('GlassSegmentedControl', () {
    testWidgets('iOS 26+: UISegmentedControl con los textos', (tester) async {
      GlassSupport.debugNativeOverride = true;
      String? got;
      await tester.pumpWidget(
        _app(
          GlassSegmentedControl<String>(
            segments: _segments,
            value: 'b',
            onChanged: (v) => got = v,
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final c = tester.widget<CNSegmentedControl>(
        find.byType(CNSegmentedControl),
      );
      expect(c.labels, ['Uno', 'Dos', 'Tres']);
      expect(c.selectedIndex, 1);
      expect(c.height, GlassSegmentedControl.height);
      c.onValueChanged(2);
      expect(got, 'c');
      await _unmount(tester);
    });

    testWidgets('iOS anterior: el control deslizante de Cupertino', (
      tester,
    ) async {
      var v = 'a';
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, set) => GlassSegmentedControl<String>(
              segments: _segments,
              value: v,
              onChanged: (n) => set(() => v = n),
            ),
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(
        find.byType(CupertinoSlidingSegmentedControl<String>),
        findsOneWidget,
      );
      await tester.tap(find.text('Tres'));
      await tester.pumpAndSettle();
      expect(v, 'c');
    });

    testWidgets('Android: SegmentedButton de Material 3', (tester) async {
      var v = 'a';
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, set) => GlassSegmentedControl<String>(
              segments: _segments,
              value: v,
              showsSelectedIconOnAndroid: false,
              onChanged: (n) => set(() => v = n),
            ),
          ),
        ),
      );
      final b = tester.widget<SegmentedButton<String>>(
        find.byType(SegmentedButton<String>),
      );
      expect(b.showSelectedIcon, isFalse);
      await tester.tap(find.text('Dos'));
      await tester.pumpAndSettle();
      expect(v, 'b');
    });
  });

  group('GlassSlider', () {
    testWidgets('iOS 26+: UISlider con pasos, marcas y acento', (tester) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          GlassSlider(
            value: 0.5,
            divisions: 4,
            showsTicks: true,
            onChanged: (_) {},
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final s = tester.widget<CNSlider>(find.byType(CNSlider));
      expect(s.color, _accent);
      expect(s.step, 0.25);
      expect(s.numberOfTicks, 5);
      await _unmount(tester);
    });

    testWidgets('iOS anterior: CupertinoSlider; Android: Slider', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          GlassSlider(value: 2, max: 10, onChanged: (_) {}),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(find.byType(CupertinoSlider), findsOneWidget);
      await tester.pumpWidget(
        _app(
          GlassSlider(
            value: 2,
            max: 10,
            leading: const Icon(Icons.volume_mute),
            onChanged: (_) {},
          ),
        ),
      );
      // El tema pasa de iOS a Android con una animación.
      await tester.pumpAndSettle();
      expect(find.byType(Slider), findsOneWidget);
      expect(find.byIcon(Icons.volume_mute), findsOneWidget);
    });
  });

  group('GlassStepper', () {
    testWidgets('iOS 26+: UIStepper', (tester) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          GlassStepper(value: 3, max: 5, onChanged: (_) {}),
          platform: TargetPlatform.iOS,
        ),
      );
      final s = tester.widget<CNStepper>(find.byType(CNStepper));
      expect(s.value, 3);
      expect(s.max, 5);
      await _unmount(tester);
    });

    testWidgets('iOS anterior: 94 × 32, sube y no pasa del máximo', (
      tester,
    ) async {
      var v = 4.0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, set) => GlassStepper(
              value: v,
              max: 5,
              onChanged: (n) => set(() => v = n),
            ),
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(
        tester.getSize(find.byKey(const Key('glass-stepper-plus'))).height,
        32,
      );
      await tester.tap(find.byKey(const Key('glass-stepper-plus')));
      await tester.pump();
      expect(v, 5);
      await tester.tap(find.byKey(const Key('glass-stepper-plus')));
      await tester.pump();
      expect(v, 5);
      await tester.tap(find.byKey(const Key('glass-stepper-minus')));
      await tester.pump();
      expect(v, 4);
    });

    testWidgets('Android: dos botones tonales', (tester) async {
      var v = 0.0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, set) =>
                GlassStepper(value: v, onChanged: (n) => set(() => v = n)),
          ),
        ),
      );
      final minus = tester.widget<IconButton>(
        find.byKey(const Key('glass-stepper-minus')),
      );
      expect(minus.onPressed, isNull, reason: 'en el mínimo');
      await tester.tap(find.byKey(const Key('glass-stepper-plus')));
      await tester.pump();
      expect(v, 1);
    });
  });

  group('GlassPageControl', () {
    testWidgets('iOS 26+: UIPageControl', (tester) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          const GlassPageControl(count: 4, currentPage: 2),
          platform: TargetPlatform.iOS,
        ),
      );
      final p = tester.widget<CNPageControl>(find.byType(CNPageControl));
      expect(p.numberOfPages, 4);
      expect(p.currentPage, 2);
      await _unmount(tester);
    });

    testWidgets('respaldo: tocar a la derecha pasa de página; una sola '
        'página no se ve', (tester) async {
      int? got;
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 200,
            child: GlassPageControl(count: 3, onChanged: (p) => got = p),
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final box = tester.getRect(find.byKey(const Key('glass-page-control')));
      await tester.tapAt(box.centerRight - const Offset(10, 0));
      await tester.pumpAndSettle();
      expect(got, 1);
      await tester.pumpWidget(_app(const GlassPageControl(count: 1)));
      expect(find.byKey(const Key('glass-page-control')), findsNothing);
    });
  });

  group('Progreso', () {
    testWidgets('iOS: barra de 4 pt; sin valor, la ruedita', (tester) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(width: 200, child: GlassProgressBar(value: 0.4)),
          platform: TargetPlatform.iOS,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const Key('glass-progress-bar'))).height,
        4,
      );
      await tester.pumpWidget(
        _app(const GlassProgressBar(value: null), platform: TargetPlatform.iOS),
      );
      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    });

    testWidgets('Android: LinearProgressIndicator y '
        'CircularProgressIndicator', (tester) async {
      await tester.pumpWidget(_app(const GlassProgressBar(value: 0.4)));
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        0.4,
      );
      await tester.pumpWidget(
        _app(const GlassActivityIndicator(size: GlassActivitySize.large)),
      );
      expect(tester.getSize(find.byType(CircularProgressIndicator)).width, 37);
    });

    testWidgets('iOS: la ruedita de 20 pt o 37 pt', (tester) async {
      await tester.pumpWidget(
        _app(
          const GlassActivityIndicator(size: GlassActivitySize.large),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(
        tester
            .widget<CupertinoActivityIndicator>(
              find.byType(CupertinoActivityIndicator),
            )
            .radius,
        18.5,
      );
    });
  });

  group('GlassGauge', () {
    testWidgets('iOS 26+: el Gauge de SwiftUI con su estilo', (tester) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          const GlassGauge(
            value: 72,
            max: 100,
            style: GlassGaugeStyle.linearCapacity,
            label: 'Almacenamiento',
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final g = tester.widget<CNGauge>(find.byType(CNGauge));
      expect(g.style, CNGaugeStyle.capacity);
      expect(g.tint, _accent);
      await _unmount(tester);
    });

    testWidgets('respaldo: anillo con el porcentaje; barra con etiqueta', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const GlassGauge(value: 0.25)));
      expect(find.byKey(const Key('glass-gauge-ring')), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);
      await tester.pumpWidget(
        _app(
          const GlassGauge(
            value: 3,
            max: 4,
            style: GlassGaugeStyle.linear,
            label: 'Meta',
            minimumValueLabel: '0',
            maximumValueLabel: '4',
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(find.byKey(const Key('glass-gauge-line')), findsOneWidget);
      expect(find.text('Meta'), findsOneWidget);
    });
  });

  group('showGlassAlert', () {
    Widget opener(void Function(BuildContext) open, TargetPlatform p) => _app(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => open(context),
          child: const Text('abrir'),
        ),
      ),
      platform: p,
    );

    testWidgets('iOS anterior: CupertinoAlertDialog con campo; devuelve el '
        'botón y el texto', (tester) async {
      GlassAlertResult<String>? r;
      await tester.pumpWidget(
        opener((c) async {
          r = await showGlassAlert<String>(
            context: c,
            title: 'Renombrar',
            textFields: const [GlassAlertTextField(initialText: 'Hola')],
            actions: const [
              GlassAlertAction(label: 'Cancelar', cancel: true),
              GlassAlertAction(
                label: 'Guardar',
                value: 'ok',
                preferred: true,
                key: Key('save'),
              ),
            ],
          );
        }, TargetPlatform.iOS),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('glass-alert-field-0')),
        'Nuevo',
      );
      await tester.tap(find.byKey(const Key('save')));
      await tester.pumpAndSettle();
      expect(r?.value, 'ok');
      expect(r?.textFields, ['Nuevo']);
    });

    testWidgets('Android: AlertDialog, cancelar primero y la destructiva '
        'en rojo', (tester) async {
      await tester.pumpWidget(
        opener((c) {
          showGlassAlert<bool>(
            context: c,
            title: '¿Borrar?',
            actions: const [
              GlassAlertAction(
                label: 'Borrar',
                value: true,
                destructive: true,
                key: Key('del'),
              ),
              GlassAlertAction(label: 'Cancelar', cancel: true),
            ],
          );
        }, TargetPlatform.android),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      final labels = tester
          .widgetList<TextButton>(find.byType(TextButton))
          .map((b) => (b.child! as Text).data)
          .where((t) => t != 'abrir')
          .toList();
      expect(labels, ['Cancelar', 'Borrar']);
    });
  });

  group('showGlassPopover', () {
    testWidgets('sale debajo del botón y tocar fuera lo cierra', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showGlassPopover<void>(
                    context: context,
                    anchor: context,
                    builder: (_) => const Text('Contenido'),
                  ),
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      final card = find.byKey(const Key('glass-popover-card'));
      expect(card, findsOneWidget);
      expect(
        tester.getTopLeft(card).dy,
        greaterThan(tester.getBottomLeft(find.text('abrir')).dy),
      );
      await tester.tapAt(const Offset(5, 590));
      await tester.pumpAndSettle();
      expect(find.text('Contenido'), findsNothing);
    });
  });

  group('GlassContextMenu', () {
    const sections = [
      GlassMenuSection(
        title: 'Elemento',
        items: [
          GlassMenuItem(
            value: 'copy',
            label: 'Copiar',
            sfSymbol: 'doc.on.doc',
            icon: Icons.copy,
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

    testWidgets('iOS 26+: UIContextMenuInteraction con una línea entre '
        'secciones', (tester) async {
      GlassSupport.debugNativeOverride = true;
      String? got;
      await tester.pumpWidget(
        _app(
          GlassContextMenu(
            sections: sections,
            onSelected: (v) => got = v,
            child: const Text('Fila'),
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final m = tester.widget<CNContextMenu>(find.byType(CNContextMenu));
      expect(m.items, hasLength(3));
      expect(m.items[1], isA<CNPopupMenuDivider>());
      expect((m.items[2] as CNPopupMenuItem).isDestructive, isTrue);
      m.onSelected([2]);
      expect(got, 'delete');
      await _unmount(tester);
    });

    testWidgets('Android: mantener pulsado abre el menú de Material', (
      tester,
    ) async {
      String? got;
      await tester.pumpWidget(
        _app(
          GlassContextMenu(
            sections: sections,
            onSelected: (v) => got = v,
            child: const SizedBox(width: 200, height: 60, child: Text('Fila')),
          ),
        ),
      );
      await tester.longPress(find.text('Fila'));
      await tester.pumpAndSettle();
      expect(find.text('Elemento'), findsOneWidget);
      await tester.tap(find.byKey(const Key('glass-context-copy')));
      await tester.pumpAndSettle();
      expect(got, 'copy');
    });

    testWidgets('iOS anterior: CupertinoContextMenu', (tester) async {
      await tester.pumpWidget(
        _app(
          GlassContextMenu(
            sections: sections,
            onSelected: (_) {},
            child: const Text('Fila'),
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(find.byType(CupertinoContextMenu), findsOneWidget);
    });
  });

  group('Campos de texto', () {
    testWidgets('iOS: rectángulo de 12 pt con borrar; seguro sin borrar', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const Column(
            children: [
              GlassTextField(placeholder: 'Nombre'),
              GlassTextField.secure(placeholder: 'Contraseña'),
            ],
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final fields = tester
          .widgetList<CupertinoTextField>(find.byType(CupertinoTextField))
          .toList();
      expect(fields[0].clearButtonMode, OverlayVisibilityMode.editing);
      expect(fields[1].obscureText, isTrue);
      expect(fields[1].clearButtonMode, OverlayVisibilityMode.never);
      expect(
        (fields[0].decoration!.borderRadius as BorderRadius).topLeft.x,
        GlassTextField.radius,
      );
      expect(
        tester.getSize(find.byType(CupertinoTextField).first).height,
        greaterThanOrEqualTo(GlassTextField.minHeight),
      );
    });

    testWidgets('Android: el ojo muestra la contraseña', (tester) async {
      await tester.pumpWidget(
        _app(const GlassTextField.secure(placeholder: 'Contraseña')),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue,
      );
      await tester.tap(find.byKey(const Key('glass-secure-toggle')));
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isFalse,
      );
    });

    testWidgets('fichas: la coma cierra una ficha y tocarla la quita', (
      tester,
    ) async {
      var tokens = <String>['ana'];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, set) => GlassTokenField(
              tokens: tokens,
              onChanged: (t) => set(() => tokens = t),
            ),
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      await tester.enterText(
        find.byKey(const Key('glass-token-input')),
        'beto,',
      );
      await tester.pump();
      expect(tokens, ['ana', 'beto']);
      await tester.tap(find.byKey(const Key('glass-token-0')));
      await tester.pump();
      expect(tokens, ['beto']);
    });
  });

  group('Listas', () {
    testWidgets('iOS 26+: sección de 26 pt de radio; antes, 10 pt', (
      tester,
    ) async {
      GlassSupport.debugNativeOverride = true;
      Widget section() => _app(
        const GlassListSection(
          header: 'Cuenta',
          children: [
            GlassListRow(
              title: 'Perfil',
              accessory: GlassListAccessory.chevron,
            ),
          ],
        ),
        platform: TargetPlatform.iOS,
      );
      await tester.pumpWidget(section());
      BorderRadiusGeometry radius() {
        final section = tester.widget<CupertinoListSection>(
          find.byType(CupertinoListSection),
        );
        return section.decoration!.borderRadius!;
      }

      expect(radius(), BorderRadius.circular(GlassListSection.radius));
      expect(find.byType(CupertinoListTileChevron), findsOneWidget);
      GlassSupport.debugNativeOverride = false;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(section());
      expect(radius(), BorderRadius.circular(GlassListSection.legacyRadius));
    });

    testWidgets('Android: ListTile con ✓ y valor', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          GlassListSection(
            children: [
              GlassListRow(
                title: 'Español',
                value: 'es',
                accessory: GlassListAccessory.checkmark,
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.tap(find.text('Español'));
      expect(taps, 1);
    });

    testWidgets('grupo desplegable: abre, gira el chevrón y cierra', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const GlassDisclosureGroup(
            title: 'Avanzado',
            children: [Text('Detalle')],
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(find.text('Detalle'), findsNothing);
      await tester.tap(find.byKey(const Key('glass-disclosure-header')));
      await tester.pumpAndSettle();
      expect(find.text('Detalle'), findsOneWidget);
      await tester.tap(find.byKey(const Key('glass-disclosure-header')));
      await tester.pumpAndSettle();
      expect(find.text('Detalle'), findsNothing);
    });
  });

  group('Selectores', () {
    const options = [
      GlassSelectOption(value: 1, label: 'Uno'),
      GlassSelectOption(value: 2, label: 'Dos'),
      GlassSelectOption(value: 3, label: 'Tres'),
    ];

    testWidgets('iOS: la rueda de 216 pt con filas de 32', (tester) async {
      await tester.pumpWidget(
        _app(
          GlassWheelPicker<int>(options: options, value: 2, onChanged: (_) {}),
          platform: TargetPlatform.iOS,
        ),
      );
      final p = tester.widget<CupertinoPicker>(find.byType(CupertinoPicker));
      expect(p.itemExtent, GlassWheelPicker.itemExtent);
      expect(tester.getSize(find.byType(CupertinoPicker)).height, 216);
    });

    testWidgets('Android: DropdownMenu', (tester) async {
      await tester.pumpWidget(
        _app(
          GlassWheelPicker<int>(options: options, value: 2, onChanged: (_) {}),
        ),
      );
      expect(find.byType(DropdownMenu<int>), findsOneWidget);
    });

    testWidgets('iOS 26+: UIColorWell; respaldo: la cuadrícula elige', (
      tester,
    ) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          GlassColorWell(color: Colors.red, onChanged: (_) {}),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(find.byType(CNColorWell), findsOneWidget);
      await _unmount(tester);
      GlassSupport.debugNativeOverride = null;
      Color? got;
      await tester.pumpWidget(
        _app(GlassColorWell(color: Colors.red, onChanged: (c) => got = c)),
      );
      await tester.tap(find.byKey(const Key('glass-color-well')));
      await tester.pumpAndSettle();
      final first = glassColorGrid()[3][4];
      await tester.tap(
        find.byKey(Key('glass-color-${first.toARGB32().toRadixString(16)}')),
      );
      await tester.pumpAndSettle();
      expect(got, first);
    });

    testWidgets('GlassDatePicker en modo hora: UIDatePicker .time', (
      tester,
    ) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          GlassDatePicker(
            value: DateTime(2026, 1, 2, 9, 30),
            mode: GlassDatePickerMode.time,
            onChanged: (_) {},
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final p = tester.widget<CNDatePicker>(find.byType(CNDatePicker));
      expect(p.mode, CNDatePickerMode.time);
      expect(p.value, DateTime(2026, 1, 2, 9, 30));
      await _unmount(tester);
    });
  });

  group('Botones y globos', () {
    testWidgets('iOS 26+: GlassButton es un UIButton .prominentGlass', (
      tester,
    ) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          GlassButton(
            label: 'Continuar',
            sfSymbol: 'arrow.right',
            style: GlassButtonStyle.prominent,
            onPressed: () {},
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final b = tester.widget<CNButton>(find.byType(CNButton));
      expect(b.config.style, CNButtonStyle.prominentGlass);
      expect(b.tint, _accent);
      expect(b.config.minHeight, kGlassButtonSize);
      await _unmount(tester);
    });

    testWidgets('respaldo: FilledButton en Android; tonal sin prominente', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(GlassButton(label: 'Seguir', icon: Icons.add, onPressed: () {})),
      );
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.text('Seguir'), findsOneWidget);
    });

    testWidgets('cerrar: sin onPressed cierra la ruta', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const Scaffold(body: Center(child: GlassCloseButton())),
                ),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('glass-close')));
      await tester.pumpAndSettle();
      expect(find.byType(GlassCloseButton), findsNothing);
    });

    testWidgets('globo: 99+ desde 100, nada con 0', (tester) async {
      await tester.pumpWidget(
        _app(const GlassBadge(count: 120), platform: TargetPlatform.iOS),
      );
      expect(find.text('99+'), findsOneWidget);
      await tester.pumpWidget(
        _app(const GlassBadge(count: 0), platform: TargetPlatform.iOS),
      );
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('efecto de borde: UIScrollEdgeEffect .hard en iOS 26+', (
      tester,
    ) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          const SizedBox(
            height: 80,
            child: GlassScrollEdgeEffect(
              color: Colors.white,
              edge: GlassScrollEdge.bottom,
              hard: true,
            ),
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final e = tester.widget<CNScrollEdgeEffect>(
        find.byType(CNScrollEdgeEffect),
      );
      expect(e.style, CNScrollEdgeStyle.hard);
      expect(e.edge, CNScrollEdge.bottom);
      await _unmount(tester);
    });
  });

  group('GlassTabBar: búsqueda y accesorio', () {
    const tabs = [
      GlassTabItem(
        icon: Icons.home,
        sfSymbol: 'house',
        activeSfSymbol: 'house.fill',
        label: 'Inicio',
      ),
      GlassTabItem(
        icon: Icons.settings,
        sfSymbol: 'gearshape',
        activeSfSymbol: 'gearshape.fill',
        label: 'Ajustes',
      ),
    ];

    testWidgets('iOS 26+: UISearchTab y el accesorio en cápsula; recogida, '
        'en línea', (tester) async {
      GlassSupport.debugNativeOverride = true;
      Widget bar(bool minimized) => _app(
        GlassTabBar(
          items: tabs,
          currentIndex: 0,
          onTap: (_) {},
          minimized: minimized,
          search: const GlassTabSearch(label: 'Buscar', placeholder: 'Buscar'),
          bottomAccessory: const Text('Reproduciendo'),
        ),
        platform: TargetPlatform.iOS,
      );
      await tester.pumpWidget(bar(false));
      final t = tester.widget<CNTabBar>(find.byType(CNTabBar));
      expect(t.searchItem?.label, 'Buscar');
      expect(find.byKey(const Key('glass-tab-accessory')), findsOneWidget);
      await tester.pumpWidget(bar(true));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('glass-tab-accessory-inline')),
        findsOneWidget,
      );
      await _unmount(tester);
    });

    testWidgets('iOS anterior: la búsqueda es una pestaña más que avisa', (
      tester,
    ) async {
      bool? active;
      var tapped = -1;
      await tester.pumpWidget(
        _app(
          GlassTabBar(
            items: tabs,
            currentIndex: 0,
            onTap: (i) => tapped = i,
            search: GlassTabSearch(
              label: 'Buscar',
              placeholder: 'Buscar',
              onActiveChanged: (a) => active = a,
            ),
            bottomAccessory: const Text('Reproduciendo'),
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(find.text('Reproduciendo'), findsOneWidget);
      await tester.tap(find.byKey(const Key('glass-tab-search')));
      await tester.pumpAndSettle();
      expect(active, isTrue);
      expect(tapped, -1);
    });
  });

  group('showGlassSheet: detents', () {
    testWidgets('solo .large(): abre a pantalla completa', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showGlassSheet<void>(
                context: context,
                title: 'Hoja',
                doneLabel: 'Listo',
                detents: const [GlassSheetMetrics.large],
                builder: (_, c) => ListView(controller: c),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      final s = tester.widget<DraggableScrollableSheet>(
        find.byType(DraggableScrollableSheet),
      );
      expect(s.initialChildSize, 1);
      expect(s.snapSizes, isEmpty);
    });
  });
}
