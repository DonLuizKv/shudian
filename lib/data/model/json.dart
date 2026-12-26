/// Small helpers shared by the JSON models.
library;

typedef Json = Map<String, dynamic>;

/// Default value of optional `copyWith` parameters that can be set to null.
const Object keep = _Keep();

class _Keep {
  const _Keep();
}

/// Dates are stored in UTC, ISO 8601, to the millisecond.
String encodeDate(DateTime date) => date.toUtc().toIso8601String();

DateTime decodeDate(Object? value) => DateTime.parse(value as String).toUtc();

DateTime? decodeDateOrNull(Object? value) =>
    value == null ? null : decodeDate(value);

List<String> stringList(Object? value) =>
    value == null ? const [] : List<String>.unmodifiable(value as List);

/// Deep equality of decoded JSON values (maps, lists and scalars).
bool jsonEquals(Object? a, Object? b) {
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !jsonEquals(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!jsonEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is num && b is num) return a == b;
  return a == b;
}

/// A copy of [value] that shares nothing with it.
Object? jsonClone(Object? value) => switch (value) {
  Map() => {for (final e in value.entries) e.key as String: jsonClone(e.value)},
  List() => [for (final v in value) jsonClone(v)],
  _ => value,
};
