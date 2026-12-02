import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/ui/estado_carga.dart';
import '../../piezas/domain/pieza.dart';
import '../../piezas/domain/piezas_repository.dart';
import '../../vehiculos/domain/actualizar_kilometraje.dart';
import '../../vehiculos/domain/vehiculo.dart';
import '../../vehiculos/domain/vehiculos_repository.dart';
import '../domain/calcular_estado_piezas.dart';
import '../domain/estado_pieza.dart';
import '../domain/mantenimiento.dart';
import '../domain/mantenimientos_repository.dart';

/// Detalle de un vehículo: estado de cada pieza e historial de mantenimientos.
/// Todo se consulta al servicio remoto cada vez (no hay datos guardados sin conexión).
class DetalleVehiculoViewModel extends ChangeNotifier {
  DetalleVehiculoViewModel({
    required this.vehiculoId,
    required this._vehiculos,
    required this._piezas,
    required this._mantenimientos,
    required this._calcularEstado,
    required this._actualizarKilometraje,
  });

  final int vehiculoId;
  final VehiculosRepository _vehiculos;
  final PiezasRepository _piezas;
  final MantenimientosRepository _mantenimientos;
  final CalcularEstadoPiezas _calcularEstado;
  final ActualizarKilometraje _actualizarKilometraje;

  EstadoCarga _estado = EstadoCarga.cargando;
  Failure? _error;
  Vehiculo? _vehiculo;
  List<EstadoPieza> _estados = const [];
  List<Mantenimiento> _historial = const [];
  bool _ocupado = false;

  EstadoCarga get estado => _estado;
  Failure? get error => _error;
  Vehiculo? get vehiculo => _vehiculo;
  List<EstadoPieza> get estados => _estados;
  List<Mantenimiento> get historial => _historial;
  bool get ocupado => _ocupado;

  /// Cuántas piezas hay en cada situación (para el resumen).
  Map<Situacion, int> get resumen => {
        for (final s in Situacion.values) s: _estados.where((e) => e.situacion == s).length,
      };

  Future<void> cargar({bool mostrarCarga = true}) async {
    if (mostrarCarga) {
      _estado = EstadoCarga.cargando;
      _error = null;
      notifyListeners();
    }
    try {
      // Las tres consultas van en paralelo.
      final vehiculoF = _vehiculos.obtener(vehiculoId);
      final piezasF = _piezas.listar();
      final historialF = _mantenimientos.listarPorVehiculo(vehiculoId);
      await Future.wait([vehiculoF, piezasF, historialF]);

      final vehiculo = await vehiculoF;
      final List<Pieza> piezas = await piezasF;
      _historial = await historialF;
      _vehiculo = vehiculo;
      _estados = _calcularEstado(
        kmVehiculo: vehiculo.km,
        piezas: piezas,
        mantenimientos: _historial,
      );
      _estado = EstadoCarga.datos;
      _error = null;
    } on Failure catch (f) {
      _error = f;
      _estado = EstadoCarga.error;
    }
    notifyListeners();
  }

  Future<String?> actualizarKm(int nuevoKm) {
    final v = _vehiculo;
    if (v == null) return Future.value('El vehículo no está cargado.');
    return _operar(() => _actualizarKilometraje(v, nuevoKm));
  }

  Future<String?> eliminarRegistro(Mantenimiento m) =>
      _operar(() => _mantenimientos.eliminar(m.id));

  Future<String?> _operar(Future<void> Function() accion) async {
    _ocupado = true;
    notifyListeners();
    try {
      await accion();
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
