// Dobles de prueba (mocktail) compartidos por las pruebas.
// Ninguna prueba necesita Supabase ni internet.
import 'package:kilo_flutter/features/auth/domain/auth_repository.dart';
import 'package:kilo_flutter/features/mantenimientos/domain/mantenimiento.dart';
import 'package:kilo_flutter/features/mantenimientos/domain/mantenimientos_repository.dart';
import 'package:kilo_flutter/features/piezas/domain/pieza.dart';
import 'package:kilo_flutter/features/piezas/domain/piezas_repository.dart';
import 'package:kilo_flutter/features/vehiculos/domain/vehiculo.dart';
import 'package:kilo_flutter/features/vehiculos/domain/vehiculos_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockVehiculosRepository extends Mock implements VehiculosRepository {}

class MockPiezasRepository extends Mock implements PiezasRepository {}

class MockMantenimientosRepository extends Mock implements MantenimientosRepository {}

const mazda = Vehiculo(id: 1, nombre: 'Mazda 3 2019', placa: 'PBX-482', carroceria: 'Sedán', km: 68450);

const aceite = Pieza(id: 1, nombre: 'Aceite del motor', intervaloKm: 10000, intervaloMeses: 6);
const llantas = Pieza(id: 3, nombre: 'Llantas', intervaloKm: 40000, intervaloMeses: 36);
const bateria = Pieza(id: 5, nombre: 'Batería', intervaloKm: 60000);

Mantenimiento cambio({
  required int id,
  required Pieza pieza,
  required DateTime fecha,
  required int km,
}) =>
    Mantenimiento(
      id: id,
      vehiculoId: mazda.id,
      piezaId: pieza.id,
      piezaNombre: pieza.nombre,
      fecha: fecha,
      km: km,
      nota: '',
    );

void registrarValoresDePrueba() {
  registerFallbackValue(
    NuevoMantenimiento(vehiculoId: 1, piezaId: 1, fecha: DateTime(2026), km: 0),
  );
}
