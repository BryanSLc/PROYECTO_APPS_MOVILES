import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../domain/auth_repository.dart';

enum ResultadoRegistro { sesionAbierta, confirmarCorreo, error }

/// Estado y acciones de la pantalla Sign up.
class SignUpViewModel extends ChangeNotifier {
  SignUpViewModel(this._repositorio);

  final AuthRepository _repositorio;

  bool _cargando = false;
  String? _error;

  bool get cargando => _cargando;
  String? get error => _error;

  Future<ResultadoRegistro> registrarse({
    required String nombre,
    required String email,
    required String password,
  }) async {
    if (_cargando) return ResultadoRegistro.error;
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      final usuario = await _repositorio.registrarse(
        nombre: nombre,
        email: email,
        password: password,
      );
      return usuario == null
          ? ResultadoRegistro.confirmarCorreo
          : ResultadoRegistro.sesionAbierta;
    } on Failure catch (f) {
      _error = f.mensaje;
      return ResultadoRegistro.error;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }
}
