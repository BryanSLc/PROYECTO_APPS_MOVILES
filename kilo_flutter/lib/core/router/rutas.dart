/// Direcciones de las pantallas (un solo lugar para no escribirlas a mano).
class Rutas {
  const Rutas._();

  static const signIn = '/sign-in';
  static const signUp = '/sign-up';

  static const vehiculos = '/vehiculos';
  static const nuevoVehiculo = '/vehiculos/nuevo';
  static const piezas = '/piezas';

  /// Parámetro de ruta: /vehiculos/:id
  static String detalleVehiculo(int id) => '$vehiculos/$id';

  /// Parámetro de ruta + parámetro de consulta opcional: /vehiculos/:id/registrar?pieza=3
  static String registrarMantenimiento(int vehiculoId, {int? piezaId}) => Uri(
        path: '$vehiculos/$vehiculoId/registrar',
        queryParameters: piezaId == null ? null : {'pieza': '$piezaId'},
      ).toString();

  /// Pantalla a la que se llega después de iniciar sesión.
  static const inicio = vehiculos;

  static const publicas = {signIn, signUp};
}
