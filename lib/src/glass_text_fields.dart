import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass_support.dart';
import 'glass_theme.dart';

// ---------------------------------------------------------------------------
// Campo de texto
// ---------------------------------------------------------------------------

/// Un campo de texto de una línea, un campo seguro o un editor de varias
/// líneas.
///
/// En iOS (todas las versiones) es el campo del sistema dibujado en
/// Flutter (`CupertinoTextField`): un rectángulo redondeado de 12 pt de
/// radio y al menos 44 pt de alto, de gris de relleno, con el botón de
/// borrar (ⓧ) mientras se escribe, como pide Apple («show a Clear button»).
/// No es de vidrio (los campos van en el contenido) ni una vista nativa: un
/// `UITextField` metido en Flutter pelea con el teclado y el foco. En
/// Android, el `TextField` relleno de Material 3, con [placeholder] como
/// etiqueta flotante y, si es seguro, el ojo para mostrar la contraseña.
///
/// - [GlassTextField.new]: una línea.
/// - [GlassTextField.secure]: contraseña (`SecureField`): sin borrar ni
///   autocorregir, autocompletado de contraseña.
/// - [GlassTextField.multiline]: un editor de varias líneas (`TextEditor`),
///   que crece de [minLines] a [maxLines].
///
/// https://developer.apple.com/design/human-interface-guidelines/text-fields
/// https://m3.material.io/components/text-fields/overview
class GlassTextField extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool obscureText;
  final int minLines;
  final int? maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final bool autofocus;

  /// Un SF Symbol / ícono al inicio del campo (iOS / Android).
  final IconData? prefixIcon;

  /// Un texto de error debajo (Android) o el borde rojo (iOS).
  final String? errorText;

  /// El nombre del botón del ojo que muestra la contraseña (Android,
  /// [GlassTextField.secure]).
  final String? revealLabel;

  const GlassTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.enabled = true,
    this.autofocus = false,
    this.prefixIcon,
    this.errorText,
  }) : obscureText = false,
       revealLabel = null,
       minLines = 1,
       maxLines = 1;

  const GlassTextField.secure({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.enabled = true,
    this.autofocus = false,
    this.prefixIcon,
    this.errorText,
    this.revealLabel,
  }) : obscureText = true,
       minLines = 1,
       maxLines = 1,
       keyboardType = TextInputType.visiblePassword;

  const GlassTextField.multiline({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.minLines = 3,
    this.maxLines = 8,
    this.enabled = true,
    this.autofocus = false,
    this.errorText,
  }) : obscureText = false,
       onSubmitted = null,
       keyboardType = TextInputType.multiline,
       textInputAction = TextInputAction.newline,
       autofillHints = null,
       revealLabel = null,
       prefixIcon = null;

  /// La altura mínima de un campo de una línea (el área táctil de Apple).
  static const double minHeight = 44;

  /// El radio de las esquinas del campo en iOS.
  static const double radius = 12;

  @override
  Widget build(BuildContext context) {
    if (GlassSupport.usesMaterial(context)) {
      return _MaterialField(field: this);
    }
    final error = errorText;
    final border = error == null
        ? null
        : Border.all(color: CupertinoColors.systemRed.resolveFrom(context));
    final field = CupertinoTextField(
      controller: controller,
      focusNode: focusNode,
      placeholder: placeholder,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      obscureText: obscureText,
      autocorrect: !obscureText,
      enableSuggestions: !obscureText,
      minLines: maxLines == 1 ? null : minLines,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      enabled: enabled,
      autofocus: autofocus,
      clearButtonMode: obscureText || maxLines != 1
          ? OverlayVisibilityMode.never
          : OverlayVisibilityMode.editing,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      prefix: prefixIcon == null
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(start: 10),
              child: Icon(
                prefixIcon,
                size: 20,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
      decoration: BoxDecoration(
        color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
        borderRadius: BorderRadius.circular(radius),
        border: border,
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: minHeight),
      child: error == null ? field : Semantics(hint: error, child: field),
    );
  }
}

class _MaterialField extends StatefulWidget {
  final GlassTextField field;

  const _MaterialField({required this.field});

  @override
  State<_MaterialField> createState() => _MaterialFieldState();
}

class _MaterialFieldState extends State<_MaterialField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final f = widget.field;
    return TextField(
      controller: f.controller,
      focusNode: f.focusNode,
      onChanged: f.onChanged,
      onSubmitted: f.onSubmitted,
      obscureText: f.obscureText && _hidden,
      autocorrect: !f.obscureText,
      enableSuggestions: !f.obscureText,
      minLines: f.maxLines == 1 ? null : f.minLines,
      maxLines: f.obscureText ? 1 : f.maxLines,
      keyboardType: f.keyboardType,
      textInputAction: f.textInputAction,
      autofillHints: f.autofillHints,
      enabled: f.enabled,
      autofocus: f.autofocus,
      decoration: InputDecoration(
        filled: true,
        labelText: f.placeholder,
        errorText: f.errorText,
        prefixIcon: f.prefixIcon == null ? null : Icon(f.prefixIcon),
        suffixIcon: f.obscureText
            ? IconButton(
                key: const Key('glass-secure-toggle'),
                tooltip: f.revealLabel,
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Campo de fichas
// ---------------------------------------------------------------------------

/// Un campo que convierte lo escrito en fichas (destinatarios, etiquetas).
///
/// Al escribir una coma, un punto y coma o Intro, el texto se vuelve una
/// ficha; borrar con el campo vacío quita la última. En iOS cada ficha es
/// una cápsula del acento al 15 % con el texto en el acento (como los
/// destinatarios de Mail), dentro del mismo rectángulo redondeado de
/// [GlassTextField]. En Android, `InputChip` de Material 3 con su ✕.
///
/// HIG: «Token fields» es un control de macOS; en iOS se arma así, con
/// `UISearchToken` en los buscadores. Por eso es una réplica en Flutter.
///
/// https://developer.apple.com/design/human-interface-guidelines/token-fields
/// https://m3.material.io/components/chips/guidelines
class GlassTokenField extends StatefulWidget {
  final List<String> tokens;
  final ValueChanged<List<String>> onChanged;
  final String? placeholder;

  /// Qué caracteres cierran una ficha (además de Intro).
  final List<String> separators;
  final bool enabled;

  /// El nombre de cada ficha para VoiceOver, y el de quitarla.
  final String Function(String token)? removeLabel;

  const GlassTokenField({
    super.key,
    required this.tokens,
    required this.onChanged,
    this.placeholder,
    this.separators = const [',', ';'],
    this.enabled = true,
    this.removeLabel,
  });

  @override
  State<GlassTokenField> createState() => _GlassTokenFieldState();
}

class _GlassTokenFieldState extends State<GlassTokenField> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.onKeyEvent = _onKey;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controller.text.isEmpty &&
        widget.tokens.isNotEmpty) {
      _remove(widget.tokens.length - 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _commit(String raw) {
    final t = raw.trim();
    _controller.clear();
    if (t.isEmpty || widget.tokens.contains(t)) return;
    HapticFeedback.selectionClick();
    widget.onChanged([...widget.tokens, t]);
  }

  void _remove(int i) {
    final next = [...widget.tokens]..removeAt(i);
    widget.onChanged(next);
  }

  void _onText(String text) {
    for (final s in widget.separators) {
      if (text.contains(s)) {
        final parts = text.split(s);
        for (final p in parts.take(parts.length - 1)) {
          _commit(p);
        }
        _controller.text = parts.last;
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final material = GlassSupport.usesMaterial(context);
    final colors = context.glassColors;
    final scheme = Theme.of(context).colorScheme;
    final input = SizedBox(
      width: 120,
      child: material
          ? TextField(
              key: const Key('glass-token-input'),
              controller: _controller,
              focusNode: _focus,
              enabled: widget.enabled,
              onChanged: _onText,
              onSubmitted: _commit,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: widget.tokens.isEmpty ? widget.placeholder : null,
              ),
            )
          : CupertinoTextField.borderless(
              key: const Key('glass-token-input'),
              controller: _controller,
              focusNode: _focus,
              enabled: widget.enabled,
              onChanged: _onText,
              onSubmitted: _commit,
              textInputAction: TextInputAction.done,
              padding: const EdgeInsets.symmetric(vertical: 6),
              placeholder: widget.tokens.isEmpty ? widget.placeholder : null,
            ),
    );
    final chips = [
      for (var i = 0; i < widget.tokens.length; i++)
        material
            ? InputChip(
                key: Key('glass-token-$i'),
                label: Text(widget.tokens[i]),
                onDeleted: widget.enabled ? () => _remove(i) : null,
                deleteButtonTooltipMessage: widget.removeLabel?.call(
                  widget.tokens[i],
                ),
              )
            : Semantics(
                key: Key('glass-token-$i'),
                label: widget.tokens[i],
                button: true,
                onTap: widget.enabled ? () => _remove(i) : null,
                hint: widget.removeLabel?.call(widget.tokens[i]),
                child: GestureDetector(
                  onTap: widget.enabled ? () => _remove(i) : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: colors.accent.withValues(alpha: 0.15),
                    ),
                    child: Text(
                      widget.tokens[i],
                      style: TextStyle(color: colors.accentInk, fontSize: 15),
                    ),
                  ),
                ),
              ),
    ];
    final wrap = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _focus.requestFocus(),
      child: Container(
        constraints: const BoxConstraints(minHeight: GlassTextField.minHeight),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: material
            ? BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
                border: Border(
                  bottom: BorderSide(color: scheme.onSurfaceVariant),
                ),
              )
            : BoxDecoration(
                color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
                borderRadius: BorderRadius.circular(GlassTextField.radius),
              ),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [...chips, input],
        ),
      ),
    );
    return wrap;
  }
}
