import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/rutas.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/adaptable.dart';
import '../../../core/ui/estado_carga.dart';
import '../../../core/ui/vistas_estado.dart';
import '../../../core/utils/formato.dart';
import '../../mantenimientos/presentation/widgets/situacion_ui.dart';
import '../domain/vehiculo.dart';
import 'vehiculo_activo.dart';
import 'vehiculos_view_model.dart';

/// Mis vehículos: consulta de la entidad maestra 2, con el diseño de la app nativa.
class VehiculosScreen extends StatefulWidget {
  const VehiculosScreen({super.key});

  @override
  State<VehiculosScreen> createState() => _VehiculosScreenState();
}

class _VehiculosScreenState extends State<VehiculosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<VehiculosViewModel>().cargar());
  }

  Future<void> _agregar() async {
    final activo = context.read<VehiculoActivo>();
    final creado = await context.push<bool>(Rutas.nuevoVehiculo);
    // Inicio y esta lista vuelven a consultar al servicio remoto.
    if (creado == true) activo.avisarCambios();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VehiculosViewModel>();
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Encabezado como en la app nativa: título y botón redondo "+".
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text('Mis vehículos', style: tema.textTheme.headlineSmall),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Agregar vehículo',
                    onPressed: vm.ocupado ? null : _agregar,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: switch (vm.estado) {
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
                  child: Adaptable.esAncho(context)
                      ? _Cuadricula(vehiculos: vm.vehiculos)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: vm.vehiculos.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (_, i) => TarjetaVehiculo(vehiculo: vm.vehiculos[i]),
                        ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla ancha: varias columnas. Las filas toman la altura de su tarjeta más
/// alta, así no hay desbordes aunque el usuario agrande el texto.
class _Cuadricula extends StatelessWidget {
  const _Cuadricula({required this.vehiculos});

  final List<Vehiculo> vehiculos;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final columnas = (limites.maxWidth / 400).floor().clamp(2, 4);
        final filas = <List<Vehiculo>>[
          for (var i = 0; i < vehiculos.length; i += columnas)
            vehiculos.skip(i).take(columnas).toList(),
        ];
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: filas.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var c = 0; c < columnas; c++) ...[
                  if (c > 0) const SizedBox(width: 12),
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
      },
    );
  }
}

/// Tarjeta de un vehículo, como en la app nativa: tipo abreviado, datos,
/// "Vehículo activo", piezas vencidas y un punto de color por pieza.
/// Tocarla la deja como vehículo de Inicio.
class TarjetaVehiculo extends StatelessWidget {
  const TarjetaVehiculo({super.key, required this.vehiculo});

  final Vehiculo vehiculo;

  static String _abreviatura(String carroceria) {
    final texto = carroceria.trim().toUpperCase();
    return texto.length <= 3 ? texto : texto.substring(0, 3);
  }

  void _elegir(BuildContext context) {
    context.read<VehiculosViewModel>().elegirActivo(vehiculo);
    context.go(Rutas.inicio);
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

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = PaletaKilo.de(context);
    final vm = context.watch<VehiculosViewModel>();
    final activo = vm.activoId == vehiculo.id;
    final vencidos = vm.vencidosDe(vehiculo);
    final estados = vm.estadosDe(vehiculo);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _elegir(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                label:
                    '${vehiculo.nombre}, ${vehiculo.placa}, ${vehiculo.carroceria}, '
                    '${enKm(vehiculo.km)}${activo ? ', vehículo activo' : ''}'
                    '${vencidos > 0 ? ', $vencidos vencidos' : ''}. Toca para verlo en Inicio.',
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: activo ? p.moradoSuave : p.superficieSuave,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: p.borde),
                        ),
                        child: Text(
                          _abreviatura(vehiculo.carroceria),
                          style: tema.textTheme.labelSmall?.copyWith(
                            color: activo ? p.morado : p.tintaMedia,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(vehiculo.nombre, style: tema.textTheme.titleSmall),
                            Text(
                              '${vehiculo.placa} · ${vehiculo.carroceria} · ${enKm(vehiculo.km)}',
                              style: tema.textTheme.bodySmall?.copyWith(color: p.tintaSuave),
                            ),
                            if (activo)
                              Text(
                                'Vehículo activo',
                                style: tema.textTheme.labelSmall?.copyWith(color: p.morado),
                              ),
                          ],
                        ),
                      ),
                      if (vencidos > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          '$vencidos vencido(s)',
                          style: tema.textTheme.labelSmall?.copyWith(color: p.rojoVencido),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (estados.isNotEmpty) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      for (final e in estados)
                        Semantics(
                          label: '${e.pieza.nombre}: ${e.situacion.etiqueta}',
                          excludeSemantics: true,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PuntoSituacion(e.situacion),
                              const SizedBox(width: 4),
                              Text(e.pieza.nombre, style: tema.textTheme.labelSmall),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: vm.ocupado ? null : () => _eliminar(context),
                  style: TextButton.styleFrom(foregroundColor: p.rojoVencido),
                  child: Text('Eliminar', semanticsLabel: 'Eliminar ${vehiculo.nombre}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
