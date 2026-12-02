import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/estado_pieza.dart';

/// Color e ícono de cada situación. El ícono acompaña al color para que el
/// estado no dependa solo del color (accesibilidad).
extension SituacionUi on Situacion {
  Color get color => switch (this) {
        Situacion.vencido => ColoresEstado.vencido,
        Situacion.proximo => ColoresEstado.proximo,
        Situacion.alDia => ColoresEstado.alDia,
        Situacion.sinDatos => ColoresEstado.sinDatos,
      };

  IconData get icono => switch (this) {
        Situacion.vencido => Icons.error_rounded,
        Situacion.proximo => Icons.warning_amber_rounded,
        Situacion.alDia => Icons.check_circle_rounded,
        Situacion.sinDatos => Icons.help_outline_rounded,
      };
}

/// Etiqueta pequeña con el estado de una pieza.
class ChipSituacion extends StatelessWidget {
  const ChipSituacion(this.situacion, {super.key});

  final Situacion situacion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: situacion.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(situacion.icono, size: 16, color: situacion.color),
          const SizedBox(width: 4),
          Text(
            situacion.etiqueta,
            style: TextStyle(color: situacion.color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
