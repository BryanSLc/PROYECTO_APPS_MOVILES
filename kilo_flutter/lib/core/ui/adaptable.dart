import 'package:flutter/widgets.dart';

/// Puntos de quiebre del diseño adaptable.
class Adaptable {
  const Adaptable._();

  /// Desde este ancho (tablet, o teléfono en horizontal) se usa riel lateral y cuadrícula.
  static const anchoMedio = 720.0;

  /// Desde este ancho el detalle se muestra en dos columnas.
  static const anchoGrande = 1000.0;

  static bool esAncho(BuildContext context) => MediaQuery.sizeOf(context).width >= anchoMedio;
}
