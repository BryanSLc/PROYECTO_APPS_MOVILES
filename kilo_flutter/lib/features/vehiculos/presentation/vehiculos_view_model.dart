import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/ui/estado_carga.dart';
import '../../mantenimientos/domain/calcular_estado_piezas.dart';
import '../../mantenimientos/domain/estado_pieza.dart';
import '../../mantenimientos/domain/mantenimiento.dart';
import '../../mantenimientos/domain/mantenimientos_repository.dart';
import '../../piezas/domain/piezas_repository.dart';
import '../domain/actualizar_kilometraje.dart';
import '../domain/vehiculo.dart';
import '../domain/vehiculos_repository.dart';
import 'vehiculo_activo.dart';

/// Lista de vehículos del usuario (entidad maestra 2), con el estado de las
/// piezas de cada uno (los puntos de colores de la tarjeta, como en la app nativa).
/// No llama a Supabase: usa los repositorios y casos de uso que le entrega Provider.
class VehiculosViewModel extends ChangeNotifier {
  VehiculosViewModel(
    this._repositorio,
    this._actualizarKilometraje, {
    required this._piezas,
    required this._mantenimientos,
    this._calcularEstado = const CalcularEstadoPiezas(),
    VehiculoActivo? activo,
  }) : _activo = activo ?? VehiculoActivo() {
    _revisionVista = _activo.revision;
    _activoVisto = _activo.id;
    _activo.addListener(_alCambiarActivo);
  }

  final VehiculosRepository _repositorio;
  final ActualizarKilometraje _actualizarKilometraje;
  final PiezasRepository _piezas;
  final MantenimientosRepository _mantenimientos;
  final CalcularEstadoPiezas _calcularEstado;
  final VehiculoActivo _activo;

  late int _revisionVista;
  int? _activoVisto;

  EstadoCarga _estado = EstadoCarga.cargando;
  List<Vehiculo> _vehiculos = const [];
  Map<int, List<EstadoPieza>> _estadosPorVehiculo = const {};
  Failure? _error;
  bool _ocupado = false;

  EstadoCarga get estado => _estado;
  List<Vehiculo> get vehiculos => _vehiculos;
  Failure? get error => _error;

  /// true mientras se guarda un cambio (para desactivar botones).
  bool get ocupado => _ocupado;

  /// Id del vehículo que se ve en Inicio (el elegido o, si no hay, el primero).
  int? get activoId {
    final elegido = _activo.id;
    if (elegido != null && _vehiculos.any((v) => v.id == elegido)) return elegido;
    return _vehiculos.isEmpty ? null : _vehiculos.first.id;
  }

  /// Estado de cada pieza del vehículo (vacío si no se pudo calcular).
  List<EstadoPieza> estadosDe(Vehiculo v) => _estadosPorVehiculo[v.id] ?? const [];

  int vencidosDe(Vehiculo v) =>
      estadosDe(v).where((e) => e.situacion == Situacion.vencido).length;

  Future<void> cargar({bool mostrarCarga = true}) async {
    if (mostrarCarga) {
      _estado = EstadoCarga.cargando;
      _error = null;
      notifyListeners();
    }
    try {
      _vehiculos = await _repositorio.listar();
      _estadosPorVehiculo = await _calcularEstados();
      _estado = _vehiculos.isEmpty ? EstadoCarga.vacio : EstadoCarga.datos;
      _error = null;
    } on Failure catch (f) {
      _error = f;
      _estado = EstadoCarga.error;
    }
    notifyListeners();
  }

  /// Los puntos de estado son un extra: si esa consulta falla, la lista se
  /// muestra igual (sin puntos) en lugar de bloquear toda la pantalla.
  Future<Map<int, List<EstadoPieza>>> _calcularEstados() async {
    if (_vehiculos.isEmpty) return const {};
    try {
      final piezasF = _piezas.listar();
      final mantenimientosF = _mantenimientos.listarTodos();
      final piezas = await piezasF;
      final todos = await mantenimientosF;
      final porVehiculo = <int, List<Mantenimiento>>{};
      for (final m in todos) {
        porVehiculo.putIfAbsent(m.vehiculoId, () => []).add(m);
      }
      return {
        for (final v in _vehiculos)
          v.id: _calcularEstado(
            kmVehiculo: v.km,
            piezas: piezas,
            mantenimientos: porVehiculo[v.id] ?? const [],
          ),
      };
    } on Failure {
      return const {};
    }
  }

  /// El usuario tocó un vehículo: pasa a ser el de Inicio.
  void elegirActivo(Vehiculo v) => _activo.elegir(v.id);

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
      // Avisa a Inicio; esta lista ya está al día y no se vuelve a consultar.
      _revisionVista = _activo.revision + 1;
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
    if (_activo.revision != _revisionVista) {
      _revisionVista = _activo.revision;
      _activoVisto = _activo.id;
      cargar(mostrarCarga: false);
    } else if (_activo.id != _activoVisto) {
      // Solo cambió el vehículo de Inicio: se redibuja la etiqueta "Vehículo activo".
      _activoVisto = _activo.id;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _activo.removeListener(_alCambiarActivo);
    super.dispose();
  }
}
