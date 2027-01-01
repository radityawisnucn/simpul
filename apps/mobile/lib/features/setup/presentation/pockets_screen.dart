import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/message.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/institutions.dart';
import '../domain/money.dart';
import '../domain/setup_draft.dart';
import '../domain/setup_path.dart';
import 'amount_field.dart';
import 'setup_controller.dart';
import 'setup_step.dart';
import 'wallet_card.dart';
import 'wallet_sheets.dart';

String? _nameError(
  AppLocalizations l10n,
  List<SetupPocket> pockets,
  SetupPocket pocket,
) {
  if (pocket.name.isEmpty) return l10n.fieldRequired;
  final taken = pockets.any(
    (p) =>
        p.id != pocket.id && p.name.toLowerCase() == pocket.name.toLowerCase(),
  );
  return taken ? l10n.pocketNameTaken : null;
}

/// O04: splits Wallets into Pockets (FR-ONB-05, ADR-0020).
class PocketsScreen extends ConsumerWidget {
  const PocketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(setupControllerProvider);
    final valid =
        draft.pocketsBalanced &&
        draft.wallets.every(
          (w) => w.pockets.every((p) => _nameError(l10n, w.pockets, p) == null),
        );

    return SetupStep(
      step: stepCount('/setup/pockets', draft.picks),
      title: l10n.pocketsTitle,
      backId: SemanticsIds.setupBackButton,
      onBack: () => context.go('/setup/wallets'),
      actions: [
        Semantics(
          identifier: SemanticsIds.setupNextButton,
          child: FilledButton(
            onPressed: valid
                ? () => context.go(stepAfter('/setup/pockets', draft.picks))
                : null,
            child: Text(l10n.next),
          ),
        ),
      ],
      children: [
        for (final wallet in draft.wallets)
          Padding(
            key: ValueKey(wallet.id),
            padding: const EdgeInsets.only(bottom: 16),
            child: _WalletPockets(wallet),
          ),
      ],
    );
  }
}

class _WalletPockets extends ConsumerWidget {
  const _WalletPockets(this.wallet);

  final SetupWallet wallet;

  /// Pockets count toward the account limit too (BR-41).
  bool _room(BuildContext context, WidgetRef ref, int more) {
    if (ref.read(setupControllerProvider).accountCount + more <= maxAccounts) {
      return true;
    }
    final message = AppLocalizations.of(context).walletsLimit(maxAccounts);
    showMessage(ScaffoldMessenger.of(context), message, tone: MessageTone.info);
    return false;
  }

  void _set(WidgetRef ref, List<SetupPocket> pockets) => ref
      .read(setupControllerProvider.notifier)
      .apply((d) => d.saveWallet(wallet.copyWith(pockets: pockets)));

  SetupPocket _pocket(WidgetRef ref, String name, int amountMinor) =>
      SetupPocket(
        id: ref.read(setupControllerProvider.notifier).newId(),
        name: name,
        amountMinor: amountMinor,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final pockets = wallet.pockets;
    final split = pockets.isNotEmpty;
    final label = '${wallet.institutionName} · ${wallet.name}';
    String money(int minor) =>
        exactMoney(minor, wallet.currency, l10n.localeName);

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        // Fields sit on the card, so they need a fill of their own.
        data: theme.copyWith(
          inputDecorationTheme: theme.inputDecorationTheme.copyWith(
            fillColor: colors.secondaryContainer,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 12,
                children: [
                  WalletSwatch(
                    institutionFor(wallet.institutionCode),
                    design: wallet.design,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: theme.textTheme.titleMedium),
                        Text(money(wallet.balanceMinor), style: muted),
                      ],
                    ),
                  ),
                  // Only the switch splits: a tap on the row does nothing.
                  MergeSemantics(
                    child: Semantics(
                      identifier:
                          '${SemanticsIds.setupPocketSplitToggle}.${wallet.id}',
                      label: label,
                      child: Switch(
                        value: split,
                        onChanged: (on) {
                          if (!on) return _set(ref, const []);
                          if (!_room(context, ref, 2)) return;
                          _set(ref, [
                            _pocket(
                              ref,
                              l10n.pocketDefaultDaily,
                              wallet.balanceMinor,
                            ),
                            _pocket(ref, l10n.pocketDefaultSavings, 0),
                          ]);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              if (!split)
                Text(l10n.pocketsSingle, style: muted)
              else ...[
                const Divider(height: 1),
                for (final pocket in pockets)
                  _PocketRow(
                    key: ValueKey(pocket.id),
                    pocket: pocket,
                    currency: wallet.currency,
                    nameError: _nameError(l10n, pockets, pocket),
                    onChanged: (changed) => _set(ref, [
                      for (final p in pockets) p.id == changed.id ? changed : p,
                    ]),
                    rest: pocket == pockets.first,
                    // Fewer than two pockets is what the switch is for, and
                    // what is left over always has a place.
                    onRemove: pockets.length > 2 && pocket != pockets.first
                        ? () => _set(ref, [
                            for (final p in pockets)
                              if (p.id != pocket.id) p,
                          ])
                        : null,
                  ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    identifier:
                        '${SemanticsIds.setupPocketAddButton}.${wallet.id}',
                    child: TextButton.icon(
                      icon: const Icon(Icons.add, size: 20),
                      label: Text(l10n.pocketAdd),
                      onPressed: () {
                        if (!_room(context, ref, 1)) return;
                        var n = pockets.length + 1;
                        while (pockets.any(
                          (p) => p.name == l10n.pocketNumbered(n),
                        )) {
                          n++;
                        }
                        _set(ref, [
                          ...pockets,
                          _pocket(ref, l10n.pocketNumbered(n), 0),
                        ]);
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PocketRow extends StatefulWidget {
  const _PocketRow({
    super.key,
    required this.pocket,
    required this.currency,
    required this.nameError,
    required this.onChanged,
    required this.onRemove,
    required this.rest,
  });

  /// Holds what the others leave: its amount is shown, not typed.
  final bool rest;
  final SetupPocket pocket;
  final String currency;
  final String? nameError;
  final ValueChanged<SetupPocket> onChanged;
  final VoidCallback? onRemove;

  @override
  State<_PocketRow> createState() => _PocketRowState();
}

class _PocketRowState extends State<_PocketRow> {
  late final _name = TextEditingController(text: widget.pocket.name);
  TextEditingController? _amount;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final minor = widget.pocket.amountMinor;
    _amount ??= TextEditingController(
      text: minor == 0 || minor > maxAmountMinor
          ? ''
          : amountText(
              minor,
              widget.currency,
              AppLocalizations.of(context).localeName,
            ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _amount?.dispose();
    super.dispose();
  }

  void _changed() {
    widget.onChanged(
      SetupPocket(
        id: widget.pocket.id,
        name: _name.text.trim(),
        // Too large to parse still has to keep "Lanjut" closed.
        amountMinor:
            parseMoney(_amount!.text, widget.currency) ?? maxAmountMinor + 1,
      ),
    );
  }

  Widget _rest(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final left = widget.pocket.amountMinor;
    String money(int minor) =>
        exactMoney(minor, widget.currency, l10n.localeName);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            identifier:
                '${SemanticsIds.setupPocketRestText}.${widget.pocket.id}',
            liveRegion: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                money(left < 0 ? 0 : left),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          Text(
            left < 0 ? l10n.pocketOver(money(-left)) : l10n.pocketRest,
            style: theme.textTheme.bodySmall!.copyWith(
              color: left < 0 ? colors.error : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget.pocket.id;
    final name = SetupInput(
      id: '${SemanticsIds.setupPocketNameInput}.$id',
      label: l10n.pocketName,
      showLabel: false,
      field: TextField(
        controller: _name,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [LengthLimitingTextInputFormatter(maxNameLength)],
        onChanged: (_) => _changed(),
        decoration: InputDecoration(
          hintText: l10n.pocketName,
          errorText: widget.nameError,
          errorMaxLines: 3,
        ),
      ),
    );
    final amount = widget.rest
        ? _rest(l10n)
        : SetupInput(
            id: '${SemanticsIds.setupPocketAmountInput}.$id',
            label: l10n.pocketAmount,
            showLabel: false,
            field: AmountField(
              controller: _amount!,
              currency: widget.currency,
              style: Theme.of(context).textTheme.titleMedium,
              error: parseMoney(_amount!.text, widget.currency) == null
                  ? l10n.walletBalanceMax(
                      exactMoney(
                        maxAmountMinor,
                        widget.currency,
                        l10n.localeName,
                      ),
                    )
                  : null,
              onChanged: (_) => _changed(),
            ),
          );
    final remove = widget.onRemove == null
        ? null
        : Semantics(
            identifier: '${SemanticsIds.setupPocketRemoveButton}.$id',
            child: IconButton(
              icon: const Icon(Icons.close, size: 20),
              tooltip: l10n.pocketRemove,
              onPressed: widget.onRemove,
            ),
          );

    return LayoutBuilder(
      builder: (context, box) {
        // Side by side only while both stay readable.
        if (box.maxWidth < MediaQuery.textScalerOf(context).scale(280)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              name,
              amount,
              if (remove != null)
                Align(alignment: AlignmentDirectional.centerEnd, child: remove),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(child: name),
            Expanded(child: amount),
            ?remove,
          ],
        );
      },
    );
  }
}
