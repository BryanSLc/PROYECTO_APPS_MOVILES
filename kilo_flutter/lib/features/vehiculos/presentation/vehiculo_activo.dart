import 'package:flutter/foundation.dart';

/// Vehículo que se muestra en Inicio ("Tu vehículo"), como en la app nativa.
///
/// Vive solo en memoria mientras la app está abierta: no se guarda en el
/// teléfono (no hay datos de negocio sin conexión). Si no se eligió ninguno,
/// Inicio usa el primero de la lista.
///
/// También avisa cuando los datos cambiaron en otra pestaña (se agregó o eliminó
/// un vehículo, se actualizó el km o se registró un mantenimiento) para que
/// Inicio y Mis vehículos vuelvan a consultar al servicio remoto.
class VehiculoActivo extends ChangeNotifier {
  int? _id;
  int _revision = 0;

  int? get id => _id;

  /// Sube cada vez que alguien avisa que los datos cambiaron.
  int get revision => _revision;

  /// El usuario eligió otro vehículo.
  void elegir(int id) {
    if (id == _id) return;
    _id = id;
    notifyListeners();
  }

  /// Fija el vehículo sin avisar (cuando Inicio toma el primero por defecto).
  void fijarSinAvisar(int? id) => _id = id;

  void avisarCambios() {
    _revision++;
    notifyListeners();
  }
}
