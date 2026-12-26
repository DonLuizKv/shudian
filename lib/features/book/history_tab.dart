import 'package:material_ui/material_ui.dart';

import '../../data/model/work.dart';

/// Bookmark 3: the history of the work.
class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key, required this.work});

  final Work work;

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('El historial llega en la próxima etapa.'));
}
