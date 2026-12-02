import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/formato.dart';
import '../../domain/validaciones_vehiculo.dart';
import '../../domain/vehiculo.dart';

/// Pide el nuevo kilometraje. Devuelve el valor escrito o null si se canceló.
/// La regla "no puede ser menor al actual" la aplica el caso de uso.
Future<int?> pedirNuevoKm(BuildContext context, Vehiculo vehiculo) {
  return showDialog<int>(
    context: context,
    builder: (_) => _DialogoActualizarKm(vehiculo: vehiculo),
  );
}

class _DialogoActualizarKm extends StatefulWidget {
  const _DialogoActualizarKm({required this.vehiculo});

  final Vehiculo vehiculo;

  @override
  State<_DialogoActualizarKm> createState() => _DialogoActualizarKmState();
}

class _DialogoActualizarKmState extends State<_DialogoActualizarKm> {
  final _form = GlobalKey<FormState>();
  late final _km = TextEditingController(text: '${widget.vehiculo.km}');

  @override
  void dispose() {
    _km.dispose();
    super.dispose();
  }

  void _aceptar() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, int.parse(_km.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Actualizar kilometraje'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.vehiculo.nombre} · actual: ${enKm(widget.vehiculo.km)}'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _km,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: ValidacionesVehiculo.km,
              onFieldSubmitted: (_) => _aceptar(),
              decoration: const InputDecoration(labelText: 'Nuevo kilometraje', suffixText: 'km'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _aceptar, child: const Text('Guardar')),
      ],
    );
  }
}
