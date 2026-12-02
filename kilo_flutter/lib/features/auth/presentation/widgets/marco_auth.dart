import 'package:flutter/material.dart';

/// Marco común de Sign in y Sign up: logo, título y formulario centrado
/// con un ancho máximo (se ve bien en teléfono, tablet u horizontal).
class MarcoAuth extends StatelessWidget {
  const MarcoAuth({super.key, required this.titulo, required this.subtitulo, required this.hijo});

  final String titulo;
  final String subtitulo;
  final Widget hijo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.speed_rounded, size: 56, color: tema.colorScheme.primary,
                      semanticLabel: 'Logo de Kilo'),
                  const SizedBox(height: 12),
                  Text(titulo,
                      style: tema.textTheme.headlineSmall, textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(subtitulo,
                      style: tema.textTheme.bodyMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  hijo,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
