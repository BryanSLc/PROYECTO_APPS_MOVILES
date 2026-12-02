import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/preferencias_repository.dart';

/// shared_preferences solo guarda el tema elegido (preferencia no crítica).
class PreferenciasRepositoryImpl implements PreferenciasRepository {
  PreferenciasRepositoryImpl([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const _claveTema = 'tema';

  @override
  Future<ThemeMode> leerTema() async {
    final guardado = await _prefs.getString(_claveTema);
    return ThemeMode.values.firstWhere(
      (m) => m.name == guardado,
      orElse: () => ThemeMode.system,
    );
  }

  @override
  Future<void> guardarTema(ThemeMode modo) => _prefs.setString(_claveTema, modo.name);
}
