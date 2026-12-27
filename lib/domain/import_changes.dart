import '../data/model/collection.dart';
import '../data/model/work.dart';

/// What an import adds or changes, recorded as one change of the history
/// by `LibraryRepository.applyImport`.
class ImportChanges {
  const ImportChanges({
    this.newCollections = const [],
    this.newWorks = const [],
    this.updatedWorks = const [],
    this.updatedCollections = const [],
  });

  final List<Collection> newCollections;
  final List<Work> newWorks;

  /// New versions of works already in the library; only the fields that
  /// differ are recorded.
  final List<Work> updatedWorks;

  /// Shelves renamed by the import.
  final List<Collection> updatedCollections;

  bool get isEmpty =>
      newCollections.isEmpty &&
      newWorks.isEmpty &&
      updatedWorks.isEmpty &&
      updatedCollections.isEmpty;
}
