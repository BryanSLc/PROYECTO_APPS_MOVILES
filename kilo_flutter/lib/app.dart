import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';

/// Raíz de la app. Por ahora solo comprueba que hay conexión con Supabase;
/// la autenticación y la navegación llegan en los siguientes commits.
class KiloApp extends StatelessWidget {
  const KiloApp({super.key, required this.cliente});

  final SupabaseClient cliente;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kilo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro(),
      darkTheme: AppTheme.oscuro(),
      home: const Scaffold(
        body: Center(child: Text('Kilo · conectado a Supabase')),
      ),
    );
  }
}
