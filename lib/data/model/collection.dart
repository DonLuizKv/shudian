import 'json.dart';

/// A collection of my own: a shelf.
class Collection {
  const Collection({
    required this.id,
    required this.name,
    required this.order,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// Position of the shelf on the home screen.
  final int order;
  final DateTime createdAt;

  Collection copyWith({String? name, int? order}) => Collection(
    id: id,
    name: name ?? this.name,
    order: order ?? this.order,
    createdAt: createdAt,
  );

  Json toJson() => {
    'id': id,
    'name': name,
    'order': order,
    'createdAt': encodeDate(createdAt),
  };

  factory Collection.fromJson(Json json) => Collection(
    id: json['id'] as String,
    name: json['name'] as String,
    order: json['order'] as int,
    createdAt: decodeDate(json['createdAt']),
  );
}
