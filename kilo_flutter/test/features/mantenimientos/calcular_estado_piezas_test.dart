import 'package:flutter_test/flutter_test.dart';
import 'package:kilo_flutter/features/mantenimientos/domain/calcular_estado_piezas.dart';
import 'package:kilo_flutter/features/mantenimientos/domain/estado_pieza.dart';

import '../../dobles.dart';

void main() {
  const calcular = CalcularEstadoPiezas();
  final hoy = DateTime(2026, 12, 1);

  EstadoPieza estadoDe(int km, List<dynamic> cambios, {required String pieza}) => calcular(
        kmVehiculo: km,
        piezas: const [aceite, llantas, bateria],
        mantenimientos: cambios.cast(),
        hoy: hoy,
      ).firstWhere((e) => e.pieza.nombre == pieza);

  test('sin registros la pieza queda "Sin datos"', () {
    expect(estadoDe(68450, [], pieza: 'Batería').situacion, Situacion.sinDatos);
  });

  test('al 50 % del intervalo está al día', () {
    final e = estadoDe(
      65000,
      [cambio(id: 1, pieza: aceite, fecha: DateTime(2026, 11, 1), km: 60000)],
      pieza: 'Aceite del motor',
    );
    expect(e.situacion, Situacion.alDia);
    expect(e.kmMeta, 70000);
    expect(e.kmRestantes, 5000);
  });

  test('desde el 80 % por km pasa a "Próximo"', () {
    final e = estadoDe(
      68450,
      [cambio(id: 1, pieza: aceite, fecha: DateTime(2026, 11, 1), km: 60000)],
      pieza: 'Aceite del motor',
    );
    expect(e.situacion, Situacion.proximo);
  });

  test('vence por tiempo aunque tenga pocos km', () {
    final e = estadoDe(
      61000,
      [cambio(id: 1, pieza: aceite, fecha: DateTime(2026, 5, 20), km: 60000)],
      pieza: 'Aceite del motor',
    );
    expect(e.situacion, Situacion.vencido);
    expect(e.limitaPorTiempo, isTrue);
    expect(e.fechaLimite, DateTime(2026, 11, 20));
  });

  test('usa el cambio más reciente por fecha', () {
    final e = estadoDe(
      68450,
      [
        cambio(id: 1, pieza: llantas, fecha: DateTime(2024, 1, 1), km: 10000),
        cambio(id: 2, pieza: llantas, fecha: DateTime(2025, 6, 15), km: 48000),
      ],
      pieza: 'Llantas',
    );
    expect(e.ultimo!.id, 2);
    expect(e.situacion, Situacion.alDia);
  });

  test('ordena primero lo más urgente', () {
    final estados = calcular(
      kmVehiculo: 68450,
      piezas: const [aceite, llantas, bateria],
      mantenimientos: [
        cambio(id: 1, pieza: aceite, fecha: DateTime(2026, 5, 20), km: 60000),
        cambio(id: 2, pieza: llantas, fecha: DateTime(2025, 6, 15), km: 48000),
      ],
      hoy: hoy,
    );
    expect(estados.first.situacion, Situacion.vencido);
    expect(estados.last.situacion, Situacion.sinDatos);
  });

  test('sumarMeses no desborda el día', () {
    expect(sumarMeses(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
    expect(sumarMeses(DateTime(2026, 8, 15), 6), DateTime(2027, 2, 15));
  });
}
