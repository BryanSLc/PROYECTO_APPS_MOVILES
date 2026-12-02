/// Usuario autenticado (modelo de dominio: no depende de Supabase).
class Usuario {
  const Usuario({required this.id, required this.email, required this.nombre});

  final String id;
  final String email;
  final String nombre;
}
