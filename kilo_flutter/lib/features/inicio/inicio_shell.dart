import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui/adaptable.dart';

/// Marco de las pantallas principales.
/// Teléfono vertical: barra de pestañas inferior.
/// Pantalla ancha (tablet u horizontal): riel de navegación lateral.
/// Cada pestaña conserva su estado (StatefulShellRoute.indexedStack).
class InicioShell extends StatelessWidget {
  const InicioShell({super.key, required this.navegacion});

  final StatefulNavigationShell navegacion;

  void _irA(int indice) => navegacion.goBranch(
        indice,
        // Tocar la pestaña activa vuelve a su pantalla inicial.
        initialLocation: indice == navegacion.currentIndex,
      );

  static const _destinos = [
    (Icons.home_outlined, Icons.home_rounded, 'Inicio'),
    (Icons.directions_car_outlined, Icons.directions_car_rounded, 'Vehículos'),
    (Icons.settings_outlined, Icons.settings_rounded, 'Ajustes'),
  ];

  @override
  Widget build(BuildContext context) {
    if (Adaptable.esAncho(context)) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              right: false,
              child: NavigationRail(
                selectedIndex: navegacion.currentIndex,
                onDestinationSelected: _irA,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final (icono, activo, texto) in _destinos)
                    NavigationRailDestination(
                      icon: Icon(icono),
                      selectedIcon: Icon(activo),
                      label: Text(texto),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navegacion),
          ],
        ),
      );
    }

    return Scaffold(
      body: navegacion,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navegacion.currentIndex,
        onDestinationSelected: _irA,
        destinations: [
          for (final (icono, activo, texto) in _destinos)
            NavigationDestination(icon: Icon(icono), selectedIcon: Icon(activo), label: texto),
        ],
      ),
    );
  }
}
