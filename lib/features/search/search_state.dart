import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/model/work.dart';
import '../../domain/search.dart';

/// Text and filters of the search bar on Inicio.
final workFilterProvider = NotifierProvider<WorkFilterNotifier, WorkFilter>(
  WorkFilterNotifier.new,
);

class WorkFilterNotifier extends Notifier<WorkFilter> {
  @override
  WorkFilter build() => const WorkFilter();

  void set(WorkFilter filter) => state = filter;
  void query(String text) => state = state.copyWith(query: text);
}

/// The works that pass the current filter.
final searchResultsProvider = Provider<List<Work>>((ref) {
  final library = ref.watch(libraryProvider).value;
  if (library == null) return const [];
  return searchWorks(library, ref.watch(workFilterProvider));
});
