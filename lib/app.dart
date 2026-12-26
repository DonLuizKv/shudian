import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/providers.dart';
import 'core/router/router.dart';
import 'core/theme/shudian_themes.dart';
import 'core/theme/theme_provider.dart';
import 'core/widgets/brand_mark.dart';

class ShudianApp extends ConsumerStatefulWidget {
  const ShudianApp({super.key});

  @override
  ConsumerState<ShudianApp> createState() => _ShudianAppState();
}

class _ShudianAppState extends ConsumerState<ShudianApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Pending edits are saved as soon as the app leaves the screen.
    _lifecycle = AppLifecycleListener(onHide: _flush, onDetach: _flush);
  }

  void _flush() {
    ref.read(repositoryProvider).whenData((repo) => repo.flush().ignore());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = buildTheme(ref.watch(themeIdProvider));
    final repo = ref.watch(repositoryProvider);
    if (!repo.hasValue) {
      return MaterialApp(
        title: 'Shudian',
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: repo.hasError
            ? _OpenError(
                error: repo.error!,
                onRetry: () => ref.invalidate(repositoryProvider),
              )
            : const _Loading(),
      );
    }
    return MaterialApp.router(
      title: 'Shudian',
      debugShowCheckedModeBanner: false,
      theme: theme,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

/// Loading screen: 书店 next to the name.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: BrandMark()));
}

class _OpenError extends StatelessWidget {
  const _OpenError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'No se pudo abrir la biblioteca',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text('$error'),
            const SizedBox(height: 12),
            const Text(
              'Tus archivos no se han modificado. Si el problema sigue, '
              'importa tu última exportación.',
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    ),
  );
}
