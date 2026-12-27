# Shudian 书店

Librería personal para registrar el anime y el manga que he visto o leído,
con comentarios e historial de cambios. Sin cuentas, sin servidor y sin
conexión: todo queda en el teléfono.

## Funciones

En construcción (versión 1):

- Fichas con título, tipo, estado, progreso, nota, comentarios y etiquetas.
- Colecciones propias, búsqueda y filtros.
- Historial por obra: ver cambios, añadir mensajes, restaurar valores.
- Importar copias de seguridad de Mihon (`.tachibk`).
- Exportar e importar todos los datos.
- Temas Neón rosa, Marino y Papel.

## Instalar

Descarga `shudian-vX.Y.Z.apk` de la última versión en las releases de
[DonLuizKv/shudian-releases](https://github.com/DonLuizKv/shudian-releases/releases/latest)
y ábrelo en el teléfono. Desde la 1.0.0 la app avisa de las versiones nuevas y
las instala desde Ajustes → Actualizaciones; tus datos no se tocan.

## Desarrollo

Requisitos: Flutter 3.50 (Dart 3.14) y el SDK de Android.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

La arquitectura y el modelo de datos están en
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

### Fuentes e icono

Las fuentes van dentro de la app (SIL Open Font License, en
`assets/fonts/licenses/`). Se generan desde Google Fonts con pesos fijos y
solo caracteres latinos:

```powershell
python -m pip install --user fonttools
python tool/assets/build_fonts.py
python tool/assets/build_icons.py              # propuestas de icono en assets/branding/
powershell -File tool/assets/preview_icons.ps1 # vista previa con máscara de lanzador
```

El carácter 书 del icono es el trazado de Noto Serif SC, no un dibujo.

### Esquema de Mihon

`proto/mihon_backup.proto` sigue los modelos de Mihon v0.21.3. Para regenerar
las clases Dart (se suben al repositorio, compilar no necesita `protoc`):

```powershell
dart pub global activate protoc_plugin
powershell -File tool/proto/generate.ps1   # usa protoc del PATH o de tool/.cache/protoc
```


Vista rápida de las pantallas, sin teléfono, con datos de ejemplo en los tres temas:

```powershell
flutter test tool/screens/screens_test.dart   # PNG en tool/.cache/screens/
```

## Publicar una versión

Con [Versioner](../Versioner) (`Versioner/projects/shudian.yaml`):

```powershell
versioner release shudian patch --dry-run
versioner release shudian patch      # o minor, major, x.y.z
```

Las notas salen de la sección `## [X.Y.Z]` de [CHANGELOG.md](CHANGELOG.md):
solo funciones, correcciones y problemas conocidos. El APK de release se firma
con la llave de `~/.shudian-signing/keystore.properties`, fuera del repositorio;
sin ella la compilación de release falla. Guarda una copia: sin la misma llave,
la app instalada no puede actualizarse.

El icono sale de `assets/branding/icon_shu_*` con
`python tool/assets/build_android_icon.py` y
`powershell -File tool/assets/render_legacy_icons.ps1`.
