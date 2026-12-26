import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/model/library.dart';
import '../data/model/settings.dart';
import '../data/storage/settings_store.dart';
import '../domain/library_repository.dart';

/// Private folder of the app where the library lives. Set in `main`.
final dataDirProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('dataDirProvider sin valor'),
);

/// Settings read before the first frame. Set in `main`.
final initialSettingsProvider = Provider<Settings>((ref) => const Settings());

final settingsProvider = NotifierProvider<SettingsNotifier, Settings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() => ref.watch(initialSettingsProvider);

  Future<void> update(Settings Function(Settings) change) async {
    state = change(state);
    await SettingsStore(ref.read(dataDirProvider)).save(state);
  }
}

/// The library, opened once. While it opens the loading screen is shown.
final repositoryProvider = FutureProvider<LibraryRepository>((ref) async {
  final repo = await LibraryRepository.open(ref.watch(dataDirProvider));
  ref.onDispose(repo.close);
  return repo;
});

/// The current library, updated after each change.
final libraryProvider = StreamProvider<Library>((ref) async* {
  final repo = await ref.watch(repositoryProvider.future);
  yield repo.library;
  yield* repo.changes;
});
