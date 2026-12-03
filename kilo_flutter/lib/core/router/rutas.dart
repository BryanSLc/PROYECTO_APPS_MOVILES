/// Direcciones de las pantallas (un solo lugar para no escribirlas a mano).
class Rutas {
  const Rutas._();

  static const signIn = '/sign-in';
  static const signUp = '/sign-up';

  /// Pestañas, como en la app nativa: Inicio, Vehículos y Ajustes.
  static const inicio = '/inicio';
  static const vehiculos = '/vehiculos';
  static const ajustes = '/ajustes';

  static const nuevoVehiculo = '/vehiculos/nuevo';

  /// Catálogo de piezas (entidad maestra 1), dentro de Ajustes.
  static const piezas = '/ajustes/piezas';

  /// Parámetro de ruta: /vehiculos/:id
  static String detalleVehiculo(int id) => '$vehiculos/$id';

  /// Parámetro de ruta + parámetro de consulta opcional: /vehiculos/:id/registrar?pieza=3
  static String registrarMantenimiento(int vehiculoId, {int? piezaId}) => Uri(
        path: '$vehiculos/$vehiculoId/registrar',
        queryParameters: piezaId == null ? null : {'pieza': '$piezaId'},
      ).toString();

  static const publicas = {signIn, signUp};
}
