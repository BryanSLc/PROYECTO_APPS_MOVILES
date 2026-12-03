import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/estado_pieza.dart';

/// Color, fondo e ícono de cada situación, con los colores de la app nativa
/// (rojo vencido, ámbar próximo, verde al día, gris sin datos) en modo claro y oscuro.
/// El ícono acompaña al color para que el estado no dependa solo del color (accesibilidad).
extension SituacionUi on Situacion {
  Color color(BuildContext context) {
    final p = PaletaKilo.de(context);
    return switch (this) {
      Situacion.vencido => p.rojoVencido,
      Situacion.proximo => p.ambarProximo,
      Situacion.alDia => p.verdeAlDia,
      Situacion.sinDatos => p.grisSinDatos,
    };
  }

  Color fondo(BuildContext context) {
    final p = PaletaKilo.de(context);
    return switch (this) {
      Situacion.vencido => p.rojoVencidoFondo,
      Situacion.proximo => p.ambarProximoFondo,
      Situacion.alDia => p.verdeAlDiaFondo,
      Situacion.sinDatos => p.grisSinDatosFondo,
    };
  }

  IconData get icono => switch (this) {
    Situacion.vencido => Icons.error_rounded,
    Situacion.proximo => Icons.warning_amber_rounded,
    Situacion.alDia => Icons.check_circle_rounded,
    Situacion.sinDatos => Icons.help_outline_rounded,
  };

  /// Título de la tarjeta de Inicio y de su hoja (como en la app nativa).
  String get plural => switch (this) {
    Situacion.vencido => 'Vencidos',
    Situacion.proximo => 'Próximos',
    Situacion.alDia => 'Al día',
    Situacion.sinDatos => 'Sin datos',
  };

  String get descripcion => switch (this) {
    Situacion.vencido => 'Ya pasaron su límite de kilómetros o de tiempo.',
    Situacion.proximo => 'Están a punto de llegar a su límite.',
    Situacion.alDia => 'No necesitan cambio por ahora.',
    Situacion.sinDatos => 'Aún no tienen un mantenimiento registrado.',
  };
}

/// Punto de color del estado (acompaña siempre a un texto).
class PuntoSituacion extends StatelessWidget {
  const PuntoSituacion(this.situacion, {super.key, this.tamano = 8});

  final Situacion situacion;
  final double tamano;

  @override
  Widget build(BuildContext context) => Container(
    width: tamano,
    height: tamano,
    decoration: BoxDecoration(color: situacion.color(context), shape: BoxShape.circle),
  );
}

/// Etiqueta pequeña con el estado de una pieza.
class ChipSituacion extends StatelessWidget {
  const ChipSituacion(this.situacion, {super.key});

  final Situacion situacion;

  @override
  Widget build(BuildContext context) {
    final color = situacion.color(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: situacion.fondo(context),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(situacion.icono, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            situacion.etiqueta,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
