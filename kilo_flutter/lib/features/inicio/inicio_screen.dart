import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/rutas.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/adaptable.dart';
import '../../core/ui/estado_carga.dart';
import '../../core/ui/vistas_estado.dart';
import '../../core/utils/formato.dart';
import '../auth/presentation/sesion_view_model.dart';
import '../mantenimientos/domain/estado_pieza.dart';
import '../mantenimientos/presentation/widgets/situacion_ui.dart';
import '../vehiculos/domain/vehiculo.dart';
import '../vehiculos/presentation/vehiculo_activo.dart';
import '../vehiculos/presentation/widgets/dialogo_actualizar_km.dart';
import 'inicio_view_model.dart';

/// Inicio: "Tu vehículo", con el mismo diseño de la app nativa.
class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<InicioViewModel>().cargar());
  }

  /// Abre otra pantalla y, al volver, avisa que los datos pudieron cambiar
  /// (Inicio y Mis vehículos vuelven a consultar al servicio remoto).
  Future<void> _abrir(String ruta) async {
    final activo = context.read<VehiculoActivo>();
    await context.push(ruta);
    activo.avisarCambios();
  }

  Future<void> _actualizarKm(Vehiculo v) async {
    final vm = context.read<InicioViewModel>();
    final nuevo = await pedirNuevoKm(context, v);
    if (nuevo == null) return;
    final error = await vm.actualizarKm(nuevo);
    if (mounted) mostrarMensaje(context, error ?? 'Kilometraje actualizado');
  }

  Future<void> _cambiar() async {
    final vm = context.read<InicioViewModel>();
    final elegido = await showModalBottomSheet<Vehiculo>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _HojaVehiculos(vehiculos: vm.vehiculos, actual: vm.vehiculo!),
    );
    if (elegido != null) vm.cambiarA(elegido);
  }

  Future<void> _verPiezas(Situacion s) async {
    final vm = context.read<InicioViewModel>();
    final estado = await showModalBottomSheet<EstadoPieza>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _HojaPiezas(situacion: s, piezas: vm.piezasEn(s)),
    );
    if (estado != null && vm.vehiculo != null) {
      await _abrir(Rutas.registrarMantenimiento(vm.vehiculo!.id, piezaId: estado.pieza.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<InicioViewModel>();
    return Scaffold(
      body: SafeArea(
        child: switch (vm.estado) {
          EstadoCarga.cargando => const VistaCargando(mensaje: 'Cargando tu vehículo'),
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
              onPressed: () => _abrir(Rutas.nuevoVehiculo),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Agregar vehículo'),
            ),
          ),
          EstadoCarga.datos => RefreshIndicator(
            onRefresh: () => vm.cargar(mostrarCarga: false),
            child: _Contenido(
              vm: vm,
              onCambiar: _cambiar,
              onActualizarKm: () => _actualizarKm(vm.vehiculo!),
              onVerHistorial: () => _abrir(Rutas.detalleVehiculo(vm.vehiculo!.id)),
              onVerPiezas: _verPiezas,
            ),
          ),
        },
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({
    required this.vm,
    required this.onCambiar,
    required this.onActualizarKm,
    required this.onVerHistorial,
    required this.onVerPiezas,
  });

  final InicioViewModel vm;
  final VoidCallback onCambiar;
  final VoidCallback onActualizarKm;
  final VoidCallback onVerHistorial;
  final ValueChanged<Situacion> onVerPiezas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = PaletaKilo.de(context);
    final nombre = context.select<SesionViewModel, String?>((s) => s.usuario?.nombre);
    final ancho = Adaptable.esAncho(context);

    Widget tarjeta(Situacion s) => _TarjetaEstado(
      situacion: s,
      cantidad: vm.piezasEn(s).length,
      onTap: () => onVerPiezas(s),
    );

    // Teléfono: rejilla de 2 x 2. Pantalla ancha: las 4 en una fila.
    final filas = ancho
        ? [Situacion.values]
        : [
            [Situacion.vencido, Situacion.proximo],
            [Situacion.alDia, Situacion.sinDatos],
          ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          children: [
            Text(
              'Hola, ${nombre ?? ''}',
              style: tema.textTheme.bodySmall?.copyWith(color: p.tintaSuave),
            ),
            Text('Tu vehículo', style: tema.textTheme.headlineSmall),
            const SizedBox(height: 16),
            _TarjetaVehiculo(
              vehiculo: vm.vehiculo!,
              ocupado: vm.ocupado,
              puedeCambiar: vm.vehiculos.length > 1,
              onCambiar: onCambiar,
              onActualizarKm: onActualizarKm,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Mantenimientos',
                    style: tema.textTheme.labelMedium?.copyWith(color: p.tintaMedia),
                  ),
                ),
                TextButton(onPressed: onVerHistorial, child: const Text('Ver historial')),
              ],
            ),
            const SizedBox(height: 4),
            for (final (i, fila) in filas.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (j, s) in fila.indexed) ...[
                      if (j > 0) const SizedBox(width: 12),
                      Expanded(child: tarjeta(s)),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TarjetaVehiculo extends StatelessWidget {
  const _TarjetaVehiculo({
    required this.vehiculo,
    required this.ocupado,
    required this.puedeCambiar,
    required this.onCambiar,
    required this.onActualizarKm,
  });

  final Vehiculo vehiculo;
  final bool ocupado;
  final bool puedeCambiar;
  final VoidCallback onCambiar;
  final VoidCallback onActualizarKm;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = PaletaKilo.de(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.borde),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: p.superficieSuave,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.borde),
                  ),
                  child: Icon(Icons.directions_car_rounded, color: p.tintaTenue, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vehiculo.nombre, style: tema.textTheme.titleMedium),
                      Text(
                        '${vehiculo.placa} · ${vehiculo.carroceria}',
                        style: tema.textTheme.bodySmall?.copyWith(color: p.tintaSuave),
                      ),
                    ],
                  ),
                ),
                if (puedeCambiar)
                  TextButton(
                    onPressed: onCambiar,
                    child: Text('Cambiar', semanticsLabel: 'Cambiar de vehículo'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Kilometraje actual',
                      style: tema.textTheme.labelSmall?.copyWith(color: p.tintaSuave),
                    ),
                    Text(
                      enKm(vehiculo.km),
                      style: tema.textTheme.headlineMedium?.copyWith(
                        fontSize: 29,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                      ),
                    ),
                  ],
                ),
                FilledButton(
                  onPressed: ocupado ? null : onActualizarKm,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                  child: const Text('Actualizar km'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de un estado (Vencidos, Próximos, Al día, Sin datos) con cuántas piezas hay.
class _TarjetaEstado extends StatelessWidget {
  const _TarjetaEstado({required this.situacion, required this.cantidad, required this.onTap});

  final Situacion situacion;
  final int cantidad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = PaletaKilo.de(context);
    final color = situacion.color(context);
    final fondo = situacion.fondo(context);
    final unidad = cantidad == 1 ? 'pieza' : 'piezas';
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.borde),
      ),
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          button: true,
          label: '${situacion.plural}: $cantidad $unidad. Toca para ver cuáles.',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: fondo,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PuntoSituacion(situacion, tamano: 6),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          situacion.plural,
                          style: tema.textTheme.labelSmall?.copyWith(color: color),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$cantidad',
                      style: tema.textTheme.headlineSmall?.copyWith(fontSize: 26, height: 1),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        unidad,
                        style: tema.textTheme.bodySmall?.copyWith(color: p.tintaSuave),
                      ),
                    ),
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(color: fondo, shape: BoxShape.circle),
                      child: Icon(Icons.chevron_right_rounded, size: 18, color: color),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hoja con las piezas de un estado. Tocar una abre "Registrar mantenimiento".
class _HojaPiezas extends StatelessWidget {
  const _HojaPiezas({required this.situacion, required this.piezas});

  final Situacion situacion;
  final List<EstadoPieza> piezas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = PaletaKilo.de(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Row(
              children: [
                PuntoSituacion(situacion),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${situacion.plural} (${piezas.length})',
                    style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
              ],
            ),
            Text(
              situacion.descripcion,
              style: tema.textTheme.bodySmall?.copyWith(color: p.tintaSuave),
            ),
            const SizedBox(height: 12),
            if (piezas.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No hay piezas en este estado.',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyMedium?.copyWith(color: p.tintaSuave),
                ),
              ),
            for (final e in piezas) ...[
              Material(
                color: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: p.borde),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: PuntoSituacion(situacion),
                  minLeadingWidth: 8,
                  title: Text(e.pieza.nombre),
                  subtitle: Text(e.detalle),
                  trailing: Icon(Icons.chevron_right_rounded, color: p.tintaTenue),
                  onTap: () => Navigator.pop(context, e),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

/// Hoja para elegir qué vehículo se muestra en Inicio.
class _HojaVehiculos extends StatelessWidget {
  const _HojaVehiculos({required this.vehiculos, required this.actual});

  final List<Vehiculo> vehiculos;
  final Vehiculo actual;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text('Elige un vehículo', style: tema.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final v in vehiculos)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(v.nombre),
                subtitle: Text('${v.placa} · ${v.carroceria} · ${enKm(v.km)}'),
                trailing: v.id == actual.id
                    ? Icon(Icons.check_rounded, color: tema.colorScheme.primary)
                    : null,
                selected: v.id == actual.id,
                onTap: () => Navigator.pop(context, v),
              ),
          ],
        ),
      ),
    );
  }
}
