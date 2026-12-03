import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/rutas.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/sesion_view_model.dart';
import '../../auth/presentation/widgets/boton_cerrar_sesion.dart';
import 'tema_view_model.dart';

/// Ajustes ("Configuración"), con el diseño de la app nativa: tema oscuro,
/// catálogo de piezas (entidad maestra 1) y cerrar sesión.
class AjustesScreen extends StatelessWidget {
  const AjustesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = PaletaKilo.de(context);
    final temaVm = context.watch<TemaViewModel>();
    final sesion = context.watch<SesionViewModel>();
    final oscuro = tema.brightness == Brightness.dark;
    final suave = tema.textTheme.bodySmall?.copyWith(color: p.tintaSuave);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Semantics(
                  header: true,
                  child: Text('Configuración', style: tema.textTheme.headlineSmall),
                ),
                Text('Se guarda en este dispositivo', style: suave),
                const SizedBox(height: 16),
                Card(
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    title: const Text('Tema oscuro'),
                    subtitle: const Text('Cambia entre el modo claro y el oscuro'),
                    value: oscuro,
                    onChanged: (v) => temaVm.cambiar(v ? ThemeMode.dark : ThemeMode.light),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: Icon(Icons.build_rounded, color: p.morado),
                        title: const Text('Catálogo de piezas'),
                        subtitle: const Text('Cada cuánto se cambia cada pieza'),
                        trailing: Icon(Icons.chevron_right_rounded, color: p.tintaTenue),
                        onTap: () => context.go(Rutas.piezas),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: Icon(Icons.logout_rounded, color: p.rojoVencido),
                        title: Text('Cerrar sesión', style: TextStyle(color: p.rojoVencido)),
                        subtitle: Text(sesion.usuario?.email ?? ''),
                        enabled: !sesion.cerrando,
                        onTap: () => cerrarSesionConConfirmacion(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'El tema se guarda en este dispositivo. Tus vehículos y mantenimientos '
                  'se guardan en tu cuenta en la nube (Supabase), no en el teléfono.',
                  style: suave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
