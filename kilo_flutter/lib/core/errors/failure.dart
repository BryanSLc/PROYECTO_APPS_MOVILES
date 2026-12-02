import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Error ya traducido para mostrarlo al usuario.
///
/// Los repositorios convierten cualquier excepción del servicio remoto en un
/// [Failure]; así los ViewModels y las vistas nunca dependen de Supabase.
class Failure implements Exception {
  const Failure(this.mensaje, {this.sinConexion = false});

  final String mensaje;

  /// true cuando el fallo fue de red: la vista ofrece "Reintentar".
  final bool sinConexion;

  @override
  String toString() => mensaje;
}

const _mensajeSinConexion =
    'No hay conexión con el servidor. Revisa tu internet e inténtalo de nuevo.';

/// Convierte cualquier error en un [Failure] con un mensaje en español.
Failure aFailure(Object error) {
  if (error is Failure) return error;

  if (error is SocketException ||
      error is TimeoutException ||
      error is http.ClientException ||
      error is AuthRetryableFetchException) {
    return const Failure(_mensajeSinConexion, sinConexion: true);
  }

  if (error is AuthException) return Failure(_mensajeAuth(error));

  if (error is PostgrestException) return Failure(_mensajePostgrest(error));

  return const Failure('Ocurrió un error inesperado. Inténtalo de nuevo.');
}

String _mensajeAuth(AuthException e) {
  switch (e.code) {
    case 'invalid_credentials':
      return 'Correo o contraseña incorrectos.';
    case 'user_already_exists':
    case 'email_exists':
      return 'Ya existe una cuenta con ese correo.';
    case 'weak_password':
      return 'La contraseña es muy débil (mínimo 6 caracteres).';
    case 'email_not_confirmed':
      return 'Confirma tu correo antes de iniciar sesión.';
    case 'over_email_send_rate_limit':
    case 'over_request_rate_limit':
      return 'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
  }
  if (e.statusCode == '401' || e.statusCode == '403') {
    return 'Tu sesión expiró. Vuelve a iniciar sesión.';
  }
  return e.message;
}

String _mensajePostgrest(PostgrestException e) {
  switch (e.code) {
    case '23505':
      return 'Ya existe un registro con esos datos.';
    case '23514':
      return 'Algún dato no es válido.';
    case '23503':
      return 'El registro relacionado ya no existe.';
    case '42501':
      return 'No tienes permiso para esta operación.';
    case 'PGRST301':
    case 'PGRST303':
      return 'Tu sesión expiró. Vuelve a iniciar sesión.';
  }
  return 'El servidor respondió con un error (${e.code ?? 'desconocido'}).';
}
