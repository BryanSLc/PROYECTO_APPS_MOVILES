import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/ui/aviso_error.dart';
import '../domain/validaciones_vehiculo.dart';
import '../domain/vehiculo.dart';
import 'nuevo_vehiculo_view_model.dart';

/// Crear un vehículo, con el diseño de la app nativa (campos de dos en dos y
/// el tipo de vehículo en botones). Al guardar vuelve con `true`.
class NuevoVehiculoScreen extends StatefulWidget {
  const NuevoVehiculoScreen({super.key});

  @override
  State<NuevoVehiculoScreen> createState() => _NuevoVehiculoScreenState();
}

class _NuevoVehiculoScreenState extends State<NuevoVehiculoScreen> {
  final _form = GlobalKey<FormState>();
  final _marca = TextEditingController();
  final _modelo = TextEditingController();
  final _anio = TextEditingController();
  final _placa = TextEditingController();
  final _km = TextEditingController();

  @override
  void dispose() {
    for (final c in [_marca, _modelo, _anio, _placa, _km]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ok = await context.read<NuevoVehiculoViewModel>().guardar(
          marca: _marca.text,
          modelo: _modelo.text,
          anio: _anio.text,
          placa: _placa.text,
          km: int.parse(_km.text.trim()),
        );
    if (ok && mounted) context.pop(true);
  }

  /// Dos campos en una fila (en pantallas muy angostas, uno debajo del otro).
  Widget _par(Widget a, Widget b) => LayoutBuilder(
        builder: (context, limites) => limites.maxWidth < 320
            ? Column(children: [a, const SizedBox(height: 12), b])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)],
              ),
      );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NuevoVehiculoViewModel>();
    final tema = Theme.of(context);
    final p = PaletaKilo.de(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar vehículo')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (vm.error != null) AvisoError(vm.error!),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _par(
                              TextFormField(
                                controller: _marca,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                validator: (v) => ValidacionesVehiculo.requerido(v, 'la marca'),
                                decoration: const InputDecoration(labelText: 'Marca'),
                              ),
                              TextFormField(
                                controller: _modelo,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                validator: (v) => ValidacionesVehiculo.requerido(v, 'el modelo'),
                                decoration: const InputDecoration(labelText: 'Modelo'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _par(
                              TextFormField(
                                controller: _anio,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(4),
                                ],
                                validator: ValidacionesVehiculo.anio,
                                decoration: const InputDecoration(labelText: 'Año (opcional)'),
                              ),
                              TextFormField(
                                controller: _placa,
                                textCapitalization: TextCapitalization.characters,
                                textInputAction: TextInputAction.next,
                                validator: ValidacionesVehiculo.placa,
                                decoration: const InputDecoration(labelText: 'Placa'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _km,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: ValidacionesVehiculo.km,
                              onFieldSubmitted: (_) => _guardar(),
                              decoration: const InputDecoration(
                                labelText: 'Kilometraje actual',
                                suffixText: 'km',
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Tipo de vehículo',
                              style: tema.textTheme.bodyMedium?.copyWith(color: p.tintaMedia),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final c in carrocerias)
                                  ChoiceChip(
                                    label: Text(c),
                                    selected: vm.carroceria == c,
                                    showCheckmark: false,
                                    selectedColor: p.moradoSuave,
                                    labelStyle: tema.textTheme.labelMedium?.copyWith(
                                      color: vm.carroceria == c ? p.moradoOscuro : p.tintaMedia,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    onSelected: vm.guardando
                                        ? null
                                        : (_) => vm.elegirCarroceria(c),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: vm.guardando ? null : _guardar,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      child: vm.guardando
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            )
                          : const Text('Guardar vehículo'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
