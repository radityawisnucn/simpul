import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../auth/presentation/session_controller.dart';
import '../../../core/api_error.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/grouped_digits.dart';
import '../../../core/design/icon_pill.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/confirm_dialog.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart';
import '../../setup/presentation/figure_head.dart';
import '../data/market_repository.dart';
import '../domain/asset.dart';
import '../domain/asset_catalog.dart';
import '../domain/decimal.dart';
import 'wealth_controller.dart';
import 'wealth_widgets.dart';

const _maxName = 60;
const _maxNote = 140;

/// S56: adds a holding, or with [assetId] edits one. The type and the currency
/// are fixed once saved, so the edit page shows them and does not ask.
class AssetFormScreen extends ConsumerStatefulWidget {
  const AssetFormScreen({
    super.key,
    this.assetId,
    this.onInput,
    this.klass,
    this.name,
  });

  final String? assetId;

  /// What a new one starts as.
  final AssetClass? klass;
  final String? name;

  /// Takes what was filled in instead of saving it: setup has no account yet
  /// (ADR-0069).
  final ValueChanged<AssetInput>? onInput;

  @override
  ConsumerState<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends ConsumerState<AssetFormScreen> {
  late final _name = TextEditingController(text: widget.name);
  final _symbol = TextEditingController();
  final _quantity = TextEditingController();
  final _buy = TextEditingController();
  final _now = TextEditingController();
  final _interest = TextEditingController();
  final _note = TextEditingController();
  late var _klass = widget.klass ?? AssetClass.stock;

  /// Chosen by hand, until the name says what it is after all.
  var _classPicked = false;

  /// The types are open though the name was recognised.
  var _choosing = false;
  late var _noting = false;
  String? _pickedCurrency;

  /// What the name was taken for, and what that put in the symbol.
  KnownAsset? _known;
  String? _guessedCurrency;
  var _guessedSymbol = '';

  /// Null until the switch is touched: on for whatever has a price, off for an
  /// asset saved without.
  bool? _follow;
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
    _follow = a.followsMarket;
    String price(String? p) => p == null ? '' : parseDecimal(p) ?? p;
    _name.text = a.name;
    _symbol.text = a.symbol ?? '';
    String typed(String? p) =>
        p == null ? '' : groupPlain(price(p), _localeName);
    _quantity.text = typed(a.shownQuantity);
    _buy.text = typed(a.avgBuyPrice);
    _now.text = typed(a.currentPrice);
    _interest.text = typed(a.interestRatePct);
    _note.text = a.note ?? '';
    _noting = _note.text.isNotEmpty;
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

  @override
  void initState() {
    super.initState();
    if (widget.name case final name?) _guess(detectAsset(name));
  }

  /// Fills in what the name speaks of. What it says goes over a type that was
  /// chosen before: gold is no mutual fund. A name that says nothing takes the
  /// guess back.
  void _guess(KnownAsset? known) {
    if (_editing) return;
    _known = known;
    _choosing = false;
    if (known != null) {
      _classPicked = false;
      _klass = known.klass;
    } else if (!_classPicked) {
      _klass = widget.klass ?? AssetClass.stock;
    }
    _guessedCurrency = known?.currency;
    if (_symbol.text == _guessedSymbol) {
      _symbol.text = _guessedSymbol = known?.symbol ?? '';
    }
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
        asset?.currency ??
        _guessedCurrency ??
        _pickedCurrency ??
        _defaultCurrency(base);
    final amount = klass == AssetClass.deposit || klass == AssetClass.debt;

    // What each field says, or null when it is empty or wrong.
    final quantityLots = amount
        ? '1'
        : parseDecimal(
            ungroup(_quantity.text, locale),
            maxInteger: inLots(klass, currency) ? 14 : 16,
          );
    final quantity = quantityLots == null || quantityLots == '0'
        ? null
        : inLots(klass, currency)
        ? shiftDecimal(quantityLots, lotShift)
        : quantityLots;
    final buy = _price(_buy);
    // The market's price stands in for the one typed, once there is one.
    final market = followedSymbol(klass, _symbol.text);
    final wants = market != null && (_follow ?? true);
    final quote = wants
        ? ref.watch(marketPriceProvider((klass, market)))
        : const AsyncData<MarketPrice?>(null);
    final following = quote.value?.inCurrency(currency);
    final now = following ?? _price(_now);
    final exp = exponentOf(currency);
    bool fits(String? price) =>
        quantity == null || price == null || valueFits(quantity, price, exp);
    String? interest = parseDecimal(
      ungroup(_interest.text, locale),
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

    final priceDigits = GroupedDigits(
      locale,
      decimals: 4,
      maxWhole: 999999999999999,
      readPasted: (text) => parsePrice(text, currency),
    );
    String? plain(String text) =>
        parsePrice(text, currency) ?? parseDecimal(text);
    final units = GroupedDigits(
      locale,
      decimals: 8,
      maxWhole: 999999999999999,
      readPasted: plain,
    );
    final percent = GroupedDigits(
      locale,
      decimals: 3,
      maxWhole: 100,
      readPasted: plain,
    );
    Widget field(
      String id,
      String key,
      String label, {
      String? error,
      GroupedDigits? digits,
      TextCapitalization capitalization = TextCapitalization.none,
    }) => Semantics(
      // Fields come and go around it, also while one is typed in.
      key: ValueKey(key),
      identifier: id,
      child: SimpulField(
        label: label,
        controller: _controllerFor(key),
        error: error,
        prefix: digits == priceDigits
            ? moneySymbol(currency, locale).trim()
            : null,
        digits: digits,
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

    final (worth, cost) = (preview(now), preview(buy));
    final gain = klass == AssetClass.debt || worth == 0 || cost == 0
        ? null
        : '${signedMoney(worth - cost, currency, locale)} · '
              '${formatPercent(pctTenths(worth - cost, cost)!, locale)}';
    final message = _failureMessage(l10n);
    return SimpulPage(
      title: _editing ? l10n.wealthEditTitle : l10n.wealthNewTitle,
      backId: SemanticsIds.wealthFormBackButton,
      onBack: _leave,
      trailing: ConfirmButton(
        id: SemanticsIds.wealthFormSaveButton,
        label: _sending ? l10n.reviewSaving : l10n.wealthSave,
        busy: _sending,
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
                follows: following == null ? null : market,
              )
            : null,
      ),
      actions: [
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
        FigureHead(
          currency: currency,
          // What it is worth is typed for a deposit or a debt, and worked out
          // from the price for the rest.
          amount: amount ? _now : null,
          amountId: amount
              ? SemanticsIds.wealthFormNowPriceInput
              : SemanticsIds.wealthFormValueText,
          amountLabel: amount ? nowLabel : l10n.wealthEstimate,
          amountFormatter: priceDigits,
          onAmount: (_) => setState(() => _touched.add('now')),
          shown: exactMoney(preview(now), currency, locale),
          name: _name,
          nameId: SemanticsIds.wealthFormNameInput,
          nameHint: l10n.wealthFieldName,
          maxName: _maxName,
          onName: (text) => setState(() {
            _touched.add('name');
            _guess(detectAsset(text));
          }),
          error:
              message ??
              error('name', ok: nameOk, required: true) ??
              (amount
                  ? error(
                      'now',
                      ok: nowOk,
                      required: true,
                      server: 'currentPrice',
                    )
                  : null),
          errorId: SemanticsIds.wealthFormErrorText,
        ),
        if (asset == null) ...[
          SmoothSize(child: _suggestions(l10n, theme)),
          SmoothSize(child: _types(l10n, theme, klass)),
          // One that is traded in one currency only has no choice.
          if (_guessedCurrency == null)
            ChoiceRow(
              centered: true,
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
            if (!amount) ...[
              if (klass != AssetClass.gold && _known?.symbol == null)
                field(
                  SemanticsIds.wealthFormSymbolInput,
                  'symbol',
                  l10n.wealthFieldSymbol,
                  capitalization: TextCapitalization.characters,
                ),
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
                digits: units,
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
              if (market != null)
                _FollowRow(
                  on: wants,
                  loading: quote.isLoading,
                  gold: klass == AssetClass.gold,
                  price: following == null
                      ? null
                      : l10n.wealthFollowNote(
                          '${moneySymbol(currency, locale)}'
                          '${groupPlain(following, locale)}',
                          quote.value!.source,
                        ),
                  onChanged: (on) => setState(() {
                    // The last price is where typing one starts.
                    if (!on && following != null) {
                      _now.text = groupPlain(following, locale);
                      _touched.add('now');
                    }
                    _follow = on;
                  }),
                ),
              if (following == null)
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
                  digits: priceDigits,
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
              digits: priceDigits,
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
                digits: percent,
              ),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: WealthLine(
                label: l10n.wealthCost,
                value: exactMoney(preview(buy), currency, locale),
                id: SemanticsIds.wealthFormCostText,
              ),
            ),
            if (gain != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: WealthLine(
                  label: l10n.wealthGain,
                  value: gain,
                  id: SemanticsIds.wealthFormGainText,
                ),
              ),
            if (_noting)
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
              )
            else
              PillWrap(
                children: [
                  DashedPill(
                    id: SemanticsIds.wealthFormNoteButton,
                    label: l10n.wealthNoteAdd,
                    onPressed: () => setState(() => _noting = true),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  /// What the name could be; what is held most while there is none.
  Widget _suggestions(AppLocalizations l10n, ThemeData theme) {
    final typed = _name.text.trim();
    final like = typed.isEmpty
        ? popularAssets
        : [
            for (final a in assetsLike(typed))
              if (a.name != typed && a.symbol != _known?.symbol) a,
          ];
    if (like.isEmpty) return const SizedBox(width: double.infinity);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          if (typed.isEmpty)
            Text(
              l10n.wealthPopular,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          PillWrap(
            children: [
              for (final a in like)
                DashedPill(
                  id: '${SemanticsIds.wealthFormSuggestItem}.${a.symbol}',
                  label: '${a.name} · ${a.symbol}',
                  onPressed: () => setState(() {
                    _name.text = a.name;
                    _touched.add('name');
                    // Picked by name: it is what it is.
                    _guessedSymbol = _symbol.text;
                    _guess(a);
                  }),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static const _typeIcons = {
    AssetClass.stock: Icons.show_chart,
    AssetClass.crypto: Icons.currency_bitcoin,
    AssetClass.fund: Icons.pie_chart_outline,
    AssetClass.gold: Icons.workspace_premium_outlined,
    AssetClass.deposit: Icons.account_balance_outlined,
    AssetClass.debt: Icons.credit_card,
  };

  /// The type the name says, alone; all of them while it says nothing.
  Widget _types(AppLocalizations l10n, ThemeData theme, AssetClass klass) {
    final known = _known;
    if (known != null && !_choosing && known.klass == klass) {
      return Column(
        children: [
          PillWrap(
            children: [
              IconPill(
                id: '${SemanticsIds.wealthFormClassItem}.${klass.name}',
                icon: _typeIcons[klass],
                label: [
                  assetClassLabel(l10n, klass),
                  ?known.symbol,
                ].join(' · '),
                selected: true,
                onTap: () => setState(() => _choosing = true),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              identifier: SemanticsIds.wealthFormDetectedText,
              liveRegion: true,
              child: Text(
                l10n.wealthDetectedHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      );
    }
    return PillWrap(
      children: [
        for (final k in AssetClass.values)
          IconPill(
            id: '${SemanticsIds.wealthFormClassItem}.${k.name}',
            icon: _typeIcons[k],
            label: assetClassLabel(l10n, k),
            selected: k == klass,
            onTap: () => setState(() {
              _choosing = false;
              if (_known?.klass == k) return;
              _guess(null);
              _klass = k;
              _classPicked = true;
            }),
          ),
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
    required String? follows,
  }) {
    final controller = ref.read(
      assetsProvider(ref.read(sessionUserProvider)).notifier,
    );
    final symbol = _symbol.text.trim().toUpperCase();
    final amount = klass == AssetClass.deposit || klass == AssetClass.debt;
    if (asset == null) {
      final input = AssetInput(
        klass: klass,
        name: _name.text.trim(),
        symbol:
            follows ??
            (symbol.isEmpty || amount || klass == AssetClass.gold
                ? null
                : symbol),
        quantity: quantity,
        avgBuyPrice: buy,
        currentPrice: now,
        currency: currency,
        maturityDate: amount ? _maturity : null,
        interestRatePct: amount ? interest : null,
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        followsMarket: follows != null,
      );
      return _run(() async {
        final take = widget.onInput;
        take == null ? await controller.create(input) : take(input);
      });
    }
    // The version from the list now: a conflict reloads it under the form.
    final latest =
        ref
            .read(assetsProvider(ref.read(sessionUserProvider)))
            .value
            ?.where((a) => a.id == asset.id)
            .firstOrNull ??
        asset;
    // Without a price now, one that follows the market goes on doing so.
    final off = follows == null && asset.followsMarket && _follow == false;
    final on = follows != null && !asset.followsMarket;
    final patch = AssetPatch(
      name: _moved('name', _name) ? _name.text.trim() : null,
      symbol: on
          ? follows
          : _moved('symbol', _symbol)
          ? symbol
          : null,
      quantity: !amount && _moved('quantity', _quantity) ? quantity : null,
      avgBuyPrice: _moved('buy', _buy) ? (buy ?? '') : null,
      currentPrice: on || follows == null && _moved('now', _now) ? now : null,
      maturityDate: amount && _maturity != _seedMaturity ? _maturity : null,
      interestRatePct: amount && _moved('interest', _interest)
          ? (interest ?? '')
          : null,
      note: _moved('note', _note) ? _note.text.trim() : null,
      followsMarket: on
          ? true
          : off
          ? false
          : null,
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
      patch.followsMarket,
    ].every((v) => v == null);
    if (unchanged) {
      _leave();
      return Future.value();
    }
    return _run(() => controller.edit(latest, patch));
  }
}

/// The switch between the market's price and one's own.
class _FollowRow extends StatelessWidget {
  const _FollowRow({
    required this.on,
    required this.loading,
    required this.gold,
    required this.price,
    required this.onChanged,
  });

  final bool on;
  final bool loading;
  final bool gold;

  /// With its source; null while there is none.
  final String? price;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return SimpulCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
        child: MergeSemantics(
          child: Semantics(
            identifier: SemanticsIds.wealthFormFollowToggle,
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.wealthFollow, style: theme.textTheme.bodyLarge),
                      if (on)
                        Text(
                          price ??
                              (loading
                                  ? l10n.wealthFollowLoading
                                  : l10n.wealthFollowNone),
                          style: muted,
                        ),
                      if (on && gold && price != null)
                        Text(l10n.wealthFollowGold, style: muted),
                    ],
                  ),
                ),
                Switch(value: on, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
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
