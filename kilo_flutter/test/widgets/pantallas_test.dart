import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kilo_flutter/core/errors/failure.dart';
import 'package:kilo_flutter/core/theme/app_theme.dart';
import 'package:kilo_flutter/features/auth/domain/usuario.dart';
import 'package:kilo_flutter/features/inicio/inicio_screen.dart';
import 'package:kilo_flutter/features/inicio/inicio_view_model.dart';
import 'package:kilo_flutter/features/vehiculos/presentation/vehiculo_activo.dart';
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

  late VehiculoActivo activo;

  setUp(() {
    auth = MockAuthRepository();
    vehiculos = MockVehiculosRepository();
    piezas = MockPiezasRepository();
    mantenimientos = MockMantenimientosRepository();
    prefs = _MockPreferencias();
    activo = VehiculoActivo();
    when(() => auth.usuarioActual).thenReturn(null);
    when(() => auth.cambiosDeSesion).thenAnswer((_) => const Stream.empty());
    when(() => piezas.listar()).thenAnswer((_) async => const [aceite, llantas, bateria]);
    when(() => mantenimientos.listarTodos()).thenAnswer((_) async => []);
  });

  VehiculosViewModel nuevoVm() => VehiculosViewModel(
        vehiculos,
        ActualizarKilometraje(vehiculos),
        piezas: piezas,
        mantenimientos: mantenimientos,
        activo: activo,
      );

  /// Monta una pantalla con las dependencias que entrega Provider en la app real
  /// (y con el tema de Kilo, para revisar también su contraste).
  Widget montar(Widget pantalla, ChangeNotifier vm) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SesionViewModel(auth)),
          ChangeNotifierProvider(create: (_) => TemaViewModel(prefs)),
          ChangeNotifierProvider.value(value: activo),
          if (vm is VehiculosViewModel) ChangeNotifierProvider.value(value: vm),
          if (vm is DetalleVehiculoViewModel) ChangeNotifierProvider.value(value: vm),
          if (vm is InicioViewModel) ChangeNotifierProvider.value(value: vm),
        ],
        child: MaterialApp(theme: AppTheme.claro(), home: pantalla),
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
    final vm = nuevoVm();

    await tester.pumpWidget(montar(const VehiculosScreen(), vm));
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Mazda 3 2019'), findsOneWidget);
  });

  testWidgets('lista vacía invita a agregar un vehículo', (tester) async {
    when(() => vehiculos.listar()).thenAnswer((_) async => []);
    final vm = nuevoVm();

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
    final vm = nuevoVm();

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
    final vm = nuevoVm();
    final semantica = tester.ensureSemantics();

    await tester.pumpWidget(montar(const VehiculosScreen(), vm));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Agregar vehículo'), findsOneWidget);
    expect(find.bySemanticsLabel('Eliminar Mazda 3 2019'), findsOneWidget);
    // La tarjeta dice que es el vehículo de Inicio.
    expect(find.text('Vehículo activo'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantica.dispose();
  });

  testWidgets('Inicio cuenta las piezas por estado y abre la lista de cada estado',
      (tester) async {
    tamano(tester, const Size(400, 800));
    when(() => auth.usuarioActual)
        .thenReturn(const Usuario(id: 'u1', email: 'andrea@correo.com', nombre: 'Andrea'));
    when(() => vehiculos.listar()).thenAnswer((_) async => [mazda]);
    when(() => mantenimientos.listarPorVehiculo(1)).thenAnswer((_) async => [
          // Aceite cambiado hace 18 450 km (cada 10 000): vencido.
          cambio(id: 1, pieza: aceite, fecha: DateTime.now(), km: 50000),
          cambio(id: 2, pieza: llantas, fecha: DateTime.now(), km: 68000),
        ]);
    final vm = InicioViewModel(
      vehiculos: vehiculos,
      piezas: piezas,
      mantenimientos: mantenimientos,
      calcularEstado: const CalcularEstadoPiezas(),
      actualizarKilometraje: ActualizarKilometraje(vehiculos),
      activo: activo,
    );

    await tester.pumpWidget(montar(const InicioScreen(), vm));
    await tester.pumpAndSettle();

    expect(find.text('Hola, Andrea'), findsOneWidget);
    expect(find.text('Mazda 3 2019'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Vencidos: 1 pieza')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Sin datos: 1 pieza')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.bySemanticsLabel(RegExp('^Vencidos')));
    await tester.pumpAndSettle();
    expect(find.text('Vencidos (1)'), findsOneWidget);
    expect(find.text('Aceite del motor'), findsOneWidget);
  });
}
