import 'package:flutter/material.dart';

/// Indicador de carga centrado.
class VistaCargando extends StatelessWidget {
  const VistaCargando({super.key, this.mensaje = 'Cargando...'});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: mensaje,
        liveRegion: true,
        child: const CircularProgressIndicator(),
      ),
    );
  }
}

/// Mensaje para cuando la consulta no trajo datos.
class VistaVacia extends StatelessWidget {
  const VistaVacia({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.accion,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 64, color: tema.colorScheme.outline),
            const SizedBox(height: 16),
            Text(titulo, style: tema.textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(mensaje, style: tema.textTheme.bodyMedium, textAlign: TextAlign.center),
            if (accion != null) ...[const SizedBox(height: 24), accion!],
          ],
        ),
      ),
    );
  }
}

/// Mensaje de error con botón "Reintentar".
class VistaError extends StatelessWidget {
  const VistaError({
    super.key,
    required this.mensaje,
    required this.onReintentar,
    this.sinConexion = false,
  });

  final String mensaje;
  final VoidCallback onReintentar;
  final bool sinConexion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              sinConexion ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
              size: 64,
              color: tema.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(mensaje, style: tema.textTheme.bodyLarge, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Muestra un error corto en la parte inferior (para acciones que fallan).
void mostrarMensaje(BuildContext context, String mensaje, {VoidCallback? onReintentar}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mensaje),
        action: onReintentar == null
            ? null
            : SnackBarAction(label: 'Reintentar', onPressed: onReintentar),
      ),
    );
}
