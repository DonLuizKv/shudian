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

## Portadas

La ficha guarda solo la dirección de la portada. La miniatura WebP
(240 x 360, calidad 75, unos 10 a 20 KB) vive en `thumbs/<sha256>.webp`,
con nombre según su contenido: dos direcciones con la misma imagen comparten
archivo. `thumbs/index.json` relaciona direcciones y archivos y guarda el
último uso. Al pasar el límite de Ajustes se borran las menos usadas; se
vuelven a descargar al verlas. Las miniaturas no entran en el historial ni
en las exportaciones.

## Importación de Mihon

`proto/mihon_backup.proto` se transcribió campo a campo de los modelos de
Mihon v0.21.3 (`app/src/main/java/eu/kanade/tachiyomi/data/backup/models/`),
con los mismos números. Las clases Dart están en `lib/data/mihon/proto/`
y se regeneran con `tool/proto/generate.ps1`. Los campos que añaden
versiones más nuevas de Mihon se ignoran al leer.

- Solo entran los manga de la biblioteca de Mihon (`favorite`).
- Progreso: capítulos leídos y total, contando cada número de capítulo una
  vez (varios scanlators no duplican).
- Estado: pendiente sin leídos; terminado si la serie acabó y está todo
  leído; en curso en el resto.
- Categorías → estantes (por nombre, reutilizando los míos), géneros →
  etiquetas, notas → un comentario, portada → dirección.
- Cada obra guarda `externalRefs: mihon <source>:<url>`.

Antes de guardar hay una vista previa con nuevas, actualizadas, posibles
coincidencias (mismo título sin origen Mihon: "es la misma", "es otra" u
"omitir") y sin cambios. Al reimportar solo se actualiza lo que viene de
Mihon: más capítulos leídos (nunca menos), el total y la portada si no
había. Título, estado, nota, etiquetas, estantes y comentarios propios no
se tocan. Todo queda en el historial como un único cambio con el mensaje
"Importado de Mihon".

## Exportar e importar mis datos

La exportación (`shudian-AAAA-MM-DD.shudian`) es JSON comprimido con gzip:
`format`, `schema`, la biblioteca, el historial completo y los ajustes.

- En una librería vacía se restaura tal cual, historial incluido.
- Si ya hay datos, se fusiona. Para cada campo distinto, el historial de
  cada lado dice cuál es más nuevo: si el valor de un lado fue un valor
  pasado del otro, gana el otro sin preguntar. Las etiquetas y los
  comentarios añadidos en cada lado se juntan, y lo borrado en un lado
  sigue borrado. Lo que cambió en los dos lados de forma distinta es un
  conflicto: la app lo muestra y elijo "lo mío", "el archivo" o "ambos"
  (en listas); por defecto se queda lo mío. Las obras que borré aquí y
  siguen en el archivo se preguntan aparte.