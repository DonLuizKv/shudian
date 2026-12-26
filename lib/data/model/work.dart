import 'enums.dart';
import 'json.dart';

/// How far I am in a work.
class Progress {
  const Progress({this.current = 0, this.total, required this.unit});

  final int current;

  /// Length of the work, when known. It sets the thickness of the spine.
  final int? total;
  final ProgressUnit unit;

  Progress copyWith({int? current, Object? total = keep, ProgressUnit? unit}) =>
      Progress(
        current: current ?? this.current,
        total: total == keep ? this.total : total as int?,
        unit: unit ?? this.unit,
      );

  Json toJson() => {
    'unit': unit.name,
    if (current != 0) 'current': current,
    'total': ?total,
  };

  factory Progress.fromJson(Json json) => Progress(
    current: json['current'] as int? ?? 0,
    total: json['total'] as int?,
    unit: ProgressUnit.fromName(json['unit'] as String),
  );

  @override
  bool operator ==(Object other) =>
      other is Progress &&
      other.current == current &&
      other.total == total &&
      other.unit == unit;

  @override
  int get hashCode => Object.hash(current, total, unit);
}

/// One dated entry of "Mis comentarios".
class Comment {
  const Comment({
    required this.id,
    required this.text,
    required this.createdAt,
    this.editedAt,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final DateTime? editedAt;

  Json toJson() => {
    'id': id,
    'text': text,
    'createdAt': encodeDate(createdAt),
    if (editedAt != null) 'editedAt': encodeDate(editedAt!),
  };

  factory Comment.fromJson(Json json) => Comment(
    id: json['id'] as String,
    text: json['text'] as String,
    createdAt: decodeDate(json['createdAt']),
    editedAt: decodeDateOrNull(json['editedAt']),
  );
}

/// One more time through the work.
class Reread {
  const Reread({required this.id, required this.startedAt, this.finishedAt});

  final String id;
  final DateTime startedAt;
  final DateTime? finishedAt;

  Json toJson() => {
    'id': id,
    'startedAt': encodeDate(startedAt),
    if (finishedAt != null) 'finishedAt': encodeDate(finishedAt!),
  };

  factory Reread.fromJson(Json json) => Reread(
    id: json['id'] as String,
    startedAt: decodeDate(json['startedAt']),
    finishedAt: decodeDateOrNull(json['finishedAt']),
  );
}

class Relation {
  const Relation({required this.workId, required this.type});

  final String workId;
  final RelationType type;

  Json toJson() => {'workId': workId, 'type': type.name};

  factory Relation.fromJson(Json json) => Relation(
    workId: json['workId'] as String,
    type: RelationType.fromName(json['type'] as String),
  );

  @override
  bool operator ==(Object other) =>
      other is Relation && other.workId == workId && other.type == type;

  @override
  int get hashCode => Object.hash(workId, type);
}

/// Where a work came from, to recognise it when importing again.
/// For Mihon: provider `mihon`, key `<source id>:<url>`.
class ExternalRef {
  const ExternalRef({required this.provider, required this.key});

  final String provider;
  final String key;

  Json toJson() => {'provider': provider, 'key': key};

  factory ExternalRef.fromJson(Json json) => ExternalRef(
    provider: json['provider'] as String,
    key: json['key'] as String,
  );

  @override
  bool operator ==(Object other) =>
      other is ExternalRef && other.provider == provider && other.key == key;

  @override
  int get hashCode => Object.hash(provider, key);
}

/// The cover: its address and the hash of the small WebP thumbnail.
class Cover {
  const Cover({this.url, this.thumb});

  final String? url;

  /// SHA-256 of the thumbnail file in the cover cache.
  final String? thumb;

  bool get isEmpty => url == null && thumb == null;

  Json toJson() => {'url': ?url, 'thumb': ?thumb};

  factory Cover.fromJson(Json json) =>
      Cover(url: json['url'] as String?, thumb: json['thumb'] as String?);

  @override
  bool operator ==(Object other) =>
      other is Cover && other.url == url && other.thumb == thumb;

  @override
  int get hashCode => Object.hash(url, thumb);
}

/// A work: the card of one anime or manga.
class Work {
  Work({
    required this.id,
    required this.kind,
    required this.title,
    this.altTitles = const [],
    this.status = WorkStatus.planned,
    Progress? progress,
    double? rating,
    this.tags = const [],
    this.collectionIds = const [],
    this.comments = const [],
    this.cover = const Cover(),
    this.relations = const [],
    this.rereads = const [],
    this.externalRefs = const [],
    this.extra = const {},
    required this.createdAt,
    required this.updatedAt,
  }) : progress = progress ?? Progress(unit: kind.defaultUnit),
       rating = checkRating(rating);

  final String id;
  final WorkKind kind;
  final String title;
  final List<String> altTitles;
  final WorkStatus status;
  final Progress progress;

  /// From 0.5 to 10 in half points; null when not rated.
  final double? rating;
  final List<String> tags;
  final List<String> collectionIds;
  final List<Comment> comments;
  final Cover cover;
  final List<Relation> relations;
  final List<Reread> rereads;
  final List<ExternalRef> externalRefs;

  /// Fields of future kinds (platform of a game, seasons of a series...).
  final Json extra;
  final DateTime createdAt;
  final DateTime updatedAt;

  static double? checkRating(double? rating) {
    if (rating == null) return null;
    if (rating < 0.5 || rating > 10 || (rating * 2) != (rating * 2).round()) {
      throw ArgumentError.value(
        rating,
        'rating',
        'de 0,5 a 10 en medios puntos',
      );
    }
    return rating;
  }

  /// Compact JSON: empty fields are left out to save space.
  Json toJson() => {
    'id': id,
    'kind': kind.name,
    'title': title,
    if (altTitles.isNotEmpty) 'altTitles': altTitles,
    'status': status.name,
    'progress': progress.toJson(),
    'rating': ?rating,
    if (tags.isNotEmpty) 'tags': tags,
    if (collectionIds.isNotEmpty) 'collectionIds': collectionIds,
    if (comments.isNotEmpty) 'comments': [for (final c in comments) c.toJson()],
    if (!cover.isEmpty) 'cover': cover.toJson(),
    if (relations.isNotEmpty)
      'relations': [for (final r in relations) r.toJson()],
    if (rereads.isNotEmpty) 'rereads': [for (final r in rereads) r.toJson()],
    if (externalRefs.isNotEmpty)
      'externalRefs': [for (final r in externalRefs) r.toJson()],
    if (extra.isNotEmpty) 'extra': extra,
    'createdAt': encodeDate(createdAt),
    'updatedAt': encodeDate(updatedAt),
  };

  factory Work.fromJson(Json json) {
    final kind = WorkKind.fromName(json['kind'] as String);
    List<T> list<T>(String key, T Function(Json) decode) => [
      for (final item in (json[key] as List?) ?? const []) decode(item as Json),
    ];
    return Work(
      id: json['id'] as String,
      kind: kind,
      title: json['title'] as String,
      altTitles: stringList(json['altTitles']),
      status: WorkStatus.fromName(json['status'] as String),
      progress: json['progress'] == null
          ? null
          : Progress.fromJson(json['progress'] as Json),
      rating: (json['rating'] as num?)?.toDouble(),
      tags: stringList(json['tags']),
      collectionIds: stringList(json['collectionIds']),
      comments: list('comments', Comment.fromJson),
      cover: json['cover'] == null
          ? const Cover()
          : Cover.fromJson(json['cover'] as Json),
      relations: list('relations', Relation.fromJson),
      rereads: list('rereads', Reread.fromJson),
      externalRefs: list('externalRefs', ExternalRef.fromJson),
      extra: (json['extra'] as Json?) ?? const {},
      createdAt: decodeDate(json['createdAt']),
      updatedAt: decodeDate(json['updatedAt']),
    );
  }

  Work copyWith({
    WorkKind? kind,
    String? title,
    List<String>? altTitles,
    WorkStatus? status,
    Progress? progress,
    Object? rating = keep,
    List<String>? tags,
    List<String>? collectionIds,
    List<Comment>? comments,
    Cover? cover,
    List<Relation>? relations,
    List<Reread>? rereads,
    List<ExternalRef>? externalRefs,
    Json? extra,
    DateTime? updatedAt,
  }) => Work(
    id: id,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    altTitles: altTitles ?? this.altTitles,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    rating: rating == keep ? this.rating : (rating as num?)?.toDouble(),
    tags: tags ?? this.tags,
    collectionIds: collectionIds ?? this.collectionIds,
    comments: comments ?? this.comments,
    cover: cover ?? this.cover,
    relations: relations ?? this.relations,
    rereads: rereads ?? this.rereads,
    externalRefs: externalRefs ?? this.externalRefs,
    extra: extra ?? this.extra,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
