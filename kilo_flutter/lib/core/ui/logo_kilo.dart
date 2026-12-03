import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logo de Kilo: cuadro morado con la K blanca, igual al ícono de la app.
class LogoKilo extends StatelessWidget {
  const LogoKilo({super.key, this.tamano = 72});

  final double tamano;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo de Kilo',
      image: true,
      child: Container(
        width: tamano,
        height: tamano,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppTheme.moradoMarca,
          borderRadius: BorderRadius.circular(tamano * 0.28),
        ),
        child: ExcludeSemantics(
          child: Text(
            'K',
            style: TextStyle(
              color: Colors.white,
              fontSize: tamano * 0.47,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}
