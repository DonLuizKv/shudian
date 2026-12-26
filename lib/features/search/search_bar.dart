import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/shudian_themes.dart';
import 'filter_sheet.dart';
import 'search_state.dart';

/// The search field, always under the title of Inicio, with the filters.
class LibrarySearchBar extends ConsumerStatefulWidget
    implements PreferredSizeWidget {
  const LibrarySearchBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  ConsumerState<LibrarySearchBar> createState() => _LibrarySearchBarState();
}

class _LibrarySearchBarState extends ConsumerState<LibrarySearchBar> {
  late final _text = TextEditingController(
    text: ref.read(workFilterProvider).query,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final filter = ref.watch(workFilterProvider);
    final count = filter.filterCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _text,
              textInputAction: TextInputAction.search,
              onChanged: ref.read(workFilterProvider.notifier).query,
              decoration: InputDecoration(
                hintText: 'Buscar en la librería',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: filter.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Borrar búsqueda',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _text.clear();
                          ref.read(workFilterProvider.notifier).query('');
                        },
                      ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            backgroundColor: palette.accent,
            textColor: palette.onAccent,
            child: IconButton(
              tooltip: 'Filtros y orden',
              icon: const Icon(Icons.tune),
              onPressed: () => showFilterSheet(context),
            ),
          ),
        ],
      ),
    );
  }
}
