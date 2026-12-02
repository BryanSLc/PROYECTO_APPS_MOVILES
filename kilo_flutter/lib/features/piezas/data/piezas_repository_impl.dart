import '../../../core/errors/failure.dart';
import '../domain/pieza.dart';
import '../domain/piezas_repository.dart';
import 'piezas_service.dart';

class PiezasRepositoryImpl implements PiezasRepository {
  PiezasRepositoryImpl(this._servicio);

  final PiezasService _servicio;

  @override
  Future<List<Pieza>> listar() async {
    try {
      final filas = await _servicio.listar();
      return filas.map(piezaDesdeMapa).toList();
    } catch (e) {
      throw aFailure(e);
    }
  }
}

/// JSON de Supabase → entidad de dominio.
Pieza piezaDesdeMapa(Map<String, dynamic> m) => Pieza(
      id: (m['id'] as num).toInt(),
      nombre: m['nombre'] as String,
      intervaloKm: (m['intervalo_km'] as num).toInt(),
      intervaloMeses: (m['intervalo_meses'] as num?)?.toInt(),
    );
