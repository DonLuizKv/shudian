import 'json.dart';

/// What a line of the history does.
enum HistoryOp {
  /// A work or collection appears. `newValue` is its JSON.
  create,

  /// A work or collection is removed. `oldValue` is its JSON, so it can be
  /// brought back.
  delete,

  /// A field takes a new value (`null` clears it).
  set,

  /// An item is added to a list field.
  add,

  /// An item is removed from a list field.
  remove,

  /// An item of a list with ids (comments, rereads) changes. `key` is its id.
  update,

  /// A message added later to the change `ref`.
  note;

  static HistoryOp fromName(String name) => values.firstWhere(
    (op) => op.name == name,
    orElse: () => throw FormatException('Operación desconocida: $name'),
  );
}

/// One line of `history.jsonl`: a single change, never a full library.
class HistoryEntry {
  const HistoryEntry({
    required this.seq,
    required this.at,
    required this.op,
    this.work,
    this.collection,
    this.field,
    this.key,
    this.oldValue,
    this.newValue,
    this.message,
    this.restoredFrom,
    this.ref,
  }) : assert((work == null) != (collection == null) || op == HistoryOp.note);

  /// Position in the history, from 1, without gaps.
  final int seq;
  final DateTime at;
  final HistoryOp op;

  /// Id of the work changed, or of the [collection].
  final String? work;
  final String? collection;
  final String? field;
  final String? key;
  final Object? oldValue;
  final Object? newValue;
  final String? message;

  /// The change whose value this one brings back.
  final int? restoredFrom;

  /// For [HistoryOp.note]: the change the message belongs to.
  final int? ref;

  HistoryEntry copyWith({int? seq, DateTime? at, String? message}) =>
      HistoryEntry(
        seq: seq ?? this.seq,
        at: at ?? this.at,
        op: op,
        work: work,
        collection: collection,
        field: field,
        key: key,
        oldValue: oldValue,
        newValue: newValue,
        message: message ?? this.message,
        restoredFrom: restoredFrom,
        ref: ref,
      );

  Json toJson() => {
    'seq': seq,
    'at': encodeDate(at),
    'op': op.name,
    'work': ?work,
    'collection': ?collection,
    'field': ?field,
    'key': ?key,
    'old': ?oldValue,
    'new': ?newValue,
    'msg': ?message,
    'restoredFrom': ?restoredFrom,
    'ref': ?ref,
  };

  factory HistoryEntry.fromJson(Json json) => HistoryEntry(
    seq: json['seq'] as int,
    at: decodeDate(json['at']),
    op: HistoryOp.fromName(json['op'] as String),
    work: json['work'] as String?,
    collection: json['collection'] as String?,
    field: json['field'] as String?,
    key: json['key'] as String?,
    oldValue: json['old'],
    newValue: json['new'],
    message: json['msg'] as String?,
    restoredFrom: json['restoredFrom'] as int?,
    ref: json['ref'] as int?,
  );
}
