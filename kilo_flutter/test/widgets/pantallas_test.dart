import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kilo_flutter/core/errors/failure.dart';
import 'package:kilo_flutter/features/ajustes/domain/preferencias_repository.dart';
import 'package:kilo_flutter/features/ajustes/presentation/tema_view_model.dart';
import 'package:kilo_flutter/features/auth/presentation/sesion_view_model.dart';
import 'package:kilo_flutter/features/mantenimientos/domain/calcular_estado_piezas.dart';
import 'package:kilo_flutter/features/mantenimientos/presentation/detalle_vehiculo_screen.dart';
import 'package:kilo_flutter/features/mantenimientos/presentation/detalle_vehiculo_view_model.dart';
import 'package:kilo_flutter/features/vehiculos/domain/actualizar_kilometraje.dart';
import 'package:kilo_flutter/features/vehiculos/domain/vehiculo.dart';
import 'package:kilo_flutter/features/vehiculos/presentation/vehiculos_screen.dart';
import 'package:kilo_flutter/features/vehiculos/presentation/vehiculos_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import '../dobles.dart';

class _MockPreferencias extends Mock implements PreferenciasRepository {}

void main() {
  late MockAuthRepository auth;
  late MockVehiculosRepository vehiculos;
  late MockPiezasRepository piezas;
  late MockMantenimientosRepository mantenimientos;
  late _MockPreferencias prefs;

  setUp(() {
    auth = MockAuthRepository();
    vehiculos = MockVehiculosRepository();
    piezas = MockPiezasRepository();
    mantenimientos = MockMantenimientosRepository();
    prefs = _MockPreferencias();
    when(() => auth.usuarioActual).thenReturn(null);
    when(() => auth.cambiosDeSesion).thenAnswer((_) => const Stream.empty());
  });

  /// Monta una pantalla con las dependencias que entrega Provider en la app real.
  Widget montar(Widget pantalla, ChangeNotifier vm) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SesionViewModel(auth)),
          ChangeNotifierProvider(create: (_) => TemaViewModel(prefs)),
          if (vm is VehiculosViewModel) ChangeNotifierProvider.value(value: vm),
          if (vm is DetalleVehiculoViewModel) ChangeNotifierProvider.value(value: vm),
        ],
        child: MaterialApp(home: pantalla),
      );

  void tamano(WidgetTester tester, Size s) {
    tester.view.physicalSize = s;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('error de red muestra "Reintentar" y al tocarlo vuelve a consultar', (tester) async {
    var intentos = 0;
    when(() => vehiculos.listar()).thenAnswer((_) async {
      intentos++;
      if (intentos == 1) throw const Failure('Sin conexión', sinConexion: true);
      return [mazda];
    });
    final vm = VehiculosViewModel(vehiculos, ActualizarKilometraje(vehiculos));

    await tester.pumpWidget(montar(const VehiculosScreen(), vm));
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Mazda 3 2019'), findsOneWidget);
  });

  testWidgets('lista vacía invita a agregar un vehículo', (tester) async {
    when(() => vehiculos.listar()).thenAnswer((_) async => []);
    final vm = VehiculosViewModel(vehiculos, ActualizarKilometraje(vehiculos));

    await tester.pumpWidget(montar(const VehiculosScreen(), vm));
    await tester.pumpAndSettle();

    expect(find.text('Aún no tienes vehículos'), findsOneWidget);
  });

  testWidgets('en pantalla ancha los vehículos se muestran en columnas sin desbordes',
      (tester) async {
    tamano(tester, const Size(1280, 800));
    when(() => vehiculos.listar()).thenAnswer((_) async => [
          for (var i = 1; i <= 5; i++)
            Vehiculo(id: i, nombre: 'Vehículo $i', placa: 'ABC-00$i', carroceria: 'SUV', km: 1000 * i),
        ]);
    final vm = VehiculosViewModel(vehiculos, ActualizarKilometraje(vehiculos));

    await tester.pumpWidget(montar(const VehiculosScreen(), vm));
    await tester.pumpAndSettle();

    final uno = tester.getTopLeft(find.text('Vehículo 1'));
    final dos = tester.getTopLeft(find.text('Vehículo 2'));
    expect(dos.dy, uno.dy, reason: 'los dos primeros van en la misma fila');
    expect(tester.takeException(), isNull);
  });

  for (final s in const [Size(400, 800), Size(800, 400), Size(1280, 800)]) {
    testWidgets('detalle del vehículo sin desbordes en ${s.width.toInt()}x${s.height.toInt()}',
        (tester) async {
      tamano(tester, s);
      when(() => vehiculos.obtener(1)).thenAnswer((_) async => mazda);
      when(() => piezas.listar()).thenAnswer((_) async => const [aceite, llantas, bateria]);
      when(() => mantenimientos.listarPorVehiculo(1)).thenAnswer((_) async => [
            cambio(id: 1, pieza: aceite, fecha: DateTime(2026, 5, 20), km: 60000),
            cambio(id: 2, pieza: llantas, fecha: DateTime(2025, 6, 15), km: 48000),
          ]);
      final vm = DetalleVehiculoViewModel(
        vehiculoId: 1,
        vehiculos: vehiculos,
        piezas: piezas,
        mantenimientos: mantenimientos,
        calcularEstado: const CalcularEstadoPiezas(),
        actualizarKilometraje: ActualizarKilometraje(vehiculos),
      );

      await tester.pumpWidget(montar(const DetalleVehiculoScreen(), vm));
      await tester.pumpAndSettle();

      expect(find.text('Estado de las piezas'), findsOneWidget);
      // En pantallas angostas el historial está más abajo: se desplaza hasta verlo.
      await tester.scrollUntilVisible(
        find.text('Historial'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Historial'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('los botones de íconos tienen etiqueta para lectores de pantalla', (tester) async {
    when(() => vehiculos.listar()).thenAnswer((_) async => [mazda]);
    final vm = VehiculosViewModel(vehiculos, ActualizarKilometraje(vehiculos));
    final semantica = tester.ensureSemantics();

    await tester.pumpWidget(montar(const VehiculosScreen(), vm));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Cerrar sesión'), findsOneWidget);
    expect(find.byTooltip('Cambiar tema'), findsOneWidget);
    expect(find.byTooltip('Acciones de Mazda 3 2019'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantica.dispose();
  });
}
