import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/sesion_view_model.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/sign_in_view_model.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/auth/presentation/sign_up_view_model.dart';
import '../../features/inicio/inicio_screen.dart';

/// Direcciones de las pantallas.
class Rutas {
  const Rutas._();

  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const inicio = '/';

  static const publicas = {signIn, signUp};
}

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

GoRouter crearRouter(SesionViewModel sesion) {
  return GoRouter(
    initialLocation: Rutas.inicio,
    // Cada vez que la sesión cambia, go_router vuelve a evaluar redirect.
    refreshListenable: sesion,
    redirect: (context, state) =>
        redireccionPorSesion(autenticado: sesion.autenticado, uri: state.uri),
    routes: [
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
      GoRoute(
        path: Rutas.inicio,
        builder: (context, state) => const InicioScreen(),
      ),
    ],
  );
}
