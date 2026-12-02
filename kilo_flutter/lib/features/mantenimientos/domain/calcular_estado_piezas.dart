import 'dart:math';

import '../../../core/utils/formato.dart';
import '../../piezas/domain/pieza.dart';
import 'estado_pieza.dart';
import 'mantenimiento.dart';

/// Caso de uso (regla de negocio de Kilo, igual que en la app nativa):
/// cada pieza vence por kilometraje o por tiempo, lo que ocurra primero.
///
///   avance por km     = (km actual - km del último cambio) / intervalo km
///   avance por tiempo = días transcurridos / días del intervalo
///   se toma el mayor:  >= 100 % Vencido · 80–99 % Próximo · < 80 % Al día
class CalcularEstadoPiezas {
  const CalcularEstadoPiezas();

  static const umbralProximo = 0.8;

  List<EstadoPieza> call({
    required int kmVehiculo,
    required List<Pieza> piezas,
    required List<Mantenimiento> mantenimientos,
    DateTime? hoy,
  }) {
    final dia = soloFecha(hoy ?? DateTime.now());
    final estados = [
      for (final p in piezas) _estadoDe(p, kmVehiculo, mantenimientos, dia),
    ];
    // Primero lo más urgente.
    estados.sort((a, b) {
      final porSituacion = a.situacion.index.compareTo(b.situacion.index);
      return porSituacion != 0 ? porSituacion : b.progreso.compareTo(a.progreso);
    });
    return estados;
  }

  EstadoPieza _estadoDe(Pieza pieza, int kmVehiculo, List<Mantenimiento> todos, DateTime hoy) {
    final dePieza = todos.where((m) => m.piezaId == pieza.id).toList();
    if (dePieza.isEmpty) return EstadoPieza(pieza: pieza, situacion: Situacion.sinDatos);

    // El último es el más reciente por fecha; si empatan, el de id mayor.
    final ultimo = dePieza.reduce((a, b) {
      final c = a.fecha.compareTo(b.fecha);
      return (c > 0 || (c == 0 && a.id > b.id)) ? a : b;
    });

    final intervaloKm = max(pieza.intervaloKm, 1);
    final kmMeta = ultimo.km + intervaloKm;
    final progresoKm = max(kmVehiculo - ultimo.km, 0) / intervaloKm;

    DateTime? fechaLimite;
    var progresoTiempo = 0.0;
    if (pieza.intervaloMeses != null) {
      final desde = soloFecha(ultimo.fecha);
      fechaLimite = sumarMeses(desde, pieza.intervaloMeses!);
      final diasIntervalo = max(fechaLimite.difference(desde).inDays, 1);
      final diasPasados = max(hoy.difference(desde).inDays, 0);
      progresoTiempo = diasPasados / diasIntervalo;
    }

    final progreso = max(progresoKm, progresoTiempo);
    final situacion = progreso >= 1
        ? Situacion.vencido
        : progreso >= umbralProximo
            ? Situacion.proximo
            : Situacion.alDia;

    return EstadoPieza(
      pieza: pieza,
      situacion: situacion,
      ultimo: ultimo,
      kmMeta: kmMeta,
      fechaLimite: fechaLimite,
      kmRestantes: kmMeta - kmVehiculo,
      progreso: progreso,
      limitaPorTiempo: fechaLimite != null && progresoTiempo > progresoKm,
    );
  }
}

/// Suma meses sin desbordar el día (31 ene + 1 mes = 28/29 feb).
DateTime sumarMeses(DateTime fecha, int meses) {
  final total = fecha.month - 1 + meses;
  final anio = fecha.year + total ~/ 12;
  final mes = total % 12 + 1;
  final ultimoDia = DateTime(anio, mes + 1, 0).day;
  return DateTime(anio, mes, min(fecha.day, ultimoDia));
}
