import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_error.dart';
import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';
import '../data/sample_wealth_repository.dart';
import '../data/wealth_repository.dart';
import '../domain/asset.dart';

/// Today, replaceable in tests.
final wealthClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Wealth has data to read: an onboarded user on the server, or a demo on
/// sample data. Signed out, or still in setup, there is nothing to ask for.
final wealthEnabledProvider = Provider<bool>(
  (ref) =>
      ref.watch(serverUserProvider) != null || ref.watch(sampleDataProvider),
);

/// A demo on sample data holds its assets in memory and never calls the
/// server (D-75); everyone else goes to the API.
final wealthRepositoryProvider = Provider<WealthRepository>((ref) {
  if (!ref.watch(sampleDataProvider)) {
    return ref.watch(wealthApiRepositoryProvider);
  }
  return SampleWealthRepository(
    seed: sampleAssets,
    rate: FxRate(idrPerUsd: 16250, asOf: DateTime(2026, 12, 7)),
    now: ref.read(wealthClockProvider),
    wallets: () {
      final view = ref.read(moneyViewProvider);
      return (currency: view.currency, totalMinor: view.totalMinor);
    },
  );
});

/// Failures that say the asset on screen is not what the server holds.
const _gone = {'VERSION_CONFLICT', 'ARCHIVED', 'NOT_FOUND'};

/// The user's active assets. Mutations throw the repository's `DioException`
/// for the form to read; on a conflict the list reloads first.
class AssetsController extends AsyncNotifier<List<Asset>> {
  AssetsController(this.userId);

  /// Whose data this is: a rebuild keeps the previous value, which must never
  /// be another user's or Space's.
  final String? userId;

  @override
  Future<List<Asset>> build() async {
    // Left behind by a switch or a sign-out: asking now would answer with
    // someone else's list.
    final now = ref.watch(sessionUserProvider);
    if (userId == null || now != userId) return const [];
    if (!ref.watch(wealthEnabledProvider)) return const [];
    return ref.watch(wealthRepositoryProvider).list();
  }

  WealthRepository get _repo => ref.read(wealthRepositoryProvider);

  /// Runs [call]; a conflict, an archived or a missing asset reloads the list.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (e) {
      if (_gone.contains(problemCode(e))) ref.invalidateSelf();
      rethrow;
    }
  }

  void _set(List<Asset> assets) {
    state = AsyncData(assets);
    ref.invalidate(wealthSummaryProvider);
  }

  Future<Asset> create(AssetInput input) => _guard(() async {
    final made = await _repo.create(input);
    // A list that was loading while this saved may already hold it.
    _set([
      for (final a in state.value ?? const <Asset>[])
        if (a.id != made.id) a,
      made,
    ]);
    return made;
  });

  Future<Asset> edit(Asset asset, AssetPatch patch) => _guard(() async {
    final saved = await _repo.update(asset.id, asset.version, patch);
    _set([
      for (final a in state.value ?? const <Asset>[])
        if (a.id == saved.id) saved else a,
    ]);
    return saved;
  });

  Future<AssetSwapped> swap(
    Asset from,
    Asset to, {
    required String out,
    required String arrives,
  }) => _guard(() async {
    final done = await _repo.swap(from, to, out: out, arrives: arrives);
    _set([
      for (final a in state.value ?? const <Asset>[])
        if (a.id == done.to.id)
          done.to
        else if (a.id != from.id)
          a
        else
          ?done.from,
    ]);
    return done;
  });

  /// The proceeds are a journal: the money reloads too.
  Future<Asset?> sell(
    Asset asset, {
    required String quantity,
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
  }) => _guard(() async {
    final left = await _repo.sell(
      asset,
      quantity: quantity,
      accountId: accountId,
      amountMinor: amountMinor,
      idempotencyKey: idempotencyKey,
    );
    _set([
      for (final a in state.value ?? const <Asset>[])
        if (a.id != asset.id) a else ?left,
    ]);
    ref.invalidate(serverMoneyProvider);
    return left;
  });

  Future<void> archive(Asset asset) => _guard(() async {
    await _repo.archive(asset.id);
    _set([
      for (final a in state.value ?? const <Asset>[])
        if (a.id != asset.id) a,
    ]);
  });
}

final assetsProvider =
    AsyncNotifierProvider.family<AssetsController, List<Asset>, String?>(
      AssetsController.new,
      // The screens offer a retry; no silent retries behind it.
      retry: (_, _) => null,
    );

/// What the user picked on the toggle; null shows the base currency.
class DisplayCurrency extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    return null;
  }

  void pick(String? currency) => state = currency;
}

final displayCurrencyProvider = NotifierProvider<DisplayCurrency, String?>(
  DisplayCurrency.new,
);

/// The currency the figures are shown in.
final shownCurrencyProvider = Provider<String>(
  (ref) =>
      ref.watch(displayCurrencyProvider) ??
      ref.watch(moneyViewProvider.select((v) => v.currency)),
);

/// Net worth and the converted figures in one currency. A change in the
/// Wallets' money or in the assets reloads it.
final wealthSummaryProvider = FutureProvider.autoDispose
    .family<WealthSummary, String>((ref, currency) async {
      ref.watch(sessionControllerProvider.select((s) => s.value?.id));
      ref.watch(moneyViewProvider);
      if (!ref.watch(wealthEnabledProvider)) {
        return WealthSummary(
          currency: currency,
          accountsMinor: 0,
          investmentsMinor: 0,
          debtsMinor: 0,
          netMinor: 0,
        );
      }
      return ref.watch(wealthRepositoryProvider).summary(currency);
    }, retry: (_, _) => null);

/// The summary in the currency of the toggle, for a widget that stays on
/// screen. While another currency loads the last one stays, so no figure or
/// card goes away for a moment (ADR-0056).
mixin KeepsSummary<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  WealthSummary? _last;
  String? _user;

  /// The user changed and nothing of theirs has arrived: the provider may
  /// still hold the value of the one before.
  var _waiting = false;

  AsyncValue<WealthSummary> watchSummary() {
    // Never the figures of another user or Space.
    final user = ref.watch(sessionUserProvider);
    if (user != _user) {
      _last = null;
      _waiting = _user != null;
    }
    _user = user;
    final now = ref.watch(
      wealthSummaryProvider(ref.watch(shownCurrencyProvider)),
    );
    if (!now.isLoading) _waiting = false;
    if (_waiting) return const AsyncLoading();
    if (now.hasValue || !now.isLoading) _last = now.value;
    final last = _last;
    return now.hasValue || last == null ? now : AsyncData(last);
  }
}
