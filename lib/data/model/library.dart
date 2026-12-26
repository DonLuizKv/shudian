import 'collection.dart';
import 'json.dart';
import 'work.dart';

/// Current state of every card: what `library.json.gz` holds.
class Library {
  Library({
    this.seq = 0,
    Map<String, Work> works = const {},
    Map<String, Collection> collections = const {},
  }) : works = Map.unmodifiable(works),
       collections = Map.unmodifiable(collections);

  /// Version of the file format. Bump it and add a migration in
  /// `storage/migrations.dart` when the format changes.
  static const schema = 1;

  /// Last history entry applied to this state.
  final int seq;
  final Map<String, Work> works;
  final Map<String, Collection> collections;

  Library copyWith({
    int? seq,
    Map<String, Work>? works,
    Map<String, Collection>? collections,
  }) => Library(
    seq: seq ?? this.seq,
    works: works ?? this.works,
    collections: collections ?? this.collections,
  );

  Json toJson() => {
    'schema': schema,
    'seq': seq,
    'works': [for (final w in works.values) w.toJson()],
    'collections': [for (final c in collections.values) c.toJson()],
  };

  /// Reads a library already migrated to [schema].
  factory Library.fromJson(Json json) => Library(
    seq: json['seq'] as int? ?? 0,
    works: {
      for (final item in json['works'] as List? ?? const [])
        (item as Json)['id'] as String: Work.fromJson(item),
    },
    collections: {
      for (final item in json['collections'] as List? ?? const [])
        (item as Json)['id'] as String: Collection.fromJson(item),
    },
  );
}
