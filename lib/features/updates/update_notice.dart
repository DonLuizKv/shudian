import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/shudian_themes.dart';
import 'update_controller.dart';
import 'update_release.dart';

/// A quiet line at the top of Inicio when a new version exists. It checks
/// once when it first appears; closing it hides it until the next launch.
class UpdateBanner extends ConsumerStatefulWidget {
  const UpdateBanner({super.key});

  @override
  ConsumerState<UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends ConsumerState<UpdateBanner> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(updateProvider.notifier).checkOnLaunch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(updateProvider);
    final release = state.release;
    if (!state.hasUpdate || state.dismissed || release == null) {
      return const SizedBox.shrink();
    }
    final palette = context.palette;
    return Material(
      color: palette.surface(0.08),
      child: InkWell(
        onTap: () => showUpdateSheet(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
          child: Row(
            children: [
              Icon(Icons.system_update_outlined, color: palette.accentInk),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Shudian ${release.version} está disponible'),
              ),
              IconButton(
                tooltip: 'Ahora no',
                icon: const Icon(Icons.close),
                onPressed: ref.read(updateProvider.notifier).dismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showUpdateSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _UpdateSheet(),
    );

class _UpdateSheet extends ConsumerWidget {
  const _UpdateSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(updateProvider);
    final notifier = ref.read(updateProvider.notifier);
    final release = state.release;
    final text = Theme.of(context).textTheme;
    final muted = context.palette.ink.withValues(alpha: 0.65);
    if (release == null) return const SizedBox(height: 120);
    final mb = (release.size / (1024 * 1024)).toStringAsFixed(1);

    final Widget action = switch (state.status) {
      UpdateStatus.downloading => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(value: state.progress),
          const SizedBox(height: 8),
          Text('Descargando… ${(state.progress * 100).round()} %'),
        ],
      ),
      UpdateStatus.ready => FilledButton(
        onPressed: notifier.install,
        child: const Text('Instalar'),
      ),
      _ => FilledButton(
        onPressed: notifier.download,
        child: Text('Descargar ($mb MB)'),
      ),
    };

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text('Shudian ${release.version}', style: text.headlineSmall),
            Text('Tienes la $appVersion.', style: TextStyle(color: muted)),
            const SizedBox(height: 16),
            for (final block in parseNotes(release.notes))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: switch (block) {
                  NoteHeading(:final text) => Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      text,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  NoteBullet(:final text) => Text('•  $text'),
                  NoteParagraph(:final text) => Text(text),
                },
              ),
            const SizedBox(height: 16),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  state.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            action,
            const SizedBox(height: 8),
            Text(
              'Tus datos no se tocan: la actualización solo cambia la app.',
              style: TextStyle(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ajustes → Actualizaciones: the installed version and a manual check.
class UpdateSettingsTile extends ConsumerWidget {
  const UpdateSettingsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(updateProvider);
    final notifier = ref.read(updateProvider.notifier);
    final subtitle = switch (state.status) {
      UpdateStatus.checking => 'Buscando…',
      UpdateStatus.upToDate => 'Tienes la última versión.',
      UpdateStatus.failed when state.release == null =>
        state.error ?? UpdateController.checkFailedMessage,
      _ when state.hasUpdate => '${state.release!.version} disponible',
      _ => 'Toca para buscar una versión nueva.',
    };
    return ListTile(
      leading: const Icon(Icons.system_update_outlined),
      title: Text('Shudian $appVersion'),
      subtitle: Text(subtitle),
      enabled: notifier.isSupported,
      onTap: () async {
        if (state.hasUpdate) return showUpdateSheet(context);
        await notifier.check(manual: true);
        if (context.mounted && ref.read(updateProvider).hasUpdate) {
          await showUpdateSheet(context);
        }
      },
    );
  }
}
