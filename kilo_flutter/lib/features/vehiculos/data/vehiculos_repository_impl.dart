import '../../../core/errors/failure.dart';
import '../domain/vehiculo.dart';
import '../domain/vehiculos_repository.dart';
import 'vehiculos_service.dart';

class VehiculosRepositoryImpl implements VehiculosRepository {
  VehiculosRepositoryImpl(this._servicio);

  final VehiculosService _servicio;

  @override
  Future<List<Vehiculo>> listar() => _intentar(() async {
        final filas = await _servicio.listar();
        return filas.map(vehiculoDesdeMapa).toList();
      });

  @override
  Future<Vehiculo> obtener(int id) =>
      _intentar(() async => vehiculoDesdeMapa(await _servicio.obtener(id)));

  @override
  Future<Vehiculo> crear(NuevoVehiculo v) => _intentar(() async {
        final fila = await _servicio.crear({
          'nombre': v.nombre.trim(),
          'placa': v.placa.trim().toUpperCase(),
          'carroceria': v.carroceria,
          'km': v.km,
        });
        return vehiculoDesdeMapa(fila);
      });

  @override
  Future<Vehiculo> actualizarKm(int id, int km) =>
      _intentar(() async => vehiculoDesdeMapa(await _servicio.actualizarKm(id, km)));

  @override
  Future<void> eliminar(int id) => _intentar(() => _servicio.eliminar(id));

  /// Convierte cualquier excepción remota en Failure.
  Future<T> _intentar<T>(Future<T> Function() accion) async {
    try {
      return await accion();
    } catch (e) {
      throw aFailure(e);
    }
  }
}

/// JSON de Supabase → entidad de dominio.
Vehiculo vehiculoDesdeMapa(Map<String, dynamic> m) => Vehiculo(
      id: (m['id'] as num).toInt(),
      nombre: m['nombre'] as String,
      placa: m['placa'] as String,
      carroceria: m['carroceria'] as String,
      km: (m['km'] as num).toInt(),
    );
