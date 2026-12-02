import 'package:flutter/material.dart';

import '../domain/preferencias_repository.dart';

/// Tema de la app (sistema, claro u oscuro), recordado entre sesiones.
class TemaViewModel extends ChangeNotifier {
  TemaViewModel(this._repositorio);

  final PreferenciasRepository _repositorio;

  ThemeMode _modo = ThemeMode.system;

  ThemeMode get modo => _modo;

  Future<void> cargar() async {
    try {
      _modo = await _repositorio.leerTema();
      notifyListeners();
    } catch (_) {
      // Si no se puede leer, se queda el tema del sistema.
    }
  }

  Future<void> cambiar(ThemeMode modo) async {
    if (modo == _modo) return;
    _modo = modo;
    notifyListeners();
    try {
      await _repositorio.guardarTema(modo);
    } catch (_) {
      // No es crítico: el tema funciona aunque no se haya guardado.
    }
  }
}
