import 'pieza.dart';

/// Contrato del catálogo de piezas. Es de solo lectura para los usuarios:
/// el catálogo lo administra el equipo en Supabase (ver supabase/schema.sql).
abstract interface class PiezasRepository {
  Future<List<Pieza>> listar();
}
