import 'usuario.dart';

/// Contrato de autenticación. Los ViewModels solo conocen esta interfaz.
///
/// Todas las operaciones lanzan `Failure` (core/errors) cuando algo sale mal.
abstract interface class AuthRepository {
  /// Usuario de la sesión actual (restaurada al abrir la app), o null.
  Usuario? get usuarioActual;

  /// Emite cada vez que se inicia o se cierra la sesión.
  Stream<Usuario?> get cambiosDeSesion;

  Future<Usuario> iniciarSesion({required String email, required String password});

  /// Crea la cuenta. Devuelve null si el servicio pide confirmar el correo
  /// antes de abrir la sesión.
  Future<Usuario?> registrarse({
    required String nombre,
    required String email,
    required String password,
  });

  Future<void> cerrarSesion();
}
