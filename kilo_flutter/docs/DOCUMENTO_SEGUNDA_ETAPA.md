# Kilo · Segunda etapa: Flutter y datos remotos

Contenido para el documento Word de la entrega. Completar los integrantes y pegar
las capturas en la sección 11.

**Repositorio:** https://github.com/BryanSLc/PROYECTO_APPS_MOVILES (carpeta `kilo_flutter/`)

## 1. Tema y problema

Los dueños de vehículos olvidan cuándo cambiaron el aceite, las llantas o los frenos, y
terminan haciendo el mantenimiento tarde (más gasto y riesgo) o antes de tiempo. **Kilo**
registra cada mantenimiento y, con el kilometraje actual, calcula qué piezas están
**vencidas**, **próximas** (80 % a 99 % de su intervalo) o **al día**. Una pieza vence por
kilometraje o por tiempo, lo que ocurra primero.

En la primera etapa Kilo era una app nativa (Kotlin, Room, datos solo en el teléfono). En
esta etapa se rehízo en Flutter y los datos viven en un servicio remoto con usuarios propios.

## 2. Usuarios

- **Conductor / dueño de vehículo:** se registra, agrega sus vehículos, actualiza el
  kilometraje y registra los mantenimientos. Solo ve sus propios datos.
- **Administrador del catálogo (equipo):** mantiene el catálogo de piezas e intervalos
  directamente en Supabase. No usa la app para esto.

## 3. Flujo principal

1. Sign up o Sign in.
2. Vehículos → agregar un vehículo (marca, modelo, año, placa, tipo, km). Tocar un
   vehículo lo deja como "vehículo activo".
3. Inicio ("Tu vehículo") → el vehículo activo, su kilometraje y cuántas piezas están
   vencidas, próximas, al día o sin datos. Tocar un estado muestra esas piezas.
4. Tocar una pieza → registrar mantenimiento (pieza, fecha, km, nota). Al volver, Inicio
   vuelve a consultar al servicio remoto y muestra el estado recalculado.
5. "Ver historial" → detalle del vehículo con el estado de cada pieza y el historial.
6. "Actualizar km" cuando el odómetro avanza.

## 4. Pantallas

| Pantalla | Ruta (go_router) | Acceso |
| --- | --- | --- |
| Sign in | `/sign-in?desde=&mensaje=` | Pública |
| Sign up | `/sign-up` | Pública |
| Inicio: vehículo activo y resumen por estado (consulta transaccional) | `/inicio` | Requiere sesión |
| Mis vehículos (maestra 2) | `/vehiculos` | Requiere sesión |
| Agregar vehículo | `/vehiculos/nuevo` | Requiere sesión |
| Ajustes: tema y cerrar sesión | `/ajustes` | Requiere sesión |
| Catálogo de piezas (maestra 1) | `/ajustes/piezas` | Requiere sesión |
| Detalle del vehículo: estado + historial (consulta transaccional) | `/vehiculos/:id` | Requiere sesión |
| Registrar mantenimiento (registro transaccional) | `/vehiculos/:id/registrar?pieza=` | Requiere sesión |

Parámetros: `:id` (parámetro de ruta), `?pieza=` (pieza preseleccionada al tocar una
pieza en Inicio o en el detalle), `?desde=` (a dónde volver después de iniciar sesión) y `?mensaje=`
(aviso tras registrarse).

## 5. Entidades y relaciones

```
piezas (maestra 1)          vehiculos (maestra 2)
  id                          id
  nombre (único)              user_id → auth.users
  intervalo_km                nombre, placa (única por usuario)
  intervalo_meses (opcional)  carroceria, km
        │                            │
        └──────────┐      ┌──────────┘
                   ▼      ▼
            mantenimientos (transaccional)
              id, user_id
              vehiculo_id → vehiculos (on delete cascade)
              pieza_id    → piezas
              fecha (no futura), km, nota
```

Un vehículo tiene muchos mantenimientos; una pieza aparece en muchos mantenimientos;
cada mantenimiento relaciona exactamente una pieza con un vehículo.

## 6. Operaciones elegidas y justificación

| Entidad | Operaciones | Justificación |
| --- | --- | --- |
| Piezas | Consultar | Es un catálogo común con intervalos recomendados; si cada usuario lo editara, los estados dejarían de ser comparables. Lo administra el equipo en Supabase. |
| Vehículos | Consultar (lista y uno), crear, actualizar km, eliminar | El usuario gestiona sus vehículos. Solo se edita el km porque es lo único que cambia con el uso; la placa o el modelo no cambian. Eliminar borra su historial (cascade). |
| Mantenimientos | Registrar, consultar por vehículo, eliminar | Registrar y consultar son el núcleo de la app. Eliminar corrige un registro equivocado. No se edita: se elimina y se vuelve a registrar, así el historial es fiel a lo que pasó. |

Reglas de negocio (casos de uso en `domain/`):

- `ActualizarKilometraje`: el kilometraje nunca puede bajar.
- `RegistrarMantenimiento`: la fecha no puede ser futura y el km del cambio no puede ser
  mayor al km actual del vehículo ("Primero actualiza el kilometraje").
- `CalcularEstadoPiezas`: avance por km y por tiempo; se toma el mayor (≥ 100 % vencido,
  80–99 % próximo, < 80 % al día, sin registros = sin datos).

## 7. Autenticación y sesión

- **Servicio:** Supabase Auth (correo y contraseña). Emite un **JWT** que el SDK envía en
  cada solicitud a la base de datos.
- **Protección de datos:** Row Level Security en las tres tablas. Cada usuario solo puede
  leer y modificar sus vehículos y mantenimientos (`user_id = auth.uid()`); el catálogo es
  de solo lectura para usuarios autenticados. Aunque alguien conozca la clave publicable,
  sin sesión no ve datos.
- **Rutas protegidas:** `go_router` escucha a `SesionViewModel` (`refreshListenable`) y su
  `redirect` manda a Sign in cualquier ruta protegida sin sesión, recordando a dónde iba.
- **Restaurar sesión:** la sesión (JWT y refresh token) se guarda **cifrada** con
  `flutter_secure_storage` (`core/storage/sesion_segura.dart`), no en shared_preferences.
  Al abrir la app, Supabase la restaura y renueva el token.
- **Cerrar sesión:** en Ajustes (con confirmación); borra la sesión
  guardada y el router vuelve a Sign in.

## 8. Servicio remoto

- **Supabase** (PostgreSQL + PostgREST + Auth) con el SDK oficial `supabase_flutter`.
- Cada funcionalidad tiene su servicio (`*_service.dart`), única clase que usa el SDK.
  Las consultas usan `Future` y `async/await`, reciben JSON (`Map<String, dynamic>`) y
  tienen un tiempo máximo de 15 s.
- Los repositorios convierten el JSON en entidades y cualquier error (sin red, tiempo
  agotado, credenciales, RLS, datos duplicados) en un `Failure` con mensaje en español.
- **Sin datos offline:** no hay base de datos local ni caché. Cada pantalla vuelve a
  consultar al servicio al abrirse, al deslizar hacia abajo y después de cada cambio.
  Si no hay red se muestra el error con el botón **Reintentar**.
- **Claves:** la URL y la clave publicable llegan por `--dart-define-from-file=env.json`;
  `env.json` está en `.gitignore`. En el repositorio solo está `env.example.json`.

## 9. Arquitectura

Organización por funcionalidad (`features/auth`, `vehiculos`, `piezas`,
`mantenimientos`, `ajustes`) con tres capas cada una:

```
Vista (Screen)  ──watch/acciones──▶  ViewModel (ChangeNotifier)
                                          │ usa
                                          ▼
                              Caso de uso / Repositorio (contrato, domain/)
                                          │ implementado por
                                          ▼
                              RepositoryImpl (data/) ──▶ Service (SDK Supabase) ──▶ Supabase
```

- **Vistas:** reciben estado y acciones del ViewModel; nunca llaman al servicio.
- **ViewModels:** `ChangeNotifier` con estados **cargando, datos, vacío y error**. No hacen
  solicitudes remotas: usan repositorios y casos de uso.
- **Provider:** `app.dart` crea servicios → repositorios → casos de uso y los entrega con
  `Provider`; cada ruta crea su ViewModel con `ChangeNotifierProvider` leyendo esas
  dependencias (`context.read`). Ningún ViewModel crea sus dependencias.
- **shared_preferences:** solo para el tema (claro u oscuro). El vehículo activo de Inicio
  se guarda solo en memoria (`VehiculoActivo`), no en el teléfono.

## 10. Herramientas

Flutter 3.47 · Dart 3.13 · Visual Studio Code · emulador Android · Git y GitHub ·
`supabase_flutter` · `go_router` · `provider` · `flutter_secure_storage` ·
`shared_preferences` · `intl` · `flutter_test` · `mocktail`.

### Puntos opcionales

- **Diseño:** mismos colores, tipografía, ícono y pantallas que la app nativa de Kilo
  (pestañas Inicio, Vehículos y Ajustes), en modo claro y oscuro.

- **Diseño adaptable:** desde 720 dp de ancho (tablet o teléfono en horizontal) la barra
  inferior pasa a riel lateral y los vehículos se muestran en columnas; desde 1000 dp el
  detalle muestra estado e historial lado a lado. Los formularios tienen ancho máximo.
- **Pruebas automatizadas:** `flutter test` (36 pruebas) con `mocktail`: ViewModels de
  Sign in y Vehículos (datos, vacío, error y reintento), casos de uso, protección de rutas,
  Inicio (conteo por estado) y pantallas sin desbordes en 400×800, 800×400 y 1280×800. No dependen de la API.
- **Accesibilidad:** botones de íconos con etiqueta (tooltip), tarjetas con descripción
  para lectores de pantalla, estados con ícono además de
  color, colores con contraste suficiente, tamaño de toque de 48 dp y anuncios de errores
  para lectores de pantalla. Verificado con `androidTapTargetGuideline` y
  `labeledTapTargetGuideline`.

## 11. Evidencias 

1. Sign up y Sign in.
2. Mis vehículos y Catálogo de piezas (las dos maestras).
3. Registrar mantenimiento → aparece en el historial al volver a consultar.

    ![Registrar mantenimiento](capturas/flutter_01.png)

    ![Registrar mantenimiento](capturas/flutter_02.png)

    ![Historial actualizado](capturas/flutter_03.png)
    
4. La fila nueva en la tabla `mantenimientos` del panel de Supabase.

    ![Tablas en Supabase](capturas/flutter_04.png)

5. Modo avión: error de red con el botón Reintentar.

    ![Inicio sin conexión](capturas/flutter_05.jpg)

    ![Sign in sin conexión](capturas/flutter_05b.jpg)

6. Pantalla en horizontal (diseño adaptable).

    ![Inicio en horizontal](capturas/flutter_06.jpeg)

7. Resultado de `flutter test`.

    ![Resultado de flutter test](capturas/flutter_07.png)
