import '../data/model/enums.dart';
import '../data/model/library.dart';
import '../data/model/work.dart';

/// How results are ordered.
enum WorkSort {
  title('Título'),
  updated('Últimos cambios'),
  added('Añadidos recientemente'),
  rating('Nota');

  const WorkSort(this.label);

  final String label;
}

/// "Sin estante" in the collection filter.
const noCollection = '';

/// What the search bar and the filters ask for.
class WorkFilter {
  const WorkFilter({
    this.query = '',
    this.kinds = const {},
    this.statuses = const {},
    this.tags = const {},
    this.collectionId,
    this.minRating,
    this.sort = WorkSort.title,
  });

  final String query;

  /// Empty sets mean "any".
  final Set<WorkKind> kinds;
  final Set<WorkStatus> statuses;

  /// Every tag in the set must be on the work (ignoring case).
  final Set<String> tags;

  /// A collection id, [noCollection] or null for any.
  final String? collectionId;
  final double? minRating;
  final WorkSort sort;

  /// True when something narrows the library (not just the order).
  bool get isActive =>
      query.trim().isNotEmpty ||
      kinds.isNotEmpty ||
      statuses.isNotEmpty ||
      tags.isNotEmpty ||
      collectionId != null ||
      minRating != null;

  /// Number of filters set, without the text.
  int get filterCount =>
      (kinds.isEmpty ? 0 : 1) +
      (statuses.isEmpty ? 0 : 1) +
      (tags.isEmpty ? 0 : 1) +
      (collectionId == null ? 0 : 1) +
      (minRating == null ? 0 : 1);

  WorkFilter copyWith({
    String? query,
    Set<WorkKind>? kinds,
    Set<WorkStatus>? statuses,
    Set<String>? tags,
    Object? collectionId = _keep,
    Object? minRating = _keep,
    WorkSort? sort,
  }) => WorkFilter(
    query: query ?? this.query,
    kinds: kinds ?? this.kinds,
    statuses: statuses ?? this.statuses,
    tags: tags ?? this.tags,
    collectionId: collectionId == _keep
        ? this.collectionId
        : collectionId as String?,
    minRating: minRating == _keep ? this.minRating : minRating as double?,
    sort: sort ?? this.sort,
  );

  /// Same narrowing, text and order cleared.
  WorkFilter clearFilters() => WorkFilter(query: query, sort: sort);
}

const _keep = Object();

const _accents = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'ã': 'a',
  'å': 'a',
  'ā': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'ē': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ī': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'õ': 'o',
  'ō': 'o',
  'ø': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ū': 'u',
  'ñ': 'n',
  'ç': 'c',
  'ý': 'y',
  'ÿ': 'y',
};

/// Lower case, without accents and with single spaces, so "Pokémon" is
/// found with "pokemon".
String normalize(String text) {
  final buffer = StringBuffer();
  var space = false;
  for (final char in text.toLowerCase().split('')) {
    if (char.trim().isEmpty) {
      space = buffer.isNotEmpty;
      continue;
    }
    if (space) buffer.write(' ');
    space = false;
    buffer.write(_accents[char] ?? char);
  }
  return buffer.toString();
}

/// Normalised texts of a work, computed once per version of the work.
class _Index {
  _Index(Work w)
    : title = normalize(w.title),
      alt = [for (final t in w.altTitles) normalize(t)],
      tags = {for (final t in w.tags) normalize(t)},
      comments = [for (final c in w.comments) normalize(c.text)];

  final String title;
  final List<String> alt;
  final Set<String> tags;
  final List<String> comments;
}

final _indexes = Expando<_Index>('search index');

_Index _indexOf(Work work) => _indexes[work] ??= _Index(work);

/// How well [work] matches the words of [query]: 0 is no match. Every word
/// must appear somewhere; a title that starts with the text ranks highest.
int matchScore(Work work, String query) {
  final q = normalize(query);
  if (q.isEmpty) return 1;
  final index = _indexOf(work);
  var score = 0;
  for (final word in q.split(' ')) {
    var best = 0;
    if (index.title.startsWith(word)) {
      best = 6;
    } else if (index.title.contains(' $word')) {
      best = 5;
    } else if (index.title.contains(word)) {
      best = 4;
    } else if (index.alt.any((t) => t.contains(word))) {
      best = 3;
    } else if (index.tags.any((t) => t.contains(word))) {
      best = 2;
    } else if (index.comments.any((t) => t.contains(word))) {
      best = 1;
    }
    if (best == 0) return 0;
    score += best;
  }
  // The whole text at the start of the title beats loose words.
  if (index.title.startsWith(q)) score += 10;
  return score;
}

/// The works that pass [filter], in its order. With text, better matches
/// go first and the order breaks ties.
List<Work> searchWorks(Library library, WorkFilter filter) {
  final tags = {for (final t in filter.tags) normalize(t)};
  final scored = <(Work, int)>[];
  for (final work in library.works.values) {
    if (filter.kinds.isNotEmpty && !filter.kinds.contains(work.kind)) continue;
    if (filter.statuses.isNotEmpty && !filter.statuses.contains(work.status)) {
      continue;
    }
    if (filter.minRating != null && (work.rating ?? 0) < filter.minRating!) {
      continue;
    }
    if (filter.collectionId != null) {
      final ids = work.collectionIds.where(library.collections.containsKey);
      final ok = filter.collectionId == noCollection
          ? ids.isEmpty
          : ids.contains(filter.collectionId);
      if (!ok) continue;
    }
    if (tags.isNotEmpty && !_indexOf(work).tags.containsAll(tags)) continue;
    final score = matchScore(work, filter.query);
    if (score > 0) scored.add((work, score));
  }
  final order = _comparator(filter.sort);
  scored.sort((a, b) {
    final byScore = b.$2.compareTo(a.$2);
    return byScore != 0 ? byScore : order(a.$1, b.$1);
  });
  return [for (final (work, _) in scored) work];
}

int Function(Work, Work) _comparator(WorkSort sort) => switch (sort) {
  WorkSort.title => (a, b) => _indexOf(a).title.compareTo(_indexOf(b).title),
  WorkSort.updated => (a, b) => b.updatedAt.compareTo(a.updatedAt),
  WorkSort.added => (a, b) => b.createdAt.compareTo(a.createdAt),
  WorkSort.rating => (a, b) {
    final byRating = (b.rating ?? 0).compareTo(a.rating ?? 0);
    return byRating != 0
        ? byRating
        : _indexOf(a).title.compareTo(_indexOf(b).title);
  },
};

/// Every tag in the library with how many works carry it, most used first.
List<(String, int)> allTags(Library library) {
  final counts = <String, (String, int)>{};
  for (final work in library.works.values) {
    for (final tag in work.tags) {
      final key = normalize(tag);
      final (label, n) = counts[key] ?? (tag, 0);
      counts[key] = (label, n + 1);
    }
  }
  return counts.values.toList()..sort((a, b) {
    final byCount = b.$2.compareTo(a.$2);
    return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
  });
}
