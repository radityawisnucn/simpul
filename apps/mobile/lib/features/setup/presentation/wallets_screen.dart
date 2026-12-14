import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/institutions.dart';
import '../domain/money.dart';
import '../domain/setup_draft.dart';
import 'setup_controller.dart';
import 'step_ring.dart';
import 'wallet_card.dart';
import 'wallet_sheets.dart';

/// O03: the Wallets the user holds (FR-ONB-04, 05).
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    if (ref.read(setupControllerProvider).accountCount >= maxAccounts) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.walletsLimit(maxAccounts))));
      return;
    }
    // "Back" in the details returns to the institutions.
    var again = true;
    while (again) {
      if (!context.mounted) return;
      final institution = await showInstitutionSheet(context);
      if (institution == null || !context.mounted) return;
      again = await showWalletSheet(context, institution: institution) ?? false;
    }
  }

  /// Only the last card of the stack is whole.
  static BorderRadius _radius(bool last) => last
      ? BorderRadius.circular(22)
      : const BorderRadius.vertical(top: Radius.circular(22));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final draft = ref.watch(setupControllerProvider);
    final wallets = draft.wallets;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    String money(int minor, String currency) =>
        formatMoney(minor, currency, l10n.localeName);

    return SimpulPage(
      title: l10n.walletsTitle,
      subtitle: wallets.isEmpty ? l10n.walletsSubtitle : null,
      backId: SemanticsIds.setupBackButton,
      onBack: () => context.go('/setup/income'),
      trailing: const StepRing(step: 2),
      actions: [
        wallets.isEmpty
            ? Semantics(
                identifier: SemanticsIds.setupWalletAddButton,
                child: FilledButton(
                  onPressed: () => _add(context, ref),
                  child: Text(l10n.walletsAdd),
                ),
              )
            : Semantics(
                identifier: SemanticsIds.setupNextButton,
                child: FilledButton(
                  onPressed: () => context.go('/setup/pockets'),
                  child: Text(l10n.next),
                ),
              ),
      ],
      children: wallets.isEmpty
          ? [
              DashedButton(
                id: SemanticsIds.setupWalletFirstButton,
                label: l10n.walletsAddFirst,
                height: 210,
                onPressed: () => _add(context, ref),
              ),
            ]
          : [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 8,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.walletsTotal, style: muted),
                      for (final currency in {
                        for (final w in wallets) w.currency,
                      })
                        Semantics(
                          identifier:
                              '${SemanticsIds.setupWalletTotalText}.$currency',
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              money(draft.totalMinor(currency), currency),
                              style: theme.textTheme.headlineSmall,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(l10n.walletsCount(wallets.length), style: muted),
                ],
              ),
              const SizedBox(height: 16),
              for (final (i, wallet) in wallets.indexed)
                Stack(
                  children: [
                    // The card above shows behind this one's round corners.
                    if (i > 0)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 22,
                        child: ColoredBox(
                          color: Color(
                            institutionFor(
                              wallets[i - 1].institutionCode,
                            ).color,
                          ),
                        ),
                      ),
                    MergeSemantics(
                      child: Semantics(
                        identifier:
                            '${SemanticsIds.setupWalletCardItem}.${wallet.id}',
                        button: true,
                        child: Stack(
                          children: [
                            WalletCard(
                              skin: institutionFor(wallet.institutionCode),
                              title: wallet.institutionName,
                              name: wallet.name,
                              balance: money(
                                wallet.balanceMinor,
                                wallet.currency,
                              ),
                              stacked: i > 0,
                              minHeight: i == wallets.length - 1 ? 180 : 64,
                              radius: _radius(i == wallets.length - 1),
                            ),
                            // On top of the skin, so focus and ripple show.
                            Positioned.fill(
                              child: Material(
                                type: MaterialType.transparency,
                                child: InkWell(
                                  borderRadius: _radius(
                                    i == wallets.length - 1,
                                  ),
                                  onTap: () => showWalletSheet(
                                    context,
                                    institution: institutionFor(
                                      wallet.institutionCode,
                                    ),
                                    wallet: wallet,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              DashedButton(
                id: SemanticsIds.setupWalletMoreButton,
                label: l10n.walletsAddMore,
                height: 52,
                onPressed: () => _add(context, ref),
              ),
            ],
    );
  }
}

class DashedButton extends StatelessWidget {
  const DashedButton({
    super.key,
    required this.id,
    required this.label,
    required this.height,
    required this.onPressed,
  });

  final String id;
  final String label;
  final double height;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: id,
      child: CustomPaint(
        painter: _DashedBorder(Theme.of(context).colorScheme.primary),
        child: TextButton(
          style: TextButton.styleFrom(
            minimumSize: Size.fromHeight(height),
            padding: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          onPressed: onPressed,
          child: Flex(
            direction: height > 100 ? Axis.vertical : Axis.horizontal,
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(Icons.add, size: height > 100 ? 32 : 20),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          const Radius.circular(18),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in path.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += 13) {
        canvas.drawPath(metric.extractPath(start, start + 7), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
