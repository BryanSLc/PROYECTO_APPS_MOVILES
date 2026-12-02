import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/red.dart';

/// Servicio remoto de la tabla `piezas` (SDK de Supabase / PostgREST).
class PiezasService {
  PiezasService(this._cliente);

  final SupabaseClient _cliente;

  Future<List<Map<String, dynamic>>> listar() => _cliente
      .from('piezas')
      .select('id, nombre, intervalo_km, intervalo_meses')
      .order('id')
      .timeout(tiempoMaximoRed);
}
