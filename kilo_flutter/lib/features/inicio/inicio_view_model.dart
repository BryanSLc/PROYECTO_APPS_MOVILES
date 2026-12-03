import 'package:flutter/foundation.dart';

import '../../core/errors/failure.dart';
import '../../core/ui/estado_carga.dart';
import '../mantenimientos/domain/calcular_estado_piezas.dart';
import '../mantenimientos/domain/estado_pieza.dart';
import '../mantenimientos/domain/mantenimientos_repository.dart';
import '../piezas/domain/piezas_repository.dart';
import '../vehiculos/domain/actualizar_kilometraje.dart';
import '../vehiculos/domain/vehiculo.dart';
import '../vehiculos/domain/vehiculos_repository.dart';
import '../vehiculos/presentation/vehiculo_activo.dart';

/// Inicio ("Tu vehículo"), como en la app nativa: el vehículo activo, su
/// kilometraje y cuántas piezas hay en cada estado (vencido, próximo, al día,
/// sin datos). Todo se consulta al servicio remoto cada vez.
class InicioViewModel extends ChangeNotifier {
  InicioViewModel({
    required this._vehiculos,
    required this._piezas,
    required this._mantenimientos,
    required this._calcularEstado,
    required this._actualizarKilometraje,
    required this._activo,
  }) {
    _revisionVista = _activo.revision;
    _activo.addListener(_alCambiarActivo);
  }

  final VehiculosRepository _vehiculos;
  final PiezasRepository _piezas;
  final MantenimientosRepository _mantenimientos;
  final CalcularEstadoPiezas _calcularEstado;
  final ActualizarKilometraje _actualizarKilometraje;
  final VehiculoActivo _activo;

  late int _revisionVista;

  EstadoCarga _estado = EstadoCarga.cargando;
  Failure? _error;
  List<Vehiculo> _todos = const [];
  Vehiculo? _vehiculo;
  List<EstadoPieza> _estados = const [];
  bool _ocupado = false;

  EstadoCarga get estado => _estado;
  Failure? get error => _error;

  /// Todos los vehículos (para "Cambiar").
  List<Vehiculo> get vehiculos => _todos;

  /// Vehículo que se muestra.
  Vehiculo? get vehiculo => _vehiculo;
  List<EstadoPieza> get estados => _estados;
  bool get ocupado => _ocupado;

  List<EstadoPieza> piezasEn(Situacion s) => _estados.where((e) => e.situacion == s).toList();

  Future<void> cargar({bool mostrarCarga = true}) async {
    if (mostrarCarga) {
      _estado = EstadoCarga.cargando;
      _error = null;
      notifyListeners();
    }
    try {
      _todos = await _vehiculos.listar();
      if (_todos.isEmpty) {
        _vehiculo = null;
        _estados = const [];
        _activo.fijarSinAvisar(null);
        _estado = EstadoCarga.vacio;
      } else {
        final elegido = _todos.where((v) => v.id == _activo.id);
        final vehiculo = elegido.isNotEmpty ? elegido.first : _todos.first;
        _activo.fijarSinAvisar(vehiculo.id);

        final piezasF = _piezas.listar();
        final historialF = _mantenimientos.listarPorVehiculo(vehiculo.id);
        final piezas = await piezasF;
        final historial = await historialF;

        _vehiculo = vehiculo;
        _estados = _calcularEstado(
          kmVehiculo: vehiculo.km,
          piezas: piezas,
          mantenimientos: historial,
        );
        _estado = EstadoCarga.datos;
      }
      _error = null;
    } on Failure catch (f) {
      _error = f;
      _estado = EstadoCarga.error;
    }
    notifyListeners();
  }

  /// "Cambiar": muestra otro vehículo en Inicio.
  void cambiarA(Vehiculo v) => _activo.elegir(v.id);

  /// Devuelve el mensaje de error o null si se guardó.
  Future<String?> actualizarKm(int nuevoKm) async {
    final v = _vehiculo;
    if (v == null) return 'No hay un vehículo seleccionado.';
    _ocupado = true;
    notifyListeners();
    try {
      await _actualizarKilometraje(v, nuevoKm);
      // Avisa a "Mis vehículos" y vuelve a consultar aquí.
      _activo.avisarCambios();
      return null;
    } on Failure catch (f) {
      return f.mensaje;
    } finally {
      _ocupado = false;
      notifyListeners();
    }
  }

  void _alCambiarActivo() {
    final cambioDeDatos = _activo.revision != _revisionVista;
    _revisionVista = _activo.revision;
    final cambioDeVehiculo = _activo.id != _vehiculo?.id;
    if (cambioDeDatos || cambioDeVehiculo) {
      // Otro vehículo: se muestra la carga. Mismo vehículo: se refresca sin parpadeo.
      cargar(mostrarCarga: cambioDeVehiculo && !cambioDeDatos);
    }
  }

  @override
  void dispose() {
    _activo.removeListener(_alCambiarActivo);
    super.dispose();
  }
}
