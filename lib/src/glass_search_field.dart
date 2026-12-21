import 'package:flutter/cupertino.dart';
import 'package:material_expressive_kit/material_expressive_kit.dart';

import 'glass_support.dart';
import 'glass_theme.dart';

/// El buscador de arriba de una lista, al lado de los botones de vidrio.
///
/// En iOS 26+ es el campo de búsqueda del sistema en forma de cápsula (los
/// controles de iOS 26 son más redondos y siguen la curva de la pantalla).
/// No es de vidrio: Apple pone el buscador «inline», encima de la lista que
/// filtra, como parte del contenido (HIG, Search fields), y el vidrio se
/// reserva para la capa de controles. Tampoco es una vista nativa: un campo
/// de texto nativo dentro de Flutter pelea con el teclado, el foco y el
/// autocorrector; el de Flutter ya se comporta como el del sistema.
///
/// En Android es el `SearchBar` de Material 3 (`M3SearchField`). Antes de
/// iOS 26 es el campo que dé
/// [LiquidGlassThemeData.searchFieldFallbackBuilder], o un
/// `CupertinoSearchTextField` sin más.
///
/// https://developer.apple.com/design/human-interface-guidelines/search-fields
class GlassSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  const GlassSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    if (GlassSupport.usesMaterial(context)) {
      // Android: el `SearchBar` de Material 3 en el contenido.
      return M3SearchField(
        controller: controller,
        hint: hint,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        focusNode: focusNode,
      );
    }
    final native = GlassSupport.isNative(context);
    final builder = LiquidGlassTheme.of(context).searchFieldFallbackBuilder;
    if (builder != null) {
      return builder(
        context,
        GlassSearchFieldFallback(
          controller: controller,
          hint: hint,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          focusNode: focusNode,
          capsule: native,
        ),
      );
    }
    return CupertinoSearchTextField(
      controller: controller,
      focusNode: focusNode,
      placeholder: hint,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      borderRadius: native ? BorderRadius.circular(22) : null,
    );
  }
}
