import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/router.dart';
import 'core/theme/shudian_themes.dart';
import 'core/theme/theme_provider.dart';

class ShudianApp extends ConsumerWidget {
  const ShudianApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeId = ref.watch(themeIdProvider);
    return MaterialApp.router(
      title: 'Shudian',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(themeId),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
