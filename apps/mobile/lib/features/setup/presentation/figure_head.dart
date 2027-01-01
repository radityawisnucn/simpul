import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/grouped_digits.dart';
import '../../../core/design/money_keys.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'amount_field.dart';

/// The top of every form about money: the amount, large and typed right there,
/// and under it what it is for (ADR-0072, after Worthful). No boxes: the sheet
/// is the box.
class FigureHead extends StatefulWidget {
  const FigureHead({
    super.key,
    required this.currency,
    this.amount,
    this.shown,
    this.amountId,
    this.amountLabel,
    this.amountFormatter,
    this.onAmount,
    this.name,
    this.nameId,
    this.nameHint,
    this.nameFixed,
    this.onName,
    this.maxName = 60,
    this.error,
    this.errorId,
    this.autofocus = false,
  });

  final String currency;

  /// What is typed; null shows [shown] instead, a figure worked out.
  final TextEditingController? amount;
  final String? shown;
  final String? amountId;

  /// Read out: there is only the figure to see.
  final String? amountLabel;

  /// Other than whole money, e.g. a price with four decimals.
  final GroupedDigits? amountFormatter;
  final ValueChanged<String>? onAmount;

  /// Null shows [nameFixed].
  final TextEditingController? name;
  final String? nameId;
  final String? nameHint;
  final String? nameFixed;
  final ValueChanged<String>? onName;
  final int maxName;

  /// What keeps it from being saved.
  final String? error;
  final String? errorId;

  /// Starts with the amount.
  final bool autofocus;

  @override
  State<FigureHead> createState() => _FigureHeadState();
}

class _FigureHeadState extends State<FigureHead> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final big = theme.textTheme.displaySmall!.copyWith(
      fontWeight: FontWeight.w700,
      color: colors.onSurface,
    );
    final quiet = theme.textTheme.titleMedium!.copyWith(
      color: colors.onSurfaceVariant,
    );
    InputDecoration bare(String? hint, TextStyle style) =>
        InputDecoration.collapsed(hintText: hint, hintStyle: style).copyWith(
          filled: false,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          counterText: '',
        );

    final Widget figure;
    if (widget.amount case final amount?) {
      figure = Semantics(
        identifier: widget.amountId,
        child: MergeSemantics(
          child: Semantics(
            label: widget.amountLabel,
            // As wide as the figure, so the symbol stands beside it.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _focus.requestFocus,
              child: ListenableBuilder(
                listenable: amount,
                builder: (context, field) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        moneySymbol(widget.currency, locale),
                        style: big.copyWith(
                          fontSize: big.fontSize! * 0.6,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Flexible(child: IntrinsicWidth(child: field)),
                  ],
                ),
                child: MoneyTextField(
                  controller: amount,
                  focus: _focus,
                  autofocus: widget.autofocus,
                  style: big,
                  digits:
                      widget.amountFormatter ??
                      moneyDigits(widget.currency, locale),
                  onChanged: widget.onAmount,
                  decoration: bare('0', big.copyWith(color: colors.outline)),
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      figure = Semantics(
        identifier: widget.amountId,
        label: widget.amountLabel,
        liveRegion: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(widget.shown ?? '', style: big),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Center(child: figure),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            child: widget.name == null
                ? Text(
                    widget.nameFixed ?? '',
                    textAlign: TextAlign.center,
                    style: quiet,
                  )
                : Semantics(
                    identifier: widget.nameId,
                    child: MergeSemantics(
                      child: Semantics(
                        label: widget.nameHint,
                        child: TextField(
                          controller: widget.name,
                          textAlign: TextAlign.center,
                          textCapitalization: TextCapitalization.sentences,
                          style: theme.textTheme.titleMedium,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(widget.maxName),
                          ],
                          onChanged: widget.onName,
                          decoration: bare(widget.nameHint, quiet).copyWith(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                            isCollapsed: false,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        if (widget.error case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Semantics(
              identifier: widget.errorId,
              liveRegion: true,
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.error),
              ),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
