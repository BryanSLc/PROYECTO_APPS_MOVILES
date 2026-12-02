import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/estado_carga.dart';
import '../../../core/ui/vistas_estado.dart';
import '../../ajustes/presentation/boton_tema.dart';
import '../../auth/presentation/widgets/boton_cerrar_sesion.dart';
import 'piezas_view_model.dart';

/// Catálogo de piezas con su intervalo de cambio.
class PiezasScreen extends StatefulWidget {
  const PiezasScreen({super.key});

  @override
  State<PiezasScreen> createState() => _PiezasScreenState();
}

class _PiezasScreenState extends State<PiezasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<PiezasViewModel>().cargar());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PiezasViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de piezas'),
        actions: const [BotonTema(), BotonCerrarSesion()],
      ),
      body: switch (vm.estado) {
        EstadoCarga.cargando => const VistaCargando(mensaje: 'Cargando piezas'),
        EstadoCarga.error => VistaError(
            mensaje: vm.error!.mensaje,
            sinConexion: vm.error!.sinConexion,
            onReintentar: vm.cargar,
          ),
        EstadoCarga.vacio => VistaVacia(
            icono: Icons.build_circle_outlined,
            titulo: 'Sin piezas',
            mensaje: 'El catálogo está vacío. Ejecuta supabase/schema.sql en tu proyecto.',
            accion: OutlinedButton(onPressed: vm.cargar, child: const Text('Volver a consultar')),
          ),
        EstadoCarga.datos => RefreshIndicator(
            onRefresh: vm.cargar,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: vm.piezas.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final p = vm.piezas[i];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.build_rounded)),
                    title: Text(p.nombre),
                    subtitle: Text(p.descripcionIntervalo),
                  ),
                );
              },
            ),
          ),
      },
    );
  }
}
