import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// Un aviso breve de Material 3: la *snackbar* abajo, flotando sobre la
/// barra de navegación o el FAB, con una acción opcional («Deshacer»,
/// «Reintentar»). TalkBack lo lee al aparecer.
///
/// https://m3.material.io/components/snackbar
abstract final class M3Notice {
  /// Muestra [message] en el `ScaffoldMessenger` de [context] (o en el de
  /// [messenger]). Devuelve `false` si no hay ninguno.
  static bool show(
    BuildContext context, {
    required String message,
    IconData? icon,
    Color? iconColor,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
    ScaffoldMessengerState? messenger,
  }) {
    final target = messenger ?? ScaffoldMessenger.maybeOf(context);
    if (target == null) return false;
    target
      ..hideCurrentSnackBar()
      ..showSnackBar(
        snackBar(
          message: message,
          icon: icon,
          iconColor: iconColor,
          actionLabel: actionLabel,
          onAction: onAction,
          duration: duration,
        ),
      );
    announce(context, message);
    return true;
  }

  /// La snackbar de [show], para quien la muestra por su cuenta.
  static SnackBar snackBar({
    required String message,
    IconData? icon,
    Color? iconColor,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
  }) {
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: duration,
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 12),
          ],
          Expanded(child: Text(message)),
        ],
      ),
      action: actionLabel == null
          ? null
          : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
    );
  }

  /// Pide a TalkBack (o VoiceOver) que lea [message] ahora.
  static void announce(BuildContext context, String message) {
    final view = View.maybeOf(context);
    if (view == null) return;
    SemanticsService.sendAnnouncement(
      view,
      message,
      Directionality.maybeOf(context) ?? TextDirection.ltr,
    );
  }
}
