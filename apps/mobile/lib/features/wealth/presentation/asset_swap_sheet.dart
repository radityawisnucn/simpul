import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/message.dart';
import '../../../core/api_error.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/swipe_to_confirm.dart';
import '../../../core/idempotency_key.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/session_controller.dart';
import '../../fx/domain/fx_math.dart';
import '../../fx/presentation/fx_provider.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../record/presentation/entry_parts.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart' show moneySymbol;
import '../domain/asset.dart';
import '../domain/decimal.dart';
import 'wealth_controller.dart';
import 'wealth_widgets.dart';

/// Units typed so far after [key]: a digit, `,` or `back`; at most
/// [fraction] decimals.
String pressUnits(String typed, String key, {int fraction = 8}) {
  if (key == 'back') {
    return typed.isEmpty ? '' : typed.substring(0, typed.length - 1);
  }
  if (key == ',') {
    return typed.contains('.') || fraction == 0
        ? typed
        : '${typed.isEmpty ? '0' : typed}.';
  }
  final parts = typed.split('.');
  if (parts.length > 1 && parts[1].length >= fraction) return typed;
  if (parts.length == 1 && parts[0].length >= 12) return typed;
  return typed == '0' ? key : '$typed$key';
}

/// Move from one holding into another (ADR-0039), or sell it into a Wallet
/// (ADR-0040), drawn like a transfer.
class AssetSwapSheet extends ConsumerStatefulWidget {
  const AssetSwapSheet({super.key, this.fromId, this.sell = false});

  /// The asset the sheet was opened from.
  final String? fromId;

  /// Opens with a Wallet as the target.
  final bool sell;

  @override
  ConsumerState<AssetSwapSheet> createState() => _AssetSwapSheetState();
}

class _AssetSwapSheetState extends ConsumerState<AssetSwapSheet> {
  late var _from = widget.fromId;

  /// An asset's or an account's id.
  String? _to;
  late var _toWallet = widget.sell;

  /// Typed in the unit shown: lots for a stock.
  var _out = '';

  /// What arrives, typed; null follows today's prices.
  String? _in;
  var _typingIn = false;
  var _reviewing = false;

  /// The side whose choices take the place of the keypad.
  bool? _open;
  var _sending = false;
  Object? _failure;

  /// Lives until the sale works or changes, so a retry after a timeout
  /// replays instead of selling twice.
  (Object, String)? _key;

  void _close() => context.canPop() ? context.pop() : context.go('/wallet');

  static int _shift(Asset a) => inLots(a.klass, a.currency) ? lotShift : 0;

  /// [typed] in the unit the server counts; null while it is no number.
  static String? _units(Asset a, String typed) {
    // Turned around, a stock can carry two decimals more than are typed.
    final n = parseDecimal(
      typed.endsWith('.') ? '${typed}0' : typed,
      maxFraction: 10,
    );
    return n == null ? null : shiftDecimal(n, _shift(a));
  }

  static String _shown(Asset a, String units) =>
      shiftDecimal(units, -_shift(a));

  Future<void> _send(Future<(String, String?)> Function() call) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      final (said, gone) = await call();
      showMessage(messenger, said, body: gone, icon: Icons.swap_horiz);
      if (mounted) _close();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _failure = e;
      });
    }
  }

  AssetsController get _assets =>
      ref.read(assetsProvider(ref.read(sessionUserProvider)).notifier);

  Future<void> _swap(Asset from, Asset to, String out, String arrives) {
    final l10n = AppLocalizations.of(context);
    return _send(() async {
      final done = await _assets.swap(from, to, out: out, arrives: arrives);
      return (
        l10n.assetSwapSaved(_name(from), _name(to)),
        done.from == null ? l10n.assetSwapGone(_name(from)) : null,
      );
    });
  }

  Future<void> _sell(Asset from, Account to, String out, int amount) {
    final l10n = AppLocalizations.of(context);
    final request = (from.id, from.version, _idOf(to), out, amount);
    if (_key?.$1 != request) _key = (request, newIdempotencyKey());
    return _send(() async {
      final left = await _assets.sell(
        from,
        quantity: out,
        accountId: _idOf(to),
        amountMinor: amount,
        idempotencyKey: _key!.$2,
      );
      return (
        l10n.assetSellSaved(
          exactMoney(amount, to.currency, l10n.localeName),
          _name(from),
          to.label,
        ),
        left == null ? l10n.assetSwapGone(_name(from)) : null,
      );
    });
  }

  static String _idOf(Account a) => a.pocket ?? a.walletId;

  static String _name(Asset a) => a.symbol ?? a.name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final assets = [
      for (final a
          in ref.watch(assetsProvider(ref.watch(sessionUserProvider))).value ??
              const <Asset>[])
        if (a.hasUnitPrice) a,
    ];
    final view = ref.watch(moneyViewProvider);
    // The sample's Wallets are not on the server.
    final accounts = ref.watch(serverUserProvider) == null
        ? const <Account>[]
        : accountsOf(view);
    final selling = accounts.isNotEmpty && (_toWallet || assets.length < 2);
    final title = Text(
      selling ? l10n.assetSellTitle : l10n.assetSwapTitle,
      style: theme.textTheme.titleMedium,
    );
    if (assets.isEmpty || (assets.length < 2 && !selling)) {
      return SheetBody(
        header: SheetHeader(
          closeId: SemanticsIds.swapCloseButton,
          onClose: _close,
          middle: title,
        ),
        children: [Text(l10n.assetSwapNeedTwo, textAlign: TextAlign.center)],
      );
    }
    final from = assets.where((a) => a.id == _from).firstOrNull ?? assets.first;
    // One of the two is set.
    final Account? account = !selling
        ? null
        : accounts.where((a) => _idOf(a) == _to).firstOrNull ??
              // No rate to think about, when there is such a Wallet.
              accounts.where((a) => a.currency == from.currency).firstOrNull ??
              accounts.first;
    final Asset? to = selling
        ? null
        : assets.where((a) => a.id == _to && a.id != from.id).firstOrNull ??
              // The same kind first: that is the likely swap.
              assets
                  .where((a) => a.id != from.id && a.klass == from.klass)
                  .firstOrNull ??
              assets.firstWhere((a) => a.id != from.id);

    final toCurrency = account?.currency ?? to!.currency;
    final rate = from.currency == toCurrency
        ? null
        : ref.watch(fxLatestProvider).value?.rate;
    final out = _units(from, _out);
    final outValue =
        out == null ||
            !valueFits(out, from.currentPrice, exponentOf(from.currency))
        ? null
        : valueMinor(out, from.currentPrice, exponentOf(from.currency));

    // What arrives: units of an asset, or money.
    final arrives = to == null || out == null
        ? null
        : _in == null
        ? swapQuantity(
            out,
            from.currentPrice,
            to.currentPrice,
            fromCurrency: from.currency,
            toCurrency: to.currency,
            rate: rate,
            // Nobody buys part of a share on the IDX.
            digits: inLots(to.klass, to.currency) ? 0 : 8,
          )
        : _units(to, _in!);
    int? received;
    if (account != null) {
      if (_in != null) {
        final n = parseDecimal(_in!.endsWith('.') ? '${_in}0' : _in!);
        final e = exponentOf(account.currency);
        received = n == null || !valueFits(n, '1', e)
            ? null
            : valueMinor(n, '1', e);
      } else if (outValue != null &&
          (from.currency == account.currency || rate != null)) {
        received = convertMinor(
          outValue,
          from: from.currency,
          to: account.currency,
          rate: rate ?? '1',
        );
      }
      if (received != null && received > maxAmountMinor) received = null;
    }
    final enough = out == null || compareDecimal(out, from.quantity) <= 0;
    final ready =
        out != null &&
        out != '0' &&
        enough &&
        (account == null
            ? arrives != null && arrives != '0'
            : received != null && received > 0);
    final warning = !enough
        ? l10n.assetSwapShort(_name(from), quantityLabel(l10n, from))
        : out != null &&
              out != '0' &&
              _in == null &&
              arrives == null &&
              received == null
        ? l10n.assetSwapNoRate
        : null;

    // Typed text keeps its zeros and mark: "0,0" is on its way to "0,05".
    String typedNumber(String t) {
      final parts = t.split('.');
      final whole = formatDecimal(parts[0].isEmpty ? '0' : parts[0], locale);
      final mark = locale.startsWith('id') ? ',' : '.';
      return parts.length > 1 ? '$whole$mark${parts[1]}' : whole;
    }

    String typed(Asset a, String t) => unitsText(l10n, a, typedNumber(t));
    String money(int minor, String currency) =>
        formatMoney(minor, currency, locale);
    String entered(int minor, String currency) =>
        exactMoney(minor, currency, locale);

    void show(bool isFrom) => setState(() {
      _open = _open == isFrom ? null : isFrom;
      _reviewing = false;
    });
    void type(bool isFrom) => setState(() {
      _typingIn = !isFrom;
      _reviewing = false;
      _open = null;
    });
    bool typing(bool isFrom) =>
        !_reviewing && _open == null && _typingIn != isFrom;

    final source = MoveSide(
      from: true,
      label: l10n.assetSwapFrom,
      place: PickPill(
        id: SemanticsIds.swapFromButton,
        label: _name(from),
        open: _open == true,
        onTap: () => show(true),
      ),
      held: '${l10n.assetSwapHeld}\n${quantityLabel(l10n, from)}',
      amount: typed(from, _out),
      amountId: SemanticsIds.swapOutButton,
      typing: typing(true),
      onAmount: () => type(true),
    );
    final target = MoveSide(
      from: false,
      label: account == null ? l10n.assetSwapTo : l10n.assetSellTo,
      place: PickPill(
        id: SemanticsIds.swapToButton,
        label: account?.label ?? _name(to!),
        leading: account == null ? null : accountSwatch(view, account),
        open: _open == false,
        onTap: () => show(false),
      ),
      held: account == null
          ? '${l10n.assetSwapHeld}\n${quantityLabel(l10n, to!)}'
          : '${l10n.transferBalance}\n${money(account.balanceMinor, account.currency)}',
      amount: account != null
          ? (_in == null
                ? entered(received ?? 0, account.currency)
                : '${moneySymbol(account.currency, locale)}${typedNumber(_in!)}')
          : _in == null
          ? quantityLabel(
              l10n,
              to!,
              arrives == null ? '0' : _shown(to, arrives),
            )
          : typed(to!, _in!),
      amountId: SemanticsIds.swapInButton,
      typing: typing(false),
      onAmount: () => type(false),
    );

    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 12,
        children: [
          Expanded(child: Text(label, style: muted)),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );

    final failure = _failure;
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.swapCloseButton,
        onClose: _close,
        middle: title,
      ),
      foot: PadSwitcher(
        child: SizedBox(
          key: ValueKey(_reviewing),
          width: double.infinity,
          child: _reviewing
              ? Column(
                  spacing: 8,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (failure != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          switch (problemCode(failure)) {
                            'VERSION_CONFLICT' => l10n.wealthErrorConflict,
                            'ARCHIVED' || 'NOT_FOUND' => l10n.wealthErrorGone,
                            'VALIDATION_FAILED' => l10n.wealthErrorInvalid,
                            _ =>
                              rateLimitMessage(l10n, failure) ??
                                  l10n.errorGeneric,
                          },
                          textAlign: TextAlign.center,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    SwipeToConfirm(
                      id: SemanticsIds.swapConfirmButton,
                      label: _sending
                          ? l10n.reviewSaving
                          : selling
                          ? l10n.assetSellSwipe
                          : l10n.assetSwapSwipe,
                      busy: _sending,
                      onConfirm: !ready
                          ? null
                          : account != null
                          ? () => _sell(from, account, out, received!)
                          : () => _swap(from, to!, out, arrives!),
                    ),
                  ],
                )
              : Semantics(
                  identifier: SemanticsIds.swapReviewButton,
                  child: FilledButton(
                    onPressed: ready
                        ? () => setState(() {
                            _open = null;
                            _reviewing = true;
                          })
                        : null,
                    child: Text(l10n.transferReview),
                  ),
                ),
        ),
      ),
      children: [
        MovePair(
          // Buying from a Wallet is not built (ADR-0040).
          turnId: to == null ? null : SemanticsIds.swapTurnButton,
          onTurn: _sending || to == null
              ? null
              : () => setState(() {
                  _from = to.id;
                  _to = from.id;
                  _out = arrives == null || arrives == '0'
                      ? ''
                      : _shown(to, arrives);
                  _in = null;
                  _typingIn = false;
                  _reviewing = false;
                  _open = null;
                }),
          sides: [source, target],
        ),
        const SizedBox(height: 12),
        if (outValue != null && outValue > 0)
          Text(
            '${l10n.assetSwapValue}: ${entered(outValue, from.currency)}',
            textAlign: TextAlign.center,
            style: muted,
          ),
        if (_in != null && !_reviewing)
          Center(
            child: Semantics(
              identifier: SemanticsIds.swapMarketButton,
              child: TextButton(
                onPressed: () => setState(() {
                  _in = null;
                  _typingIn = false;
                }),
                child: Text(l10n.assetSwapUseMarket),
              ),
            ),
          ),
        if (warning != null)
          Semantics(
            identifier: SemanticsIds.swapWarningText,
            liveRegion: true,
            child: Text(
              warning,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
        const SizedBox(height: 8),
        PadSwitcher(
          child: switch (_open) {
            final isFrom? => PickPanel<String>(
              key: ValueKey(isFrom),
              title: isFrom
                  ? l10n.assetSwapFrom
                  : selling
                  ? l10n.assetSellTo
                  : l10n.assetSwapTo,
              options: [
                for (final a in assets)
                  if (isFrom || a.id != from.id)
                    (
                      id: '${isFrom ? SemanticsIds.swapFromItem : SemanticsIds.swapToItem}.${a.id}',
                      label: '${_name(a)} · ${assetClassLabel(l10n, a.klass)}',
                      result: a.id,
                      value: quantityLabel(l10n, a),
                      leading: null,
                      group: selling && !isFrom
                          ? l10n.wealthRowInvestments
                          : null,
                    ),
                if (!isFrom)
                  for (final o in accountOptions(l10n, view))
                    if (accounts.any((a) => _idOf(a) == _idOf(o.result)))
                      (
                        id: '${SemanticsIds.swapToItem}.${_idOf(o.result)}',
                        label: o.label,
                        result: _idOf(o.result),
                        value: o.value,
                        leading: o.leading,
                        group: o.group,
                      ),
              ],
              selected: (id) =>
                  id ==
                  (isFrom
                      ? from.id
                      : account == null
                      ? to!.id
                      : _idOf(account)),
              onPick: (id) => setState(() {
                if (isFrom) {
                  if (id != from.id) _out = '';
                  _from = id;
                } else {
                  _to = id;
                  _toWallet = accounts.any((a) => _idOf(a) == id);
                }
                // A typed amount was in the other asset's units.
                _in = null;
                _typingIn = false;
                _open = null;
              }),
              onClose: () => setState(() => _open = null),
            ),
            null when _reviewing => InSight(
              key: const ValueKey('summary'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (ready) ...[
                    line(
                      _name(from),
                      l10n.transferAfter(
                        quantityLabel(
                          l10n,
                          from,
                          _shown(from, subtractDecimal(from.quantity, out)),
                        ),
                      ),
                    ),
                    if (account != null)
                      line(
                        account.label,
                        l10n.transferAfter(
                          money(
                            account.balanceMinor + received!,
                            account.currency,
                          ),
                        ),
                      )
                    else
                      line(
                        _name(to!),
                        l10n.transferAfter(
                          quantityLabel(
                            l10n,
                            to,
                            _shown(to, addDecimal(to.quantity, arrives!)),
                          ),
                        ),
                      ),
                  ],
                  Text(
                    selling ? l10n.assetSellNote : l10n.assetSwapNote,
                    style: muted,
                  ),
                ],
              ),
            ),
            null => _UnitPad(
              onKey: (k) => setState(() {
                if (_typingIn) {
                  _in = pressUnits(
                    _in ?? '',
                    k,
                    fraction: account == null
                        ? 8
                        : exponentOf(account.currency),
                  );
                } else {
                  _out = pressUnits(_out, k);
                }
              }),
            ),
          },
        ),
      ],
    );
  }
}

/// Digits and a decimal mark: units come in parts, amounts of money do not.
class _UnitPad extends StatelessWidget {
  const _UnitPad({required this.onKey});

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mark = l10n.localeName.startsWith('id') ? ',' : '.';
    return Column(
      children: [
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          [',', '0', 'back'],
        ])
          Row(
            children: [
              for (final k in row)
                Expanded(
                  child: Semantics(
                    identifier: '${SemanticsIds.swapKeyItem}.$k',
                    label: k == 'back' ? l10n.addBackspace : null,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 48),
                        textStyle: theme.textTheme.titleLarge,
                      ),
                      onPressed: () => onKey(k),
                      child: k == 'back'
                          ? const Icon(Icons.backspace_outlined, size: 20)
                          : Text(k == ',' ? mark : k),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
