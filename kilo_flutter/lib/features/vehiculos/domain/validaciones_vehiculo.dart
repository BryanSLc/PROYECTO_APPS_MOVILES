/// Validaciones del formulario de vehículo.
/// Devuelven el mensaje de error o null si el valor es válido.
class ValidacionesVehiculo {
  const ValidacionesVehiculo._();

  static final _placa = RegExp(r'^[A-Z0-9-]{5,8}$');

  static String? requerido(String? valor, String campo) =>
      (valor?.trim().isEmpty ?? true) ? 'Escribe $campo' : null;

  static String? placa(String? valor) {
    final v = valor?.trim().toUpperCase() ?? '';
    if (v.isEmpty) return 'Escribe la placa';
    if (!_placa.hasMatch(v)) return 'Usa letras, números y guion (ej. PBX-4821)';
    return null;
  }

  static String? anio(String? valor) {
    final v = valor?.trim() ?? '';
    if (v.isEmpty) return null; // opcional
    final n = int.tryParse(v);
    final siguiente = DateTime.now().year + 1;
    if (n == null || n < 1950 || n > siguiente) return 'Año entre 1950 y $siguiente';
    return null;
  }

  static String? km(String? valor) {
    final v = valor?.trim() ?? '';
    if (v.isEmpty) return 'Escribe el kilometraje';
    final n = int.tryParse(v);
    if (n == null || n < 0) return 'Kilometraje no válido';
    if (n > 9999999) return 'Máximo 9.999.999 km';
    return null;
  }
}
