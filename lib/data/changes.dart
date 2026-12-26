/// Changes as history entries: computing them from two versions of a
/// card, and applying them to the library. Both work on the JSON of the
/// models, so any field (also future ones) is covered the same way.
library;

import 'model/collection.dart';
import 'model/history_entry.dart';
import 'model/json.dart';
import 'model/library.dart';
import 'model/work.dart';

/// List fields whose items are compared whole (a tag, a relation...).
const setListFields = {
  'altTitles',
  'tags',
  'collectionIds',
  'relations',
  'externalRefs',
};

/// List fields whose items have an `id` and can be edited in place.
const keyedListFields = {'comments', 'rereads'};

/// Fields the history does not track: fixed or derived from the entries.
const _untracked = {'id', 'createdAt', 'updatedAt'};

/// The entries that turn [before] into [after], with `seq` 0 and the
/// date unset. Each changed field gives its own entry.
List<HistoryEntry> diffWork(Work before, Work after, {String? message}) {
  assert(before.id == after.id);
  final a = before.toJson();
  final b = after.toJson();
  final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  HistoryEntry entry(
    HistoryOp op,
    String field, {
    String? key,
    Object? oldValue,
    Object? newValue,
  }) => HistoryEntry(
    seq: 0,
    at: epoch,
    op: op,
    work: before.id,
    field: field,
    key: key,
    oldValue: oldValue,
    newValue: newValue,
    message: message,
  );

  final entries = <HistoryEntry>[];
  final fields = {...a.keys, ...b.keys}.difference(_untracked);
  for (final field in fields) {
    final oldValue = a[field];
    final newValue = b[field];
    if (jsonEquals(oldValue, newValue)) continue;
    if (setListFields.contains(field)) {
      final oldItems = (oldValue as List?) ?? const [];
      final newItems = (newValue as List?) ?? const [];
      for (final item in oldItems) {
        if (!newItems.any((n) => jsonEquals(n, item))) {
          entries.add(entry(HistoryOp.remove, field, oldValue: item));
        }
      }
      for (final item in newItems) {
        if (!oldItems.any((o) => jsonEquals(o, item))) {
          entries.add(entry(HistoryOp.add, field, newValue: item));
        }
      }
    } else if (keyedListFields.contains(field)) {
      final oldItems = {
        for (final item in (oldValue as List?) ?? const [])
          (item as Json)['id']: item,
      };
      final newItems = {
        for (final item in (newValue as List?) ?? const [])
          (item as Json)['id']: item,
      };
      for (final MapEntry(:key, :value) in oldItems.entries) {
        final next = newItems[key];
        if (next == null) {
          entries.add(entry(HistoryOp.remove, field, oldValue: value));
        } else if (!jsonEquals(value, next)) {
          entries.add(
            entry(
              HistoryOp.update,
              field,
              key: key as String,
              oldValue: value,
              newValue: next,
            ),
          );
        }
      }
      for (final MapEntry(:key, :value) in newItems.entries) {
        if (!oldItems.containsKey(key)) {
          entries.add(entry(HistoryOp.add, field, newValue: value));
        }
      }
    } else {
      entries.add(
        entry(HistoryOp.set, field, oldValue: oldValue, newValue: newValue),
      );
    }
  }
  return entries;
}

/// Applies [entry] to the JSON of a work, in place.
void applyToJson(Json json, HistoryEntry entry) {
  final field = entry.field!;
  switch (entry.op) {
    case HistoryOp.set:
      if (entry.newValue == null) {
        json.remove(field);
      } else {
        json[field] = jsonClone(entry.newValue);
      }
    case HistoryOp.add:
      final items = [...(json[field] as List?) ?? const []];
      final exists = keyedListFields.contains(field)
          ? items.any(
              (i) => (i as Json)['id'] == (entry.newValue as Json)['id'],
            )
          : items.any((i) => jsonEquals(i, entry.newValue));
      if (!exists) items.add(jsonClone(entry.newValue));
      json[field] = items;
    case HistoryOp.remove:
      final items = [...(json[field] as List?) ?? const []];
      if (keyedListFields.contains(field)) {
        final id = (entry.oldValue as Json)['id'];
        items.removeWhere((i) => (i as Json)['id'] == id);
      } else {
        items.removeWhere((i) => jsonEquals(i, entry.oldValue));
      }
      if (items.isEmpty) {
        json.remove(field);
      } else {
        json[field] = items;
      }
    case HistoryOp.update:
      final items = [...(json[field] as List?) ?? const []];
      final index = items.indexWhere((i) => (i as Json)['id'] == entry.key);
      if (index < 0) {
        throw StateError('No existe ${entry.key} en $field (${entry.seq})');
      }
      items[index] = jsonClone(entry.newValue);
      json[field] = items;
    case HistoryOp.create || HistoryOp.delete || HistoryOp.note:
      throw ArgumentError('${entry.op} no cambia un campo');
  }
}

/// The library after [entry]. Its `seq` becomes the entry's.
Library applyEntry(Library library, HistoryEntry entry) {
  if (entry.seq != library.seq + 1) {
    throw StateError(
      'Historial fuera de orden: ${entry.seq} tras ${library.seq}',
    );
  }
  if (entry.op == HistoryOp.note) return library.copyWith(seq: entry.seq);

  if (entry.collection != null) {
    final collections = {...library.collections};
    final id = entry.collection!;
    switch (entry.op) {
      case HistoryOp.create:
        collections[id] = Collection.fromJson(entry.newValue as Json);
      case HistoryOp.delete:
        collections.remove(id);
      case _:
        final current = collections[id];
        if (current == null) throw StateError('No existe la colección $id');
        final json = current.toJson();
        applyToJson(json, entry);
        collections[id] = Collection.fromJson(json);
    }
    return library.copyWith(seq: entry.seq, collections: collections);
  }

  final works = {...library.works};
  final id = entry.work!;
  switch (entry.op) {
    case HistoryOp.create:
      works[id] = Work.fromJson(entry.newValue as Json);
    case HistoryOp.delete:
      works.remove(id);
    case _:
      final current = works[id];
      if (current == null) throw StateError('No existe la obra $id');
      final json = current.toJson();
      applyToJson(json, entry);
      json['updatedAt'] = encodeDate(entry.at);
      works[id] = Work.fromJson(json);
  }
  return library.copyWith(seq: entry.seq, works: works);
}

/// The entry that undoes [entry], recorded as a new change that points to
/// it. With [useNewValue] the value [entry] set is brought back instead of
/// the one it replaced (for `set` only). [current] is the library now.
HistoryEntry restoreEntry(
  Library current,
  HistoryEntry entry, {
  bool useNewValue = false,
}) {
  final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  HistoryEntry make(
    HistoryOp op, {
    String? field,
    String? key,
    Object? oldValue,
    Object? newValue,
  }) => HistoryEntry(
    seq: 0,
    at: epoch,
    op: op,
    work: entry.work,
    collection: entry.collection,
    field: field,
    key: key,
    oldValue: oldValue,
    newValue: newValue,
    restoredFrom: entry.seq,
  );

  Json? currentJson() => entry.work != null
      ? current.works[entry.work]?.toJson()
      : current.collections[entry.collection]?.toJson();

  switch (entry.op) {
    case HistoryOp.set:
      final json = currentJson();
      if (json == null) throw StateError('Ya no existe');
      return make(
        HistoryOp.set,
        field: entry.field,
        oldValue: json[entry.field],
        newValue: useNewValue ? entry.newValue : entry.oldValue,
      );
    case HistoryOp.add:
      return make(
        HistoryOp.remove,
        field: entry.field,
        oldValue: entry.newValue,
      );
    case HistoryOp.remove:
      return make(HistoryOp.add, field: entry.field, newValue: entry.oldValue);
    case HistoryOp.update:
      final json = currentJson();
      final items = (json?[entry.field] as List?) ?? const [];
      final now = items.cast<Json?>().firstWhere(
        (i) => i!['id'] == entry.key,
        orElse: () => null,
      );
      if (now == null) throw StateError('Ya no existe');
      return make(
        HistoryOp.update,
        field: entry.field,
        key: entry.key,
        oldValue: now,
        newValue: entry.oldValue,
      );
    case HistoryOp.delete:
      return make(HistoryOp.create, newValue: entry.oldValue);
    case HistoryOp.create:
      final json = currentJson();
      if (json == null) throw StateError('Ya no existe');
      return make(HistoryOp.delete, oldValue: json);
    case HistoryOp.note:
      throw ArgumentError('Un mensaje no se restaura');
  }
}
