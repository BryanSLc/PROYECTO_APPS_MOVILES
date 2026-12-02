import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/rutas.dart';
import '../../../core/ui/adaptable.dart';
import '../../../core/ui/estado_carga.dart';
import '../../../core/ui/vistas_estado.dart';
import '../../../core/utils/formato.dart';
import '../../ajustes/presentation/boton_tema.dart';
import '../../auth/presentation/widgets/boton_cerrar_sesion.dart';
import '../domain/vehiculo.dart';
import 'vehiculos_view_model.dart';
import 'widgets/dialogo_actualizar_km.dart';

/// Mis vehículos: consulta de la entidad maestra 2.
class VehiculosScreen extends StatefulWidget {
  const VehiculosScreen({super.key});

  @override
  State<VehiculosScreen> createState() => _VehiculosScreenState();
}

class _VehiculosScreenState extends State<VehiculosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<VehiculosViewModel>().cargar());
  }

  Future<void> _agregar() async {
    final vm = context.read<VehiculosViewModel>();
    final creado = await context.push<bool>(Rutas.nuevoVehiculo);
    if (creado == true) await vm.cargar(mostrarCarga: false);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VehiculosViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis vehículos'),
        actions: const [BotonTema(), BotonCerrarSesion()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: vm.ocupado ? null : _agregar,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Agregar vehículo'),
      ),
      body: switch (vm.estado) {
        EstadoCarga.cargando => const VistaCargando(mensaje: 'Cargando vehículos'),
        EstadoCarga.error => VistaError(
            mensaje: vm.error!.mensaje,
            sinConexion: vm.error!.sinConexion,
            onReintentar: vm.cargar,
          ),
        EstadoCarga.vacio => VistaVacia(
            icono: Icons.directions_car_outlined,
            titulo: 'Aún no tienes vehículos',
            mensaje: 'Agrega tu primer vehículo para empezar a controlar su mantenimiento.',
            accion: FilledButton.icon(
              onPressed: _agregar,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Agregar vehículo'),
            ),
          ),
        EstadoCarga.datos => RefreshIndicator(
            onRefresh: () => vm.cargar(mostrarCarga: false),
            // Pantalla ancha: cuadrícula; teléfono vertical: lista.
            // Las filas toman la altura de su tarjeta más alta: no hay desbordes
            // aunque el usuario agrande el texto.
            child: Adaptable.esAncho(context)
                ? LayoutBuilder(builder: (context, limites) {
                    final columnas = (limites.maxWidth / 400).floor().clamp(2, 4);
                    final filas = <List<Vehiculo>>[
                      for (var i = 0; i < vm.vehiculos.length; i += columnas)
                        vm.vehiculos.skip(i).take(columnas).toList(),
                    ];
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      itemCount: filas.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var c = 0; c < columnas; c++) ...[
                              if (c > 0) const SizedBox(width: 8),
                              Expanded(
                                child: c < filas[i].length
                                    ? TarjetaVehiculo(vehiculo: filas[i][c])
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  })
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    itemCount: vm.vehiculos.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => TarjetaVehiculo(vehiculo: vm.vehiculos[i]),
                  ),
          ),
      },
    );
  }
}

/// Tarjeta de un vehículo con su menú de acciones.
class TarjetaVehiculo extends StatelessWidget {
  const TarjetaVehiculo({super.key, required this.vehiculo});

  final Vehiculo vehiculo;

  Future<void> _actualizarKm(BuildContext context) async {
    final vm = context.read<VehiculosViewModel>();
    final nuevo = await pedirNuevoKm(context, vehiculo);
    if (nuevo == null) return;
    final error = await vm.actualizarKm(vehiculo, nuevo);
    if (!context.mounted) return;
    mostrarMensaje(context, error ?? 'Kilometraje actualizado');
  }

  Future<void> _eliminar(BuildContext context) async {
    final vm = context.read<VehiculosViewModel>();
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Eliminar vehículo'),
        content: Text('Se borrará ${vehiculo.nombre} y todo su historial de mantenimientos.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmado != true) return;
    final error = await vm.eliminar(vehiculo);
    if (!context.mounted) return;
    mostrarMensaje(context, error ?? 'Vehículo eliminado');
  }

  /// Abre el detalle (pasa el id por la ruta) y al volver refresca la lista.
  Future<void> _abrirDetalle(BuildContext context) async {
    final vm = context.read<VehiculosViewModel>();
    await context.push(Rutas.detalleVehiculo(vehiculo.id));
    await vm.cargar(mostrarCarga: false);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        leading: CircleAvatar(
          backgroundColor: tema.colorScheme.primaryContainer,
          child: Icon(Icons.directions_car_rounded, color: tema.colorScheme.onPrimaryContainer),
        ),
        title: Text(vehiculo.nombre),
        subtitle: Text('${vehiculo.placa} · ${vehiculo.carroceria}\n${enKm(vehiculo.km)}'),
        isThreeLine: true,
        onTap: () => _abrirDetalle(context),
        trailing: PopupMenuButton<String>(
          tooltip: 'Acciones de ${vehiculo.nombre}',
          onSelected: (opcion) => switch (opcion) {
            'km' => _actualizarKm(context),
            _ => _eliminar(context),
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'km', child: Text('Actualizar kilometraje')),
            PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
          ],
        ),
      ),
    );
  }
}
