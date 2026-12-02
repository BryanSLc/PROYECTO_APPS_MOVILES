import '../../../core/utils/formato.dart';
import '../../piezas/domain/pieza.dart';
import 'mantenimiento.dart';

enum Situacion {
  vencido('Vencido'),
  proximo('Próximo'),
  alDia('Al día'),
  sinDatos('Sin datos');

  const Situacion(this.etiqueta);

  final String etiqueta;
}

/// Cómo está una pieza en un vehículo según su último mantenimiento.
class EstadoPieza {
  const EstadoPieza({
    required this.pieza,
    required this.situacion,
    this.ultimo,
    this.kmMeta,
    this.fechaLimite,
    this.kmRestantes,
    this.progreso = 0,
    this.limitaPorTiempo = false,
  });

  final Pieza pieza;
  final Situacion situacion;
  final Mantenimiento? ultimo;

  /// Kilometraje en el que toca el próximo cambio.
  final int? kmMeta;

  /// Fecha en la que toca el próximo cambio (si la pieza vence por tiempo).
  final DateTime? fechaLimite;

  /// Negativo cuando ya se pasó.
  final int? kmRestantes;

  /// 0 = recién cambiada, 1 = llegó al límite (el mayor entre km y tiempo).
  final double progreso;

  /// true si lo que más pesa es el tiempo y no los km.
  final bool limitaPorTiempo;

  String get detalle {
    switch (situacion) {
      case Situacion.sinDatos:
        return 'Sin registro';
      case Situacion.vencido:
        if (limitaPorTiempo && fechaLimite != null) return 'Venció el ${fechaCorta(fechaLimite!)}';
        final atraso = -(kmRestantes ?? 0);
        return atraso > 0 ? '${enKm(atraso)} de retraso' : 'Llegó a su límite de km';
      case Situacion.proximo:
      case Situacion.alDia:
        if (limitaPorTiempo && fechaLimite != null) return 'Antes del ${fechaCorta(fechaLimite!)}';
        return 'Faltan ${enKm(kmRestantes ?? 0)}';
    }
  }
}
