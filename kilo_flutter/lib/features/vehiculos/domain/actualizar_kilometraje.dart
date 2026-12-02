import '../../../core/errors/failure.dart';
import '../../../core/utils/formato.dart';
import 'vehiculo.dart';
import 'vehiculos_repository.dart';

/// Caso de uso: actualizar el odómetro. Regla de negocio de Kilo:
/// el kilometraje nunca puede bajar.
class ActualizarKilometraje {
  const ActualizarKilometraje(this._repositorio);

  final VehiculosRepository _repositorio;

  static const kmMaximo = 9999999;

  Future<Vehiculo> call(Vehiculo vehiculo, int nuevoKm) async {
    if (nuevoKm < vehiculo.km) {
      throw Failure('No puede ser menor al actual (${enKm(vehiculo.km)}).');
    }
    if (nuevoKm > kmMaximo) throw const Failure('El kilometraje no es válido.');
    return _repositorio.actualizarKm(vehiculo.id, nuevoKm);
  }
}
