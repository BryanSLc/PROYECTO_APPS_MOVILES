import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository_impl.dart';
import 'features/auth/data/auth_service.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/ajustes/data/preferencias_repository_impl.dart';
import 'features/ajustes/domain/preferencias_repository.dart';
import 'features/ajustes/presentation/tema_view_model.dart';
import 'features/auth/presentation/sesion_view_model.dart';
import 'features/mantenimientos/data/mantenimientos_repository_impl.dart';
import 'features/mantenimientos/data/mantenimientos_service.dart';
import 'features/mantenimientos/domain/calcular_estado_piezas.dart';
import 'features/mantenimientos/domain/mantenimientos_repository.dart';
import 'features/mantenimientos/domain/registrar_mantenimiento.dart';
import 'features/piezas/data/piezas_repository_impl.dart';
import 'features/piezas/data/piezas_service.dart';
import 'features/piezas/domain/piezas_repository.dart';
import 'features/vehiculos/data/vehiculos_repository_impl.dart';
import 'features/vehiculos/data/vehiculos_service.dart';
import 'features/vehiculos/domain/actualizar_kilometraje.dart';
import 'features/vehiculos/domain/vehiculos_repository.dart';
import 'features/vehiculos/presentation/vehiculo_activo.dart';

/// Raíz de la app: aquí Provider entrega las dependencias
/// (servicio remoto → repositorio → ViewModel). Nadie las crea a mano en las vistas.
class KiloApp extends StatelessWidget {
  const KiloApp({super.key, required this.cliente});

  final SupabaseClient cliente;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ---- datos: servicios remotos
        Provider(create: (_) => AuthService(cliente)),
        Provider(create: (_) => PiezasService(cliente)),
        Provider(create: (_) => VehiculosService(cliente)),
        Provider(create: (_) => MantenimientosService(cliente)),
        // ---- datos: repositorios (se exponen por su contrato)
        Provider<AuthRepository>(create: (c) => AuthRepositoryImpl(c.read<AuthService>())),
        Provider<PiezasRepository>(create: (c) => PiezasRepositoryImpl(c.read<PiezasService>())),
        Provider<VehiculosRepository>(
          create: (c) => VehiculosRepositoryImpl(c.read<VehiculosService>()),
        ),
        Provider<MantenimientosRepository>(
          create: (c) => MantenimientosRepositoryImpl(c.read<MantenimientosService>()),
        ),
        // ---- dominio: casos de uso
        Provider(create: (c) => ActualizarKilometraje(c.read<VehiculosRepository>())),
        Provider(create: (c) => RegistrarMantenimiento(c.read<MantenimientosRepository>())),
        Provider(create: (_) => const CalcularEstadoPiezas()),
        // ---- presentación: estado global
        ChangeNotifierProvider(create: (c) => SesionViewModel(c.read<AuthRepository>())),
        // Vehículo que se muestra en Inicio (solo en memoria).
        ChangeNotifierProvider(create: (_) => VehiculoActivo()),
        // ---- preferencias no críticas (tema): shared_preferences
        Provider<PreferenciasRepository>(create: (_) => PreferenciasRepositoryImpl()),
        ChangeNotifierProvider(
          create: (c) => TemaViewModel(c.read<PreferenciasRepository>())..cargar(),
        ),
      ],
      child: const _AppConRouter(),
    );
  }
}

class _AppConRouter extends StatefulWidget {
  const _AppConRouter();

  @override
  State<_AppConRouter> createState() => _AppConRouterState();
}

class _AppConRouterState extends State<_AppConRouter> {
  late final GoRouter _router = crearRouter(context.read<SesionViewModel>());

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Kilo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro(),
      darkTheme: AppTheme.oscuro(),
      themeMode: context.watch<TemaViewModel>().modo,
      routerConfig: _router,
    );
  }
}
