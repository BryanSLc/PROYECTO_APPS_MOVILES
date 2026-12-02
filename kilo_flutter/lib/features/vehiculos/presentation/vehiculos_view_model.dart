import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/ui/estado_carga.dart';
import '../domain/actualizar_kilometraje.dart';
import '../domain/vehiculo.dart';
import '../domain/vehiculos_repository.dart';

/// Lista de vehículos del usuario (entidad maestra 2).
/// No llama a Supabase: usa el repositorio y el caso de uso que le entrega Provider.
class VehiculosViewModel extends ChangeNotifier {
  VehiculosViewModel(this._repositorio, this._actualizarKilometraje);

  final VehiculosRepository _repositorio;
  final ActualizarKilometraje _actualizarKilometraje;

  EstadoCarga _estado = EstadoCarga.cargando;
  List<Vehiculo> _vehiculos = const [];
  Failure? _error;
  bool _ocupado = false;

  EstadoCarga get estado => _estado;
  List<Vehiculo> get vehiculos => _vehiculos;
  Failure? get error => _error;

  /// true mientras se guarda un cambio (para desactivar botones).
  bool get ocupado => _ocupado;

  Future<void> cargar({bool mostrarCarga = true}) async {
    if (mostrarCarga) {
      _estado = EstadoCarga.cargando;
      _error = null;
      notifyListeners();
    }
    try {
      _vehiculos = await _repositorio.listar();
      _estado = _vehiculos.isEmpty ? EstadoCarga.vacio : EstadoCarga.datos;
      _error = null;
    } on Failure catch (f) {
      _error = f;
      _estado = EstadoCarga.error;
    }
    notifyListeners();
  }

  /// Devuelve el mensaje de error o null si se guardó.
  Future<String?> actualizarKm(Vehiculo vehiculo, int nuevoKm) =>
      _operar(() => _actualizarKilometraje(vehiculo, nuevoKm));

  /// Devuelve el mensaje de error o null si se eliminó.
  Future<String?> eliminar(Vehiculo vehiculo) => _operar(() => _repositorio.eliminar(vehiculo.id));

  Future<String?> _operar(Future<void> Function() accion) async {
    _ocupado = true;
    notifyListeners();
    try {
      await accion();
      // Se vuelve a consultar al servicio remoto para mostrar lo que quedó guardado.
      await cargar(mostrarCarga: false);
      return null;
    } on Failure catch (f) {
      return f.mensaje;
    } finally {
      _ocupado = false;
      notifyListeners();
    }
  }
}
