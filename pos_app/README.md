# POS Sucursal — app móvil

App Flutter del POS multi-sucursal. Es el cliente del backend Django de `../pos_backend/`
y está pensada para usarse en el mostrador desde un teléfono Android.

El contrato de la API está en [`docs/api_contracts.md`](docs/api_contracts.md) y el esquema
OpenAPI en `docs/openapi.yaml`. **El backend es la fuente de verdad.**

## Requisitos

- Flutter estable (probado con 3.41.7, Dart 3.11.5).
- Android SDK con `adb` en el `PATH`.
- El backend corriendo (ver `../CLAUDE.md`): `python manage.py runserver`.

## Preparar el proyecto

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

Los archivos `*.g.dart` y `*.freezed.dart` se generan: no se editan a mano.

## Ejecutar en un teléfono Android físico

Activa primero las **Opciones de desarrollador** y la **Depuración USB** en el teléfono, conéctalo
y acepta el aviso "¿Permitir depuración USB?". `adb devices` debe mostrarlo como `device`.

### Método principal: USB

```bash
scripts/run_device.sh            # Linux / macOS
scripts\run_device.ps1           # Windows (PowerShell)
```

El script ejecuta `adb reverse tcp:8000 tcp:8000`, de modo que `http://localhost:8000` en el
teléfono llega al backend del PC, y luego lanza
`flutter run --dart-define=API_BASE_URL=http://localhost:8000`.

`adb reverse` se pierde al desconectar el cable: vuelve a ejecutar el script.

### Método alternativo: Wi-Fi (misma red)

1. Arranca el backend escuchando en todas las interfaces:
   `python manage.py runserver 0.0.0.0:8000`
2. Lanza la app con `wifi`: el script lee por adb la IP del teléfono y usa la del PC en esa misma
   red, así que sirve igual al cambiar de Wi-Fi.

```bash
scripts/run_device.sh wifi
scripts\run_device.ps1 wifi
```

La IP queda fija al compilar: al cambiar de red hay que volver a ejecutar el script (un hot
restart no basta). En desarrollo el backend acepta cualquier host, así que no hay que tocar
`pos_backend/.env`. Si la detección falla, indica la IP a mano en lugar de `wifi`
(`scripts/run_device.sh 192.168.1.50`).

El tráfico HTTP sin cifrar solo está permitido en compilaciones de depuración
(`android/app/src/debug/AndroidManifest.xml`). Una compilación release exige HTTPS.

### Otro puerto u opciones de Flutter

```bash
API_PORT=8001 scripts/run_device.sh           # el backend escucha en otro puerto
scripts/run_device.sh "" -d <device_id>       # USB, eligiendo el dispositivo
```

## Vista previa de diseño

En depuración se puede abrir `DesignPreviewScreen` (`/design-preview`) desde el enlace bajo el
botón de ingreso o desde la pestaña Más: un catálogo de todos los componentes globales con datos
de ejemplo, sin llamar al backend. Sirve para revisar colores, tipografía, tarjetas y estados.

## Primer uso

La app abre en el login. Entra con un usuario del backend (por ejemplo el creado con
`python manage.py createsuperuser`, que queda como gerente con acceso a todas las sucursales):

- Si el negocio no tiene sucursales, un gerente pasa a crear la primera.
- Con una sola sucursal activa se entra directo a Inicio.
- Un gerente con acceso a todas y varias sucursales elige en cuál trabajar.

## Tests y verificación

```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze            # debe terminar sin advertencias
flutter test               # tests unitarios y de widgets
flutter build apk --debug  # debe compilar
```

El test de integración (`integration_test/`) llega en la última fase y se ejecuta en el teléfono
con `adb reverse` activo: `flutter test integration_test -d <device_id>`.
