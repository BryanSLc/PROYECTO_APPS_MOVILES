import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/red.dart';

/// Servicio remoto de la tabla `vehiculos`.
/// El JWT de la sesión viaja en cada solicitud y RLS filtra por usuario:
/// cada uno solo ve sus vehículos. `user_id` lo pone la base (auth.uid()).
class VehiculosService {
  VehiculosService(this._cliente);

  final SupabaseClient _cliente;

  static const _columnas = 'id, nombre, placa, carroceria, km';

  SupabaseQueryBuilder get _tabla => _cliente.from('vehiculos');

  Future<List<Map<String, dynamic>>> listar() =>
      _tabla.select(_columnas).order('created_at').timeout(tiempoMaximoRed);

  Future<Map<String, dynamic>> obtener(int id) =>
      _tabla.select(_columnas).eq('id', id).single().timeout(tiempoMaximoRed);

  Future<Map<String, dynamic>> crear(Map<String, dynamic> datos) =>
      _tabla.insert(datos).select(_columnas).single().timeout(tiempoMaximoRed);

  Future<Map<String, dynamic>> actualizarKm(int id, int km) => _tabla
      .update({'km': km})
      .eq('id', id)
      .select(_columnas)
      .single()
      .timeout(tiempoMaximoRed);

  Future<void> eliminar(int id) => _tabla.delete().eq('id', id).timeout(tiempoMaximoRed);
}
