import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Guarda la sesión de Supabase (access token y refresh token) en el
/// almacenamiento cifrado del sistema (Android Keystore) con flutter_secure_storage.
///
/// Por defecto supabase_flutter la guardaría en shared_preferences, que NO es seguro:
/// por eso se reemplaza aquí. Así la sesión se restaura al abrir la app sin exponer el token.
class SesionSeguraStorage extends LocalStorage {
  const SesionSeguraStorage(this._almacen);

  final FlutterSecureStorage _almacen;

  static const _clave = 'kilo_sesion_supabase';

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() => _almacen.containsKey(key: _clave);

  @override
  Future<String?> accessToken() => _almacen.read(key: _clave);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _almacen.write(key: _clave, value: persistSessionString);

  @override
  Future<void> removePersistedSession() => _almacen.delete(key: _clave);
}

/// Almacén temporal del flujo PKCE (código verificador), también cifrado.
class PkceSeguroStorage extends GotrueAsyncStorage {
  const PkceSeguroStorage(this._almacen);

  final FlutterSecureStorage _almacen;

  @override
  Future<String?> getItem({required String key}) => _almacen.read(key: key);

  @override
  Future<void> setItem({required String key, required String value}) =>
      _almacen.write(key: key, value: value);

  @override
  Future<void> removeItem({required String key}) => _almacen.delete(key: key);
}
