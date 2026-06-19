# Inventree Local

Sistema de inventario **standalone** (sin servidor) multiplataforma, inspirado en
[InvenTree-app](https://github.com/inventree/inventree-app), pero con base de datos
**local SQLite** propia. Corre de forma nativa en **Windows** y **Android** desde el
mismo código fuente (Flutter).

## Funcionalidades

- Gestión de **Artículos** (nombre, SKU, descripción, precio, stock mínimo)
- Gestión de **Categorías** y **Ubicaciones**
- **Movimientos de stock**: entradas, salidas y ajustes, con historial
- **Dashboard**: total de artículos, alertas de stock bajo, valor total del inventario
- Búsqueda de artículos por nombre o SKU
- Interfaz adaptable: barra inferior en móvil, menú lateral en escritorio
- Todo funciona **sin conexión a internet** (base de datos local)

## Requisitos previos

1. Instalar el [Flutter SDK](https://docs.flutter.dev/get-started/install) (canal estable).
2. Verificar la instalación:
   ```bash
   flutter doctor
   ```
3. Para **Windows**: habilitar soporte de escritorio
   ```bash
   flutter config --enable-windows-desktop
   ```
4. Para **Android**: tener Android Studio / SDK instalado, o un dispositivo/emulador conectado.

## Instalación del proyecto

```bash
cd inventree_local
flutter pub get
```

## Ejecutar en Windows

```bash
flutter run -d windows
```

Para generar el ejecutable de distribución (.exe):

```bash
flutter build windows
```

El ejecutable quedará en `build/windows/x64/runner/Release/`.

## Ejecutar en Android

Conecta un dispositivo por USB (con depuración USB activada) o abre un emulador, luego:

```bash
flutter run -d android
```

Para generar el APK instalable:

```bash
flutter build apk --release
```

El APK quedará en `build/app/outputs/flutter-apk/app-release.apk`.

## Estructura del proyecto

```
lib/
  db/app_database.dart       -> Conexión SQLite (sqflite + sqflite_common_ffi)
  models/                    -> Category, StockLocation, InventoryItem, StockMovement
  services/                  -> Lógica CRUD para cada modelo
  screens/
    home_screen.dart         -> Navegación principal (responsive)
    dashboard_screen.dart    -> Resumen / estadísticas
    items_screen.dart        -> Listado y búsqueda de artículos
    item_edit_screen.dart    -> Crear/editar artículo
    item_detail_screen.dart  -> Detalle, movimientos de stock, historial
    categories_screen.dart   -> CRUD de categorías
    locations_screen.dart    -> CRUD de ubicaciones
  main.dart                  -> Punto de entrada
```

## ¿Dónde se guardan los datos?

La base de datos SQLite (`inventory.db`) se guarda en la carpeta de documentos de la
aplicación en cada plataforma (gestionada automáticamente por `path_provider`), dentro
de una subcarpeta `InventreeLocal`. No requiere ningún servidor externo.

## Notas sobre la diferencia con InvenTree-app original

InvenTree-app (el repositorio original) es un **cliente** que se conecta por API REST
a un servidor InvenTree ya existente (Python/Django) — no tiene base de datos propia.
Este proyecto, en cambio, es un sistema **autocontenido**: toda la lógica y los datos
viven en el dispositivo, así que no necesitas levantar ningún servidor ni Docker.

Si en el futuro quieres sincronizar entre varios dispositivos o añadir un backend
(API REST con FastAPI/Django y PostgreSQL), la capa `services/` está diseñada para
poder sustituirse fácilmente por llamadas HTTP sin tocar las pantallas.
