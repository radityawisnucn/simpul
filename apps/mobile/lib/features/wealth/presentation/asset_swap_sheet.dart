import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_error.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/swipe_to_confirm.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/session_controller.dart';
import '../../fx/presentation/fx_provider.dart';
import '../../record/presentation/entry_parts.dart';
import '../../setup/domain/money.dart';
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

/// Move from one holding into another, drawn like a transfer (ADR-0039).
class AssetSwapSheet extends ConsumerStatefulWidget {
  const AssetSwapSheet({super.key, this.fromId});

  /// The asset the sheet was opened from.
  final String? fromId;

  @override
  ConsumerState<AssetSwapSheet> createState() => _AssetSwapSheetState();
}

class _AssetSwapSheetState extends ConsumerState<AssetSwapSheet> {
  late var _from = widget.fromId;
  String? _to;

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

  Future<void> _send(Asset from, Asset to, String out, String arrives) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      final done = await ref
          .read(assetsProvider(ref.read(sessionUserProvider)).notifier)
          .swap(from, to, out: out, arrives: arrives);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            [
              l10n.assetSwapSaved(_name(from), _name(to)),
              if (done.from == null) l10n.assetSwapGone(_name(from)),
            ].join(' '),
          ),
        ),
      );
      if (mounted) _close();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _failure = e;
      });
    }
  }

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
    final title = Text(l10n.assetSwapTitle, style: theme.textTheme.titleMedium);
    if (assets.length < 2) {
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
    final to =
        assets.where((a) => a.id == _to && a.id != from.id).firstOrNull ??
        // The same kind first: that is the likely swap.
        assets
            .where((a) => a.id != from.id && a.klass == from.klass)
            .firstOrNull ??
        assets.firstWhere((a) => a.id != from.id);

    final rate = from.currency == to.currency
        ? null
        : ref.watch(fxLatestProvider).value?.rate;
    final out = _units(from, _out);
    final market = out == null
        ? null
        : swapQuantity(
            out,
            from.currentPrice,
            to.currentPrice,
            fromCurrency: from.currency,
            toCurrency: to.currency,
            rate: rate,
            // Nobody buys part of a share on the IDX.
            digits: inLots(to.klass, to.currency) ? 0 : 8,
          );
    final arrives = _in == null ? market : _units(to, _in!);
    final enough = out == null || compareDecimal(out, from.quantity) <= 0;
    final ready =
        out != null &&
        out != '0' &&
        arrives != null &&
        arrives != '0' &&
        enough;
    final warning = !enough
        ? l10n.assetSwapShort(_name(from), quantityLabel(l10n, from))
        : out != null && out != '0' && arrives == null && _in == null
        ? l10n.assetSwapNoRate
        : null;

    // Typed text keeps its zeros and mark: "0,0" is on its way to "0,05".
    String typed(Asset a, String t) {
      final parts = t.split('.');
      final whole = formatDecimal(parts[0].isEmpty ? '0' : parts[0], locale);
      final mark = locale.startsWith('id') ? ',' : '.';
      return unitsText(
        l10n,
        a,
        parts.length > 1 ? '$whole$mark${parts[1]}' : whole,
      );
    }

    String value(Asset a, String? real) => formatMoney(
      real == null || !valueFits(real, a.currentPrice, exponentOf(a.currency))
          ? 0
          : valueMinor(real, a.currentPrice, exponentOf(a.currency)),
      a.currency,
      locale,
    );
    Widget pick(bool isFrom, Asset a) => PickPill(
      id: isFrom ? SemanticsIds.swapFromButton : SemanticsIds.swapToButton,
      label: _name(a),
      open: _open == isFrom,
      onTap: () => setState(() {
        _open = _open == isFrom ? null : isFrom;
        _reviewing = false;
      }),
    );

    Widget side(bool isFrom) {
      final a = isFrom ? from : to;
      final real = isFrom ? out : arrives;
      return MoveSide(
        from: isFrom,
        label: isFrom ? l10n.assetSwapFrom : l10n.assetSwapTo,
        place: pick(isFrom, a),
        held: '${l10n.assetSwapHeld}\n${quantityLabel(l10n, a)}',
        amount: isFrom
            ? typed(a, _out)
            : _in == null
            ? quantityLabel(l10n, a, real == null ? '0' : _shown(a, real))
            : typed(a, _in!),
        amountId: isFrom
            ? SemanticsIds.swapOutButton
            : SemanticsIds.swapInButton,
        typing: !_reviewing && _open == null && _typingIn != isFrom,
        onAmount: () => setState(() {
          _typingIn = !isFrom;
          _reviewing = false;
          _open = null;
        }),
      );
    }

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
        confirmId: _reviewing ? null : SemanticsIds.swapReviewButton,
        confirmLabel: l10n.transferReview,
        onConfirm: ready
            ? () => setState(() {
                _open = null;
                _reviewing = true;
              })
            : null,
      ),
      children: [
        MovePair(
          turnId: SemanticsIds.swapTurnButton,
          onTurn: _sending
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
          sides: [side(true), side(false)],
        ),
        const SizedBox(height: 12),
        if (out != null && out != '0')
          Text(
            '${l10n.assetSwapValue}: ${value(from, out)}',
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
              title: isFrom ? l10n.assetSwapFrom : l10n.assetSwapTo,
              options: [
                for (final a in assets)
                  if (isFrom || a.id != from.id)
                    (
                      id: '${isFrom ? SemanticsIds.swapFromItem : SemanticsIds.swapToItem}.${a.id}',
                      label: '${_name(a)} · ${assetClassLabel(l10n, a.klass)}',
                      result: a.id,
                      value: quantityLabel(l10n, a),
                      leading: null,
                    ),
              ],
              selected: (id) => id == (isFrom ? from : to).id,
              onPick: (id) => setState(() {
                if (isFrom) {
                  if (id != from.id) _out = '';
                  _from = id;
                } else {
                  _to = id;
                }
                // A typed amount was in the other asset's units.
                _in = null;
                _typingIn = false;
                _open = null;
              }),
              onClose: () => setState(() => _open = null),
            ),
            null when _reviewing => Column(
              key: const ValueKey('summary'),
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
                  line(
                    _name(to),
                    l10n.transferAfter(
                      quantityLabel(
                        l10n,
                        to,
                        _shown(to, addDecimal(to.quantity, arrives)),
                      ),
                    ),
                  ),
                ],
                Text(l10n.assetSwapNote, style: muted),
                if (failure != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Semantics(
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
                  ),
                const SizedBox(height: 16),
                SwipeToConfirm(
                  id: SemanticsIds.swapConfirmButton,
                  label: _sending ? l10n.reviewSaving : l10n.assetSwapSwipe,
                  busy: _sending,
                  onConfirm: ready ? () => _send(from, to, out, arrives) : null,
                ),
              ],
            ),
            null => _UnitPad(
              onKey: (k) => setState(() {
                if (_typingIn) {
                  _in = pressUnits(_in ?? '', k);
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
