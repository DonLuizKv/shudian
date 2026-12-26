/// Kind of work. Movies, series and games come later: adding a value here
/// and its unit is enough for the data layer.
enum WorkKind {
  anime('Anime', ProgressUnit.episode),
  manga('Manga', ProgressUnit.chapter);

  const WorkKind(this.label, this.defaultUnit);

  final String label;
  final ProgressUnit defaultUnit;

  static WorkKind fromName(String name) => values.firstWhere(
    (k) => k.name == name,
    orElse: () => throw FormatException('Tipo de obra desconocido: $name'),
  );
}

enum ProgressUnit {
  episode('episodio', 'episodios'),
  chapter('capítulo', 'capítulos'),
  volume('tomo', 'tomos');

  const ProgressUnit(this.singular, this.plural);

  final String singular;
  final String plural;

  static ProgressUnit fromName(String name) => values.firstWhere(
    (u) => u.name == name,
    orElse: () => throw FormatException('Unidad desconocida: $name'),
  );
}

enum WorkStatus {
  planned('Pendiente'),
  inProgress('En curso'),
  completed('Terminado'),
  paused('Pausado'),
  dropped('Abandonado'),
  seenForgotten('Visto, no lo recuerdo');

  const WorkStatus(this.label);

  final String label;

  static WorkStatus fromName(String name) => values.firstWhere(
    (s) => s.name == name,
    orElse: () => throw FormatException('Estado desconocido: $name'),
  );
}

enum RelationType {
  sequel('Secuela'),
  prequel('Precuela'),
  adaptation('Adaptación'),
  sideStory('Historia paralela'),
  other('Relacionado');

  const RelationType(this.label);

  final String label;

  static RelationType fromName(String name) => values.firstWhere(
    (t) => t.name == name,
    orElse: () => RelationType.other,
  );
}
