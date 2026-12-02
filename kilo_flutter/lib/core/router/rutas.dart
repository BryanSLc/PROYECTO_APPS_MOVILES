/// Direcciones de las pantallas (un solo lugar para no escribirlas a mano).
class Rutas {
  const Rutas._();

  static const signIn = '/sign-in';
  static const signUp = '/sign-up';

  static const vehiculos = '/vehiculos';
  static const nuevoVehiculo = '/vehiculos/nuevo';
  static const piezas = '/piezas';

  /// Pantalla a la que se llega después de iniciar sesión.
  static const inicio = vehiculos;

  static const publicas = {signIn, signUp};
}
