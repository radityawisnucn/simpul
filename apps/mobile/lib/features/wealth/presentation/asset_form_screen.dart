import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../auth/presentation/session_controller.dart';
import '../../../core/api_error.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/grouped_digits.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/confirm_dialog.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart';
import '../domain/asset.dart';
import '../domain/decimal.dart';
import 'wealth_controller.dart';
import 'wealth_widgets.dart';

const _maxName = 60;
const _maxNote = 140;

/// S56: adds a holding, or with [assetId] edits one. The type and the currency
/// are fixed once saved, so the edit page shows them and does not ask.
class AssetFormScreen extends ConsumerStatefulWidget {
  const AssetFormScreen({super.key, this.assetId});

  final String? assetId;

  @override
  ConsumerState<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends ConsumerState<AssetFormScreen> {
  final _name = TextEditingController();
  final _symbol = TextEditingController();
  final _quantity = TextEditingController();
  final _buy = TextEditingController();
  final _now = TextEditingController();
  final _interest = TextEditingController();
  final _note = TextEditingController();
  var _klass = AssetClass.stock;
  String? _pickedCurrency;
  DateTime? _maturity;

  /// What each field held when the edit page opened; only a field that moved
  /// from it is sent, so an untouched price is never re-read or re-sent.
  Map<String, String>? _seed;
  DateTime? _seedMaturity;

  /// Fields the user typed in: their errors show, an untouched one stays quiet.
  final _touched = <String>{};
  var _sending = false;
  Object? _failure;

  @override
  void dispose() {
    for (final c in [_name, _symbol, _quantity, _buy, _now, _interest, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _localeName => AppLocalizations.of(context).localeName;

  /// A price as typed, up to four decimals, or null.
  String? _price(TextEditingController c) =>
      parseDecimal(ungroup(c.text, _localeName), maxFraction: 4);

  bool get _editing => widget.assetId != null;

  /// [saved] tells whoever opened the form that it is done.
  void _leave({bool saved = false}) =>
      context.canPop() ? context.pop(saved) : context.go('/wallet/assets');

  /// Puts the saved values in the fields, once.
  void _seedFrom(Asset a) {
    String price(String? p) => p == null ? '' : parseDecimal(p) ?? p;
    _name.text = a.name;
    _symbol.text = a.symbol ?? '';
    _quantity.text = parseDecimal(a.shownQuantity) ?? a.shownQuantity;
    String typed(String? p) =>
        p == null ? '' : groupPlain(price(p), _localeName);
    _buy.text = typed(a.avgBuyPrice);
    _now.text = typed(a.currentPrice);
    _interest.text = price(a.interestRatePct);
    _note.text = a.note ?? '';
    _maturity = _seedMaturity = a.maturityDate;
    _seed = {
      'name': _name.text,
      'symbol': _symbol.text,
      'quantity': _quantity.text,
      'buy': _buy.text,
      'now': _now.text,
      'interest': _interest.text,
      'note': _note.text,
    };
  }

  bool _moved(String key, TextEditingController c) =>
      c.text.trim() != _seed![key];

  Future<void> _pickMaturity() async {
    final today = ref.read(wealthClockProvider)();
    final picked = await showDatePicker(
      context: context,
      initialDate: _maturity ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 50),
    );
    if (picked != null) setState(() => _maturity = picked);
  }

  /// [done] leaves the form; back to where it was opened from by default.
  Future<void> _run(Future<void> Function() call, {VoidCallback? done}) async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      await call();
      if (mounted) done == null ? _leave(saved: true) : done();
    } catch (e) {
      // Whatever failed, the button comes back; nothing is logged.
      if (mounted) setState(() => _failure = e);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _archive(Asset asset) async {
    final l10n = AppLocalizations.of(context);
    final sure = await confirmDialog(
      context,
      title: l10n.wealthArchiveTitle,
      body: l10n.wealthArchiveBody(asset.name),
      confirmLabel: l10n.wealthArchive,
      confirmId: SemanticsIds.wealthFormArchiveConfirmButton,
      cancelId: SemanticsIds.wealthFormArchiveCancelButton,
    );
    if (!sure || !mounted) return;
    await _run(
      () => ref
          .read(assetsProvider(ref.read(sessionUserProvider)).notifier)
          .archive(asset),
      // The detail under the form has nothing left to show.
      done: () => context.go('/wallet'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    final base = ref.watch(moneyViewProvider.select((v) => v.currency));

    // Watched on both pages: a save then edits a list that has loaded.
    final list = ref.watch(assetsProvider(ref.watch(sessionUserProvider)));

    // The saved asset behind an edit page: wait for it, or say it is gone.
    Asset? asset;
    if (_editing) {
      asset = list.value?.where((a) => a.id == widget.assetId).firstOrNull;
      if (asset == null) {
        return SimpulPage(
          title: l10n.wealthEditTitle,
          backId: SemanticsIds.wealthFormBackButton,
          onBack: _leave,
          children: [
            if (list.value == null && list.isLoading)
              WealthLoading(
                onRetry: () => ref.invalidate(
                  assetsProvider(ref.read(sessionUserProvider)),
                ),
              )
            else
              Semantics(
                identifier: SemanticsIds.wealthFormGoneText,
                liveRegion: true,
                child: Text(
                  l10n.wealthErrorGone,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
          ],
        );
      }
      if (_seed == null) _seedFrom(asset);
    }

    final klass = asset?.klass ?? _klass;
    final currency =
        asset?.currency ?? _pickedCurrency ?? _defaultCurrency(base);
    final amount = klass == AssetClass.deposit || klass == AssetClass.debt;

    // What each field says, or null when it is empty or wrong.
    final quantityLots = amount
        ? '1'
        : parseDecimal(
            _quantity.text,
            maxInteger: inLots(klass, currency) ? 14 : 16,
          );
    final quantity = quantityLots == null || quantityLots == '0'
        ? null
        : inLots(klass, currency)
        ? shiftDecimal(quantityLots, lotShift)
        : quantityLots;
    final buy = _price(_buy);
    final now = _price(_now);
    final exp = exponentOf(currency);
    bool fits(String? price) =>
        quantity == null || price == null || valueFits(quantity, price, exp);
    String? interest = parseDecimal(
      _interest.text,
      maxFraction: 3,
      maxInteger: 3,
    );
    if (interest != null &&
        interest != '100' &&
        int.parse(interest.split('.').first) >= 100) {
      interest = null;
    }

    final nameOk =
        _name.text.trim().isNotEmpty && _name.text.trim().length <= _maxName;
    final buyOk = _buy.text.trim().isEmpty || (buy != null && fits(buy));
    final nowOk = now != null && fits(now);
    final interestOk = _interest.text.trim().isEmpty || interest != null;
    final noteOk = _note.text.trim().length <= _maxNote;
    final valid =
        nameOk &&
        (amount || quantity != null) &&
        buyOk &&
        nowOk &&
        interestOk &&
        noteOk;

    int preview(String? price) =>
        quantity == null || price == null || !fits(price)
        ? 0
        : valueMinor(quantity, price, exp);

    final serverFields =
        _failure != null && problemCode(_failure!) == 'VALIDATION_FAILED'
        ? fieldErrors(_failure!).keys.toSet()
        : const <String>{};

    String? error(
      String key, {
      required bool ok,
      required bool required,
      String? server,
      String? tooLong,
    }) {
      if (server != null && serverFields.contains(server)) {
        return l10n.wealthErrorAmount;
      }
      if (!_touched.contains(key) || ok) return null;
      return tooLong ??
          (required && _controllerFor(key).text.trim().isEmpty
              ? l10n.wealthErrorRequired
              : l10n.wealthErrorAmount);
    }

    Widget field(
      String id,
      String key,
      String label, {
      String? error,
      TextInputType? keyboard,
      bool price = false,
      TextCapitalization capitalization = TextCapitalization.none,
    }) => Semantics(
      identifier: id,
      child: SimpulField(
        label: label,
        controller: _controllerFor(key),
        error: error,
        keyboardType: keyboard,
        prefix: price ? moneySymbol(currency, locale).trim() : null,
        formatters: [
          if (price)
            GroupedDigits(
              locale,
              decimals: 4,
              maxWhole: 999999999999999,
              readPasted: (text) => parsePrice(text, currency),
            ),
        ],
        textCapitalization: capitalization,
        onChanged: (_) => setState(() => _touched.add(key)),
      ),
    );

    final quantityLabel = switch (klass) {
      AssetClass.stock =>
        inLots(klass, currency) ? l10n.wealthFieldLots : l10n.wealthFieldShares,
      AssetClass.fund => l10n.wealthFieldUnits,
      AssetClass.gold => l10n.wealthFieldGrams,
      AssetClass.crypto => l10n.wealthFieldCoins,
      AssetClass.deposit || AssetClass.debt => '',
    };
    final buyLabel = switch (klass) {
      AssetClass.deposit => l10n.wealthFieldPrincipal,
      AssetClass.debt => l10n.wealthFieldOriginal,
      _ => l10n.wealthFieldBuyPrice,
    };
    final nowLabel = switch (klass) {
      AssetClass.deposit => l10n.wealthValueNow,
      AssetClass.debt => l10n.wealthFieldOwed,
      _ => l10n.wealthFieldNowPrice,
    };
    const decimal = TextInputType.numberWithOptions(decimal: true);

    final message = _failureMessage(l10n);
    return SimpulPage(
      title: _editing ? l10n.wealthEditTitle : l10n.wealthNewTitle,
      backId: SemanticsIds.wealthFormBackButton,
      onBack: _leave,
      actions: [
        Semantics(
          identifier: SemanticsIds.wealthFormSaveButton,
          child: FilledButton(
            // Saving waits until every required field holds a valid value.
            onPressed: valid && !_sending
                ? () => _save(
                    asset: asset,
                    klass: klass,
                    currency: currency,
                    quantity: amount ? null : quantity,
                    buy: buy,
                    now: now,
                    interest: interest,
                  )
                : null,
            child: _sending
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: [
                      const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      Text(l10n.reviewSaving),
                    ],
                  )
                : Text(l10n.wealthSave),
          ),
        ),
        if (asset case final saved?)
          Semantics(
            identifier: SemanticsIds.wealthFormArchiveButton,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              icon: const Icon(Icons.archive_outlined),
              label: Text(l10n.wealthArchive),
              onPressed: _sending ? null : () => _archive(saved),
            ),
          ),
      ],
      children: [
        WealthHero(
          label: l10n.wealthEstimate,
          value: exactMoney(preview(now), currency, locale),
          valueId: SemanticsIds.wealthFormValueText,
          lines: [
            WealthLine(
              label: l10n.wealthCost,
              value: exactMoney(preview(buy), currency, locale),
              id: SemanticsIds.wealthFormCostText,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (asset == null) ...[
          ChoiceRow(
            idPrefix: SemanticsIds.wealthFormClassItem,
            selected: _klass,
            onSelected: (k) => setState(() => _klass = k),
            options: [
              for (final k in AssetClass.values)
                (k, k.name, assetClassLabel(l10n, k)),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.wealthFieldCurrency,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 4),
          ChoiceRow(
            idPrefix: SemanticsIds.wealthFormCurrencyItem,
            selected: currency,
            onSelected: (c) => setState(() => _pickedCurrency = c),
            options: const [('IDR', 'idr', 'IDR'), ('USD', 'usd', 'USD')],
          ),
        ] else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.wealthLockedHint(assetClassLabel(l10n, klass), currency),
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            field(
              SemanticsIds.wealthFormNameInput,
              'name',
              l10n.wealthFieldName,
              error: error(
                'name',
                ok: nameOk,
                required: true,
                tooLong: _name.text.trim().length > _maxName
                    ? l10n.wealthErrorTooLong(_maxName)
                    : null,
              ),
              capitalization: TextCapitalization.words,
            ),
            if (!amount && klass != AssetClass.gold)
              field(
                SemanticsIds.wealthFormSymbolInput,
                'symbol',
                l10n.wealthFieldSymbol,
                capitalization: TextCapitalization.characters,
              ),
            if (!amount) ...[
              field(
                SemanticsIds.wealthFormQuantityInput,
                'quantity',
                quantityLabel,
                error: error(
                  'quantity',
                  ok: quantity != null,
                  required: true,
                  server: 'quantity',
                ),
                keyboard: decimal,
              ),
              if (inLots(klass, currency))
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l10n.wealthLotHint,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
            field(
              SemanticsIds.wealthFormBuyPriceInput,
              'buy',
              buyLabel,
              error: error(
                'buy',
                ok: buyOk,
                required: false,
                server: 'avgBuyPrice',
              ),
              keyboard: decimal,
              price: true,
            ),
            field(
              SemanticsIds.wealthFormNowPriceInput,
              'now',
              nowLabel,
              error: error(
                'now',
                ok: nowOk,
                required: true,
                server: 'currentPrice',
              ),
              keyboard: decimal,
              price: true,
            ),
            if (amount) ...[
              _MaturityRow(
                label: l10n.wealthFieldMaturity,
                value: _maturity == null
                    ? l10n.wealthPickDate
                    : DateFormat.yMMMd(locale).format(_maturity!),
                onPressed: _pickMaturity,
              ),
              field(
                SemanticsIds.wealthFormInterestInput,
                'interest',
                l10n.wealthFieldInterest,
                error: error(
                  'interest',
                  ok: interestOk,
                  required: false,
                  server: 'interestRatePct',
                ),
                keyboard: decimal,
              ),
            ],
            field(
              SemanticsIds.wealthFormNoteInput,
              'note',
              l10n.wealthFieldNote,
              error: error(
                'note',
                ok: noteOk,
                required: false,
                tooLong: l10n.wealthErrorTooLong(_maxNote),
              ),
            ),
          ],
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              identifier: SemanticsIds.wealthFormErrorText,
              liveRegion: true,
              child: Text(
                message,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  String _defaultCurrency(String base) => base == 'USD' ? 'USD' : 'IDR';

  TextEditingController _controllerFor(String key) => switch (key) {
    'name' => _name,
    'symbol' => _symbol,
    'quantity' => _quantity,
    'buy' => _buy,
    'now' => _now,
    'interest' => _interest,
    _ => _note,
  };

  /// The message under the form for the last failed save, or null.
  String? _failureMessage(AppLocalizations l10n) {
    final e = _failure;
    if (e == null) return null;
    return switch (problemCode(e)) {
      'LIMIT_REACHED' => l10n.wealthErrorLimit,
      'VERSION_CONFLICT' => l10n.wealthErrorConflict,
      'ARCHIVED' || 'NOT_FOUND' => l10n.wealthErrorGone,
      'VALIDATION_FAILED' => l10n.wealthErrorInvalid,
      _ => rateLimitMessage(l10n, e) ?? l10n.errorGeneric,
    };
  }

  Future<void> _save({
    required Asset? asset,
    required AssetClass klass,
    required String currency,
    required String? quantity,
    required String? buy,
    required String now,
    required String? interest,
  }) {
    final controller = ref.read(
      assetsProvider(ref.read(sessionUserProvider)).notifier,
    );
    final symbol = _symbol.text.trim().toUpperCase();
    final amount = klass == AssetClass.deposit || klass == AssetClass.debt;
    if (asset == null) {
      return _run(
        () => controller.create(
          AssetInput(
            klass: klass,
            name: _name.text.trim(),
            symbol: symbol.isEmpty || amount || klass == AssetClass.gold
                ? null
                : symbol,
            quantity: quantity,
            avgBuyPrice: buy,
            currentPrice: now,
            currency: currency,
            maturityDate: amount ? _maturity : null,
            interestRatePct: amount ? interest : null,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          ),
        ),
      );
    }
    // The version from the list now: a conflict reloads it under the form.
    final latest =
        ref
            .read(assetsProvider(ref.read(sessionUserProvider)))
            .value
            ?.where((a) => a.id == asset.id)
            .firstOrNull ??
        asset;
    final patch = AssetPatch(
      name: _moved('name', _name) ? _name.text.trim() : null,
      symbol: _moved('symbol', _symbol) ? symbol : null,
      quantity: !amount && _moved('quantity', _quantity) ? quantity : null,
      avgBuyPrice: _moved('buy', _buy) ? (buy ?? '') : null,
      currentPrice: _moved('now', _now) ? now : null,
      maturityDate: amount && _maturity != _seedMaturity ? _maturity : null,
      interestRatePct: amount && _moved('interest', _interest)
          ? (interest ?? '')
          : null,
      note: _moved('note', _note) ? _note.text.trim() : null,
    );
    final unchanged = [
      patch.name,
      patch.symbol,
      patch.quantity,
      patch.avgBuyPrice,
      patch.currentPrice,
      patch.maturityDate,
      patch.interestRatePct,
      patch.note,
    ].every((v) => v == null);
    if (unchanged) {
      _leave();
      return Future.value();
    }
    return _run(() => controller.edit(latest, patch));
  }
}

/// "Matures on" with the date button beside it.
class _MaturityRow extends StatelessWidget {
  const _MaturityRow({
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label;
  final String value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyLarge!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Semantics(
            identifier: SemanticsIds.wealthFormMaturityButton,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Text(value),
              onPressed: onPressed,
            ),
          ),
        ],
      ),
    );
  }
}
