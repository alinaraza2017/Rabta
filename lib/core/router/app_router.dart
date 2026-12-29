import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/auth_scaffold.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';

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
      GoRoute(
        path: '/dashboard',
        builder: (_, _) => Scaffold(
          appBar: AppBar(title: const Text('Rabta')),
          body: Center(
            child: TextButton(
              onPressed: () => ref.read(logOutProvider)(),
              child: const Text('Log out'),
            ),
          ),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
