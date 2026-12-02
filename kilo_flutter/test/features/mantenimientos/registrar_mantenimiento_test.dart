import 'package:flutter_test/flutter_test.dart';
import 'package:kilo_flutter/core/errors/failure.dart';
import 'package:kilo_flutter/features/mantenimientos/domain/mantenimiento.dart';
import 'package:kilo_flutter/features/mantenimientos/domain/registrar_mantenimiento.dart';
import 'package:mocktail/mocktail.dart';

import '../../dobles.dart';

void main() {
  late MockMantenimientosRepository repo;
  late RegistrarMantenimiento registrar;
  final hoy = DateTime(2026, 12, 1);

  setUpAll(registrarValoresDePrueba);

  setUp(() {
    repo = MockMantenimientosRepository();
    registrar = RegistrarMantenimiento(repo);
  });

  NuevoMantenimiento nuevo({DateTime? fecha, int km = 68000}) => NuevoMantenimiento(
        vehiculoId: mazda.id,
        piezaId: aceite.id,
        fecha: fecha ?? hoy,
        km: km,
      );

  test('rechaza una fecha futura', () {
    expect(
      () => registrar(mazda, nuevo(fecha: DateTime(2026, 12, 2)), hoy: hoy),
      throwsA(isA<Failure>().having((f) => f.mensaje, 'mensaje', contains('futura'))),
    );
    verifyNever(() => repo.registrar(any()));
  });

  test('rechaza un km mayor al actual del vehículo', () {
    expect(
      () => registrar(mazda, nuevo(km: mazda.km + 1), hoy: hoy),
      throwsA(isA<Failure>().having((f) => f.mensaje, 'mensaje', contains('Primero actualiza'))),
    );
    verifyNever(() => repo.registrar(any()));
  });

  test('si es válido lo envía al repositorio', () async {
    when(() => repo.registrar(any())).thenAnswer(
      (_) async => cambio(id: 9, pieza: aceite, fecha: hoy, km: 68000),
    );

    final m = await registrar(mazda, nuevo(), hoy: hoy);

    expect(m.id, 9);
    verify(() => repo.registrar(any())).called(1);
  });
}
