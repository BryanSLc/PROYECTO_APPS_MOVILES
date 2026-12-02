import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Marco de las pantallas principales con la barra de pestañas inferior.
/// Cada pestaña conserva su estado (StatefulShellRoute.indexedStack).
class InicioShell extends StatelessWidget {
  const InicioShell({super.key, required this.navegacion});

  final StatefulNavigationShell navegacion;

  void _irA(int indice) => navegacion.goBranch(
        indice,
        // Tocar la pestaña activa vuelve a su pantalla inicial.
        initialLocation: indice == navegacion.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navegacion,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navegacion.currentIndex,
        onDestinationSelected: _irA,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car_rounded),
            label: 'Vehículos',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build_rounded),
            label: 'Piezas',
          ),
        ],
      ),
    );
  }
}
