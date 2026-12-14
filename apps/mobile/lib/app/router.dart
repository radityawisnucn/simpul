import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simpul_api/simpul_api.dart';

import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/session_controller.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/setup/domain/setup_draft.dart';
import '../features/setup/presentation/budgets_screen.dart';
import '../features/setup/presentation/done_screen.dart';
import '../features/setup/presentation/income_screen.dart';
import '../features/setup/presentation/pockets_screen.dart';
import '../features/setup/presentation/review_screen.dart';
import '../features/setup/presentation/setup_controller.dart';
import '../features/setup/presentation/wallets_screen.dart';
import '../features/welcome/presentation/splash_screen.dart';
import '../features/welcome/presentation/welcome_screen.dart';
import 'auth_redirect.dart';

const _setupSteps = {
  '/setup/income',
  '/setup/wallets',
  '/setup/pockets',
  '/setup/budgets',
  '/setup/review',
  '/setup/done',
};

/// Sends a setup deep link or reload to a step the draft can support.
String? _setupGate(String location, SetupDraft draft) {
  if (!location.startsWith('/setup')) return null;
  if (!_setupSteps.contains(location)) return '/setup/income';
  final step = _setupSteps.toList().indexOf(location);
  if (step >= 2 && draft.wallets.isEmpty) return '/setup/wallets';
  if (step >= 3 && !draft.pocketsBalanced) return '/setup/pockets';
  if (step >= 4 && !draft.budgetsFit) return '/setup/budgets';
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  // Bridges the session into the router: every change re-runs the redirect.
  final session = ValueNotifier<AsyncValue<Me?>>(const AsyncLoading());
  ref.listen(
    sessionControllerProvider,
    (_, next) => session.value = next,
    fireImmediately: true,
  );
  final router = GoRouter(
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.uri.path;
      final target = authRedirect(session: session.value, location: location);
      if (target != null) return target;
      return _setupGate(location, ref.read(setupControllerProvider));
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(
          passwordReset: state.uri.queryParameters['reset'] == 'done',
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/setup/income',
        builder: (context, state) => const IncomeScreen(),
      ),
      GoRoute(
        path: '/setup/wallets',
        builder: (context, state) => const WalletsScreen(),
      ),
      GoRoute(
        path: '/setup/pockets',
        builder: (context, state) => const PocketsScreen(),
      ),
      GoRoute(
        path: '/setup/budgets',
        builder: (context, state) => const BudgetsScreen(),
      ),
      GoRoute(
        path: '/setup/review',
        builder: (context, state) => const ReviewScreen(),
      ),
      GoRoute(
        path: '/setup/done',
        builder: (context, state) => const DoneScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});
