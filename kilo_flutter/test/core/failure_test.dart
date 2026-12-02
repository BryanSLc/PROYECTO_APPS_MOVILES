import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kilo_flutter/core/errors/failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('un fallo de red se marca como sin conexión', () {
    final f = aFailure(const SocketException('sin red'));
    expect(f.sinConexion, isTrue);
  });

  test('credenciales inválidas se traducen al español', () {
    final f = aFailure(const AuthException('Invalid login', code: 'invalid_credentials'));
    expect(f.mensaje, 'Correo o contraseña incorrectos.');
    expect(f.sinConexion, isFalse);
  });

  test('una placa repetida (23505) se explica al usuario', () {
    final f = aFailure(const PostgrestException(message: 'duplicate', code: '23505'));
    expect(f.mensaje, 'Ya existe un registro con esos datos.');
  });
}
