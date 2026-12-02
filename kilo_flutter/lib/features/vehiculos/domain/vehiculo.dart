/// Entidad maestra 2: vehículo del usuario.
class Vehiculo {
  const Vehiculo({
    required this.id,
    required this.nombre,
    required this.placa,
    required this.carroceria,
    required this.km,
  });

  final int id;

  /// Marca, modelo y año, por ejemplo "Mazda 3 2019".
  final String nombre;
  final String placa;
  final String carroceria;

  /// Kilometraje actual del odómetro.
  final int km;
}

/// Datos para crear un vehículo (todavía no tiene id).
class NuevoVehiculo {
  const NuevoVehiculo({
    required this.nombre,
    required this.placa,
    required this.carroceria,
    required this.km,
  });

  final String nombre;
  final String placa;
  final String carroceria;
  final int km;
}

const carrocerias = ['Sedán', 'Hatchback', 'SUV', 'Camioneta', 'Pickup', 'Moto'];
