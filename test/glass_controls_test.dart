// GlassSwitch, showGlassConfirmation y GlassDatePicker: los controles
// nativos de iOS 26 (UISwitch, hoja de acciones en globo, UIDatePicker
// compacto), con respaldo de Cupertino antes de iOS 26 y de Material 3 en
// Android.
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
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  tearDown(() => GlassSupport.debugNativeOverride = null);

  group('GlassSwitch', () {
    testWidgets('iOS 26+: el UISwitch del sistema, del acento', (tester) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          GlassSwitch(value: true, onChanged: (_) {}, semanticLabel: 'Avisos'),
          platform: TargetPlatform.iOS,
        ),
      );
      final sw = tester.widget<CNSwitch>(find.byType(CNSwitch));
      expect(sw.value, isTrue);
      expect(sw.color, _accent);
      expect(sw.enabled, isTrue);
      expect(sw.semanticLabel, 'Avisos');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('iOS 26+ sin onChanged: apagado', (tester) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          const GlassSwitch(value: false, onChanged: null),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(tester.widget<CNSwitch>(find.byType(CNSwitch)).enabled, isFalse);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('iOS anterior a 26: CupertinoSwitch del acento, cambia', (
      tester,
    ) async {
      var v = false;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, set) =>
                GlassSwitch(value: v, onChanged: (n) => set(() => v = n)),
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final sw = tester.widget<CupertinoSwitch>(find.byType(CupertinoSwitch));
      expect(sw.activeTrackColor, _accent);
      await tester.tap(find.byType(CupertinoSwitch));
      await tester.pumpAndSettle();
      expect(v, isTrue);
    });

    testWidgets('Android: el Switch de Material 3 con ✓ encendido', (
      tester,
    ) async {
      var v = true;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, set) =>
                GlassSwitch(value: v, onChanged: (n) => set(() => v = n)),
          ),
        ),
      );
      expect(find.byType(CupertinoSwitch), findsNothing);
      final sw = tester.widget<Switch>(find.byType(Switch));
      expect(sw.activeTrackColor, _accent);
      expect(
        sw.thumbIcon!.resolve({WidgetState.selected}),
        isA<Icon>().having((i) => i.icon, 'icon', Icons.check),
      );
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(v, isFalse);
    });
  });

  group('showGlassConfirmation', () {
    Future<void> pumpButton(
      WidgetTester tester,
      TargetPlatform platform,
      void Function(BuildContext) onTap,
    ) => tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            key: const Key('logout'),
            onPressed: () => onTap(context),
            child: const Text('Cerrar sesión'),
          ),
        ),
        platform: platform,
      ),
    );

    testWidgets('Android: diálogo de M3; la destructiva en rojo y confirma', (
      tester,
    ) async {
      bool? result;
      await pumpButton(tester, TargetPlatform.android, (context) async {
        result = await showGlassConfirm(
          context: context,
          anchor: context,
          title: '¿Cerrar sesión?',
          message: 'Tendrás que volver a escribir tu contraseña.',
          confirmLabel: 'Salir',
          destructive: true,
        );
      });
      await tester.tap(find.byKey(const Key('logout')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('¿Cerrar sesión?'), findsOneWidget);
      expect(
        find.text('Tendrás que volver a escribir tu contraseña.'),
        findsOneWidget,
      );
      final ok = tester.widget<TextButton>(
        find.byKey(const Key('glass-confirm-ok')),
      );
      final scheme = Theme.of(
        tester.element(find.byKey(const Key('glass-confirm-ok'))),
      ).colorScheme;
      expect(ok.style!.foregroundColor!.resolve({}), scheme.error);
      await tester.tap(find.byKey(const Key('glass-confirm-ok')));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('iOS anterior a 26: hoja de Cupertino; cancelar es false', (
      tester,
    ) async {
      bool? result;
      await pumpButton(tester, TargetPlatform.iOS, (context) async {
        result = await showGlassConfirm(
          context: context,
          anchor: context,
          title: '¿Cerrar sesión?',
          confirmLabel: 'Salir',
          cancelLabel: 'Cancelar',
          destructive: true,
        );
      });
      await tester.tap(find.byKey(const Key('logout')));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoActionSheet), findsOneWidget);
      await tester.tap(find.byKey(const Key('glass-confirm-cancel')));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('varias acciones: devuelve el valor de la elegida', (
      tester,
    ) async {
      String? result;
      await pumpButton(tester, TargetPlatform.iOS, (context) async {
        result = await showGlassConfirmation<String>(
          context: context,
          title: 'Archivo',
          actions: const [
            GlassConfirmAction(
              key: Key('a'),
              label: 'Archivar',
              value: 'archive',
            ),
            GlassConfirmAction(
              key: Key('d'),
              label: 'Borrar',
              value: 'delete',
              destructive: true,
            ),
          ],
        );
      });
      await tester.tap(find.byKey(const Key('logout')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('d')));
      await tester.pumpAndSettle();
      expect(result, 'delete');
    });

    testWidgets('el ancla es el rectángulo del botón en pantalla', (
      tester,
    ) async {
      Rect? rect;
      await pumpButton(tester, TargetPlatform.android, (context) {
        rect = glassAnchorRect(context);
      });
      await tester.tap(find.byKey(const Key('logout')));
      expect(rect, tester.getRect(find.byKey(const Key('logout'))));
      expect(glassAnchorRect(null), isNull);
    });
  });

  group('GlassDatePicker', () {
    testWidgets('iOS: el UIDatePicker compacto del acento, solo fecha', (
      tester,
    ) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          GlassDatePicker(
            value: DateTime(2026, 11, 22, 15, 30),
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 31),
            semanticLabel: 'Desde',
            onChanged: (_) {},
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      final p = tester.widget<CNDatePicker>(find.byType(CNDatePicker));
      expect(p.style, CNDatePickerStyle.compact);
      expect(p.mode, CNDatePickerMode.date);
      expect(p.value, DateTime(2026, 11, 22));
      expect(p.minimumDate, DateTime(2026));
      expect(p.maximumDate, DateTime(2026, 12, 31));
      expect(p.tint, _accent);
      expect(p.semanticLabel, 'Desde');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('Android: la cápsula abre el calendario de Material', (
      tester,
    ) async {
      DateTime? picked;
      await tester.pumpWidget(
        _app(
          GlassDatePicker(
            value: DateTime(2026, 11, 22),
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 31),
            onChanged: (d) => picked = d,
          ),
        ),
      );
      expect(find.byType(CNDatePicker), findsNothing);
      await tester.tap(find.byKey(const Key('glass-date-pill')));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('25'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(picked, DateTime(2026, 11, 25));
    });

    testWidgets('rango: «Hasta» no puede ser antes de «Desde»', (tester) async {
      GlassSupport.debugNativeOverride = true;
      final range = DateTimeRange(
        start: DateTime(2026, 11, 22),
        end: DateTime(2026, 12, 21),
      );
      await tester.pumpWidget(
        _app(
          GlassDateRangeFields(
            value: range,
            startLabel: 'Desde',
            endLabel: 'Hasta',
            onChanged: (_) {},
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(find.text('Desde'), findsOneWidget);
      expect(find.text('Hasta'), findsOneWidget);
      final start = tester.widget<GlassDatePicker>(
        find.byKey(const Key('glass-range-start')),
      );
      final end = tester.widget<GlassDatePicker>(
        find.byKey(const Key('glass-range-end')),
      );
      expect(start.lastDate, range.end);
      expect(end.firstDate, range.start);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('showGlassDatePicker', () {
    Future<void> pumpRow(
      WidgetTester tester,
      TargetPlatform platform,
      void Function(BuildContext) onTap,
    ) => tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            key: const Key('row'),
            onPressed: () => onTap(context),
            child: const Text('Fecha'),
          ),
        ),
        platform: platform,
      ),
    );

    testWidgets('iOS 26+: el calendario en línea en una tarjeta flotante', (
      tester,
    ) async {
      GlassSupport.debugNativeOverride = true;
      await pumpRow(tester, TargetPlatform.iOS, (context) {
        showGlassDatePicker(
          context: context,
          anchor: context,
          initial: DateTime(2026, 11, 22),
        );
      });
      await tester.tap(find.byKey(const Key('row')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('glass-date-card')), findsOneWidget);
      final p = tester.widget<CNDatePicker>(find.byType(CNDatePicker));
      expect(p.style, CNDatePickerStyle.inline);
      expect(p.tint, _accent);
      // La tarjeta va debajo de la fila (hay más espacio abajo).
      expect(
        tester.getTopLeft(find.byKey(const Key('glass-date-card'))).dy,
        greaterThan(tester.getBottomLeft(find.byKey(const Key('row'))).dy),
      );
      // Tocar fuera la cierra.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('glass-date-card')), findsNothing);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('iOS anterior a 26: la rueda con «Listo» devuelve el día', (
      tester,
    ) async {
      DateTime? picked;
      await pumpRow(tester, TargetPlatform.iOS, (context) async {
        picked = await showGlassDatePicker(
          context: context,
          initial: DateTime(2026, 11, 22, 18),
          doneLabel: 'Listo',
        );
      });
      await tester.tap(find.byKey(const Key('row')));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoDatePicker), findsOneWidget);
      await tester.tap(find.byKey(const Key('glass-date-done')));
      await tester.pumpAndSettle();
      expect(picked, DateTime(2026, 11, 22));
    });

    testWidgets('Android: el calendario de Material', (tester) async {
      await pumpRow(tester, TargetPlatform.android, (context) {
        showGlassDatePicker(context: context, initial: DateTime(2026, 11, 22));
      });
      await tester.tap(find.byKey(const Key('row')));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });
  });
}
