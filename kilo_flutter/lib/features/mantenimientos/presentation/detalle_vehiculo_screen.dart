import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/rutas.dart';
import '../../../core/ui/adaptable.dart';
import '../../../core/ui/estado_carga.dart';
import '../../../core/ui/vistas_estado.dart';
import '../../../core/utils/formato.dart';
import '../../vehiculos/domain/vehiculo.dart';
import '../../vehiculos/presentation/widgets/dialogo_actualizar_km.dart';
import '../domain/estado_pieza.dart';
import '../domain/mantenimiento.dart';
import 'detalle_vehiculo_view_model.dart';
import 'widgets/situacion_ui.dart';

/// Detalle de un vehículo (recibe el id por la ruta /vehiculos/:id).
class DetalleVehiculoScreen extends StatefulWidget {
  const DetalleVehiculoScreen({super.key});

  @override
  State<DetalleVehiculoScreen> createState() => _DetalleVehiculoScreenState();
}

class _DetalleVehiculoScreenState extends State<DetalleVehiculoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<DetalleVehiculoViewModel>().cargar(),
    );
  }

  /// Abre el formulario y, si se registró, vuelve a consultar al servicio remoto.
  Future<void> _registrar({int? piezaId}) async {
    final vm = context.read<DetalleVehiculoViewModel>();
    final registrado = await context.push<bool>(
      Rutas.registrarMantenimiento(vm.vehiculoId, piezaId: piezaId),
    );
    if (registrado == true) {
      await vm.cargar(mostrarCarga: false);
      if (mounted) mostrarMensaje(context, 'Mantenimiento registrado');
    }
  }

  Future<void> _actualizarKm(Vehiculo vehiculo) async {
    final vm = context.read<DetalleVehiculoViewModel>();
    final nuevo = await pedirNuevoKm(context, vehiculo);
    if (nuevo == null) return;
    final error = await vm.actualizarKm(nuevo);
    if (mounted) mostrarMensaje(context, error ?? 'Kilometraje actualizado');
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DetalleVehiculoViewModel>();
    final vehiculo = vm.vehiculo;
    return Scaffold(
      appBar: AppBar(
        title: Text(vehiculo?.nombre ?? 'Vehículo'),
        actions: [
          if (vehiculo != null)
            IconButton(
              tooltip: 'Actualizar kilometraje',
              icon: const Icon(Icons.speed_rounded),
              onPressed: vm.ocupado ? null : () => _actualizarKm(vehiculo),
            ),
        ],
      ),
      floatingActionButton: vm.estado == EstadoCarga.datos
          ? FloatingActionButton.extended(
              onPressed: vm.ocupado ? null : () => _registrar(),
              icon: const Icon(Icons.add_task_rounded),
              label: const Text('Registrar mantenimiento'),
            )
          : null,
      body: switch (vm.estado) {
        EstadoCarga.cargando => const VistaCargando(mensaje: 'Cargando vehículo'),
        EstadoCarga.error => VistaError(
          mensaje: vm.error!.mensaje,
          sinConexion: vm.error!.sinConexion,
          onReintentar: vm.cargar,
        ),
        _ => RefreshIndicator(
          onRefresh: () => vm.cargar(mostrarCarga: false),
          child: LayoutBuilder(
            builder: (context, limites) {
              final estado = [
                _Cabecera(vehiculo: vehiculo!, resumen: vm.resumen),
                const SizedBox(height: 24),
                Text('Estado de las piezas', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                for (final e in vm.estados) ...[
                  _TarjetaEstado(
                    estado: e,
                    onTap: () => _registrar(piezaId: e.pieza.id),
                  ),
                  const SizedBox(height: 8),
                ],
              ];
              final historial = [
                Text('Historial', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (vm.historial.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Todavía no hay mantenimientos registrados para este vehículo.',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  for (final m in vm.historial) _FilaHistorial(mantenimiento: m),
              ];

              const relleno = EdgeInsets.fromLTRB(16, 16, 16, 96);
              // Pantalla grande: estado e historial lado a lado.
              if (limites.maxWidth >= Adaptable.anchoGrande) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: relleno,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: estado,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: historial,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return ListView(
                padding: relleno,
                children: [...estado, const SizedBox(height: 16), ...historial],
              );
            },
          ),
        ),
      },
    );
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.vehiculo, required this.resumen});

  final Vehiculo vehiculo;
  final Map<Situacion, int> resumen;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${vehiculo.placa} · ${vehiculo.carroceria}', style: tema.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              enKm(vehiculo.km),
              style: tema.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in Situacion.values)
                  if ((resumen[s] ?? 0) > 0)
                    Semantics(
                      label: '${resumen[s]} ${s.etiqueta}',
                      excludeSemantics: true,
                      child: Chip(
                        avatar: Icon(s.icono, color: s.color(context), size: 18),
                        backgroundColor: s.fondo(context),
                        side: BorderSide.none,
                        label: Text('${resumen[s]} ${s.etiqueta}'),
                      ),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaEstado extends StatelessWidget {
  const _TarjetaEstado({required this.estado, required this.onTap});

  final EstadoPieza estado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final s = estado.situacion;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Semantics(
          button: true,
          label:
              '${estado.pieza.nombre}: ${s.etiqueta}, ${estado.detalle}. '
              'Toca para registrar un cambio.',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(estado.pieza.nombre, style: tema.textTheme.titleSmall)),
                    ChipSituacion(s),
                  ],
                ),
                const SizedBox(height: 8),
                Text(estado.detalle, style: tema.textTheme.bodyMedium),
                if (s != Situacion.sinDatos) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: estado.progreso.clamp(0, 1).toDouble(),
                    color: s.color(context),
                    backgroundColor: s.fondo(context),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  const SizedBox(height: 6),
                  Text(_proximoCambio(estado), style: tema.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _proximoCambio(EstadoPieza e) {
    final partes = <String>[
      if (e.kmMeta != null) enKm(e.kmMeta!),
      if (e.fechaLimite != null) fechaCorta(e.fechaLimite!),
    ];
    return 'Próximo cambio: ${partes.join(' o ')}';
  }
}

class _FilaHistorial extends StatelessWidget {
  const _FilaHistorial({required this.mantenimiento});

  final Mantenimiento mantenimiento;

  Future<void> _eliminar(BuildContext context) async {
    final vm = context.read<DetalleVehiculoViewModel>();
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Eliminar registro'),
        content: Text(
          '¿Eliminar el cambio de ${mantenimiento.piezaNombre} del '
          '${fechaCorta(mantenimiento.fecha)}?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmado != true) return;
    final error = await vm.eliminarRegistro(mantenimiento);
    if (context.mounted) mostrarMensaje(context, error ?? 'Registro eliminado');
  }

  @override
  Widget build(BuildContext context) {
    final m = mantenimiento;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.history_rounded),
      title: Text(m.piezaNombre),
      subtitle: Text(
        '${fechaCorta(m.fecha)} · ${enKm(m.km)}${m.nota.isEmpty ? '' : '\n${m.nota}'}',
      ),
      isThreeLine: m.nota.isNotEmpty,
      trailing: IconButton(
        tooltip: 'Eliminar registro de ${m.piezaNombre}',
        icon: const Icon(Icons.delete_outline_rounded),
        onPressed: () => _eliminar(context),
      ),
    );
  }
}
