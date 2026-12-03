import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/red.dart';

/// Servicio remoto de la tabla `mantenimientos`.
/// `piezas(nombre)` trae el nombre de la pieza relacionada en la misma consulta.
class MantenimientosService {
  MantenimientosService(this._cliente);

  final SupabaseClient _cliente;

  static const _columnas = 'id, vehiculo_id, pieza_id, fecha, km, nota, piezas(nombre)';

  SupabaseQueryBuilder get _tabla => _cliente.from('mantenimientos');

  Future<List<Map<String, dynamic>>> listarPorVehiculo(int vehiculoId) => _tabla
      .select(_columnas)
      .eq('vehiculo_id', vehiculoId)
      .order('fecha', ascending: false)
      .order('id', ascending: false)
      .timeout(tiempoMaximoRed);

  Future<List<Map<String, dynamic>>> listarTodos() => _tabla
      .select(_columnas)
      .order('fecha', ascending: false)
      .order('id', ascending: false)
      .timeout(tiempoMaximoRed);

  Future<Map<String, dynamic>> registrar(Map<String, dynamic> datos) =>
      _tabla.insert(datos).select(_columnas).single().timeout(tiempoMaximoRed);

  Future<void> eliminar(int id) => _tabla.delete().eq('id', id).timeout(tiempoMaximoRed);
}
