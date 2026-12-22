import 'package:flutter/material.dart';

/// El buscador de Material 3 (`SearchBar`) dentro del contenido: la píldora
/// con la lupa y la X para borrar, sin elevación.
class M3SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;

  /// El color de la píldora. Por defecto, `surfaceContainerHigh`.
  final Color? color;

  /// El ícono de la lupa (por ejemplo, de Material Symbols).
  final IconData searchIcon;
  final IconData clearIcon;

  const M3SearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
    this.color,
    this.searchIcon = Icons.search,
    this.clearIcon = Icons.close,
  });

  void _clear() {
    controller.clear();
    onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => SearchBar(
        controller: controller,
        focusNode: focusNode,
        autoFocus: autofocus,
        hintText: hint,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(
          color ?? scheme.surfaceContainerHigh,
        ),
        constraints: const BoxConstraints(minHeight: 48, maxHeight: 56),
        padding: const WidgetStatePropertyAll(
          EdgeInsetsDirectional.only(start: 12, end: 4),
        ),
        textStyle: WidgetStatePropertyAll(
          theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
        ),
        hintStyle: WidgetStatePropertyAll(
          theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        leading: Icon(searchIcon, color: scheme.onSurfaceVariant),
        trailing: [
          if (value.text.isNotEmpty)
            IconButton(
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              onPressed: _clear,
              icon: Icon(clearIcon, color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
