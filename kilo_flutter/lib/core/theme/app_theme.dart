import 'package:flutter/material.dart';

/// Tema de Kilo: los mismos colores y tipografía de la app nativa
/// (Kilo/app/src/main/java/com/kilo/kilo/ui/theme/Color.kt, Theme.kt y Type.kt).
class AppTheme {
  const AppTheme._();

  /// Morado de la marca (ícono y pantalla de arranque).
  static const moradoMarca = Color(0xFF6D28D9);

  static ThemeData claro() => _tema(PaletaKilo.clara, Brightness.light);
  static ThemeData oscuro() => _tema(PaletaKilo.oscura, Brightness.dark);

  static ThemeData _tema(PaletaKilo p, Brightness brillo) {
    final claro = brillo == Brightness.light;
    final colores = ColorScheme(
      brightness: brillo,
      primary: p.morado,
      onPrimary: p.sobreMorado,
      primaryContainer: p.moradoSuave,
      onPrimaryContainer: p.moradoOscuro,
      secondary: p.morado,
      onSecondary: p.sobreMorado,
      secondaryContainer: p.moradoSuave,
      onSecondaryContainer: claro ? p.moradoOscuro : p.tinta,
      tertiary: p.verdeAlDia,
      onTertiary: p.superficie,
      error: p.rojoVencido,
      onError: claro ? Colors.white : p.fondo,
      errorContainer: p.rojoVencidoFondo,
      onErrorContainer: p.rojoVencido,
      surface: p.superficie,
      onSurface: p.tinta,
      onSurfaceVariant: p.tintaSuave,
      surfaceContainerLowest: p.fondo,
      surfaceContainerLow: p.superficie,
      surfaceContainer: p.superficie,
      surfaceContainerHigh: p.superficieSuave,
      surfaceContainerHighest: p.superficieSuave,
      outline: p.bordeCampo,
      outlineVariant: p.borde,
      inverseSurface: p.tinta,
      onInverseSurface: p.superficie,
      inversePrimary: p.moradoSuave,
      surfaceTint: Colors.transparent,
    );

    final base = claro ? Typography.material2021().black : Typography.material2021().white;
    final texto = _tipografia(base.apply(bodyColor: p.tinta, displayColor: p.tinta));

    final esquinas = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final bordeCampo = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: p.bordeCampo),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brillo,
      colorScheme: colores,
      textTheme: texto,
      scaffoldBackgroundColor: p.fondo,
      canvasColor: p.fondo,
      dividerColor: p.borde,
      // Tamaño de toque mínimo de 48 dp en botones e íconos (accesibilidad).
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.fondo,
        foregroundColor: p.tinta,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: texto.headlineSmall,
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: p.superficie,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.borde),
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: texto.titleSmall,
        subtitleTextStyle: texto.bodySmall?.copyWith(color: p.tintaSuave),
        iconColor: p.tintaMedia,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.superficie,
        border: bordeCampo,
        enabledBorder: bordeCampo,
        focusedBorder: bordeCampo.copyWith(borderSide: BorderSide(color: p.morado, width: 2)),
        errorBorder: bordeCampo.copyWith(borderSide: BorderSide(color: p.rojoVencido)),
        focusedErrorBorder: bordeCampo.copyWith(
          borderSide: BorderSide(color: p.rojoVencido, width: 2),
        ),
        labelStyle: TextStyle(color: p.tintaMedia),
        hintStyle: TextStyle(color: p.tintaTenue),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: esquinas,
          textStyle: texto.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: esquinas,
          side: BorderSide(color: p.borde),
          textStyle: texto.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: esquinas, textStyle: texto.labelLarge),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.morado,
        foregroundColor: p.sobreMorado,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.superficie,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.moradoSuave,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (estados) => IconThemeData(
            color: estados.contains(WidgetState.selected) ? p.morado : p.tintaTenue,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (estados) => texto.labelMedium?.copyWith(
            color: estados.contains(WidgetState.selected) ? p.morado : p.tintaTenue,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: p.superficie,
        indicatorColor: p.moradoSuave,
        selectedIconTheme: IconThemeData(color: p.morado),
        unselectedIconTheme: IconThemeData(color: p.tintaTenue),
        selectedLabelTextStyle: texto.labelMedium?.copyWith(color: p.morado),
        unselectedLabelTextStyle: texto.labelMedium?.copyWith(color: p.tintaTenue),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.superficieSuave,
        side: BorderSide(color: p.borde),
        labelStyle: texto.labelMedium?.copyWith(color: p.tintaMedia),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.superficie,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.superficie,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.borde),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.tinta,
        contentTextStyle: texto.bodyMedium?.copyWith(color: p.superficie),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: DividerThemeData(color: p.borde, space: 1, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.morado),
    );
  }

  /// Tamaños y pesos de Type.kt de la app nativa.
  static TextTheme _tipografia(TextTheme base) => base.copyWith(
    headlineSmall: base.headlineSmall?.copyWith(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    titleLarge: base.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
    titleMedium: base.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
    titleSmall: base.titleSmall?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 14),
    bodySmall: base.bodySmall?.copyWith(fontSize: 13),
    labelLarge: base.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    labelMedium: base.labelMedium?.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
    labelSmall: base.labelSmall?.copyWith(fontSize: 11.5, fontWeight: FontWeight.w600),
  );
}

/// Paleta de Kilo (PaletaClara y PaletaOscura de Color.kt). Va dentro del tema
/// como extensión: `PaletaKilo.de(context)` da la del modo claro u oscuro actual.
@immutable
class PaletaKilo extends ThemeExtension<PaletaKilo> {
  const PaletaKilo({
    required this.morado,
    required this.moradoOscuro,
    required this.moradoSuave,
    required this.sobreMorado,
    required this.tinta,
    required this.tintaMedia,
    required this.tintaSuave,
    required this.tintaTenue,
    required this.fondo,
    required this.superficie,
    required this.superficieSuave,
    required this.borde,
    required this.bordeCampo,
    required this.rojoVencido,
    required this.rojoVencidoFondo,
    required this.ambarProximo,
    required this.ambarProximoFondo,
    required this.verdeAlDia,
    required this.verdeAlDiaFondo,
    required this.grisSinDatos,
    required this.grisSinDatosFondo,
  });

  final Color morado, moradoOscuro, moradoSuave, sobreMorado;
  final Color tinta, tintaMedia, tintaSuave, tintaTenue;
  final Color fondo, superficie, superficieSuave, borde, bordeCampo;
  final Color rojoVencido, rojoVencidoFondo;
  final Color ambarProximo, ambarProximoFondo;
  final Color verdeAlDia, verdeAlDiaFondo;
  final Color grisSinDatos, grisSinDatosFondo;

  static const clara = PaletaKilo(
    morado: Color(0xFF6D28D9),
    moradoOscuro: Color(0xFF5B21B6),
    moradoSuave: Color(0xFFF5F2FE),
    sobreMorado: Color(0xFFFFFFFF),
    tinta: Color(0xFF16161C),
    tintaMedia: Color(0xFF4B4B57),
    tintaSuave: Color(0xFF84848F),
    tintaTenue: Color(0xFFA0A0AB),
    fondo: Color(0xFFF4F4F8),
    superficie: Color(0xFFFFFFFF),
    superficieSuave: Color(0xFFF7F7FA),
    borde: Color(0xFFE2E2EA),
    bordeCampo: Color(0xFF8E8E9C),
    rojoVencido: Color(0xFFDC2626),
    rojoVencidoFondo: Color(0xFFFDEAEA),
    ambarProximo: Color(0xFFB45309),
    ambarProximoFondo: Color(0xFFFDF3E3),
    verdeAlDia: Color(0xFF15803D),
    verdeAlDiaFondo: Color(0xFFE8F5EC),
    grisSinDatos: Color(0xFF8A8A97),
    grisSinDatosFondo: Color(0xFFF1F1F5),
  );

  static const oscura = PaletaKilo(
    morado: Color(0xFFA78BFA),
    moradoOscuro: Color(0xFFDDD6FE),
    moradoSuave: Color(0xFF2E2350),
    sobreMorado: Color(0xFF1F1147),
    tinta: Color(0xFFECECF1),
    tintaMedia: Color(0xFFC9C9D3),
    tintaSuave: Color(0xFFA1A1AD),
    tintaTenue: Color(0xFF8A8A96),
    fondo: Color(0xFF0F0F14),
    superficie: Color(0xFF1B1B22),
    superficieSuave: Color(0xFF24242C),
    borde: Color(0xFF3A3A45),
    bordeCampo: Color(0xFF6B6B78),
    rojoVencido: Color(0xFFF87171),
    rojoVencidoFondo: Color(0xFF3B1A1C),
    ambarProximo: Color(0xFFFBBF24),
    ambarProximoFondo: Color(0xFF3A2B10),
    verdeAlDia: Color(0xFF4ADE80),
    verdeAlDiaFondo: Color(0xFF143222),
    grisSinDatos: Color(0xFFA1A1AD),
    grisSinDatosFondo: Color(0xFF2A2A33),
  );

  /// Paleta del tema actual (la clara si el tema no la trae, por ejemplo en pruebas).
  static PaletaKilo de(BuildContext context) => Theme.of(context).extension<PaletaKilo>() ?? clara;

  @override
  PaletaKilo copyWith() => this;

  @override
  PaletaKilo lerp(PaletaKilo? other, double t) => t < 0.5 || other == null ? this : other;
}
