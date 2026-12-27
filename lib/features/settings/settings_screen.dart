import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/shudian_themes.dart';
import '../../core/config/app_config.dart';
import '../../core/providers.dart';
import '../../core/theme/theme_provider.dart';
import '../transfer/data_actions.dart';
import '../updates/update_notice.dart';
import 'cover_cache_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeIdProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          const _SectionTitle('Tema'),
          RadioGroup<ShudianThemeId>(
            groupValue: current,
            onChanged: (id) {
              if (id == null) return;
              ref
                  .read(settingsProvider.notifier)
                  .update((s) => s.copyWith(theme: id.name));
            },
            child: Column(
              children: [
                for (final id in ShudianThemeId.values)
                  RadioListTile<ShudianThemeId>(
                    value: id,
                    title: Text(id.label),
                    subtitle: Text(
                      '${paletteOf(id).headingFont} · ${paletteOf(id).bodyFont}',
                    ),
                    secondary: _Swatch(paletteOf(id)),
                  ),
              ],
            ),
          ),
          const Divider(),
          const _SectionTitle('Comodidad'),
          SwitchListTile(
            title: const Text('Animaciones'),
            subtitle: const Text('Desactivadas, todo cambia al instante.'),
            value: ref.watch(settingsProvider.select((s) => s.animations)),
            onChanged: (on) => ref
                .read(settingsProvider.notifier)
                .update((s) => s.copyWith(animations: on)),
          ),
          const Divider(),
          const _SectionTitle('Datos'),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Importar copia de Mihon'),
            subtitle: const Text('Archivo .tachibk. Verás los cambios antes.'),
            onTap: () => importMihon(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.save_alt),
            title: const Text('Exportar mis datos'),
            subtitle: const Text(
              'Librería, historial y ajustes en un archivo.',
            ),
            onTap: () => exportData(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('Importar mis datos'),
            subtitle: const Text(
              'Se fusiona con lo que tienes; avisa de conflictos.',
            ),
            onTap: () => importData(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.restore_from_trash_outlined),
            title: const Text('Obras eliminadas'),
            subtitle: const Text('Recupéralas tal como estaban.'),
            onTap: () => context.push('/settings/deleted'),
          ),
          const Divider(),
          const _SectionTitle('Portadas'),
          const CoverCacheTile(),
          const Divider(),
          const _SectionTitle('Actualizaciones'),
          const UpdateSettingsTile(),
          const Divider(),
          ListTile(
            title: const Text('Licencias'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Shudian',
              applicationVersion: appVersion,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// The three colours of a theme in their 60/30/10 proportion.
class _Swatch extends StatelessWidget {
  const _Swatch(this.palette);

  final ShudianPalette palette;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: SizedBox(
      width: 40,
      height: 40,
      child: Row(
        children: [
          Expanded(flex: 6, child: ColoredBox(color: palette.background)),
          Expanded(flex: 3, child: ColoredBox(color: palette.ink)),
          Expanded(flex: 1, child: ColoredBox(color: palette.accent)),
        ],
      ),
    ),
  );
}
