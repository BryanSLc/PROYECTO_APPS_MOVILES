import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/vistas_estado.dart';
import '../auth/presentation/sesion_view_model.dart';

/// Pantalla protegida: solo se llega con una sesión válida.
class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kilo'),
        actions: [BotonCerrarSesion(sesion: sesion)],
      ),
      body: Center(
        child: Text('Hola, ${sesion.usuario?.nombre ?? ''}'),
      ),
    );
  }
}

/// Botón de la barra superior para cerrar sesión (con confirmación).
class BotonCerrarSesion extends StatelessWidget {
  const BotonCerrarSesion({super.key, required this.sesion});

  final SesionViewModel sesion;

  Future<void> _cerrar(BuildContext context) async {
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

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Cerrar sesión',
      icon: const Icon(Icons.logout_rounded),
      onPressed: sesion.cerrando ? null : () => _cerrar(context),
    );
  }
}
