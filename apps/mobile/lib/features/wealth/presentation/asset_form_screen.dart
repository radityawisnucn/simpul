import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/choice_row.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/asset.dart';
import 'wealth_controller.dart';
import 'wealth_widgets.dart';

/// S56: adds one holding.
class AssetFormScreen extends ConsumerStatefulWidget {
  const AssetFormScreen({super.key});

  @override
  ConsumerState<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends ConsumerState<AssetFormScreen> {
  final _name = TextEditingController();
  final _symbol = TextEditingController();
  final _quantity = TextEditingController();
  final _buy = TextEditingController();
  final _now = TextEditingController();
  var _klass = AssetClass.stock;

  /// Errors show once the user tried to save.
  var _tried = false;

  @override
  void dispose() {
    for (final c in [_name, _symbol, _quantity, _buy, _now]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _isDeposit => _klass == AssetClass.deposit;

  /// A deposit is one unit; a stock is typed in lots.
  int? get _quantityMilli {
    if (_isDeposit) return 1000;
    final typed = parseMilli(_quantity.text);
    return typed == null
        ? null
        : _klass == AssetClass.stock
        ? typed * sharesPerLot
        : typed;
  }

  int? _price(TextEditingController c, String currency) {
    final minor = parseMoney(c.text, currency);
    return minor == null || minor == 0 ? null : minor;
  }

  void _save(String currency) {
    setState(() => _tried = true);
    final quantity = _quantityMilli;
    final buy = _price(_buy, currency);
    final now = _price(_now, currency);
    if (_name.text.trim().isEmpty ||
        quantity == null ||
        quantity == 0 ||
        buy == null ||
        now == null ||
        !valueFits(quantity, buy) ||
        !valueFits(quantity, now)) {
      return;
    }
    final assets = ref.read(assetsProvider);
    final symbol = _symbol.text.trim().toUpperCase();
    ref
        .read(assetsProvider.notifier)
        .add(
          Asset(
            id: 'new${assets.length + 1}',
            name: _name.text.trim(),
            symbol: symbol.isEmpty || _isDeposit ? null : symbol,
            klass: _klass,
            quantityMilli: quantity,
            avgPriceMinor: buy,
            currentPriceMinor: now,
            priceDate: ref.read(wealthClockProvider)(),
          ),
        );
    context.canPop() ? context.pop() : context.go('/wealth/assets');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(moneyViewProvider.select((v) => v.currency));
    final locale = l10n.localeName;

    final quantity = _quantityMilli;
    final buy = _price(_buy, currency);
    final now = _price(_now, currency);
    // The preview stays at zero until every part is a valid number.
    int preview(int? price) =>
        quantity == null || price == null || !valueFits(quantity, price)
        ? 0
        : scaleMilli(quantity, price);

    String? priceError(int? price) =>
        !_tried ||
            (price != null && quantity != null && valueFits(quantity, price))
        ? null
        : l10n.wealthErrorAmount;

    final quantityLabel = switch (_klass) {
      AssetClass.stock => l10n.wealthFieldLots,
      AssetClass.fund => l10n.wealthFieldUnits,
      AssetClass.gold => l10n.wealthFieldGrams,
      AssetClass.crypto => l10n.wealthFieldCoins,
      AssetClass.deposit => '',
    };

    Widget field(
      String id,
      String label,
      TextEditingController controller, {
      String? error,
      TextInputType? keyboard,
      TextCapitalization capitalization = TextCapitalization.none,
    }) => Semantics(
      identifier: id,
      child: SimpulField(
        label: label,
        controller: controller,
        error: error,
        keyboardType: keyboard,
        textCapitalization: capitalization,
        onChanged: (_) => setState(() {}),
      ),
    );

    return SimpulPage(
      compact: true,
      title: l10n.wealthNewTitle,
      backId: SemanticsIds.wealthFormBackButton,
      onBack: () =>
          context.canPop() ? context.pop() : context.go('/wealth/assets'),
      actions: [
        Semantics(
          identifier: SemanticsIds.wealthFormSaveButton,
          child: FilledButton(
            onPressed: () => _save(currency),
            child: Text(l10n.wealthSave),
          ),
        ),
      ],
      children: [
        WealthHero(
          label: l10n.wealthEstimate,
          value: formatMoney(preview(now), currency, locale),
          valueId: SemanticsIds.wealthFormValueText,
          lines: [
            WealthLine(
              label: l10n.wealthCost,
              value: formatMoney(preview(buy), currency, locale),
              id: SemanticsIds.wealthFormCostText,
            ),
          ],
        ),
        const SizedBox(height: 16),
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            field(
              SemanticsIds.wealthFormNameInput,
              l10n.wealthFieldName,
              _name,
              error: _tried && _name.text.trim().isEmpty
                  ? l10n.wealthErrorRequired
                  : null,
              capitalization: TextCapitalization.words,
            ),
            if (_klass != AssetClass.gold && !_isDeposit)
              field(
                SemanticsIds.wealthFormSymbolInput,
                l10n.wealthFieldSymbol,
                _symbol,
                capitalization: TextCapitalization.characters,
              ),
            if (!_isDeposit) ...[
              field(
                SemanticsIds.wealthFormQuantityInput,
                quantityLabel,
                _quantity,
                error: _tried && (quantity == null || quantity == 0)
                    ? l10n.wealthErrorAmount
                    : null,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
              ),
              if (_klass == AssetClass.stock)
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
              _isDeposit ? l10n.wealthFieldPrincipal : l10n.wealthFieldBuyPrice,
              _buy,
              error: priceError(buy),
              keyboard: TextInputType.number,
            ),
            field(
              SemanticsIds.wealthFormNowPriceInput,
              _isDeposit ? l10n.wealthValueNow : l10n.wealthFieldNowPrice,
              _now,
              error: priceError(now),
              keyboard: TextInputType.number,
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
