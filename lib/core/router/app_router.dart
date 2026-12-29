import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/auth_scaffold.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/events/presentation/event_detail_screen.dart';
import '../../features/events/presentation/event_form_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/followups/presentation/follow_ups_screen.dart';
import '../../features/messaging/presentation/pitch_screen.dart';
import '../../features/messaging/presentation/reply_reader_screen.dart';
import '../../features/mou/presentation/mou_detail_screen.dart';
import '../../features/mou/presentation/mou_form_screen.dart';
import '../../features/mou/presentation/mou_list_screen.dart';
import '../../features/partners/presentation/csv_import_screen.dart';
import '../../features/partners/presentation/partner_detail_view.dart';
import '../../features/partners/presentation/partner_form_screen.dart';
import '../../features/pipeline/presentation/pipeline_screen.dart';
import '../../features/plans/presentation/plans_screen.dart';
import '../../features/settings/more_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../features/tasks/presentation/tasks_screen.dart';

const _publicPaths = {'/login', '/signup', '/forgot-password'};

/// Pure redirect rule, unit tested on its own.
String? authRedirect({
  required bool loading,
  required bool signedIn,
  required String location,
}) {
  if (loading) return location == '/splash' ? null : '/splash';
  if (!signedIn) return _publicPaths.contains(location) ? null : '/login';
  final onEntry = location == '/splash' || _publicPaths.contains(location);
  return onEntry ? '/dashboard' : null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref
    ..listen(authStateProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (_, state) {
      final auth = ref.read(authStateProvider);
      return authRedirect(
        loading: auth.isLoading && !auth.hasValue,
        signedIn: auth.value != null,
        location: state.matchedLocation,
      );
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, _) => const SignUpScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          for (final (path, screen) in const <(String, Widget)>[
            ('/dashboard', DashboardScreen()),
            ('/pipeline', PipelineScreen()),
            ('/follow-ups', FollowUpsScreen()),
            ('/events', EventsScreen()),
            ('/more', MoreScreen()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => screen)],
            ),
        ],
      ),
      // Full-screen pages above the shell. "new" goes before ":id".
      GoRoute(
        path: '/partners/new',
        builder: (_, _) => const PartnerFormScreen(),
      ),
      GoRoute(
        path: '/partners/:id',
        builder: (_, s) =>
            PartnerDetailScreen(partnerId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/partners/:id/edit',
        builder: (_, s) => PartnerFormScreen(partnerId: s.pathParameters['id']),
      ),
      GoRoute(path: '/events/new', builder: (_, _) => const EventFormScreen()),
      GoRoute(
        path: '/events/:id',
        builder: (_, s) => EventDetailScreen(eventId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/edit',
        builder: (_, s) => EventFormScreen(eventId: s.pathParameters['id']),
      ),
      GoRoute(path: '/mous', builder: (_, _) => const MouListScreen()),
      GoRoute(
        path: '/mous/new',
        builder: (_, s) =>
            MouFormScreen(partnerId: s.uri.queryParameters['partner']),
      ),
      GoRoute(
        path: '/mous/:id',
        builder: (_, s) => MouDetailScreen(mouId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/mous/:id/preview',
        builder: (_, s) => MouPreviewScreen(mouId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pitch',
        builder: (_, s) =>
            PitchScreen(partnerId: s.uri.queryParameters['partner']),
      ),
      GoRoute(
        path: '/reply',
        builder: (_, s) =>
            ReplyReaderScreen(partnerId: s.uri.queryParameters['partner']),
      ),
      GoRoute(path: '/tasks', builder: (_, _) => const TasksScreen()),
      GoRoute(path: '/import', builder: (_, _) => const CsvImportScreen()),
      GoRoute(path: '/plans', builder: (_, _) => const PlansScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
