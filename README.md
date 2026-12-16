# patterns_codelab

Aplicación Flutter desarrollada para practicar **records**, **patterns**, **sealed classes** y **switch expressions** de Dart 3 renderizando un documento estructurado desde JSON con `material_ui` (Material 3).

## Qué hace la aplicación

- Decodifica un documento JSON embebido (`documentJson`) con metadatos (`title`, `modified`) y bloques tipados (`h1`, `p`, `checkbox`).
- Extrae y valida la estructura mediante pattern matching (`if-case` y `switch` exhaustivos).
- Muestra una vista responsive (adaptada para móvil y escritorio/web) con:
  - Encabezado con el título del documento, fecha relativa de modificación (`formatDate`) y contador de tareas completadas.
  - Renderizado diferenciado para encabezados (`HeaderBlock`), párrafos (`ParagraphBlock`) y listas de verificación (`CheckboxBlock`) interactivas en memoria durante la sesión.
  - Selección de texto habilitada (`SelectionArea`) y estados visuales para documento vacío o error de formato (`FormatException`).

## Estructura del proyecto

```text
patterns_codelab/
├── .github/
│   └── workflows/
│       └── deploy.yml   # Workflow de build y despliegue en GitHub Pages
├── lib/
│   ├── data.dart        # Modelos (Document, sealed class Block y subclases) y documentJson
│   └── main.dart        # UI (DocumentApp, DocumentScreen, BlockWidget y formatDate)
├── pubspec.yaml         # Dependencias (material_ui: ^1.1.0) y SDK Dart ^3.0.0
└── analysis_options.yaml
```

- **`lib/data.dart`**: Contiene `Document` (getter `metadata` y método `getBlocks()`), la jerarquía sellada `Block` (`HeaderBlock`, `ParagraphBlock`, `CheckboxBlock` con `Block.fromJson`) y la constante `documentJson`.
- **`lib/main.dart`**: Define el tema Material 3 en `DocumentApp`, la pantalla principal `DocumentScreen` (con manejo de estados vacío/error y overrides locales para checkboxes), los widgets de presentación (`_DocumentHeader`, `BlockWidget`, `_CheckboxBlockTile`) y `formatDate`.

## Requisitos y ejecución en local

### Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) con soporte para Dart `^3.0.0` y el paquete `material_ui` (`^1.1.0`).

### Pasos

1. Instalar dependencias:

   ```bash
   flutter pub get
   ```

2. (Opcional) Verificar análisis estático:

   ```bash
   flutter analyze
   ```

3. Ejecutar la aplicación en un dispositivo conectado o navegador:

   ```bash
   flutter run
   ```

## Compilación para Web

Para generar el build de producción en `build/web` (por ejemplo, para alojarlo bajo una subruta en GitHub Pages):

```bash
flutter build web --release --base-href "/NOMBRE_REPO/"
```

Reemplaza `NOMBRE_REPO` por el nombre exacto de tu repositorio en GitHub.

El repositorio también incluye [.github/workflows/deploy.yml](.github/workflows/deploy.yml), que ejecuta este build automáticamente en cada `push` a `main` y publica `build/web` en GitHub Pages (requiere configurar **Settings > Pages > Source: GitHub Actions**).

## Estado actual y mejoras pendientes

- **Estado de los datos (`lib/data.dart`)**: El bloque de la línea 136 en `documentJson` usa `{"p": "..."}` en lugar de `{"type": "p", "text": "..."}`, por lo que `Block.fromJson` lanza `FormatException('Unexpected JSON format')` y la interfaz muestra el estado de error (`_DocumentErrorState`) hasta que se corrija ese objeto JSON.
- **Persistencia**: Marcar o desmarcar tareas actualiza únicamente el estado temporal en memoria (`_checkedOverrides` en `DocumentScreen`), sin persistencia en almacenamiento local.
- **Pruebas automatizadas**: El proyecto aún no cuenta con un directorio `test/` ni pruebas unitarias o de widgets.
