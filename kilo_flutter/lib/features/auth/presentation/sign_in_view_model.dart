import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../domain/auth_repository.dart';

/// Estado y acciones de la pantalla Sign in.
class SignInViewModel extends ChangeNotifier {
  SignInViewModel(this._repositorio);

  final AuthRepository _repositorio;

  bool _cargando = false;
  String? _error;

  bool get cargando => _cargando;
  String? get error => _error;

  /// Devuelve true si la sesión quedó abierta (el router navega solo).
  Future<bool> iniciarSesion(String email, String password) async {
    if (_cargando) return false;
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      await _repositorio.iniciarSesion(email: email, password: password);
      return true;
    } on Failure catch (f) {
      _error = f.mensaje;
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }
}
