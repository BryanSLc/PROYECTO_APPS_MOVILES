import 'package:flutter_test/flutter_test.dart';
import 'package:kilo_flutter/core/router/app_router.dart';

void main() {
  group('redireccionPorSesion', () {
    test('sin sesión, una ruta protegida va a Sign in recordando a dónde iba', () {
      final destino = redireccionPorSesion(autenticado: false, uri: Uri.parse('/vehiculos/7'));
      expect(destino, '/sign-in?desde=%2Fvehiculos%2F7');
    });

    test('sin sesión, Sign up no se redirige', () {
      expect(redireccionPorSesion(autenticado: false, uri: Uri.parse('/sign-up')), isNull);
    });

    test('con sesión, Sign in lleva a donde iba', () {
      final destino = redireccionPorSesion(
        autenticado: true,
        uri: Uri.parse('/sign-in?desde=%2Fvehiculos%2F7'),
      );
      expect(destino, '/vehiculos/7');
    });

    test('con sesión, un "desde" externo se ignora', () {
      final destino = redireccionPorSesion(
        autenticado: true,
        uri: Uri.parse('/sign-in?desde=//sitio-malo.com'),
      );
      expect(destino, Rutas.inicio);
    });

    test('con sesión, una ruta protegida no se redirige', () {
      expect(redireccionPorSesion(autenticado: true, uri: Uri.parse('/piezas')), isNull);
    });
  });
}
