import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Avisa el alto de [child] cada vez que cambia, después del cuadro.
///
/// Sirve para lo que flota encima de una lista (la barra de escribir del
/// de un chat): la lista deja ese lugar al final para que el último elemento no
/// quede tapado, aunque el contenido pase por detrás al desplazarse.
class MeasureHeight extends SingleChildRenderObjectWidget {
  final ValueChanged<double> onChange;

  const MeasureHeight({super.key, required this.onChange, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderMeasureHeight(onChange);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMeasureHeight renderObject,
  ) {
    renderObject.onChange = onChange;
  }
}

/// El render de [MeasureHeight].
class RenderMeasureHeight extends RenderProxyBox {
  RenderMeasureHeight(this.onChange);

  ValueChanged<double> onChange;
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _last) return;
    _last = height;
    // En el layout no se puede pedir otro build: se avisa al terminar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onChange(height);
    });
  }
}
