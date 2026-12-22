// GlassSwipeActions: deslizar una fila para ver sus acciones a los dos
// lados. En iOS, botones redondos que crecen y, hasta el fondo, una pastilla
// que hace la primera acción; en Android, el gesto de Material.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';

class _Calls {
  final list = <String>[];
  VoidCallback hit(String k) =>
      () => list.add(k);
}

Widget _app(
  Widget child, {
  TargetPlatform platform = TargetPlatform.iOS,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: ThemeData(platform: platform),
  home: Directionality(
    textDirection: direction,
    child: Scaffold(body: ListView(children: [child])),
  ),
);

GlassSwipeActions _row(
  _Calls calls, {
  bool confirmResult = true,
  bool withConfirm = false,
  bool leadingFull = true,
  VoidCallback? onDismissed,
  List<GlassSwipeAction>? leading,
}) => GlassSwipeActions(
  key: const Key('row'),
  leadingFullSwipe: leadingFull,
  onDismissed: onDismissed,
  borderRadius: BorderRadius.circular(16),
  leadingActions:
      leading ??
      [
        GlassSwipeAction(
          key: const Key('a-read'),
          icon: Icons.mark_email_read,
          label: 'Leída',
          color: Colors.blue,
          onPressed: calls.hit('read'),
        ),
        GlassSwipeAction(
          key: const Key('a-pin'),
          icon: Icons.push_pin,
          label: 'Fijar',
          color: Colors.orange,
          onPressed: calls.hit('pin'),
        ),
      ],
  trailingActions: [
    GlassSwipeAction(
      key: const Key('a-delete'),
      icon: Icons.delete,
      label: 'Quitar',
      destructive: true,
      confirm: withConfirm ? () async => confirmResult : null,
      onPressed: calls.hit('delete'),
    ),
    GlassSwipeAction(
      key: const Key('a-more'),
      icon: Icons.more_horiz,
      label: 'Más',
      onPressed: calls.hit('more'),
    ),
  ],
  child: const SizedBox(
    height: 72,
    child: ListTile(key: Key('content'), title: Text('Fila')),
  ),
);

Finder _content() => find.byKey(const Key('content'));

Future<void> _swipe(WidgetTester tester, double dx, {int steps = 12}) async {
  final g = await tester.startGesture(
    tester.getCenter(find.byKey(const Key('row'))),
  );
  for (var i = 0; i < steps; i++) {
    await g.moveBy(Offset(dx / steps, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await g.up();
  await tester.pumpAndSettle();
}

void main() {
  late List<MethodCall> haptics;

  setUp(() {
    haptics = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') haptics.add(call);
          return null;
        });
  });

  group('iOS', () {
    testWidgets(
      'a la izquierda abre las acciones del final; tocar una la hace',
      (tester) async {
        final calls = _Calls();
        await tester.pumpWidget(_app(_row(calls)));
        final x0 = tester.getTopLeft(_content()).dx;

        await _swipe(tester, -180);
        // La fila se queda abierta, corrida hacia la izquierda, con los dos
        // botones y sus nombres debajo.
        expect(tester.getTopLeft(_content()).dx, lessThan(x0 - 100));
        expect(find.byKey(const Key('a-delete')), findsOneWidget);
        expect(find.byKey(const Key('a-more')), findsOneWidget);
        expect(find.text('Quitar'), findsOneWidget);
        expect(find.text('Más'), findsOneWidget);
        // La primera es la del borde: «Quitar» a la derecha de «Más».
        expect(
          tester.getCenter(find.byKey(const Key('a-delete'))).dx,
          greaterThan(tester.getCenter(find.byKey(const Key('a-more'))).dx),
        );
        // Un círculo.
        final size = tester.getSize(find.byKey(const Key('a-more')));
        expect(size.width, size.height);

        await tester.tap(find.byKey(const Key('a-more')));
        await tester.pumpAndSettle();
        expect(calls.list, ['more']);
        // Hacer una acción que no quita la fila la cierra.
        expect(tester.getTopLeft(_content()).dx, x0);
        expect(find.byKey(const Key('a-more')), findsNothing);
      },
    );

    testWidgets('a la derecha abre las acciones del principio', (tester) async {
      final calls = _Calls();
      await tester.pumpWidget(_app(_row(calls)));
      await _swipe(tester, 180);
      expect(find.byKey(const Key('a-read')), findsOneWidget);
      expect(find.byKey(const Key('a-pin')), findsOneWidget);
      expect(find.byKey(const Key('a-delete')), findsNothing);
      // La primera va en el borde izquierdo.
      expect(
        tester.getCenter(find.byKey(const Key('a-read'))).dx,
        lessThan(tester.getCenter(find.byKey(const Key('a-pin'))).dx),
      );
      await tester.tap(find.byKey(const Key('a-pin')));
      await tester.pumpAndSettle();
      expect(calls.list, ['pin']);
    });

    testWidgets('los botones crecen mientras se desliza', (tester) async {
      final calls = _Calls();
      await tester.pumpWidget(_app(_row(calls)));
      final g = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('row'))),
      );
      await g.moveBy(const Offset(-30, 0));
      await g.moveBy(const Offset(-30, 0));
      await tester.pump();
      final small = tester.getSize(find.byKey(const Key('a-delete'))).width;
      await g.moveBy(const Offset(-100, 0));
      await tester.pump();
      final big = tester.getSize(find.byKey(const Key('a-delete'))).width;
      expect(small, lessThan(big));
      await g.up();
      await tester.pumpAndSettle();
    });

    testWidgets('tocar la fila abierta o fuera de ella la cierra', (
      tester,
    ) async {
      final calls = _Calls();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: Scaffold(
            body: Column(
              children: [
                _row(calls),
                const SizedBox(key: Key('outside'), height: 200),
              ],
            ),
          ),
        ),
      );
      final x0 = tester.getTopLeft(_content()).dx;
      await _swipe(tester, -180);
      await tester.tap(_content(), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_content()).dx, x0);
      expect(calls.list, isEmpty);

      await _swipe(tester, -180);
      await tester.tapAt(tester.getCenter(find.byKey(const Key('outside'))));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_content()).dx, x0);
    });

    testWidgets(
      'hasta el fondo: la pastilla, vibra al cruzar, quita la fila y avisa',
      (tester) async {
        final calls = _Calls();
        var dismissed = 0;
        await tester.pumpWidget(
          _app(_row(calls, onDismissed: () => dismissed++)),
        );
        final g = await tester.startGesture(
          tester.getCenter(find.byKey(const Key('row'))),
        );
        for (var i = 0; i < 12; i++) {
          await g.moveBy(const Offset(-50, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pumpAndSettle();
        // Pasado el umbral, el primer botón se estira y «Más» se va.
        final pill = tester.getSize(find.byKey(const Key('a-delete')));
        expect(pill.width, greaterThan(pill.height * 3));
        expect(haptics, hasLength(1));
        await g.up();
        await tester.pumpAndSettle();
        expect(calls.list, ['delete']);
        expect(dismissed, 1);
        // La fila salió: de alto cero.
        expect(
          tester
              .getSize(find.byKey(const Key('row'), skipOffstage: false))
              .height,
          0,
        );
      },
    );

    testWidgets('volver antes de soltar no hace nada (y vibra otra vez)', (
      tester,
    ) async {
      final calls = _Calls();
      await tester.pumpWidget(_app(_row(calls)));
      final g = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('row'))),
      );
      for (var i = 0; i < 12; i++) {
        await g.moveBy(const Offset(-50, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      for (var i = 0; i < 8; i++) {
        await g.moveBy(const Offset(50, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await tester.pumpAndSettle();
      expect(calls.list, isEmpty);
      expect(haptics, hasLength(2));
    });

    testWidgets('sin gesto hasta el fondo, soltar deja la fila abierta', (
      tester,
    ) async {
      final calls = _Calls();
      await tester.pumpWidget(_app(_row(calls, leadingFull: false)));
      await _swipe(tester, 600);
      expect(calls.list, isEmpty);
      expect(find.byKey(const Key('a-read')), findsOneWidget);
      expect(haptics, isEmpty);
    });

    testWidgets('confirmar: si dice que no, la fila vuelve y no pasa nada', (
      tester,
    ) async {
      final calls = _Calls();
      await tester.pumpWidget(
        _app(_row(calls, withConfirm: true, confirmResult: false)),
      );
      final x0 = tester.getTopLeft(_content()).dx;
      await _swipe(tester, -180);
      await tester.tap(find.byKey(const Key('a-delete')));
      await tester.pumpAndSettle();
      expect(calls.list, isEmpty);
      expect(tester.getTopLeft(_content()).dx, x0);
      expect(tester.getSize(find.byKey(const Key('row'))).height, 72);
    });

    testWidgets('confirmar: si dice que sí, la fila sale', (tester) async {
      final calls = _Calls();
      await tester.pumpWidget(_app(_row(calls, withConfirm: true)));
      await _swipe(tester, -180);
      await tester.tap(find.byKey(const Key('a-delete')));
      await tester.pumpAndSettle();
      expect(calls.list, ['delete']);
      expect(
        tester
            .getSize(find.byKey(const Key('row'), skipOffstage: false))
            .height,
        0,
      );
    });

    testWidgets('sin acciones de un lado, no se abre hacia ese lado', (
      tester,
    ) async {
      final calls = _Calls();
      await tester.pumpWidget(_app(_row(calls, leading: const [])));
      final x0 = tester.getTopLeft(_content()).dx;
      await _swipe(tester, 300);
      expect(tester.getTopLeft(_content()).dx, x0);
    });

    testWidgets('de derecha a izquierda: los lados se invierten', (
      tester,
    ) async {
      final calls = _Calls();
      await tester.pumpWidget(_app(_row(calls), direction: TextDirection.rtl));
      // En RTL el principio está a la derecha: deslizar a la izquierda
      // muestra las del principio.
      await _swipe(tester, -180);
      expect(find.byKey(const Key('a-read')), findsOneWidget);
      expect(find.byKey(const Key('a-delete')), findsNothing);
    });

    testWidgets('las acciones van para VoiceOver', (tester) async {
      final handle = tester.ensureSemantics();
      final calls = _Calls();
      await tester.pumpWidget(_app(_row(calls)));
      final node = tester.getSemantics(find.byKey(const Key('row')));
      final labels = [
        for (final id in node.getSemanticsData().customSemanticsActionIds ?? [])
          CustomSemanticsAction.getAction(id)!.label,
      ];
      expect(labels, containsAll(['Leída', 'Fijar', 'Quitar', 'Más']));
      handle.dispose();
    });
  });

  group('Android', () {
    testWidgets('el gesto de Material: pasado el umbral hace la acción', (
      tester,
    ) async {
      final calls = _Calls();
      await tester.pumpWidget(
        _app(_row(calls), platform: TargetPlatform.android),
      );
      final x0 = tester.getTopLeft(_content()).dx;
      // Poco: vuelve sin hacer nada, y no hay botones redondos.
      await _swipe(tester, 120);
      expect(calls.list, isEmpty);
      expect(tester.getTopLeft(_content()).dx, x0);

      // Hasta el fondo a la derecha: la primera del principio. No quita la
      // fila: vuelve.
      await _swipe(tester, 500);
      expect(calls.list, ['read']);
      expect(tester.getTopLeft(_content()).dx, x0);
      expect(haptics, hasLength(1));

      // A la izquierda: la primera del final, que quita la fila.
      await _swipe(tester, -500);
      expect(calls.list, ['read', 'delete']);
      expect(
        tester
            .getSize(find.byKey(const Key('row'), skipOffstage: false))
            .height,
        0,
      );
    });

    testWidgets('el fondo es el color de la acción con su ícono y su nombre', (
      tester,
    ) async {
      final calls = _Calls();
      await tester.pumpWidget(
        _app(_row(calls), platform: TargetPlatform.android),
      );
      final g = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('row'))),
      );
      await g.moveBy(const Offset(-40, 0));
      await g.moveBy(const Offset(-60, 0));
      await tester.pump();
      expect(find.text('Quitar'), findsOneWidget);
      expect(find.byIcon(Icons.delete), findsOneWidget);
      // Solo la primera del lado: «Más» va en un menú.
      expect(find.text('Más'), findsNothing);
      final bg = tester.widget<Container>(find.byKey(const Key('a-delete')));
      expect(
        bg.color,
        ThemeData(platform: TargetPlatform.android).colorScheme.error,
      );
      await g.up();
      await tester.pumpAndSettle();
    });
  });
}
