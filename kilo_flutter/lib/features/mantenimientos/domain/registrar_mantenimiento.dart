import '../../../core/errors/failure.dart';
import '../../../core/utils/formato.dart';
import '../../vehiculos/domain/vehiculo.dart';
import 'mantenimiento.dart';
import 'mantenimientos_repository.dart';

/// Caso de uso: registrar un mantenimiento validando las reglas de negocio
/// antes de enviarlo al servicio remoto.
class RegistrarMantenimiento {
  const RegistrarMantenimiento(this._repositorio);

  final MantenimientosRepository _repositorio;

  static const largoMaximoNota = 200;

  Future<Mantenimiento> call(
    Vehiculo vehiculo,
    NuevoMantenimiento nuevo, {
    DateTime? hoy,
  }) async {
    final dia = soloFecha(hoy ?? DateTime.now());

    if (nuevo.vehiculoId != vehiculo.id) {
      throw const Failure('El mantenimiento no corresponde a este vehículo.');
    }
    if (soloFecha(nuevo.fecha).isAfter(dia)) {
      throw const Failure('La fecha no puede ser futura.');
    }
    if (nuevo.km < 0) throw const Failure('El kilometraje no es válido.');
    if (nuevo.km > vehiculo.km) {
      throw Failure(
        'No puede ser mayor al kilometraje actual (${enKm(vehiculo.km)}). '
        'Primero actualiza el kilometraje.',
      );
    }
    if (nuevo.nota.trim().length > largoMaximoNota) {
      throw const Failure('La nota admite hasta $largoMaximoNota caracteres.');
    }
    return _repositorio.registrar(nuevo);
  }
}
