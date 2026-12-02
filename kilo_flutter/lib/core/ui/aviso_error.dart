import 'package:flutter/material.dart';

/// Recuadro con el error que devolvió el servicio.
class AvisoError extends StatelessWidget {
  const AvisoError(this.mensaje, {super.key});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: colores.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: colores.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(mensaje, style: TextStyle(color: colores.onErrorContainer)),
            ),
          ],
        ),
      ),
    );
  }
}
