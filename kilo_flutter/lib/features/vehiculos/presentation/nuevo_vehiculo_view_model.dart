import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../domain/vehiculo.dart';
import '../domain/vehiculos_repository.dart';

/// Formulario "Agregar vehículo".
class NuevoVehiculoViewModel extends ChangeNotifier {
  NuevoVehiculoViewModel(this._repositorio);

  final VehiculosRepository _repositorio;

  bool _guardando = false;
  String? _error;
  String _carroceria = carrocerias.first;

  bool get guardando => _guardando;
  String? get error => _error;
  String get carroceria => _carroceria;

  void elegirCarroceria(String valor) {
    _carroceria = valor;
    notifyListeners();
  }

  /// Los datos ya vienen validados por el formulario. Devuelve true si se guardó.
  Future<bool> guardar({
    required String marca,
    required String modelo,
    required String anio,
    required String placa,
    required int km,
  }) async {
    if (_guardando) return false;
    _guardando = true;
    _error = null;
    notifyListeners();
    try {
      await _repositorio.crear(NuevoVehiculo(
        nombre: _nombre(marca, modelo, anio),
        placa: placa,
        carroceria: _carroceria,
        km: km,
      ));
      return true;
    } on Failure catch (f) {
      _error = f.mensaje;
      return false;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }

  /// "Mazda" + "3" + "2019" → "Mazda 3 2019"
  static String _nombre(String marca, String modelo, String anio) =>
      [marca, modelo, anio].map((s) => s.trim()).where((s) => s.isNotEmpty).join(' ');
}
