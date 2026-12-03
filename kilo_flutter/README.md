# Kilo · Flutter + Supabase

Segunda etapa de **Kilo**, la app de mantenimiento vehicular: ahora en Flutter
(Dart), con datos remotos en Supabase y desarrollada en Visual Studio Code.

El usuario registra sus vehículos y los mantenimientos que les hace; la app le dice
qué piezas están **vencidas**, **próximas** o **al día** (por kilometraje o por tiempo,
lo que ocurra primero). Todo se guarda en la nube: sin conexión la app avisa y ofrece
**Reintentar**, pero no guarda datos de negocio en el teléfono.

La descripción completa para el documento de la entrega está en
[`docs/DOCUMENTO_SEGUNDA_ETAPA.md`](docs/DOCUMENTO_SEGUNDA_ETAPA.md).

## Requisitos

- Flutter SDK 3.44 o superior (Dart 3.12+)
- Visual Studio Code con las extensiones **Flutter** y **Dart**
- Emulador Android o un teléfono con depuración USB
- Un proyecto de [Supabase](https://supabase.com) (plan gratuito)

## 1. Preparar Supabase (una sola vez, lo hace un integrante)

1. Crear un proyecto en Supabase.
2. En **SQL Editor** pegar el contenido de [`supabase/schema.sql`](supabase/schema.sql) y pulsar **Run**.
   Crea las tablas `piezas`, `vehiculos` y `mantenimientos`, sus políticas RLS y el catálogo de piezas.
3. En **Authentication → Sign In / Providers → Email**, para la demostración se recomienda
   desactivar **Confirm email** (si queda activo, la app pide confirmar el correo antes de entrar).
4. En **Project Settings → API Keys** copiar la **Project URL** y la **Publishable key**.
5. Crear las cuentas de demostración desde la propia app (Sign up). Sus contraseñas
   se comparten con el docente por el aula virtual, **nunca en el repositorio**.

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

## 4. Pruebas

```bash
flutter test
```

Prueban ViewModels, casos de uso, la protección de rutas y las pantallas con dobles de
prueba (`mocktail`): no necesitan internet ni Supabase.

## Estructura (por funcionalidad, con Clean Architecture + MVVM)

```
lib/
├── main.dart                 Inicia Supabase con la sesión cifrada
├── app.dart                  Provider entrega servicios → repositorios → casos de uso → ViewModels
├── core/
│   ├── config/               Env (URL y clave por --dart-define), tiempo máximo de red
│   ├── errors/failure.dart   Traduce errores de red/Auth/PostgREST a mensajes en español
│   ├── router/               go_router: rutas, parámetros y redirección por sesión
│   ├── storage/              Sesión (JWT) en flutter_secure_storage
│   ├── theme/ ui/ utils/     Tema, vistas de carga/vacío/error, formatos
└── features/
    ├── auth/                 Sign up, Sign in, cerrar sesión
    ├── vehiculos/            Entidad maestra 2
    ├── piezas/               Entidad maestra 1 (catálogo)
    ├── mantenimientos/       Entidad transaccional + estado de cada pieza
    ├── ajustes/              Tema claro/oscuro (shared_preferences, no crítico)
    └── inicio/               Inicio ("Tu vehículo") y barra de pestañas / riel lateral

Cada funcionalidad:
    data/          *_service.dart (SDK de Supabase) y *_repository_impl.dart
    domain/        entidades, contrato del repositorio y casos de uso
    presentation/  *_view_model.dart (ChangeNotifier) y *_screen.dart
```
