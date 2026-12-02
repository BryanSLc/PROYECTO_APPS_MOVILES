import 'package:flutter/material.dart';

/// Preferencias NO críticas del usuario (solo el tema visual).
/// Nunca se guardan aquí datos de negocio ni tokens.
abstract interface class PreferenciasRepository {
  Future<ThemeMode> leerTema();

  Future<void> guardarTema(ThemeMode modo);
}
