import 'package:flutter_test/flutter_test.dart';
import 'package:kilo_flutter/core/errors/failure.dart';
import 'package:kilo_flutter/features/auth/domain/usuario.dart';
import 'package:kilo_flutter/features/auth/domain/validaciones.dart';
import 'package:kilo_flutter/features/auth/presentation/sign_in_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../dobles.dart';

void main() {
  late MockAuthRepository repo;
  late SignInViewModel vm;

  setUp(() {
    repo = MockAuthRepository();
    vm = SignInViewModel(repo);
  });

  test('inicia sesión y deja de cargar', () async {
    when(() => repo.iniciarSesion(email: 'ana@kilo.app', password: 'secreta1')).thenAnswer(
      (_) async => const Usuario(id: 'u1', email: 'ana@kilo.app', nombre: 'Ana'),
    );

    final ok = await vm.iniciarSesion('ana@kilo.app', 'secreta1');

    expect(ok, isTrue);
    expect(vm.cargando, isFalse);
    expect(vm.error, isNull);
  });

  test('muestra el mensaje del Failure si las credenciales son malas', () async {
    when(() => repo.iniciarSesion(email: any(named: 'email'), password: any(named: 'password')))
        .thenThrow(const Failure('Correo o contraseña incorrectos.'));

    final ok = await vm.iniciarSesion('ana@kilo.app', 'mala123');

    expect(ok, isFalse);
    expect(vm.error, 'Correo o contraseña incorrectos.');
    expect(vm.cargando, isFalse);
  });

  group('ValidacionesAuth', () {
    test('correo', () {
      expect(ValidacionesAuth.email(''), isNotNull);
      expect(ValidacionesAuth.email('sin-arroba'), isNotNull);
      expect(ValidacionesAuth.email('ana@kilo.app'), isNull);
    });

    test('contraseña de al menos 6 caracteres', () {
      expect(ValidacionesAuth.password('12345'), isNotNull);
      expect(ValidacionesAuth.password('123456'), isNull);
    });

    test('confirmación igual a la contraseña', () {
      expect(ValidacionesAuth.confirmacion('abc123', 'abc124'), isNotNull);
      expect(ValidacionesAuth.confirmacion('abc123', 'abc123'), isNull);
    });
  });
}
