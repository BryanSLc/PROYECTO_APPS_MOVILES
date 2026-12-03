import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui/vistas_estado.dart';
import '../sesion_view_model.dart';

/// Pregunta si se quiere salir y cierra la sesión (se usa en Ajustes).
/// Al cerrarla, go_router redirige solo a Sign in.
Future<void> cerrarSesionConConfirmacion(BuildContext context) async {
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
  final error = await sesion.cerrarSesion();
  if (error != null && context.mounted) mostrarMensaje(context, error);
}
