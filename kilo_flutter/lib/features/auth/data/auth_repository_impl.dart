import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../domain/auth_repository.dart';
import '../domain/usuario.dart';
import 'auth_service.dart';

/// Implementación del repositorio con Supabase Auth (JWT).
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._servicio);

  final AuthService _servicio;

  @override
  Usuario? get usuarioActual => _aUsuario(_servicio.usuarioActual);

  @override
  Stream<Usuario?> get cambiosDeSesion =>
      _servicio.cambios.map((estado) => _aUsuario(estado.session?.user));

  @override
  Future<Usuario> iniciarSesion({required String email, required String password}) async {
    try {
      final respuesta = await _servicio.iniciarSesion(email.trim(), password);
      final usuario = _aUsuario(respuesta.user);
      if (usuario == null) throw const Failure('No se pudo iniciar sesión.');
      return usuario;
    } catch (e) {
      throw aFailure(e);
    }
  }

  @override
  Future<Usuario?> registrarse({
    required String nombre,
    required String email,
    required String password,
  }) async {
    try {
      final respuesta = await _servicio.registrarse(nombre.trim(), email.trim(), password);
      // Sin sesión = Supabase exige confirmar el correo antes de entrar.
      if (respuesta.session == null) return null;
      return _aUsuario(respuesta.user);
    } catch (e) {
      throw aFailure(e);
    }
  }

  @override
  Future<void> cerrarSesion() async {
    try {
      await _servicio.cerrarSesion();
    } catch (e) {
      throw aFailure(e);
    }
  }

  Usuario? _aUsuario(User? user) {
    if (user == null) return null;
    final email = user.email ?? '';
    final nombre = user.userMetadata?['nombre'] as String?;
    return Usuario(
      id: user.id,
      email: email,
      nombre: (nombre == null || nombre.isEmpty) ? email.split('@').first : nombre,
    );
  }
}
