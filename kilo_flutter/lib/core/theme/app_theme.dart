import 'package:flutter/material.dart';

/// Colores de Kilo (el mismo morado de la app nativa).
class AppTheme {
  const AppTheme._();

  static const _semilla = Color(0xFF5B4BC4);

  static ThemeData claro() => _tema(Brightness.light);

  static ThemeData oscuro() => _tema(Brightness.dark);

  static ThemeData _tema(Brightness brillo) {
    final colores = ColorScheme.fromSeed(seedColor: _semilla, brightness: brillo);
    return ThemeData(
      colorScheme: colores,
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      cardTheme: const CardThemeData(margin: EdgeInsets.zero),
      // Tamaño de toque mínimo de 48 dp en botones e íconos (accesibilidad).
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}

/// Colores para el estado de cada pieza (contraste AA sobre fondo claro y oscuro).
class ColoresEstado {
  const ColoresEstado._();

  static const vencido = Color(0xFFC62828);
  static const proximo = Color(0xFFB26A00);
  static const alDia = Color(0xFF2E7D32);
  static const sinDatos = Color(0xFF616161);
}
