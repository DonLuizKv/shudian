import 'json.dart';

/// What Ajustes stores in `settings.json`.
class Settings {
  const Settings({
    this.theme = 'neonPink',
    this.animations = true,
    this.coverCacheMb = 50,
    this.view = 'shelves',
  });

  static const schema = 1;

  /// Name of a `ShudianThemeId`.
  final String theme;

  /// Off: every transition is instant.
  final bool animations;

  /// Size limit of the cover thumbnails, in megabytes.
  final int coverCacheMb;

  /// `shelves`, `list` or `grid`.
  final String view;

  Settings copyWith({
    String? theme,
    bool? animations,
    int? coverCacheMb,
    String? view,
  }) => Settings(
    theme: theme ?? this.theme,
    animations: animations ?? this.animations,
    coverCacheMb: coverCacheMb ?? this.coverCacheMb,
    view: view ?? this.view,
  );

  Json toJson() => {
    'schema': schema,
    'theme': theme,
    'animations': animations,
    'coverCacheMb': coverCacheMb,
    'view': view,
  };

  factory Settings.fromJson(Json json) => Settings(
    theme: json['theme'] as String? ?? 'neonPink',
    animations: json['animations'] as bool? ?? true,
    coverCacheMb: json['coverCacheMb'] as int? ?? 50,
    view: json['view'] as String? ?? 'shelves',
  );
}
