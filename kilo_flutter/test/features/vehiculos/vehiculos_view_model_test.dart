import 'package:flutter_test/flutter_test.dart';
import 'package:kilo_flutter/core/errors/failure.dart';
import 'package:kilo_flutter/core/ui/estado_carga.dart';
import 'package:kilo_flutter/features/vehiculos/domain/actualizar_kilometraje.dart';
import 'package:kilo_flutter/features/vehiculos/presentation/vehiculos_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../dobles.dart';

void main() {
  late MockVehiculosRepository repo;
  late MockPiezasRepository piezas;
  late MockMantenimientosRepository mantenimientos;
  late VehiculosViewModel vm;

  setUp(() {
    repo = MockVehiculosRepository();
    piezas = MockPiezasRepository();
    mantenimientos = MockMantenimientosRepository();
    when(() => piezas.listar()).thenAnswer((_) async => const [aceite, llantas]);
    when(() => mantenimientos.listarTodos()).thenAnswer((_) async => []);
    vm = VehiculosViewModel(
      repo,
      ActualizarKilometraje(repo),
      piezas: piezas,
      mantenimientos: mantenimientos,
    );
  });

  test('con vehículos queda en estado datos', () async {
    when(() => repo.listar()).thenAnswer((_) async => [mazda]);
    await vm.cargar();
    expect(vm.estado, EstadoCarga.datos);
    expect(vm.vehiculos, hasLength(1));
    // Sin mantenimientos, cada pieza del catálogo queda "sin datos".
    expect(vm.estadosDe(mazda), hasLength(2));
    expect(vm.vencidosDe(mazda), 0);
    expect(vm.activoId, mazda.id);
  });

  test('sin vehículos queda en estado vacío', () async {
    when(() => repo.listar()).thenAnswer((_) async => []);
    await vm.cargar();
    expect(vm.estado, EstadoCarga.vacio);
  });

  test('sin conexión queda en error y se puede reintentar', () async {
    when(() => repo.listar()).thenThrow(const Failure('Sin red', sinConexion: true));
    await vm.cargar();
    expect(vm.estado, EstadoCarga.error);
    expect(vm.error!.sinConexion, isTrue);

    // Reintento con la red de vuelta.
    when(() => repo.listar()).thenAnswer((_) async => [mazda]);
    await vm.cargar();
    expect(vm.estado, EstadoCarga.datos);
  });

  test('no deja bajar el kilometraje y no llama al servicio', () async {
    final error = await vm.actualizarKm(mazda, mazda.km - 1);
    expect(error, contains('No puede ser menor'));
    verifyNever(() => repo.actualizarKm(any(), any()));
  });

  test('actualiza el km y vuelve a consultar la lista', () async {
    when(() => repo.actualizarKm(1, 70000)).thenAnswer((_) async => mazda);
    when(() => repo.listar()).thenAnswer((_) async => [mazda]);

    final error = await vm.actualizarKm(mazda, 70000);

    expect(error, isNull);
    verify(() => repo.actualizarKm(1, 70000)).called(1);
    verify(() => repo.listar()).called(1);
  });
}
