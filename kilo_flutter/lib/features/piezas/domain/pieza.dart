import '../../../core/utils/formato.dart';

/// Entidad maestra 1: pieza del catálogo con su intervalo de cambio.
/// Vence por kilometraje o por tiempo, lo que ocurra primero.
class Pieza {
  const Pieza({
    required this.id,
    required this.nombre,
    required this.intervaloKm,
    this.intervaloMeses,
  });

  final int id;
  final String nombre;
  final int intervaloKm;

  /// null = solo vence por kilometraje.
  final int? intervaloMeses;

  String get descripcionIntervalo => intervaloMeses == null
      ? 'Cada ${enKm(intervaloKm)}'
      : 'Cada ${enKm(intervaloKm)} o $intervaloMeses meses';
}
