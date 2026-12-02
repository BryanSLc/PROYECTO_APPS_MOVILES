import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/aviso_error.dart';
import '../../../core/ui/estado_carga.dart';
import '../../../core/ui/vistas_estado.dart';
import '../../../core/utils/formato.dart';
import '../../piezas/domain/pieza.dart';
import '../../vehiculos/domain/validaciones_vehiculo.dart';
import '../domain/registrar_mantenimiento.dart';
import 'registrar_mantenimiento_view_model.dart';

/// Registrar un mantenimiento. Al guardar vuelve con `true` y el detalle
/// vuelve a consultar el historial al servicio remoto.
class RegistrarMantenimientoScreen extends StatefulWidget {
  const RegistrarMantenimientoScreen({super.key});

  @override
  State<RegistrarMantenimientoScreen> createState() => _RegistrarMantenimientoScreenState();
}

class _RegistrarMantenimientoScreenState extends State<RegistrarMantenimientoScreen> {
  final _form = GlobalKey<FormState>();
  final _km = TextEditingController();
  final _nota = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vm = context.read<RegistrarMantenimientoViewModel>();
      await vm.cargar();
      // Por defecto, el km actual del vehículo.
      if (vm.vehiculo != null && _km.text.isEmpty) _km.text = '${vm.vehiculo!.km}';
    });
  }

  @override
  void dispose() {
    _km.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final vm = context.read<RegistrarMantenimientoViewModel>();
    final hoy = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: vm.fecha,
      firstDate: DateTime(hoy.year - 30),
      lastDate: hoy,
      helpText: 'Fecha del mantenimiento',
    );
    if (elegida != null) vm.elegirFecha(elegida);
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ok = await context.read<RegistrarMantenimientoViewModel>().guardar(
          km: int.parse(_km.text.trim()),
          nota: _nota.text,
        );
    if (ok && mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegistrarMantenimientoViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar mantenimiento')),
      body: switch (vm.estado) {
        EstadoCarga.cargando => const VistaCargando(),
        EstadoCarga.error => VistaError(
            mensaje: vm.errorCarga!.mensaje,
            sinConexion: vm.errorCarga!.sinConexion,
            onReintentar: vm.cargar,
          ),
        EstadoCarga.vacio => const VistaVacia(
            icono: Icons.build_circle_outlined,
            titulo: 'Sin piezas',
            mensaje: 'El catálogo de piezas está vacío.',
          ),
        EstadoCarga.datos => _formulario(context, vm),
      },
    );
  }

  Widget _formulario(BuildContext context, RegistrarMantenimientoViewModel vm) {
    final vehiculo = vm.vehiculo!;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${vehiculo.nombre} · ${enKm(vehiculo.km)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  if (vm.error != null) AvisoError(vm.error!),
                  DropdownButtonFormField<Pieza>(
                    initialValue: vm.pieza,
                    decoration: const InputDecoration(labelText: '¿Qué se cambió?'),
                    items: [
                      for (final p in vm.opciones) DropdownMenuItem(value: p, child: Text(p.nombre)),
                    ],
                    onChanged: vm.guardando
                        ? null
                        : (p) {
                            if (p != null) vm.elegirPieza(p);
                          },
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: vm.guardando ? null : _elegirFecha,
                    borderRadius: BorderRadius.circular(4),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha',
                        suffixIcon: Icon(Icons.calendar_month_rounded),
                      ),
                      child: Text(fechaCorta(vm.fecha)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _km,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: ValidacionesVehiculo.km,
                    decoration: InputDecoration(
                      labelText: 'Kilometraje del cambio',
                      suffixText: 'km',
                      helperText: 'Máximo ${enKm(vehiculo.km)} (el actual del vehículo)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nota,
                    maxLength: RegistrarMantenimiento.largoMaximoNota,
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Nota (opcional)',
                      hintText: 'Taller, marca del repuesto...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: vm.guardando ? null : _guardar,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    child: vm.guardando
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Text('Guardar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
