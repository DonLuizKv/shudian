import '../data/model/collection.dart';
import '../data/model/enums.dart';
import '../data/model/library.dart';
import '../data/model/work.dart';

/// One shelf of the home screen: a collection, or the works without one.
class Shelf {
  const Shelf({required this.collection, required this.works});

  /// Null for "Sin estante".
  final Collection? collection;
  final List<Work> works;

  String get key => collection?.id ?? 'none';
  String get name => collection?.name ?? 'Sin estante';
}

int _byTitle(Work a, Work b) =>
    a.title.toLowerCase().compareTo(b.title.toLowerCase());

/// My collections in their order, then "Sin estante" if any work has no
/// collection. Empty collections are kept so they can be filled.
List<Shelf> buildShelves(Library library) {
  final byCollection = <String, List<Work>>{};
  final loose = <Work>[];
  for (final work in library.works.values) {
    final ids = work.collectionIds
        .where(library.collections.containsKey)
        .toList();
    if (ids.isEmpty) {
      loose.add(work);
    } else {
      for (final id in ids) {
        (byCollection[id] ??= []).add(work);
      }
    }
  }
  final collections = library.collections.values.toList()
    ..sort((a, b) => a.order.compareTo(b.order));
  return [
    for (final c in collections)
      Shelf(collection: c, works: (byCollection[c.id] ?? [])..sort(_byTitle)),
    if (loose.isNotEmpty) Shelf(collection: null, works: loose..sort(_byTitle)),
  ];
}

/// The lectern: what I have in progress, most recently touched first.
List<Work> lecternWorks(Library library) =>
    library.works.values
        .where((w) => w.status == WorkStatus.inProgress)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

/// A related work and why it is related.
class RelatedWork {
  const RelatedWork(this.work, {this.relation, this.sharedTags = const []});

  final Work work;

  /// Explicit relation (sequel, adaptation...), from either side.
  final RelationType? relation;
  final List<String> sharedTags;
}

/// Explicit relations first (both directions), then works with tags in
/// common, the most shared first, at most [limit] of those.
List<RelatedWork> relatedWorks(Library library, Work work, {int limit = 30}) {
  final explicit = <String, RelationType>{};
  for (final r in work.relations) {
    explicit[r.workId] = r.type;
  }
  for (final other in library.works.values) {
    for (final r in other.relations) {
      if (r.workId == work.id) {
        explicit.putIfAbsent(other.id, () => _inverse(r.type));
      }
    }
  }
  final result = [
    for (final MapEntry(:key, :value) in explicit.entries)
      if (library.works[key] case final other?)
        RelatedWork(other, relation: value),
  ];

  final tags = {for (final t in work.tags) t.toLowerCase()};
  if (tags.isEmpty) return result;
  final byTags = <RelatedWork>[];
  for (final other in library.works.values) {
    if (other.id == work.id || explicit.containsKey(other.id)) continue;
    final shared = [
      for (final t in other.tags)
        if (tags.contains(t.toLowerCase())) t,
    ];
    if (shared.isNotEmpty) byTags.add(RelatedWork(other, sharedTags: shared));
  }
  byTags.sort((a, b) {
    final count = b.sharedTags.length.compareTo(a.sharedTags.length);
    return count != 0 ? count : _byTitle(a.work, b.work);
  });
  return [...result, ...byTags.take(limit)];
}

RelationType _inverse(RelationType type) => switch (type) {
  RelationType.sequel => RelationType.prequel,
  RelationType.prequel => RelationType.sequel,
  _ => type,
};
