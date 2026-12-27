import '../data/backup/shudian_export.dart';
import '../data/changes.dart';
import '../data/model/collection.dart';
import '../data/model/history_entry.dart';
import '../data/model/json.dart';
import '../data/model/library.dart';
import '../data/model/work.dart';
import 'import_changes.dart';

/// How to settle a conflict.
enum ConflictChoice {
  /// Keep what I have here.
  mine,

  /// Take the value of the file.
  theirs,

  /// Keep both (lists only).
  both,
}

/// A field that changed on both sides in different ways.
class FieldConflict {
  const FieldConflict({
    required this.field,
    required this.mine,
    required this.theirs,
  });

  final String field;
  final Object? mine;
  final Object? theirs;

  bool get canCombine =>
      setListFields.contains(field) || keyedListFields.contains(field);
}

/// A work with conflicts. [merged] already carries everything that could
/// be merged on its own; [fields] are left for me to decide.
class WorkConflict {
  const WorkConflict({
    required this.mine,
    required this.theirs,
    required this.merged,
    required this.fields,
  });

  final Work mine;
  final Work theirs;
  final Work merged;
  final List<FieldConflict> fields;
}

/// A shelf renamed differently on each side.
class CollectionConflict {
  const CollectionConflict({required this.mine, required this.theirs});

  final Collection mine;
  final Collection theirs;
}

/// What importing an export would do, before I confirm.
class MergePlan {
  const MergePlan({
    this.newWorks = const [],
    this.newCollections = const [],
    this.mergedWorks = const [],
    this.conflicts = const [],
    this.collectionConflicts = const [],
    this.renamedCollections = const [],
    this.deletedHere = const [],
    this.unchanged = 0,
  });

  /// Works only in the file.
  final List<Work> newWorks;
  final List<Collection> newCollections;

  /// Works in both, merged without questions.
  final List<Work> mergedWorks;
  final List<WorkConflict> conflicts;
  final List<CollectionConflict> collectionConflicts;

  /// Shelves whose newer name is in the file.
  final List<Collection> renamedCollections;

  /// Works in the file that I deleted here: I decide whether they return.
  final List<Work> deletedHere;
  final int unchanged;

  bool get hasQuestions =>
      conflicts.isNotEmpty ||
      collectionConflicts.isNotEmpty ||
      deletedHere.isNotEmpty;

  bool get isEmpty =>
      newWorks.isEmpty &&
      newCollections.isEmpty &&
      mergedWorks.isEmpty &&
      renamedCollections.isEmpty &&
      !hasQuestions;
}

/// Past values of each field of each work in a history: values that were
/// replaced, and items that were removed. A value seen in the past of one
/// side is older than the current value of that side.
class _Past {
  _Past(List<HistoryEntry> history) {
    for (final e in history) {
      final id = e.work ?? e.collection;
      if (id == null || e.field == null) continue;
      final key = '$id/${e.field}';
      switch (e.op) {
        case HistoryOp.set:
          (_values[key] ??= []).add(e.oldValue);
        case HistoryOp.update:
          (_values['$key/${e.key}'] ??= []).add(e.oldValue);
        case HistoryOp.remove:
          (_removed[key] ??= []).add(e.oldValue);
        case _:
      }
    }
    for (final e in history) {
      if (e.op == HistoryOp.delete && e.work != null) deletedWorks.add(e.work!);
      if (e.op == HistoryOp.create && e.work != null) {
        deletedWorks.remove(e.work!);
      }
    }
  }

  final _values = <String, List<Object?>>{};
  final _removed = <String, List<Object?>>{};

  /// Works whose last create/delete is a delete.
  final deletedWorks = <String>{};

  bool hadValue(String id, String field, Object? value, [String? key]) =>
      (_values[key == null ? '$id/$field' : '$id/$field/$key'] ?? const []).any(
        (v) => jsonEquals(v, value),
      );

  bool removed(String id, String field, Object? item) {
    final list = _removed['$id/$field'] ?? const [];
    if (keyedListFields.contains(field)) {
      final itemId = (item as Json)['id'];
      return list.any((v) => (v as Json?)?['id'] == itemId);
    }
    return list.any((v) => jsonEquals(v, item));
  }
}

const _untracked = {'id', 'createdAt', 'updatedAt'};

/// Compares my library with an export. Each side's history tells which of
/// two different values is the newer: if one of them was a past value on
/// the other side, the other one wins without asking.
MergePlan planMerge(
  Library mine,
  List<HistoryEntry> myHistory,
  ShudianExport theirs,
) {
  final myPast = _Past(myHistory);
  final theirPast = _Past(theirs.history);

  // Shelves: new ones, or the same by id or by name.
  final collectionIdMap = <String, String>{};
  final newCollections = <Collection>[];
  final collectionConflicts = <CollectionConflict>[];
  final renames = <Collection>[];
  final myByName = {
    for (final c in mine.collections.values) c.name.toLowerCase(): c,
  };
  var order = mine.collections.values.fold(
    -1,
    (max, c) => c.order > max ? c.order : max,
  );
  for (final c in theirs.library.collections.values) {
    final same = mine.collections[c.id];
    if (same != null) {
      collectionIdMap[c.id] = c.id;
      if (same.name == c.name || myPast.hadValue(c.id, 'name', c.name)) {
        continue;
      }
      if (theirPast.hadValue(c.id, 'name', same.name)) {
        renames.add(same.copyWith(name: c.name));
      } else {
        collectionConflicts.add(CollectionConflict(mine: same, theirs: c));
      }
      continue;
    }
    final byName = myByName[c.name.toLowerCase()];
    if (byName != null) {
      collectionIdMap[c.id] = byName.id;
      continue;
    }
    collectionIdMap[c.id] = c.id;
    newCollections.add(c.copyWith(order: ++order));
  }

  Work remapShelves(Work w) => w.copyWith(
    collectionIds: {for (final id in w.collectionIds) ?collectionIdMap[id]}
        .toList(),
  );

  final myByRef = <String, Work>{};
  for (final w in mine.works.values) {
    for (final r in w.externalRefs) {
      myByRef['${r.provider}|${r.key}'] = w;
    }
  }

  final newWorks = <Work>[];
  final merged = <Work>[];
  final conflicts = <WorkConflict>[];
  final deletedHere = <Work>[];
  var unchanged = 0;

  for (final original in theirs.library.works.values) {
    final their = remapShelves(original);
    var my = mine.works[their.id];
    if (my == null) {
      if (myPast.deletedWorks.contains(their.id)) {
        deletedHere.add(their);
        continue;
      }
      // The same work imported on each side separately (from Mihon).
      for (final r in their.externalRefs) {
        my ??= myByRef['${r.provider}|${r.key}'];
      }
      if (my == null) {
        newWorks.add(their);
        continue;
      }
    }
    final result = _mergeWork(my, their, myPast, theirPast);
    if (result.fields.isNotEmpty) {
      conflicts.add(result);
    } else if (jsonEquals(
      _tracked(result.merged.toJson()),
      _tracked(my.toJson()),
    )) {
      unchanged++;
    } else {
      merged.add(result.merged);
    }
  }

  return MergePlan(
    newWorks: newWorks,
    newCollections: newCollections,
    mergedWorks: merged,
    conflicts: conflicts,
    collectionConflicts: collectionConflicts,
    renamedCollections: renames,
    deletedHere: deletedHere,
    unchanged: unchanged,
  );
}

Json _tracked(Json json) =>
    {...json}..removeWhere((key, _) => _untracked.contains(key));

WorkConflict _mergeWork(Work my, Work their, _Past myPast, _Past theirPast) {
  final a = _tracked(my.toJson());
  final b = _tracked(their.toJson());
  final result = {...my.toJson()};
  final fields = <FieldConflict>[];
  // Histories are per id: for a work matched by origin, the file's history
  // talks about another id.
  final theirId = their.id;

  for (final field in {...a.keys, ...b.keys}) {
    final mineValue = a[field];
    final theirsValue = b[field];
    if (jsonEquals(mineValue, theirsValue)) continue;

    if (setListFields.contains(field)) {
      final mineItems = (mineValue as List?) ?? const [];
      final theirItems = (theirsValue as List?) ?? const [];
      final out = [
        for (final item in mineItems)
          if (theirItems.any((t) => jsonEquals(t, item)) ||
              !theirPast.removed(theirId, field, item))
            item,
        for (final item in theirItems)
          if (!mineItems.any((m) => jsonEquals(m, item)) &&
              !myPast.removed(my.id, field, item))
            item,
      ];
      _put(result, field, out);
      continue;
    }

    if (keyedListFields.contains(field)) {
      final mineItems = {
        for (final i in (mineValue as List?) ?? const []) (i as Json)['id']: i,
      };
      final theirItems = {
        for (final i in (theirsValue as List?) ?? const [])
          (i as Json)['id']: i,
      };
      final out = <Object?>[];
      var conflict = false;
      for (final MapEntry(:key, :value) in mineItems.entries) {
        final other = theirItems[key];
        if (other == null) {
          if (!theirPast.removed(theirId, field, value)) out.add(value);
        } else if (jsonEquals(value, other) ||
            myPast.hadValue(my.id, field, other, key as String)) {
          out.add(value);
        } else if (theirPast.hadValue(theirId, field, value, key)) {
          out.add(other);
        } else {
          out.add(value);
          conflict = true;
        }
      }
      for (final MapEntry(:key, :value) in theirItems.entries) {
        if (!mineItems.containsKey(key) &&
            !myPast.removed(my.id, field, value)) {
          out.add(value);
        }
      }
      _put(result, field, out);
      if (conflict) {
        fields.add(
          FieldConflict(field: field, mine: mineValue, theirs: theirsValue),
        );
      }
      continue;
    }

    if (myPast.hadValue(my.id, field, theirsValue)) continue;
    if (theirPast.hadValue(theirId, field, mineValue)) {
      _put(result, field, theirsValue);
      continue;
    }
    fields.add(
      FieldConflict(field: field, mine: mineValue, theirs: theirsValue),
    );
  }
  return WorkConflict(
    mine: my,
    theirs: their,
    merged: Work.fromJson(result),
    fields: fields,
  );
}

void _put(Json json, String field, Object? value) {
  if (value == null || (value is List && value.isEmpty)) {
    json.remove(field);
  } else {
    json[field] = value;
  }
}

/// The changes after my decisions. [workChoices] is keyed by
/// `<work id>/<field>`; a missing choice keeps mine. [collectionChoices]
/// by shelf id. [restore] lists the deleted works to bring back.
ImportChanges resolveMerge(
  MergePlan plan, {
  Map<String, ConflictChoice> workChoices = const {},
  Map<String, ConflictChoice> collectionChoices = const {},
  Set<String> restore = const {},
}) {
  final updated = [...plan.mergedWorks];
  for (final c in plan.conflicts) {
    final json = c.merged.toJson();
    for (final f in c.fields) {
      final choice =
          workChoices['${c.mine.id}/${f.field}'] ?? ConflictChoice.mine;
      switch (choice) {
        case ConflictChoice.mine:
          _put(json, f.field, f.mine);
        case ConflictChoice.theirs:
          _put(json, f.field, f.theirs);
        case ConflictChoice.both:
          _put(json, f.field, _combine(f));
      }
    }
    final result = Work.fromJson(json);
    if (!jsonEquals(_tracked(result.toJson()), _tracked(c.mine.toJson()))) {
      updated.add(result);
    }
  }
  final renamed = [
    ...plan.renamedCollections,
    for (final c in plan.collectionConflicts)
      if (collectionChoices[c.mine.id] == ConflictChoice.theirs)
        c.mine.copyWith(name: c.theirs.name),
  ];
  return ImportChanges(
    newCollections: plan.newCollections,
    newWorks: [
      ...plan.newWorks,
      ...plan.deletedHere.where((w) => restore.contains(w.id)),
    ],
    updatedWorks: updated,
    updatedCollections: renamed,
  );
}

/// Both lists together: set lists without repeats; keyed lists keep mine
/// and add the file's items that I do not have.
List<Object?> _combine(FieldConflict f) {
  final mine = (f.mine as List?) ?? const [];
  final theirs = (f.theirs as List?) ?? const [];
  if (keyedListFields.contains(f.field)) {
    final ids = {for (final i in mine) (i as Json)['id']};
    return [
      ...mine,
      for (final i in theirs)
        if (!ids.contains((i as Json)['id'])) i,
    ];
  }
  return [
    ...mine,
    for (final i in theirs)
      if (!mine.any((m) => jsonEquals(m, i))) i,
  ];
}
