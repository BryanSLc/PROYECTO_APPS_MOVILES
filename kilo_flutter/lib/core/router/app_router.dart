import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/sesion_view_model.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/sign_in_view_model.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/auth/presentation/sign_up_view_model.dart';
import '../../features/ajustes/presentation/ajustes_screen.dart';
import '../../features/inicio/inicio_screen.dart';
import '../../features/inicio/inicio_shell.dart';
import '../../features/inicio/inicio_view_model.dart';
import '../../features/mantenimientos/domain/calcular_estado_piezas.dart';
import '../../features/mantenimientos/domain/mantenimientos_repository.dart';
import '../../features/mantenimientos/domain/registrar_mantenimiento.dart';
import '../../features/mantenimientos/presentation/detalle_vehiculo_screen.dart';
import '../../features/mantenimientos/presentation/detalle_vehiculo_view_model.dart';
import '../../features/mantenimientos/presentation/registrar_mantenimiento_screen.dart';
import '../../features/mantenimientos/presentation/registrar_mantenimiento_view_model.dart';
import '../../features/piezas/domain/piezas_repository.dart';
import '../../features/piezas/presentation/piezas_screen.dart';
import '../../features/piezas/presentation/piezas_view_model.dart';
import '../../features/vehiculos/domain/actualizar_kilometraje.dart';
import '../../features/vehiculos/domain/vehiculos_repository.dart';
import '../../features/vehiculos/presentation/nuevo_vehiculo_screen.dart';
import '../../features/vehiculos/presentation/nuevo_vehiculo_view_model.dart';
import '../../features/vehiculos/presentation/vehiculo_activo.dart';
import '../../features/vehiculos/presentation/vehiculos_screen.dart';
import '../../features/vehiculos/presentation/vehiculos_view_model.dart';
import 'rutas.dart';

export 'rutas.dart';

/// Decide a dónde ir según la sesión (función pura, fácil de probar):
///  - Sin sesión y en una ruta protegida → Sign in, recordando a dónde iba (?desde=).
///  - Con sesión y en Sign in / Sign up → a donde iba, o al inicio.
String? redireccionPorSesion({required bool autenticado, required Uri uri}) {
  final esPublica = Rutas.publicas.contains(uri.path);

  if (!autenticado && !esPublica) {
    return Uri(path: Rutas.signIn, queryParameters: {'desde': uri.toString()}).toString();
  }
  if (autenticado && esPublica) {
    final desde = uri.queryParameters['desde'];
    // Solo rutas internas: evita redirigir a direcciones externas.
    return (desde != null && desde.startsWith('/') && !desde.startsWith('//'))
        ? desde
        : Rutas.inicio;
  }
  return null;
}

final _navegadorRaiz = GlobalKey<NavigatorState>();

/// Lee el parámetro :id de la ruta.
int? _idDe(GoRouterState state) => int.tryParse(state.pathParameters['id'] ?? '');

GoRouter crearRouter(SesionViewModel sesion) {
  return GoRouter(
    navigatorKey: _navegadorRaiz,
    initialLocation: Rutas.inicio,
    // Cada vez que la sesión cambia, go_router vuelve a evaluar redirect.
    refreshListenable: sesion,
    redirect: (context, state) =>
        redireccionPorSesion(autenticado: sesion.autenticado, uri: state.uri),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => Rutas.inicio),
      GoRoute(
        path: Rutas.signIn,
        builder: (context, state) => ChangeNotifierProvider(
          create: (c) => SignInViewModel(c.read<AuthRepository>()),
          child: SignInScreen(mensaje: state.uri.queryParameters['mensaje']),
        ),
      ),
      GoRoute(
        path: Rutas.signUp,
        builder: (context, state) => ChangeNotifierProvider(
          create: (c) => SignUpViewModel(c.read<AuthRepository>()),
          child: const SignUpScreen(),
        ),
      ),
      // ---- rutas protegidas (requieren sesión)
      // Pantallas completas (encima de la barra de pestañas). Van antes de las
      // pestañas para que /vehiculos/nuevo y /vehiculos/:id se abran desde
      // cualquier pestaña (Inicio o Vehículos).
      GoRoute(
        path: Rutas.nuevoVehiculo,
        builder: (context, state) => ChangeNotifierProvider(
          create: (c) => NuevoVehiculoViewModel(c.read<VehiculosRepository>()),
          child: const NuevoVehiculoScreen(),
        ),
      ),
      GoRoute(
        path: '${Rutas.vehiculos}/:id',
        // Un id que no es número vuelve a la lista.
        redirect: (context, state) => _idDe(state) == null ? Rutas.vehiculos : null,
        builder: (context, state) => ChangeNotifierProvider(
          create: (c) => DetalleVehiculoViewModel(
            vehiculoId: _idDe(state)!,
            vehiculos: c.read<VehiculosRepository>(),
            piezas: c.read<PiezasRepository>(),
            mantenimientos: c.read<MantenimientosRepository>(),
            calcularEstado: c.read<CalcularEstadoPiezas>(),
            actualizarKilometraje: c.read<ActualizarKilometraje>(),
          ),
          child: const DetalleVehiculoScreen(),
        ),
        routes: [
          GoRoute(
            path: 'registrar',
            builder: (context, state) => ChangeNotifierProvider(
              create: (c) => RegistrarMantenimientoViewModel(
                vehiculoId: _idDe(state)!,
                piezaIdInicial: int.tryParse(state.uri.queryParameters['pieza'] ?? ''),
                vehiculos: c.read<VehiculosRepository>(),
                piezas: c.read<PiezasRepository>(),
                registrar: c.read<RegistrarMantenimiento>(),
              ),
              child: const RegistrarMantenimientoScreen(),
            ),
          ),
        ],
      ),
      // Pestañas, como en la app nativa: Inicio, Vehículos y Ajustes.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navegacion) => InicioShell(navegacion: navegacion),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Rutas.inicio,
              builder: (context, state) => ChangeNotifierProvider(
                create: (c) => InicioViewModel(
                  vehiculos: c.read<VehiculosRepository>(),
                  piezas: c.read<PiezasRepository>(),
                  mantenimientos: c.read<MantenimientosRepository>(),
                  calcularEstado: c.read<CalcularEstadoPiezas>(),
                  actualizarKilometraje: c.read<ActualizarKilometraje>(),
                  activo: c.read<VehiculoActivo>(),
                ),
                child: const InicioScreen(),
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Rutas.vehiculos,
              builder: (context, state) => ChangeNotifierProvider(
                create: (c) => VehiculosViewModel(
                  c.read<VehiculosRepository>(),
                  c.read<ActualizarKilometraje>(),
                  piezas: c.read<PiezasRepository>(),
                  mantenimientos: c.read<MantenimientosRepository>(),
                  calcularEstado: c.read<CalcularEstadoPiezas>(),
                  activo: c.read<VehiculoActivo>(),
                ),
                child: const VehiculosScreen(),
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Rutas.ajustes,
              builder: (context, state) => const AjustesScreen(),
              routes: [
                // Catálogo de piezas (entidad maestra 1): /ajustes/piezas
                GoRoute(
                  path: 'piezas',
                  builder: (context, state) => ChangeNotifierProvider(
                    create: (c) => PiezasViewModel(c.read<PiezasRepository>()),
                    child: const PiezasScreen(),
                  ),
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
}
