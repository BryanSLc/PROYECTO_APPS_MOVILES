import 'package:intl/intl.dart';

final _miles = NumberFormat.decimalPattern('es');
final _fecha = DateFormat('dd/MM/yyyy');

/// 68450 → "68.450 km"
String enKm(int km) => '${_miles.format(km)} km';

/// 2026-05-20 → "20/05/2026"
String fechaCorta(DateTime fecha) => _fecha.format(fecha);

/// Fecha sin hora, para comparar días.
DateTime soloFecha(DateTime f) => DateTime(f.year, f.month, f.day);
