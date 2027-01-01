import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../fx/domain/fx_math.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../wealth/presentation/net_worth.dart' show convertedTotalProvider;

/// How Home writes amounts of the base currency: in the one picked on the
/// toggle once its total and rate are here, so every figure uses the rate the
/// total names (ADR-0039).
class HomeMoney {
  const HomeMoney({required this.base, required this.shown, this.rate});

  final String base;
  final String shown;
  final String? rate;

  /// [minor] of [from] in the shown currency; null without a rate for it.
  int? of(int minor, {String? from}) {
    final currency = from ?? base;
    if (currency == shown) return minor;
    final r = rate;
    return r == null
        ? null
        : convertMinor(minor, from: currency, to: shown, rate: r);
  }

  /// Writes an amount of the base currency.
  String Function(int minor) format(String locale) =>
      (minor) => formatMoney(of(minor)!, shown, locale);
}

final homeMoneyProvider = Provider<HomeMoney>((ref) {
  final view = ref.watch(moneyViewProvider);
  final converted = ref.watch(convertedTotalProvider);
  final rate = converted?.fx?.rate;
  return converted == null || rate == null
      ? HomeMoney(
          base: view.currency,
          shown: view.currency,
          rate: view.fx?.rate,
        )
      : HomeMoney(base: view.currency, shown: converted.currency, rate: rate);
});
