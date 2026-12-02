/// Reglas de validación reutilizadas por Sign in y Sign up.
/// Devuelven el mensaje de error o null si el valor es válido.
class ValidacionesAuth {
  const ValidacionesAuth._();

  static final _formatoEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static const largoMinimoPassword = 6;

  static String? email(String? valor) {
    final v = valor?.trim() ?? '';
    if (v.isEmpty) return 'Escribe tu correo';
    if (!_formatoEmail.hasMatch(v)) return 'El correo no es válido';
    return null;
  }

  static String? password(String? valor) {
    final v = valor ?? '';
    if (v.isEmpty) return 'Escribe tu contraseña';
    if (v.length < largoMinimoPassword) {
      return 'Mínimo $largoMinimoPassword caracteres';
    }
    return null;
  }

  static String? nombre(String? valor) {
    final v = valor?.trim() ?? '';
    if (v.isEmpty) return 'Escribe tu nombre';
    if (v.length < 2) return 'El nombre es muy corto';
    return null;
  }

  static String? confirmacion(String? valor, String password) {
    if ((valor ?? '').isEmpty) return 'Repite la contraseña';
    if (valor != password) return 'Las contraseñas no coinciden';
    return null;
  }
}
