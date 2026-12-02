import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Env.configurado) {
    runApp(const _FaltaConfiguracion());
    return;
  }

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseKey,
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
