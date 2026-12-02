/// Datos de conexión a Supabase.
///
/// No se escriben en el código ni se suben al repositorio: llegan al compilar con
/// `--dart-define-from-file=env.json` (el archivo `env.json` está en .gitignore;
/// `env.example.json` muestra su forma).
class Env {
  const Env._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_KEY');

  static bool get configurado => supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
