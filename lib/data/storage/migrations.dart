import '../model/json.dart';
import '../model/library.dart';

/// Raised when the data was written by a newer Shudian.
class NewerSchemaException implements Exception {
  NewerSchemaException(this.found);

  final int found;

  @override
  String toString() =>
      'Los datos son del esquema $found y esta versión de Shudian solo '
      'entiende hasta el ${Library.schema}. Actualiza la app.';
}

/// Steps from one schema to the next: `_steps[n]` turns schema n into n+1.
/// Add one here, and bump [Library.schema], whenever the format changes.
final Map<int, Json Function(Json)> _steps = {};

/// Brings the JSON of a library (or an export) up to [Library.schema].
Json migrateLibrary(Json json) {
  var schema = json['schema'] as int? ?? 1;
  if (schema > Library.schema) throw NewerSchemaException(schema);
  var current = json;
  while (schema < Library.schema) {
    final step = _steps[schema];
    if (step == null) {
      throw StateError('Falta la migración del esquema $schema');
    }
    current = step(current);
    schema++;
    current['schema'] = schema;
  }
  return current;
}
