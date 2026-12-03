import '../../../core/errors/failure.dart';
import '../domain/mantenimiento.dart';
import '../domain/mantenimientos_repository.dart';
import 'mantenimientos_service.dart';

class MantenimientosRepositoryImpl implements MantenimientosRepository {
  MantenimientosRepositoryImpl(this._servicio);

  final MantenimientosService _servicio;

  @override
  Future<List<Mantenimiento>> listarPorVehiculo(int vehiculoId) async {
    try {
      final filas = await _servicio.listarPorVehiculo(vehiculoId);
      return filas.map(mantenimientoDesdeMapa).toList();
    } catch (e) {
      throw aFailure(e);
    }
  }

  @override
  Future<List<Mantenimiento>> listarTodos() async {
    try {
      final filas = await _servicio.listarTodos();
      return filas.map(mantenimientoDesdeMapa).toList();
    } catch (e) {
      throw aFailure(e);
    }
  }

  @override
  Future<Mantenimiento> registrar(NuevoMantenimiento m) async {
    try {
      final fila = await _servicio.registrar({
        'vehiculo_id': m.vehiculoId,
        'pieza_id': m.piezaId,
        'fecha': _fechaIso(m.fecha),
        'km': m.km,
        'nota': m.nota.trim(),
      });
      return mantenimientoDesdeMapa(fila);
    } catch (e) {
      throw aFailure(e);
    }
  }

  @override
  Future<void> eliminar(int id) async {
    try {
      await _servicio.eliminar(id);
    } catch (e) {
      throw aFailure(e);
    }
  }

  static String _fechaIso(DateTime f) =>
      '${f.year.toString().padLeft(4, '0')}-${f.month.toString().padLeft(2, '0')}-'
      '${f.day.toString().padLeft(2, '0')}';
}

/// JSON de Supabase → entidad de dominio.
Mantenimiento mantenimientoDesdeMapa(Map<String, dynamic> m) => Mantenimiento(
      id: (m['id'] as num).toInt(),
      vehiculoId: (m['vehiculo_id'] as num).toInt(),
      piezaId: (m['pieza_id'] as num).toInt(),
      piezaNombre: (m['piezas'] as Map<String, dynamic>?)?['nombre'] as String? ?? 'Pieza',
      fecha: DateTime.parse(m['fecha'] as String),
      km: (m['km'] as num).toInt(),
      nota: m['nota'] as String? ?? '',
    );
