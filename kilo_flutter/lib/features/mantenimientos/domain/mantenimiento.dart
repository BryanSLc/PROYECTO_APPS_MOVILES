/// Entidad transaccional: el cambio de UNA pieza (maestra 1) en UN vehículo (maestra 2),
/// en una fecha y con el kilometraje que tenía el vehículo en ese momento.
class Mantenimiento {
  const Mantenimiento({
    required this.id,
    required this.vehiculoId,
    required this.piezaId,
    required this.piezaNombre,
    required this.fecha,
    required this.km,
    required this.nota,
  });

  final int id;
  final int vehiculoId;
  final int piezaId;
  final String piezaNombre;
  final DateTime fecha;
  final int km;
  final String nota;
}

/// Datos para registrar un mantenimiento (todavía no tiene id).
class NuevoMantenimiento {
  const NuevoMantenimiento({
    required this.vehiculoId,
    required this.piezaId,
    required this.fecha,
    required this.km,
    this.nota = '',
  });

  final int vehiculoId;
  final int piezaId;
  final DateTime fecha;
  final int km;
  final String nota;
}
