import '../data/model/enums.dart';
import '../data/model/history_entry.dart';
import '../data/model/json.dart';
import '../data/model/library.dart';
import '../data/model/work.dart';

const _fieldLabels = {
  'title': 'Título',
  'altTitles': 'Otros títulos',
  'kind': 'Tipo',
  'status': 'Estado',
  'progress': 'Progreso',
  'rating': 'Nota',
  'tags': 'Etiquetas',
  'collectionIds': 'Estantes',
  'comments': 'Comentarios',
  'cover': 'Portada',
  'relations': 'Relacionados',
  'rereads': 'Relecturas',
  'externalRefs': 'Origen',
  'extra': 'Otros datos',
  'name': 'Nombre',
  'order': 'Posición',
};

String fieldLabel(String field) => _fieldLabels[field] ?? field;

/// A change in words: what changed and, when it applies, from what to what.
class EntryText {
  const EntryText(this.title, [this.detail]);

  final String title;
  final String? detail;

  @override
  String toString() => detail == null ? title : '$title: $detail';
}

/// Whether [entry] can be brought back with "Restaurar".
bool canRestore(HistoryEntry entry) => switch (entry.op) {
  HistoryOp.note => false,
  // Collections are restored from their own screen, not from a book.
  _ => entry.work != null,
};

EntryText describeEntry(HistoryEntry entry, Library library) {
  final field = entry.field;
  String value(Object? v) => formatValue(field, v, library);
  return switch (entry.op) {
    HistoryOp.create => EntryText(
      entry.restoredFrom != null
          ? 'Recuperada en la librería'
          : 'Añadida a la librería',
    ),
    HistoryOp.delete => const EntryText('Eliminada de la librería'),
    HistoryOp.note => EntryText('Mensaje', entry.message),
    HistoryOp.set => EntryText(
      fieldLabel(field!),
      '${value(entry.oldValue)} → ${value(entry.newValue)}',
    ),
    HistoryOp.add when field == 'rereads' => EntryText('Relectura empezada'),
    HistoryOp.add when field == 'comments' => EntryText(
      'Comentario nuevo',
      value(entry.newValue),
    ),
    HistoryOp.add => EntryText(
      '${fieldLabel(field!)}: añadido',
      value(entry.newValue),
    ),
    HistoryOp.remove when field == 'comments' => EntryText(
      'Comentario eliminado',
      value(entry.oldValue),
    ),
    HistoryOp.remove => EntryText(
      '${fieldLabel(field!)}: quitado',
      value(entry.oldValue),
    ),
    HistoryOp.update when field == 'rereads' => _rereadUpdate(entry),
    HistoryOp.update when field == 'comments' => EntryText(
      'Comentario editado',
      '${value(entry.oldValue)} → ${value(entry.newValue)}',
    ),
    HistoryOp.update => EntryText(
      fieldLabel(field!),
      '${value(entry.oldValue)} → ${value(entry.newValue)}',
    ),
  };
}

EntryText _rereadUpdate(HistoryEntry entry) {
  final before = entry.oldValue as Json?;
  final after = entry.newValue as Json?;
  if (before?['finishedAt'] == null && after?['finishedAt'] != null) {
    return const EntryText('Relectura terminada');
  }
  return const EntryText('Relectura cambiada');
}

/// A stored value as text for the history.
String formatValue(String? field, Object? value, Library library) {
  if (value == null) {
    return switch (field) {
      'rating' => 'sin nota',
      'cover' => 'sin portada',
      _ => 'vacío',
    };
  }
  switch (field) {
    case 'status':
      return WorkStatus.values
              .where((s) => s.name == value)
              .firstOrNull
              ?.label ??
          '$value';
    case 'kind':
      return WorkKind.values.where((k) => k.name == value).firstOrNull?.label ??
          '$value';
    case 'progress':
      final p = Progress.fromJson(value as Json);
      final unit = p.unit.plural;
      return p.total == null
          ? '${p.current} $unit'
          : '${p.current} / ${p.total} $unit';
    case 'rating':
      final r = (value as num).toDouble();
      return r == r.roundToDouble()
          ? '${r.toInt()}'
          : r.toString().replaceAll('.', ',');
    case 'collectionIds':
      return library.collections[value]?.name ?? 'estante eliminado';
    case 'relations':
      final r = Relation.fromJson(value as Json);
      return '${r.type.label}: ${library.works[r.workId]?.title ?? 'obra eliminada'}';
    case 'comments':
      return _excerpt((value as Json)['text'] as String);
    case 'cover':
      final url = (value as Json)['url'] as String?;
      return url == null ? 'miniatura' : Uri.tryParse(url)?.host ?? url;
    case 'externalRefs':
      return (value as Json)['provider'] as String;
    case 'altTitles' || 'tags' || 'title' || 'name':
      return '$value';
    default:
      return value is Map || value is List ? 'cambiado' : '$value';
  }
}

String _excerpt(String text) =>
    text.length <= 80 ? '«$text»' : '«${text.substring(0, 77)}…»';

/// Entries recorded together (one save) form one group, newest first.
/// Messages added later (`note`) are left out: they show in their group.
List<List<HistoryEntry>> groupHistory(List<HistoryEntry> history) {
  final groups = <List<HistoryEntry>>[];
  for (final entry in history) {
    if (entry.op == HistoryOp.note) continue;
    final last = groups.lastOrNull;
    if (last != null &&
        last.last.at == entry.at &&
        last.last.seq + 1 == entry.seq) {
      last.add(entry);
    } else {
      groups.add([entry]);
    }
  }
  return groups.reversed.toList();
}

/// The message of a group: the latest note on any of its entries, or the
/// message saved with it.
String? groupMessage(List<HistoryEntry> group, List<HistoryEntry> history) {
  final seqs = {for (final e in group) e.seq};
  final notes = history.where(
    (e) => e.op == HistoryOp.note && seqs.contains(e.ref),
  );
  if (notes.isNotEmpty) return notes.last.message;
  return group.map((e) => e.message).nonNulls.firstOrNull;
}
