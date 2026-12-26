# Arquitectura

Shudian es una app Flutter sin backend ni cuentas. Todo vive en el
almacenamiento privado de la app y funciona sin conexión.

## Capas

```
lib/
  core/       tema (colores y fuentes en un solo lugar), router, widgets comunes
  data/       Dart puro, sin Flutter: modelos, almacenamiento, importación
    model/      Work, Progress, Collection, HistoryEntry, Settings
    storage/    AtomicFile, LibraryStore, HistoryLog, CoverCache, migraciones
    mihon/      .proto generado, lector de .tachibk, mapeo y plan de importación
    backup/     exportar e importar los datos de Shudian
  domain/     LibraryRepository: aplica cambios, escribe el historial y guarda
  features/   pantallas: inicio, estantes, libro, búsqueda, ajustes, importación
```

`data/` no importa Flutter, así que sus pruebas corren con `flutter test`
sin dispositivo ni widgets.

## Modelo

Una **obra** (`Work`) tiene: `id` (ULID), `kind` (`anime`, `manga`; después
`movie`, `series`, `game`), `title`, `altTitles`, `status`, `progress`
(`current`, `total`, `unit`), `rating` (0,5 a 10 en medios puntos),
`tags`, `collectionIds`, `comments` (entradas con fecha), `cover`
(`url` y hash de la miniatura), `relations`, `rereads`, `externalRefs`
(para reconocer la obra al reimportar), `extra` (campos futuros por tipo),
`createdAt` y `updatedAt`.

Estados: pendiente, en curso, terminado, pausado, abandonado y
"visto, no lo recuerdo".

## Archivos

| Archivo | Contenido |
|---|---|
| `library.json.gz` | Estado actual: `schema`, `seq`, obras y colecciones |
| `settings.json` | Tema, animaciones, límite de caché |
| `history.jsonl` | Un cambio por línea |
| `history/<desde>-<hasta>.jsonl.gz` | Bloques rotados del historial |
| `thumbs/<sha256>.webp` | Miniaturas, una por contenido |

Línea del historial:

```json
{"seq":1235,"at":"2026-12-28T10:00:00Z","work":"01J...","op":"set","field":"status","old":"planned","new":"inProgress","msg":null}
```

Operaciones: `create`, `delete`, `set`, `add` y `remove` (listas),
`restore` (con `restoredFrom`), `reread` y `note` (un mensaje añadido
después a un cambio anterior).

Orden de escritura: primero la línea del historial (con `flush` a disco),
después, un momento más tarde, la biblioteca con archivo temporal y
renombrado. Así una ráfaga de cambios escribe la biblioteca una sola vez, y
la app la guarda al instante al pasar a segundo plano. Al abrir, si el
historial va por delante del `seq` de la biblioteca, se reaplican las
líneas pendientes, así una caída no pierde cambios.

Una línea a medio escribir al final del historial se descarta al abrir.
Una rotación interrumpida (bloque escrito, `history.jsonl` sin vaciar) se
corrige quitando las líneas que ya están en el bloque.

El formato del historial va ligado al esquema de la biblioteca: una
migración de esquema transforma también los bloques si hace falta.

## Importación de Mihon

El `.proto` se transcribe de los modelos de copia de seguridad de Mihon
(`app/src/main/java/eu/kanade/tachiyomi/data/backup/models/`) con los mismos
números de campo, fijado a un commit. Antes de guardar hay una vista previa.
Al reimportar, una obra se reconoce por su referencia externa o, si no la
tiene, por su título (con confirmación). Solo se actualizan los datos que
vienen de Mihon; la nota, los comentarios, las etiquetas y el estado propios
no se tocan.

## Importar una exportación de Shudian

Se fusiona con la biblioteca actual. Si una obra cambió en los dos lados,
la app lo muestra como conflicto y deja elegir qué valor conservar.
