import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simpul_api/simpul_api.dart';

import '../features/activity/presentation/activity_screen.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/session_controller.dart';
import '../features/budgets/presentation/budget_detail_screen.dart';
import '../features/budgets/presentation/budget_list_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/money_view/money_view_provider.dart';
import '../features/record/presentation/record_screen.dart';
import '../features/record/presentation/transfer_screen.dart';
import '../features/settings/presentation/more_screen.dart';
import '../features/settings/presentation/password_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/setup/domain/setup_draft.dart';
import '../features/setup/presentation/budgets_screen.dart';
import '../features/setup/presentation/demo_start_screen.dart';
import '../features/setup/presentation/done_screen.dart';
import '../features/setup/presentation/income_screen.dart';
import '../features/setup/presentation/pockets_screen.dart';
import '../features/setup/presentation/review_screen.dart';
import '../features/setup/presentation/setup_controller.dart';
import '../features/setup/presentation/wallets_screen.dart';
import '../features/wallet/presentation/wallet_detail_screen.dart';
import '../features/wallet/presentation/wallet_screen.dart';
import '../features/welcome/presentation/intro_screen.dart';
import '../features/welcome/presentation/intro_seen.dart';
import '../features/welcome/presentation/splash_screen.dart';
import '../features/welcome/presentation/welcome_screen.dart';
import '../l10n/gen/app_localizations.dart';
import 'auth_redirect.dart';
import 'coming_soon_screen.dart';
import 'tab_shell.dart';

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
  if (!location.startsWith('/setup') || location == '/setup/start') return null;
  if (!_setupSteps.contains(location)) return '/setup/income';
  final step = _setupSteps.toList().indexOf(location);
  if (step >= 2 && draft.wallets.isEmpty) return '/setup/wallets';
  if (step >= 3 && !draft.pocketsBalanced) return '/setup/pockets';
  if (step >= 4 && !draft.budgetsFit) return '/setup/budgets';
  return null;
}

GoRoute _soon(String path, String Function(AppLocalizations l10n) title) =>
    GoRoute(
      path: path,
      builder: (context, state) =>
          ComingSoonScreen(title: title(AppLocalizations.of(context))),
    );

/// Completes once the splash intro has played, so a fast restore does not cut
/// it short. Zero when the device asks for reduced motion.
final splashHoldProvider = Provider<Future<void>>(
  (ref) => Future<void>.delayed(
    WidgetsBinding
            .instance
            .platformDispatcher
            .accessibilityFeatures
            .disableAnimations
        ? Duration.zero
        : splashDuration,
  ),
);

final routerProvider = Provider<GoRouter>((ref) {
  // Bridges the session into the router: every change re-runs the redirect.
  // Held back until the splash intro is done; later changes pass at once.
  final session = ValueNotifier<AsyncValue<Me?>>(const AsyncLoading());
  // The flag must be known when the hold ends, or the redirect would read a
  // still-loading flag as "seen" and skip the intro.
  final hold = Future.wait([
    ref.read(splashHoldProvider),
    ref
        .read(introSeenProvider.future)
        .timeout(const Duration(seconds: 2), onTimeout: () => true),
  ]);
  var held = true;
  var disposed = false;
  hold.then((_) => held = false);
  ref.listen(sessionControllerProvider, (_, next) {
    if (!held) {
      session.value = next;
    } else {
      hold.then((_) {
        if (!disposed) session.value = next;
      });
    }
  }, fireImmediately: true);
  // Kept alive so the flag is read by the time the splash hold ends.
  ref.listen(introSeenProvider, (_, _) {});
  final router = GoRouter(
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.uri.path;
      final target = authRedirect(
        session: session.value,
        location: location,
        introSeen: ref.read(introSeenProvider).value ?? true,
      );
      if (target != null) return target;
      return _setupGate(location, ref.read(setupControllerProvider));
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/intro', builder: (context, state) => const IntroScreen()),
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
        path: '/setup/start',
        builder: (context, state) => const DemoStartScreen(),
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
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => TabShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
              GoRoute(
                path: '/budgets',
                builder: (context, state) => const BudgetListScreen(),
                routes: [
                  GoRoute(
                    path: ':key',
                    builder: (context, state) => BudgetDetailScreen(
                      budgetKey: state.pathParameters['key']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallet',
                builder: (context, state) => const WalletScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    redirect: (context, state) =>
                        ref
                            .read(moneyViewProvider)
                            .wallets
                            .any((w) => w.id == state.pathParameters['id'])
                        ? null
                        : '/wallet',
                    builder: (context, state) =>
                        WalletDetailScreen(id: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activity',
                builder: (context, state) => const ActivityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [_soon('/wealth', (l10n) => l10n.navWealth)],
          ),
        ],
      ),
      GoRoute(path: '/add', builder: (context, state) => const RecordScreen()),
      GoRoute(
        path: '/transfer',
        builder: (context, state) => const TransferScreen(),
      ),
      GoRoute(path: '/more', builder: (context, state) => const MoreScreen()),
      _soon('/bills', (l10n) => l10n.moreBills),
      _soon('/cards', (l10n) => l10n.moreCards),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'password',
            // Demo users cannot change a password (BR-42).
            redirect: (context, state) =>
                session.value.value?.isDemo ?? false ? '/settings' : null,
            builder: (context, state) => const PasswordScreen(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    disposed = true;
    router.dispose();
    session.dispose();
  });
  return router;
});
