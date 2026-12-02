import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/storage/sesion_segura.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Env.configurado) {
    runApp(const _FaltaConfiguracion());
    return;
  }

  // La sesión (JWT) se guarda cifrada con flutter_secure_storage, nunca en
  // shared_preferences. Supabase la restaura sola al abrir la app.
  const almacen = FlutterSecureStorage();
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseKey,
    authOptions: const FlutterAuthClientOptions(
      localStorage: SesionSeguraStorage(almacen),
      pkceAsyncStorage: PkceSeguroStorage(almacen),
    ),
  );

  runApp(KiloApp(cliente: Supabase.instance.client));
}

/// Se muestra si se ejecutó la app sin `--dart-define-from-file=env.json`.
class _FaltaConfiguracion extends StatelessWidget {
  const _FaltaConfiguracion();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kilo',
      theme: AppTheme.claro(),
      home: const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                'Falta la configuración de Supabase.\n\n'
                'Copia env.example.json como env.json, completa SUPABASE_URL y '
                'SUPABASE_KEY, y ejecuta:\n\n'
                'flutter run --dart-define-from-file=env.json',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
