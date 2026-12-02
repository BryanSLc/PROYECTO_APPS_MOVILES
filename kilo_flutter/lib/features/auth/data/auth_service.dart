import 'package:supabase_flutter/supabase_flutter.dart';

/// Servicio remoto de autenticación: única clase que habla con Supabase Auth.
class AuthService {
  AuthService(this._cliente);

  final SupabaseClient _cliente;

  GoTrueClient get _auth => _cliente.auth;

  User? get usuarioActual => _auth.currentUser;

  Stream<AuthState> get cambios => _auth.onAuthStateChange;

  Future<AuthResponse> iniciarSesion(String email, String password) =>
      _auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> registrarse(String nombre, String email, String password) =>
      _auth.signUp(email: email, password: password, data: {'nombre': nombre});

  Future<void> cerrarSesion() => _auth.signOut();
}
