import 'package:flutter/material.dart';
import 'package:adaptive_native_kit/adaptive_native_kit.dart';

/// Todos los controles de iOS 26 del kit, agrupados como en la HIG
/// (Selección y entrada, Estado, Presentación, Menús y acciones,
/// Organización). En un iPhone con iOS 26+ los que son nativos se ven de
/// Liquid Glass; en Android, los de Material 3.
class CatalogDemo extends StatefulWidget {
  final ValueChanged<String> onToast;

  const CatalogDemo({super.key, required this.onToast});

  @override
  State<CatalogDemo> createState() => _CatalogDemoState();
}

class _CatalogDemoState extends State<CatalogDemo> {
  String _view = 'day';
  double _volume = 0.4;
  double _guests = 2;
  bool _wifi = true;
  int _page = 0;
  double _progress = 0.35;
  String _language = 'es';
  int _size = 2;
  Color _color = const Color(0xFF5B5BD6);
  DateTime _time = DateTime(2026, 1, 1, 9, 30);
  List<String> _tags = ['ventas', 'soporte'];
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _toast(String s) => widget.onToast(s);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GlassAppBar(
        title: const Text('Controles de iOS 26'),
        leading: const GlassCloseButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 48),
        children: [
          // --- Selección y entrada -------------------------------------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: GlassSegmentedControl<String>(
              segments: const [
                GlassSegment(value: 'day', label: 'Día'),
                GlassSegment(value: 'week', label: 'Semana'),
                GlassSegment(value: 'month', label: 'Mes'),
              ],
              value: _view,
              onChanged: (v) => setState(() => _view = v),
            ),
          ),
          GlassListSection(
            header: 'Selección y entrada',
            children: [
              GlassListRow(
                title: 'Wi‑Fi',
                trailing: GlassSwitch(
                  value: _wifi,
                  onChanged: (v) => setState(() => _wifi = v),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: GlassSlider(
                  value: _volume,
                  onChanged: (v) => setState(() => _volume = v),
                  leading: const Icon(Icons.brightness_low, size: 18),
                  trailing: const Icon(Icons.brightness_high, size: 18),
                  semanticLabel: 'Brillo',
                ),
              ),
              GlassListRow(
                title: 'Invitados',
                value: '${_guests.round()}',
                trailing: GlassStepper(
                  value: _guests,
                  min: 1,
                  max: 10,
                  onChanged: (v) => setState(() => _guests = v),
                ),
              ),
              GlassListRow(
                title: 'Recordatorio',
                trailing: GlassDatePicker(
                  value: _time,
                  mode: GlassDatePickerMode.time,
                  onChanged: (v) => setState(() => _time = v),
                ),
              ),
              GlassListRow(
                title: 'Color de la etiqueta',
                trailing: GlassColorWell(
                  color: _color,
                  title: 'Color',
                  onChanged: (c) => setState(() => _color = c),
                ),
              ),
            ],
          ),
          GlassListSection(
            header: 'Idioma (en línea)',
            children: [
              for (final (v, l) in const [
                ('es', 'Español'),
                ('en', 'English'),
                ('pt', 'Português'),
              ])
                GlassListRow(
                  title: l,
                  accessory: _language == v
                      ? GlassListAccessory.checkmark
                      : GlassListAccessory.none,
                  onTap: () => setState(() => _language = v),
                ),
            ],
          ),
          GlassListSection(
            header: 'Rueda',
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: GlassWheelPicker<int>(
                  label: 'Tamaño',
                  value: _size,
                  onChanged: (v) => setState(() => _size = v),
                  options: const [
                    GlassSelectOption(value: 1, label: 'Chico'),
                    GlassSelectOption(value: 2, label: 'Mediano'),
                    GlassSelectOption(value: 3, label: 'Grande'),
                    GlassSelectOption(value: 4, label: 'Enorme'),
                  ],
                ),
              ),
            ],
          ),
          GlassListSection(
            header: 'Campos de texto',
            children: [
              const Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  children: [
                    GlassTextField(
                      placeholder: 'Nombre',
                      prefixIcon: Icons.person_outline,
                    ),
                    SizedBox(height: 8),
                    GlassTextField.secure(
                      placeholder: 'Contraseña',
                      revealLabel: 'Mostrar contraseña',
                    ),
                    SizedBox(height: 8),
                    GlassTextField.multiline(placeholder: 'Notas'),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: GlassTokenField(
                  tokens: _tags,
                  placeholder: 'Etiquetas',
                  onChanged: (t) => setState(() => _tags = t),
                ),
              ),
            ],
          ),

          // --- Estado --------------------------------------------------
          GlassListSection(
            header: 'Estado',
            footer: 'Toca la barra para avanzar.',
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: GestureDetector(
                  onTap: () => setState(
                    () => _progress = _progress >= 1 ? 0 : _progress + 0.15,
                  ),
                  child: GlassProgressBar(
                    value: _progress.clamp(0, 1),
                    semanticLabel: 'Subiendo',
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    GlassActivityIndicator(),
                    GlassActivityIndicator(size: GlassActivitySize.large),
                    GlassGauge(value: 0.72, label: 'Meta'),
                    GlassGauge(
                      value: 64,
                      max: 100,
                      style: GlassGaugeStyle.circular,
                      currentValueLabel: '64',
                      minimumValueLabel: '0',
                      maximumValueLabel: '100',
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: GlassGauge(
                  value: 38,
                  max: 64,
                  style: GlassGaugeStyle.linearCapacity,
                  label: 'Almacenamiento',
                  currentValueLabel: '38 GB',
                ),
              ),
              GlassListRow(
                title: 'Sin leer',
                trailing: const GlassBadge(count: 12),
              ),
            ],
          ),

          // --- Presentación -------------------------------------------
          SizedBox(
            height: 140,
            child: PageView(
              controller: _pages,
              onPageChanged: (p) => setState(() => _page = p),
              children: [
                for (final c in [Colors.indigo, Colors.teal, Colors.orange])
                  Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
              ],
            ),
          ),
          GlassPageControl(count: 3, currentPage: _page, controller: _pages),
          GlassListSection(
            header: 'Presentación',
            children: [
              GlassListRow(
                title: 'Alerta con campo',
                accessory: GlassListAccessory.chevron,
                onTap: () async {
                  final r = await showGlassAlert<String>(
                    context: context,
                    title: 'Renombrar lista',
                    message: 'Escribe el nuevo nombre.',
                    textFields: const [
                      GlassAlertTextField(placeholder: 'Nombre'),
                    ],
                    actions: const [
                      GlassAlertAction(label: 'Cancelar', cancel: true),
                      GlassAlertAction(
                        label: 'Guardar',
                        value: 'save',
                        preferred: true,
                      ),
                    ],
                  );
                  if (r?.value == 'save') {
                    _toast('Guardado: ${r!.textFields.first}');
                  }
                },
              ),
              Builder(
                builder: (row) => GlassListRow(
                  title: 'Popover',
                  accessory: GlassListAccessory.chevron,
                  onTap: () => showGlassPopover<void>(
                    context: context,
                    anchor: row,
                    builder: (_) => const Text(
                      'Contenido propio en un globo de vidrio anclado a la fila.',
                    ),
                  ),
                ),
              ),
              GlassListRow(
                title: 'Hoja solo a pantalla completa',
                accessory: GlassListAccessory.chevron,
                onTap: () => showGlassSheet<void>(
                  context: context,
                  title: 'Hoja',
                  doneLabel: 'Listo',
                  detents: const [GlassSheetMetrics.large],
                  builder: (_, c) => ListView.builder(
                    controller: c,
                    itemCount: 20,
                    itemBuilder: (_, i) => ListTile(title: Text('Fila $i')),
                  ),
                ),
              ),
            ],
          ),

          // --- Menús y acciones ---------------------------------------
          GlassListSection(
            header: 'Menús y acciones',
            footer: 'Mantén pulsada la fila para ver su menú.',
            children: [
              GlassContextMenu(
                sections: const [
                  GlassMenuSection(
                    items: [
                      GlassMenuItem(
                        value: 'copy',
                        label: 'Copiar',
                        sfSymbol: 'doc.on.doc',
                        icon: Icons.copy,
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
                onSelected: _toast,
                child: const GlassListRow(
                  title: 'Foto de la playa',
                  subtitle: 'Menú contextual con vista previa',
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    GlassButton(
                      label: 'Vidrio',
                      onPressed: () => _toast('Vidrio'),
                    ),
                    GlassButton(
                      label: 'Continuar',
                      sfSymbol: 'arrow.right',
                      icon: Icons.arrow_forward,
                      style: GlassButtonStyle.prominent,
                      onPressed: () => _toast('Continuar'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // --- Organización -------------------------------------------
          const GlassListSection(
            header: 'Organización',
            children: [
              GlassDisclosureGroup(
                title: 'Opciones avanzadas',
                children: [
                  GlassListRow(title: 'Registro detallado', value: 'No'),
                  GlassListRow(title: 'Servidor', value: 'Producción'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
