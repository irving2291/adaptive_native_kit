import 'package:flutter/material.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';

import 'catalog.dart';

void main() => runApp(const ExampleApp());

/// Muestra todas las piezas del kit. En un iPhone con iOS 26+ son vidrio
/// nativo; en iOS anterior y en Android, los respaldos de Flutter.
class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'adaptive_native_kit',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      // El tema del kit: aquí solo el color de acento; lo demás sale del
      // ColorScheme.
      builder: (context, child) => LiquidGlassTheme(
        data: const LiquidGlassThemeData(accentColor: Color(0xFF5B5BD6)),
        child: child!,
      ),
      home: const _Home(),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  int _tab = 0;

  static const _tabs = [
    GlassTabItem(
      icon: Icons.inbox_outlined,
      sfSymbol: 'tray',
      activeSfSymbol: 'tray.fill',
      label: 'Inicio',
      badge: 3,
    ),
    GlassTabItem(
      icon: Icons.widgets_outlined,
      sfSymbol: 'square.grid.2x2',
      activeSfSymbol: 'square.grid.2x2.fill',
      label: 'Piezas',
    ),
    GlassTabItem(
      icon: Icons.settings_outlined,
      sfSymbol: 'gearshape',
      activeSfSymbol: 'gearshape.fill',
      label: 'Ajustes',
    ),
  ];

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final floats = GlassTabBar.floats(context, _tabs.length);
    return Scaffold(
      extendBody: floats,
      body: GlassBarActions(
        actions: [
          // Botones unidos en una cápsula; el último abre un menú con
          // secciones dentro de la misma cápsula (GlassMenuGroup).
          GlassBarGroup(
            items: [
              GlassBarItem(
                icon: Icons.call_outlined,
                sfSymbol: 'phone',
                tooltip: 'Llamar',
                onPressed: () => _toast('Llamar'),
              ),
              GlassBarItem(
                icon: Icons.more_horiz,
                sfSymbol: 'ellipsis',
                tooltip: 'Más',
                onPressed: null,
                sections: const [
                  GlassMenuSection(
                    title: 'Elemento',
                    items: [
                      GlassMenuItem(
                        value: 'pin',
                        label: 'Fijar',
                        sfSymbol: 'pin',
                        icon: Icons.push_pin_outlined,
                      ),
                      GlassMenuItem(
                        value: 'share',
                        label: 'Compartir',
                        sfSymbol: 'square.and.arrow.up',
                        icon: Icons.ios_share,
                      ),
                    ],
                  ),
                  GlassMenuSection(
                    items: [
                      GlassMenuItem(
                        value: 'delete',
                        label: 'Borrar',
                        sfSymbol: 'trash',
                        icon: Icons.delete_outline,
                        destructive: true,
                      ),
                    ],
                  ),
                ],
                onSectionSelected: _toast,
              ),
            ],
          ),
        ],
        child: switch (_tab) {
          1 => _Pieces(onToast: _toast),
          _ => _List(title: _tabs[_tab].label),
        },
      ),
      bottomNavigationBar: GlassTabBar(
        items: _tabs,
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}

/// Una lista con título grande que se encoge.
class _List extends StatelessWidget {
  final String title;

  const _List({required this.title});

  @override
  Widget build(BuildContext context) {
    return GlassLargeTitleList(
      title: title,
      actions: GlassBarActions.of(context),
      onRefresh: () => Future.delayed(const Duration(seconds: 1)),
      itemCount: 40,
      itemBuilder: (context, i) => ListTile(
        leading: CircleAvatar(child: Text('${i + 1}')),
        title: Text('Fila ${i + 1}'),
        subtitle: const Text('El contenido pasa por detrás de la barra'),
      ),
    );
  }
}

/// Las demás piezas: botones, búsqueda, hoja, menú y barra de escribir.
class _Pieces extends StatefulWidget {
  final ValueChanged<String> onToast;

  const _Pieces({required this.onToast});

  @override
  State<_Pieces> createState() => _PiecesState();
}

class _PiecesState extends State<_Pieces> {
  final _search = TextEditingController();
  final _text = TextEditingController();
  final _layer = ValueNotifier<double>(0);
  String _theme = 'light';

  @override
  void dispose() {
    _search.dispose();
    _text.dispose();
    _layer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final toast = widget.onToast;
    return Stack(
      children: [
        ValueListenableBuilder<double>(
          valueListenable: _layer,
          builder: (context, bottom, _) => GlassLargeTitleList(
            title: 'Piezas',
            actions: GlassBarActions.of(context),
            header: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: GlassSearchField(
                      controller: _search,
                      hint: 'Buscar',
                    ),
                  ),
                  const SizedBox(width: 8),
                  GlassIconButton(
                    icon: Icons.add,
                    sfSymbol: 'plus',
                    tooltip: 'Nuevo',
                    prominent: true,
                    onPressed: () => toast('Nuevo'),
                  ),
                ],
              ),
            ),
            padding: EdgeInsets.only(bottom: bottom + 16),
            itemCount: 10,
            itemBuilder: (context, i) => switch (i) {
              9 => ListTile(
                key: const Key('example-expanding-search'),
                title: const Text('Buscador que se abre'),
                subtitle: const Text(
                  'GlassExpandingSearch: la lupa se convierte en el campo '
                  'con la X, con morph líquido; brillo y rebote al tocar',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _SearchDemo(onToast: toast),
                  ),
                ),
              ),
              8 => ListTile(
                key: const Key('example-catalog'),
                title: const Text('Todos los controles de iOS 26'),
                subtitle: const Text(
                  'Segmentado, slider, stepper, progreso, alerta, popover, '
                  'menú contextual, campos, listas, selectores…',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CatalogDemo(onToast: toast),
                  ),
                ),
              ),
              7 => ListTile(
                title: const Text('Switch, confirmación y fecha'),
                subtitle: const Text(
                  'GlassSwitch, showGlassConfirm, GlassDateRangeFields',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _ControlsDemo(onToast: toast),
                  ),
                ),
              ),
              6 => ListTile(
                title: const Text('Deslizar para quitar'),
                subtitle: const Text('GlassSwipeActions, a los dos lados'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _SwipeDemo(onToast: toast),
                  ),
                ),
              ),
              3 => ListTile(
                title: const Text('Pantalla de detalle'),
                subtitle: const Text('GlassAppBar y GlassActionBar'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _Detail(onToast: toast),
                  ),
                ),
              ),
              0 => ListTile(
                title: const Text('Hoja (page sheet / form sheet)'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showGlassSheet(
                  context: context,
                  title: 'Hoja',
                  doneLabel: 'Listo',
                  builder: (context, controller) => ListView.builder(
                    controller: controller,
                    itemCount: 30,
                    itemBuilder: (_, i) => ListTile(title: Text('Opción $i')),
                  ),
                ),
              ),
              1 => ListTile(
                title: const Text('Menú desplegable'),
                trailing: GlassMenuButton(
                  icon: Icons.more_horiz,
                  sfSymbol: 'ellipsis.circle',
                  tooltip: 'Opciones',
                  sections: const [
                    GlassMenuSection(
                      title: 'Ordenar',
                      items: [
                        GlassMenuItem(
                          value: 'date',
                          label: 'Por fecha',
                          sfSymbol: 'calendar',
                          icon: Icons.calendar_today,
                        ),
                        GlassMenuItem(
                          value: 'name',
                          label: 'Por nombre',
                          sfSymbol: 'textformat',
                          icon: Icons.sort_by_alpha,
                        ),
                      ],
                    ),
                  ],
                  onSelected: toast,
                ),
              ),
              2 => ListTile(
                title: const Text('Botón flotante'),
                trailing: GlassFloatingButton(
                  icon: Icons.keyboard_arrow_down,
                  sfSymbol: 'chevron.down',
                  tooltip: 'Bajar',
                  badge: 2,
                  onPressed: () => toast('Bajar'),
                ),
              ),
              4 => ListTile(
                title: const Text('Tema'),
                trailing: GlassSelectMenu<String>.options(
                  value: _theme,
                  semanticLabel: 'Tema',
                  options: const [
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
                  ],
                  onChanged: (v) => setState(() => _theme = v),
                ),
              ),
              _ => ListTile(
                title: const Text('La barra de escribir flota abajo'),
                subtitle: const Text('Adjuntar: menú sin vidrio propio'),
                trailing: GlassMenuButton.plain(
                  icon: Icons.attach_file,
                  sfSymbol: 'paperclip',
                  tooltip: 'Adjuntar',
                  sections: const [
                    GlassMenuSection(
                      items: [
                        GlassMenuItem(
                          value: 'Galería',
                          label: 'Galería',
                          sfSymbol: 'photo.on.rectangle',
                          icon: Icons.photo_outlined,
                        ),
                        GlassMenuItem(
                          value: 'Cámara',
                          label: 'Cámara',
                          sfSymbol: 'camera',
                          icon: Icons.photo_camera_outlined,
                        ),
                        GlassMenuItem(
                          value: 'Documento',
                          label: 'Documento',
                          sfSymbol: 'doc',
                          icon: Icons.description_outlined,
                        ),
                      ],
                    ),
                  ],
                  onSelected: toast,
                ),
              ),
            },
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: MeasureHeight(
            onChange: (h) => _layer.value = h,
            child: GlassComposerBar(
              field: TextField(
                controller: _text,
                minLines: 1,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Escribe algo',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              leadingIcon: Icons.add,
              leadingTooltip: 'Adjuntar',
              onLeading: () => toast('Adjuntar'),
              actionIcon: Icons.arrow_upward,
              actionTooltip: 'Enviar',
              onAction: () {
                toast(_text.text.isEmpty ? 'Vacío' : _text.text);
                _text.clear();
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Una pantalla de detalle: barra de arriba sin fondo con las acciones
/// juntas y un menú «…», y barra de acciones de abajo sin franja.
class _Detail extends StatelessWidget {
  final ValueChanged<String> onToast;

  const _Detail({required this.onToast});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GlassAppBar(
        title: const Text('Atención al cliente'),
        subtitle: 'Publicado · v6',
        items: [
          GlassBarItem(
            icon: Icons.science_outlined,
            sfSymbol: 'flask',
            tooltip: 'Probar',
            onPressed: () => onToast('Probar'),
          ),
          GlassBarItem(
            icon: Icons.more_horiz,
            sfSymbol: 'ellipsis',
            tooltip: 'Más',
            onPressed: null,
            sections: const [
              GlassMenuSection(
                items: [
                  GlassMenuItem(
                    value: 'duplicate',
                    label: 'Duplicar',
                    sfSymbol: 'plus.square.on.square',
                    icon: Icons.copy,
                  ),
                  GlassMenuItem(
                    value: 'delete',
                    label: 'Borrar',
                    sfSymbol: 'trash',
                    icon: Icons.delete_outline,
                    destructive: true,
                  ),
                ],
              ),
            ],
            onSectionSelected: onToast,
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: 30,
        itemBuilder: (_, i) => ListTile(title: Text('Campo ${i + 1}')),
      ),
      bottomNavigationBar: GlassActionBar(
        status: const Text('Guardado'),
        actions: [
          GlassActionBarButton(
            label: 'Guardar',
            onPressed: () => onToast('Guardar'),
          ),
          GlassActionBarButton(
            label: 'Publicar',
            prominent: true,
            onPressed: () => onToast('Publicar'),
          ),
        ],
      ),
    );
  }
}

/// GlassSwipeActions en una tarjeta redondeada: a la izquierda «Quitar»
/// (hasta el fondo quita la fila) y «Más»; a la derecha «Leída» (hasta el
/// fondo la marca) y «Fijar». «Quitar» pide confirmar en la última fila.
class _SwipeDemo extends StatefulWidget {
  final ValueChanged<String> onToast;

  const _SwipeDemo({required this.onToast});

  @override
  State<_SwipeDemo> createState() => _SwipeDemoState();
}

class _SwipeDemoState extends State<_SwipeDemo> {
  final _rows = List.generate(6, (i) => 'Plato ${i + 1}');

  Future<bool> _confirm(String row) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('¿Quitar $row?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Quitar'),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final toast = widget.onToast;
    final card = Theme.of(context).colorScheme.surfaceContainerLowest;
    const radius = Radius.circular(22);
    return Scaffold(
      appBar: GlassAppBar(title: const Text('Deslizar para quitar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (var i = 0; i < _rows.length; i++)
            GlassSwipeActions(
              key: ValueKey(_rows[i]),
              // Arriba la primera fila, abajo la última: la tarjeta.
              borderRadius: BorderRadius.vertical(
                top: i == 0 ? radius : Radius.zero,
                bottom: i == _rows.length - 1 ? radius : Radius.zero,
              ),
              trailingActions: [
                GlassSwipeAction(
                  icon: Icons.delete_outline,
                  label: 'Quitar',
                  destructive: true,
                  confirm: i == _rows.length - 1
                      ? () => _confirm(_rows[i])
                      : null,
                  onPressed: () {},
                ),
                GlassSwipeAction(
                  icon: Icons.more_horiz,
                  label: 'Más',
                  color: Colors.grey,
                  onPressed: () => toast('Más: ${_rows[i]}'),
                ),
              ],
              leadingActions: [
                GlassSwipeAction(
                  icon: Icons.mark_email_read_outlined,
                  label: 'Leída',
                  color: Colors.blue,
                  onPressed: () => toast('Leída: ${_rows[i]}'),
                ),
                GlassSwipeAction(
                  icon: Icons.push_pin_outlined,
                  label: 'Fijar',
                  color: Colors.orange,
                  onPressed: () => toast('Fijada: ${_rows[i]}'),
                ),
              ],
              onDismissed: () => setState(() => _rows.removeAt(i)),
              child: Material(
                color: card,
                child: ListTile(
                  minTileHeight: 76,
                  title: Text(_rows[i]),
                  subtitle: const Text('1 × \$5,00'),
                  trailing: const Text('\$5,00'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Los controles nativos de iOS 26: el switch, la confirmación en globo
/// anclada al botón y el rango de fechas con el calendario flotante.
class _ControlsDemo extends StatefulWidget {
  final ValueChanged<String> onToast;

  const _ControlsDemo({required this.onToast});

  @override
  State<_ControlsDemo> createState() => _ControlsDemoState();
}

class _ControlsDemoState extends State<_ControlsDemo> {
  bool _faceId = true;
  bool _mail = false;
  late DateTimeRange _range = DateTimeRange(
    start: DateUtils.dateOnly(
      DateTime.now(),
    ).subtract(const Duration(days: 29)),
    end: DateUtils.dateOnly(DateTime.now()),
  );

  @override
  Widget build(BuildContext context) {
    final toast = widget.onToast;
    return Scaffold(
      appBar: GlassAppBar(title: const Text('Controles')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Ingreso con Face ID'),
            subtitle: const Text('Activado en este dispositivo'),
            trailing: GlassSwitch(
              value: _faceId,
              onChanged: (v) => setState(() => _faceId = v),
            ),
          ),
          ListTile(
            title: const Text('Correo que no llegó'),
            trailing: GlassSwitch(
              value: _mail,
              onChanged: (v) => setState(() => _mail = v),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GlassDateRangeFields(
              value: _range,
              startLabel: 'Desde',
              endLabel: 'Hasta',
              lastDate: DateTime.now(),
              dividerColor: Theme.of(context).dividerColor,
              onChanged: (r) => setState(() => _range = r),
            ),
          ),
          const SizedBox(height: 16),
          Builder(
            builder: (button) => ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Cerrar sesión'),
              onTap: () async {
                final ok = await showGlassConfirm(
                  context: context,
                  anchor: button,
                  title: '¿Cerrar sesión?',
                  message: 'Tendrás que volver a escribir tu contraseña.',
                  confirmLabel: 'Cerrar sesión',
                  destructive: true,
                );
                if (ok) toast('Sesión cerrada');
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// GlassExpandingSearch arriba de una lista: un avatar, y el grupo «+» y
/// lupa que se abre en el campo de búsqueda con la X.
class _SearchDemo extends StatefulWidget {
  final ValueChanged<String> onToast;

  const _SearchDemo({required this.onToast});

  @override
  State<_SearchDemo> createState() => _SearchDemoState();
}

class _SearchDemoState extends State<_SearchDemo> {
  static const _fruits = [
    'Manzana',
    'Banana',
    'Cereza',
    'Durazno',
    'Frambuesa',
    'Granada',
    'Kiwi',
    'Limón',
    'Mango',
    'Naranja',
    'Pera',
    'Sandía',
  ];

  String _query = '';

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final f in _fruits)
        if (f.toLowerCase().contains(_query.toLowerCase())) f,
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: GlassExpandingSearch(
                key: const Key('example-search'),
                placeholder: 'Buscar frutas',
                leading: GlassBackButton(fallbackIcon: Icons.arrow_back),
                actions: [
                  GlassBarItem(
                    icon: Icons.add,
                    sfSymbol: 'plus',
                    tooltip: 'Nueva',
                    onPressed: () => widget.onToast('Nueva'),
                  ),
                ],
                onChanged: (v) => setState(() => _query = v),
                onSubmitted: (v) => widget.onToast('Buscar «$v»'),
              ),
            ),
            Expanded(
              child: ListView(
                children: [for (final f in shown) ListTile(title: Text(f))],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
