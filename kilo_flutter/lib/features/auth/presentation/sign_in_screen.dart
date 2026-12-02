import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/aviso_error.dart';
import '../domain/validaciones.dart';
import 'sign_in_view_model.dart';
import 'widgets/campo_password.dart';
import 'widgets/marco_auth.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, this.mensaje});

  /// Aviso opcional que llega por parámetro de la ruta (por ejemplo, tras registrarse).
  final String? mensaje;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    // Si sale bien, SesionViewModel cambia y go_router lleva a la pantalla protegida.
    await context.read<SignInViewModel>().iniciarSesion(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SignInViewModel>();
    return MarcoAuth(
      titulo: 'Inicia sesión',
      subtitulo: 'Controla el mantenimiento de tus vehículos',
      hijo: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.mensaje != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(widget.mensaje!, textAlign: TextAlign.center),
                ),
              if (vm.error != null) AvisoError(vm.error!),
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
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _enviar(),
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
                    : const Text('Entrar'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: vm.cargando ? null : () => context.go('/sign-up'),
                child: const Text('¿No tienes cuenta? Regístrate'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
