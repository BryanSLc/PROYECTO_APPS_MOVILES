import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui/vistas_estado.dart';
import '../sesion_view_model.dart';

/// Botón de la barra superior para cerrar sesión (con confirmación).
class BotonCerrarSesion extends StatelessWidget {
  const BotonCerrarSesion({super.key});

  Future<void> _cerrar(BuildContext context) async {
    final sesion = context.read<SesionViewModel>();
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres salir de tu cuenta?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Salir')),
        ],
      ),
    );
    if (confirmado != true) return;
    // Al cerrar la sesión, go_router redirige solo a Sign in.
    final error = await sesion.cerrarSesion();
    if (error != null && context.mounted) mostrarMensaje(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final cerrando = context.select<SesionViewModel, bool>((s) => s.cerrando);
    return IconButton(
      tooltip: 'Cerrar sesión',
      icon: const Icon(Icons.logout_rounded),
      onPressed: cerrando ? null : () => _cerrar(context),
    );
  }
}
