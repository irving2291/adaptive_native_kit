// GlassMenuButton: el menú de acciones. En iOS 26+ el UIMenu del sistema
// (círculo de vidrio de la barra, o solo el ícono con .plain); antes de
// iOS 26 y en Android, el menú desplegable de Material.
import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';

const _attach = [
  GlassMenuSection(
    items: [
      GlassMenuItem(
        value: 'gallery',
        label: 'Galería',
        sfSymbol: 'photo.on.rectangle',
        icon: Icons.photo,
      ),
      GlassMenuItem(
        value: 'camera',
        label: 'Cámara',
        sfSymbol: 'camera',
        icon: Icons.photo_camera,
      ),
      GlassMenuItem(
        value: 'audio',
        label: 'Audio',
        sfSymbol: 'waveform',
        icon: Icons.audio_file,
      ),
    ],
  ),
];

const _sectioned = [
  GlassMenuSection(
    title: 'Crear',
    items: [
      GlassMenuItem(
        value: 'new',
        label: 'Nuevo',
        sfSymbol: 'plus',
        icon: Icons.add,
      ),
    ],
  ),
  GlassMenuSection(title: 'Vacía', items: []),
  GlassMenuSection(
    items: [
      GlassMenuItem(
        value: 'del',
        label: 'Borrar',
        sfSymbol: 'trash',
        icon: Icons.delete,
        destructive: true,
      ),
      GlassMenuItem(
        value: 'arch',
        label: 'Archivar',
        sfSymbol: 'archivebox',
        icon: Icons.archive,
      ),
    ],
  ),
];

Widget _app(Widget child, {TargetPlatform platform = TargetPlatform.android}) =>
    MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  tearDown(() => GlassSupport.debugNativeOverride = null);

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets(
      'respaldo en ${platform.name}: el menú de Material, sin hoja de acciones',
      (tester) async {
        String? picked;
        await tester.pumpWidget(
          _app(
            GlassMenuButton.plain(
              icon: Icons.attach_file,
              sfSymbol: 'paperclip',
              tooltip: 'Adjuntar',
              sections: _attach,
              onSelected: (v) => picked = v,
            ),
            platform: platform,
          ),
        );
        expect(find.byType(CNPopupMenuButton), findsNothing);
        await tester.tap(find.byIcon(Icons.attach_file));
        await tester.pumpAndSettle();
        expect(find.byType(CupertinoActionSheet), findsNothing);
        // Android: el menú de Material 3 (MenuAnchor); iOS anterior a 26, el
        // desplegable de Material de siempre.
        expect(
          find.widgetWithText(
            platform == TargetPlatform.android
                ? MenuItemButton
                : PopupMenuItem<String>,
            'Cámara',
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.photo_camera), findsOneWidget);
        await tester.tap(find.text('Cámara'));
        await tester.pumpAndSettle();
        expect(picked, 'camera');
      },
    );
  }

  testWidgets('respaldo apagado: no abre el menú', (tester) async {
    await tester.pumpWidget(
      _app(
        GlassMenuButton.plain(
          icon: Icons.attach_file,
          sfSymbol: 'paperclip',
          tooltip: 'Adjuntar',
          sections: _attach,
          enabled: false,
          onSelected: (_) {},
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.attach_file), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Cámara'), findsNothing);
  });

  testWidgets(
    '.plain en iOS 26+: la misma vista del menú que la barra, sin vidrio',
    (tester) async {
      GlassSupport.debugNativeOverride = true;
      await tester.pumpWidget(
        _app(
          GlassMenuButton.plain(
            icon: Icons.attach_file,
            sfSymbol: 'paperclip',
            tooltip: 'Adjuntar',
            sections: _attach,
            size: 40,
            foregroundColor: Colors.teal,
            onSelected: (_) {},
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      // Un solo componente de menú: el de la barra (que oculta el botón
      // mientras el menú está abierto), no el CNPopupMenuButton.
      expect(find.byType(CNPopupMenuButton), findsNothing);
      final view = tester.widget<UiKitView>(find.byType(UiKitView));
      expect(view.viewType, kGlassMenuGroupViewType);
      final params = view.creationParams! as Map;
      expect(params['plain'], isTrue);
      expect(params['size'], 40.0);
      expect(params['iconSize'], 21.0);
      final item = (params['items'] as List).single as Map;
      expect(item['sfSymbol'], 'paperclip');
      expect(item['label'], 'Adjuntar');
      expect(item['iconColor'], Colors.teal.toARGB32());
      final options =
          ((item['sections'] as List).first as Map)['items'] as List;
      expect(options, hasLength(3));
      expect(options.first, containsPair('label', 'Galería'));
      expect(options.first, containsPair('sfSymbol', 'photo.on.rectangle'));
      expect(tester.getSize(find.byType(GlassMenuGroup)), const Size(40, 40));
      expect(
        tester.getSize(find.byType(UiKitView)),
        const Size(40 + 16, 40 + 16),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets('.plain apagado en iOS 26+: sin vista nativa', (tester) async {
    GlassSupport.debugNativeOverride = true;
    await tester.pumpWidget(
      _app(
        GlassMenuButton.plain(
          icon: Icons.attach_file,
          sfSymbol: 'paperclip',
          tooltip: 'Adjuntar',
          sections: _attach,
          enabled: false,
          onSelected: (_) {},
        ),
        platform: TargetPlatform.iOS,
      ),
    );
    expect(find.byType(CNPopupMenuButton), findsNothing);
    expect(find.byIcon(Icons.attach_file), findsOneWidget);
  });

  test('secciones nativas: submenús .inline con título, sin las vacías', () {
    final entries = GlassMenuButton.nativeEntries(_sectioned);
    expect(entries, hasLength(2));
    final crear = entries[0] as CNPopupMenuSubmenu;
    expect(crear.label, 'Crear');
    expect(crear.style, CNPopupMenuSubmenuStyle.inline);
    final rest = entries[1] as CNPopupMenuSubmenu;
    expect((rest.items.first as CNPopupMenuItem).isDestructive, isTrue);
  });

  test('el camino elegido se traduce al valor de la opción', () {
    expect(GlassMenuButton.valueAtPath(_attach, [1]), 'camera');
    expect(GlassMenuButton.valueAtPath(_attach, [9]), isNull);
    expect(GlassMenuButton.valueAtPath(_sectioned, [0, 0]), 'new');
    expect(GlassMenuButton.valueAtPath(_sectioned, [1, 1]), 'arch');
    expect(GlassMenuButton.valueAtPath(_sectioned, [1]), isNull);
  });
}
