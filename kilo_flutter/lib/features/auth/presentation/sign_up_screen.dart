import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/aviso_error.dart';
import '../domain/validaciones.dart';
import 'sign_up_view_model.dart';
import 'widgets/campo_password.dart';
import 'widgets/marco_auth.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmacion = TextEditingController();

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _password.dispose();
    _confirmacion.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final resultado = await context.read<SignUpViewModel>().registrarse(
          nombre: _nombre.text,
          email: _email.text,
          password: _password.text,
        );
    if (!mounted) return;
    if (resultado == ResultadoRegistro.confirmarCorreo) {
      // Parámetro de consulta: Sign in muestra el aviso.
      context.go(Uri(
        path: '/sign-in',
        queryParameters: {'mensaje': 'Cuenta creada. Revisa tu correo para confirmarla.'},
      ).toString());
    }
    // sesionAbierta: el router redirige solo a la pantalla principal.
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SignUpViewModel>();
    return MarcoAuth(
      titulo: 'Crea tu cuenta',
      subtitulo: 'Tus vehículos y mantenimientos quedan guardados en la nube',
      hijo: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (vm.error != null) AvisoError(vm.error!),
              TextFormField(
                controller: _nombre,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: ValidacionesAuth.nombre,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: ValidacionesAuth.email,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              CampoPassword(
                controller: _password,
                etiqueta: 'Contraseña',
                validator: ValidacionesAuth.password,
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: 16),
              CampoPassword(
                controller: _confirmacion,
                etiqueta: 'Repite la contraseña',
                validator: (v) => ValidacionesAuth.confirmacion(v, _password.text),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _enviar(),
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: vm.cargando ? null : _enviar,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                child: vm.cargando
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Text('Crear cuenta'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: vm.cargando ? null : () => context.go('/sign-in'),
                child: const Text('¿Ya tienes cuenta? Inicia sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
