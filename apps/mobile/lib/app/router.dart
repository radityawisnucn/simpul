import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simpul_api/simpul_api.dart' show Me;

import '../core/design/motion.dart';
import '../core/design/sheet.dart';
import '../core/platform_capabilities.dart';
import '../features/activity/presentation/activity_screen.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/session_controller.dart';
import '../features/bills/domain/bill_finder.dart' show FoundBill;
import '../features/bills/presentation/bill_form_screen.dart';
import '../features/bills/presentation/bills_screen.dart';
import '../features/budgets/presentation/budget_detail_screen.dart';
import '../features/budgets/presentation/budget_form_screen.dart';
import '../features/budgets/presentation/budget_list_screen.dart';
import '../features/budgets/presentation/goals_screen.dart';
import '../features/budgets/presentation/target_form_screen.dart';
import '../features/cards/presentation/card_form_screen.dart';
import '../features/cards/presentation/cards_controller.dart';
import '../features/cards/presentation/cards_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/money_view/money_view_provider.dart';
import '../features/allocate/presentation/allocate_screen.dart';
import '../features/activity/presentation/journal_detail_screen.dart';
import '../features/report/presentation/report_screen.dart';
import '../features/overview/presentation/overview_screen.dart';
import '../features/record/presentation/entry_parts.dart';
import '../features/record/presentation/entry_sheet.dart';
import '../features/settings/presentation/password_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/setup/domain/setup_draft.dart';
import '../features/setup/domain/setup_path.dart';
import '../features/setup/presentation/budgets_screen.dart';
import '../features/setup/presentation/choose_screen.dart';
import '../features/setup/presentation/list_steps.dart';
import '../features/setup/presentation/done_screen.dart';
import '../features/setup/presentation/income_screen.dart';
import '../features/setup/presentation/keep_screen.dart';
import '../features/setup/presentation/pockets_screen.dart';
import '../features/setup/presentation/review_screen.dart';
import '../features/setup/presentation/setup_controller.dart';
import '../features/setup/presentation/setup_step.dart';
import '../features/setup/presentation/wallets_screen.dart';
import '../features/streak/presentation/streak_sheet.dart';
import '../features/wallet/presentation/pocket_detail_screen.dart';
import '../features/wallet/presentation/wallet_detail_screen.dart';
import '../features/wallet/presentation/wallet_screen.dart';
import '../features/wealth/domain/asset.dart' show AssetClass;
import '../features/wealth/presentation/asset_detail_sheet.dart';
import '../features/wealth/presentation/asset_form_screen.dart';
import '../features/wealth/presentation/asset_swap_sheet.dart';
import '../features/wealth/presentation/assets_screen.dart';
import '../features/wealth/presentation/class_sheet.dart';
import '../features/welcome/presentation/splash_screen.dart';
import '../features/welcome/presentation/welcome_controller.dart';
import '../features/welcome/presentation/welcome_screen.dart';
import 'auth_redirect.dart';
import 'tab_shell.dart';

SheetPage<void> _sheet(
  GoRouterState state,
  Widget child, {
  String under = '/home',
  bool full = false,
  bool answers = false,
  bool handle = true,
}) => SheetPage(
  key: state.pageKey,
  location: state.uri.toString(),
  under: under,
  full: full,
  answers: answers,
  handle: handle,
  child: child,
);

/// The groups of Wallet that have a sheet of their own.
final _groups = {'money', for (final c in AssetClass.values) c.name};

/// Sends a setup deep link or reload to a step the draft can support.
String? _setupGate(String location, SetupDraft draft) {
  if (!location.startsWith('/setup')) return null;
  final steps = [
    for (final (path, _) in setupSteps) path,
    '/setup/keep',
    '/setup/done',
  ];
  final step = steps.indexOf(location);
  if (step < 0) return steps.first;
  if (step >= 2 && draft.wallets.isEmpty) return '/setup/wallets';
  if (step >= 3 && !draft.pocketsBalanced) return '/setup/pockets';
  if (step >= 5 && !draft.budgetsFit) return '/setup/budgets';
  return null;
}

/// Completes once the splash intro has played, so a fast restore does not cut
/// it short. The splash completes it; the intro, not a clock, sets the pace.
final splashDoneProvider = Provider<Completer<void>>(
  (ref) => Completer<void>(),
);

/// A card route opens only for a card in the loaded list; a link to anything
/// else lands on the list.
bool _hasCard(Ref ref, GoRouterState state) =>
    ref
        .read(cardsProvider)
        .value
        ?.cards
        .any((c) => c.id == state.pathParameters['id']) ??
    false;

final routerProvider = Provider<GoRouter>((ref) {
  // Bridges the session into the router: every change re-runs the redirect.
  // Held back until the splash intro is done; later changes pass at once.
  final session = ValueNotifier<AsyncValue<Me?>>(const AsyncLoading());
  final done = ref.read(splashDoneProvider);
  // The timeout is a safety net for a splash that never gets to run.
  final hold = done.future.timeout(
    const Duration(seconds: 10),
    onTimeout: () {},
  );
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
  final router = GoRouter(
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.uri.path;
      final draft = ref.read(setupControllerProvider);
      final target = authRedirect(
        session: session.value,
        location: location,
        keeping:
            draft.wallets.isNotEmpty &&
            ref.read(setupControllerProvider.notifier).keeping,
      );
      return target ?? _setupGate(location, draft);
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => SplashScreen(
          played: ref.read(platformCapabilitiesProvider).isWeb,
          ready: () => !ref.read(sessionControllerProvider).isLoading,
          onDone: () {
            ref.read(splashKnotProvider).waiting = true;
            if (!done.isCompleted) done.complete();
          },
        ),
      ),
      GoRoute(
        path: '/welcome',
        // From the splash it is there at once: the knot goes on where it was.
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: ref.read(splashKnotProvider).waiting
              ? Duration.zero
              : motionTime,
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          child: const WelcomeScreen(),
        ),
      ),
      GoRoute(
        // Over Welcome, like the demo's notice (ADR-0032).
        path: '/login',
        pageBuilder: (context, state) => _sheet(
          state,
          LoginScreen(
            passwordReset: state.uri.queryParameters['reset'] == 'done',
          ),
          under: '/welcome',
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) =>
            _sheet(state, const RegisterScreen(), under: '/welcome'),
      ),
      GoRoute(
        path: '/setup/choose',
        pageBuilder: (context, state) => setupPage(state, const ChooseScreen()),
      ),
      for (final (path, screen) in const [
        ('/setup/goals', GoalsStep()),
        ('/setup/bills', BillsStep()),
        ('/setup/assets', AssetsStep()),
        ('/setup/cards', CardsStep()),
      ])
        GoRoute(
          path: path,
          pageBuilder: (context, state) => setupPage(state, screen),
        ),
      GoRoute(
        path: '/setup/income',
        pageBuilder: (context, state) => setupPage(state, const IncomeScreen()),
      ),
      GoRoute(
        path: '/setup/wallets',
        pageBuilder: (context, state) =>
            setupPage(state, const WalletsScreen()),
      ),
      GoRoute(
        path: '/setup/pockets',
        pageBuilder: (context, state) =>
            setupPage(state, const PocketsScreen()),
      ),
      GoRoute(
        path: '/setup/budgets',
        pageBuilder: (context, state) =>
            setupPage(state, const BudgetsScreen()),
      ),
      GoRoute(
        path: '/setup/review',
        pageBuilder: (context, state) => setupPage(state, const ReviewScreen()),
      ),
      GoRoute(
        path: '/setup/keep',
        pageBuilder: (context, state) => setupPage(state, const KeepScreen()),
      ),
      GoRoute(
        path: '/setup/done',
        pageBuilder: (context, state) => setupPage(state, const DoneScreen()),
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
                    path: 'assets',
                    builder: (context, state) => const AssetsScreen(),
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
            routes: [
              GoRoute(
                path: '/goals',
                builder: (context, state) => const GoalsScreen(),
                routes: [
                  GoRoute(
                    path: ':key',
                    builder: (context, state) => BudgetDetailScreen(
                      budgetKey: state.pathParameters['key']!,
                      list: '/goals',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // Entry opens as sheets over the current tab (ADR-0028).
      GoRoute(
        path: '/add',
        pageBuilder: (context, state) => _sheet(
          state,
          EntrySheet(
            way:
                EntryWay.values.asNameMap()[state.uri.queryParameters['way']] ??
                EntryWay.manual,
            line: state.extra as String?,
          ),
          handle: false,
        ),
      ),
      GoRoute(
        path: '/allocate',
        builder: (context, state) =>
            AllocateScreen(accountKey: state.uri.queryParameters['account']),
      ),
      GoRoute(
        path: '/transfer',
        pageBuilder: (context, state) => _sheet(
          state,
          const EntrySheet(kind: EntryKind.transfer),
          handle: false,
        ),
      ),
      // Above the tabs like Add, so the bar never covers its Save button.
      GoRoute(
        path: '/wallet/assets/new',
        pageBuilder: (context, state) =>
            _sheet(state, const AssetFormScreen(), under: '/wallet/assets'),
      ),
      GoRoute(
        path: '/wallet/assets/swap',
        pageBuilder: (context, state) => _sheet(
          state,
          AssetSwapSheet(
            fromId: state.uri.queryParameters['from'],
            sell: state.uri.queryParameters['to'] == 'wallet',
          ),
          under: '/wallet',
        ),
      ),
      GoRoute(
        path: '/wallet/assets/:id',
        pageBuilder: (context, state) => _sheet(
          state,
          AssetDetailSheet(id: state.pathParameters['id']!),
          under: '/wallet',
        ),
      ),
      GoRoute(
        path: '/wallet/class/:klass',
        redirect: (context, state) =>
            _groups.contains(state.pathParameters['klass']) ? null : '/wallet',
        pageBuilder: (context, state) => _sheet(
          state,
          ClassSheet(
            klass: AssetClass.values.asNameMap()[state.pathParameters['klass']],
          ),
          under: '/wallet',
        ),
      ),
      GoRoute(
        path: '/wallet/assets/:id/edit',
        pageBuilder: (context, state) => _sheet(
          state,
          AssetFormScreen(assetId: state.pathParameters['id']),
          under: '/wallet/assets',
        ),
      ),
      // After the fixed paths above, or "assets" would be read as a Wallet.
      GoRoute(
        path: '/wallet/:id',
        redirect: (context, state) =>
            ref
                .read(moneyViewProvider)
                .wallets
                .any((w) => w.id == state.pathParameters['id'])
            ? null
            : '/wallet',
        pageBuilder: (context, state) => _sheet(
          state,
          WalletDetailScreen(id: state.pathParameters['id']!),
          under: '/wallet',
        ),
      ),
      GoRoute(
        path: '/wallet/:id/pocket/:pid',
        pageBuilder: (context, state) => _sheet(
          state,
          PocketDetailScreen(
            walletId: state.pathParameters['id']!,
            id: state.pathParameters['pid']!,
          ),
          under: '/wallet',
        ),
      ),
      // Links from before the Wealth tab was folded into Wallet.
      GoRoute(path: '/wealth', redirect: (context, state) => '/wallet'),
      GoRoute(
        path: '/wealth/assets',
        redirect: (context, state) => '/wallet/assets',
      ),
      // Links from before its rows moved into the menu of the avatar (ADR-0065).
      GoRoute(path: '/more', redirect: (context, state) => '/home'),
      GoRoute(
        path: '/journal/:id',
        pageBuilder: (context, state) => _sheet(
          state,
          JournalDetailScreen(id: state.pathParameters['id']!),
          under: '/activity',
        ),
      ),
      // The form of before ADR-0050; the sheet unlocks in place.
      GoRoute(
        path: '/journal/:id/edit',
        redirect: (context, state) => '/journal/${state.pathParameters['id']}',
      ),
      GoRoute(
        path: '/report',
        pageBuilder: (context, state) => _sheet(state, const ReportScreen()),
      ),
      // Not under /budgets, where the segment is a Budget's key.
      GoRoute(
        path: '/envelopes/new',
        pageBuilder: (context, state) => _sheet(
          state,
          const BudgetFormScreen(),
          under: '/budgets',
          answers: true,
        ),
      ),
      GoRoute(
        path: '/targets/new',
        pageBuilder: (context, state) =>
            _sheet(state, const TargetFormScreen(), under: '/goals'),
      ),
      GoRoute(
        path: '/overview',
        builder: (context, state) => const OverviewScreen(),
      ),
      GoRoute(
        path: '/streak',
        pageBuilder: (context, state) => SheetPage(
          key: state.pageKey,
          location: state.uri.toString(),
          handle: false,
          child: const StreakSheet(),
        ),
      ),
      GoRoute(path: '/bills', builder: (context, state) => const BillsScreen()),
      GoRoute(
        path: '/bills/new',
        pageBuilder: (context, state) => _sheet(
          state,
          BillFormScreen(
            found: switch (state.extra) {
              final FoundBill found => found,
              _ => null,
            },
          ),
          under: '/bills',
          full: true,
        ),
      ),
      GoRoute(
        path: '/bills/:id/edit',
        pageBuilder: (context, state) => _sheet(
          state,
          BillFormScreen(id: state.pathParameters['id']),
          under: '/bills',
          full: true,
        ),
      ),
      GoRoute(
        path: '/cards',
        builder: (context, state) =>
            CardsScreen(open: state.uri.queryParameters['card']),
        routes: [
          // Before ':id', or "new" would be read as a card.
          GoRoute(
            path: 'new',
            pageBuilder: (context, state) => _sheet(
              state,
              const CardFormScreen(),
              under: '/cards',
              full: true,
            ),
          ),
          GoRoute(
            path: ':id',
            // A card has no page of its own: it opens in the list (ADR-0078).
            redirect: (context, state) => state.uri.path.endsWith('/edit')
                ? (_hasCard(ref, state) ? null : '/cards')
                : Uri(
                    path: '/cards',
                    queryParameters: {'card': state.pathParameters['id']},
                  ).toString(),
            routes: [
              GoRoute(
                path: 'edit',
                pageBuilder: (context, state) => _sheet(
                  state,
                  CardFormScreen(id: state.pathParameters['id']),
                  under: '/cards',
                  full: true,
                ),
              ),
            ],
          ),
        ],
      ),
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
