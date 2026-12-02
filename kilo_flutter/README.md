# Kilo · Flutter + Supabase

Segunda etapa de **Kilo**, la app de mantenimiento vehicular: ahora en Flutter
(Dart), con datos remotos en Supabase y desarrollada en Visual Studio Code.

## Requisitos

- Flutter SDK 3.44 o superior (Dart 3.12+)
- Visual Studio Code con las extensiones **Flutter** y **Dart**
- Emulador Android o un teléfono con depuración USB
- Un proyecto de [Supabase](https://supabase.com) (plan gratuito)

## 1. Preparar Supabase (una sola vez, lo hace un integrante)

1. Crear un proyecto en Supabase.
2. En **SQL Editor** pegar el contenido de [`supabase/schema.sql`](supabase/schema.sql) y pulsar **Run**.
   Crea las tablas `piezas`, `vehiculos` y `mantenimientos`, sus políticas RLS y el catálogo de piezas.
3. En **Project Settings → API Keys** copiar la **Project URL** y la **Publishable key**.

## 2. Configurar la app en cada computador

```bash
cd kilo_flutter
cp env.example.json env.json      # en PowerShell: Copy-Item env.example.json env.json
```

Completar `env.json` con la URL y la clave publicable. **`env.json` no se sube a Git** (está en `.gitignore`).

## 3. Ejecutar

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

En VS Code basta con **Run → Start Debugging (F5)**: la configuración "Kilo (debug)" de
`.vscode/launch.json` ya pasa `--dart-define-from-file=env.json`.

APK para entregar:

```bash
flutter build apk --release --dart-define-from-file=env.json
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.
