import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../domain/auth_repository.dart';
import '../domain/usuario.dart';

/// Estado global de la sesión. go_router lo escucha (refreshListenable) para
/// proteger las rutas: si no hay usuario, todo redirige a Sign in.
class SesionViewModel extends ChangeNotifier {
  SesionViewModel(this._repositorio) : _usuario = _repositorio.usuarioActual {
    _suscripcion = _repositorio.cambiosDeSesion.listen(
      (usuario) {
        if (usuario?.id == _usuario?.id) return;
        _usuario = usuario;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  final AuthRepository _repositorio;
  late final StreamSubscription<Usuario?> _suscripcion;

  Usuario? _usuario;
  bool _cerrando = false;

  Usuario? get usuario => _usuario;
  bool get autenticado => _usuario != null;
  bool get cerrando => _cerrando;

  /// Cierra la sesión. Devuelve el mensaje de error, o null si salió bien.
  Future<String?> cerrarSesion() async {
    _cerrando = true;
    notifyListeners();
    try {
      await _repositorio.cerrarSesion();
      _usuario = null;
      return null;
    } on Failure catch (f) {
      return f.mensaje;
    } finally {
      _cerrando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _suscripcion.cancel();
    super.dispose();
  }
}
