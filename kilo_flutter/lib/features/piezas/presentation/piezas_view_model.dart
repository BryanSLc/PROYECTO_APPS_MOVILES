import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/ui/estado_carga.dart';
import '../domain/pieza.dart';
import '../domain/piezas_repository.dart';

/// Consulta del catálogo de piezas (entidad maestra 1).
class PiezasViewModel extends ChangeNotifier {
  PiezasViewModel(this._repositorio);

  final PiezasRepository _repositorio;

  EstadoCarga _estado = EstadoCarga.cargando;
  List<Pieza> _piezas = const [];
  Failure? _error;

  EstadoCarga get estado => _estado;
  List<Pieza> get piezas => _piezas;
  Failure? get error => _error;

  Future<void> cargar() async {
    _estado = EstadoCarga.cargando;
    _error = null;
    notifyListeners();
    try {
      _piezas = await _repositorio.listar();
      _estado = _piezas.isEmpty ? EstadoCarga.vacio : EstadoCarga.datos;
    } on Failure catch (f) {
      _error = f;
      _estado = EstadoCarga.error;
    }
    notifyListeners();
  }
}
