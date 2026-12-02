import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'tema_view_model.dart';

/// Menú de la barra superior para elegir el tema.
class BotonTema extends StatelessWidget {
  const BotonTema({super.key});

  static const _opciones = {
    ThemeMode.system: ('Tema del sistema', Icons.brightness_auto_rounded),
    ThemeMode.light: ('Tema claro', Icons.light_mode_rounded),
    ThemeMode.dark: ('Tema oscuro', Icons.dark_mode_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TemaViewModel>();
    return PopupMenuButton<ThemeMode>(
      tooltip: 'Cambiar tema',
      icon: Icon(_opciones[vm.modo]!.$2),
      initialValue: vm.modo,
      onSelected: vm.cambiar,
      itemBuilder: (_) => [
        for (final e in _opciones.entries)
          PopupMenuItem(
            value: e.key,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(e.value.$2),
              title: Text(e.value.$1),
            ),
          ),
      ],
    );
  }
}
