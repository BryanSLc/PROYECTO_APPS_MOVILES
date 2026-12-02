import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/ui/estado_carga.dart';
import '../../../core/utils/formato.dart';
import '../../piezas/domain/pieza.dart';
import '../../piezas/domain/piezas_repository.dart';
import '../../vehiculos/domain/vehiculo.dart';
import '../../vehiculos/domain/vehiculos_repository.dart';
import '../domain/mantenimiento.dart';
import '../domain/registrar_mantenimiento.dart';

/// Formulario "Registrar mantenimiento" (registro de la entidad transaccional).
class RegistrarMantenimientoViewModel extends ChangeNotifier {
  RegistrarMantenimientoViewModel({
    required this.vehiculoId,
    this.piezaIdInicial,
    required this._vehiculos,
    required this._piezas,
    required this._registrar,
  });

  final int vehiculoId;

  /// Pieza elegida al llegar (parámetro ?pieza= de la ruta).
  final int? piezaIdInicial;

  final VehiculosRepository _vehiculos;
  final PiezasRepository _piezas;
  final RegistrarMantenimiento _registrar;

  EstadoCarga _estado = EstadoCarga.cargando;
  Failure? _errorCarga;
  Vehiculo? _vehiculo;
  List<Pieza> _opciones = const [];
  Pieza? _pieza;
  DateTime _fecha = soloFecha(DateTime.now());
  bool _guardando = false;
  String? _error;

  EstadoCarga get estado => _estado;
  Failure? get errorCarga => _errorCarga;
  Vehiculo? get vehiculo => _vehiculo;
  List<Pieza> get opciones => _opciones;
  Pieza? get pieza => _pieza;
  DateTime get fecha => _fecha;
  bool get guardando => _guardando;
  String? get error => _error;

  /// Trae el vehículo (para su km actual) y el catálogo de piezas.
  Future<void> cargar() async {
    _estado = EstadoCarga.cargando;
    _errorCarga = null;
    notifyListeners();
    try {
      final vehiculoF = _vehiculos.obtener(vehiculoId);
      final piezasF = _piezas.listar();
      await Future.wait([vehiculoF, piezasF]);
      _vehiculo = await vehiculoF;
      _opciones = await piezasF;
      _pieza = _opciones.where((p) => p.id == piezaIdInicial).firstOrNull ?? _opciones.firstOrNull;
      _estado = _opciones.isEmpty ? EstadoCarga.vacio : EstadoCarga.datos;
    } on Failure catch (f) {
      _errorCarga = f;
      _estado = EstadoCarga.error;
    }
    notifyListeners();
  }

  void elegirPieza(Pieza p) {
    _pieza = p;
    _error = null;
    notifyListeners();
  }

  void elegirFecha(DateTime f) {
    _fecha = soloFecha(f);
    _error = null;
    notifyListeners();
  }

  /// Devuelve true si el servicio remoto guardó el registro.
  Future<bool> guardar({required int km, required String nota}) async {
    final vehiculo = _vehiculo;
    final pieza = _pieza;
    if (vehiculo == null || pieza == null || _guardando) return false;

    _guardando = true;
    _error = null;
    notifyListeners();
    try {
      await _registrar(
        vehiculo,
        NuevoMantenimiento(
          vehiculoId: vehiculo.id,
          piezaId: pieza.id,
          fecha: _fecha,
          km: km,
          nota: nota,
        ),
      );
      return true;
    } on Failure catch (f) {
      _error = f.mensaje;
      return false;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}
