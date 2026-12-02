import 'vehiculo.dart';

/// Contrato de vehículos. Operaciones elegidas para el caso de uso:
/// consultar (lista y uno), crear, actualizar el kilometraje y eliminar.
/// Todas lanzan `Failure` si algo sale mal.
abstract interface class VehiculosRepository {
  Future<List<Vehiculo>> listar();

  Future<Vehiculo> obtener(int id);

  Future<Vehiculo> crear(NuevoVehiculo vehiculo);

  Future<Vehiculo> actualizarKm(int id, int km);

  Future<void> eliminar(int id);
}
