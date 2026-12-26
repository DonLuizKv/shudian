import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/book/book_screen.dart';
import '../../features/collections/collections_screen.dart';
import '../../features/editor/work_editor_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/settings/deleted_works_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../motion.dart';
import '../providers.dart';

/// Opens the book of [workId]. [heroTag] is the tag of the spine or cover
/// it leaves from, so it flies from there.
void openBook(BuildContext context, String workId, {Object? heroTag}) =>
    context.push('/work/$workId', extra: heroTag);

final routerProvider = Provider<GoRouter>((ref) {
  /// A fade under 400 ms, or nothing when animations are off.
  Page<void> page(BuildContext context, GoRouterState state, Widget child) {
    final on =
        ref.read(settingsProvider).animations &&
        !MediaQuery.disableAnimationsOf(context);
    if (!on) return NoTransitionPage(key: state.pageKey, child: child);
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: bookOpenDuration,
      reverseTransitionDuration: bookOpenDuration,
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
  }

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'settings',
            pageBuilder: (c, s) => page(c, s, const SettingsScreen()),
            routes: [
              GoRoute(
                path: 'deleted',
                pageBuilder: (c, s) => page(c, s, const DeletedWorksScreen()),
              ),
            ],
          ),
          GoRoute(
            path: 'collections',
            pageBuilder: (c, s) => page(c, s, const CollectionsScreen()),
          ),
          GoRoute(
            path: 'work/new',
            pageBuilder: (c, s) => page(c, s, const WorkEditorScreen()),
          ),
          GoRoute(
            path: 'work/:id',
            pageBuilder: (c, s) => page(
              c,
              s,
              BookScreen(workId: s.pathParameters['id']!, heroTag: s.extra),
            ),
            routes: [
              GoRoute(
                path: 'edit',
                pageBuilder: (c, s) => page(
                  c,
                  s,
                  WorkEditorScreen(workId: s.pathParameters['id']),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
