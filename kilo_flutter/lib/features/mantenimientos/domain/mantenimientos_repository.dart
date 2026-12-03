import 'mantenimiento.dart';

/// Contrato de mantenimientos. Operaciones: registrar, consultar el historial
/// de un vehículo y eliminar un registro equivocado. Lanzan `Failure` si fallan.
abstract interface class MantenimientosRepository {
  Future<List<Mantenimiento>> listarPorVehiculo(int vehiculoId);

  /// Todos los mantenimientos del usuario (RLS solo deja ver los suyos).
  Future<List<Mantenimiento>> listarTodos();

  Future<Mantenimiento> registrar(NuevoMantenimiento mantenimiento);

  Future<void> eliminar(int id);
}
