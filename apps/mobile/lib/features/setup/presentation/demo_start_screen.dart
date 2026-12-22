import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_error.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/idempotency_key.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/onboarding_repository.dart';
import '../domain/institutions.dart';
import '../domain/money.dart';
import 'wallet_card.dart';

/// S09: a demo user starts from sample data or from an empty setup.
class DemoStartScreen extends ConsumerStatefulWidget {
  const DemoStartScreen({super.key});

  @override
  ConsumerState<DemoStartScreen> createState() => _DemoStartScreenState();
}

class _DemoStartScreenState extends ConsumerState<DemoStartScreen> {
  var _sample = true;
  var _sending = false;
  Object? _error;

  // The sample has no body, so one key serves every retry until it works.
  final _key = newIdempotencyKey();

  Future<void> _next() async {
    if (!_sample) return context.go('/setup/income');
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(onboardingRepositoryProvider)
          .seedSample(idempotencyKey: _key);
    } catch (e) {
      // The server already holding the sample is the same outcome as a success.
      if (problemCode(e) != 'ONBOARDING_ALREADY_COMPLETED') {
        if (mounted) {
          setState(() {
            _sending = false;
            _error = e;
          });
        }
        return;
      }
    }
    if (!mounted) return;
    ref.read(sessionControllerProvider.notifier).setupFinished();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget card(String code, int balance) {
      final skin = institutionFor(code);
      return WalletCard(
        skin: skin,
        title: skin.name,
        name: l10n.sampleCardName,
        balance: formatMoney(balance, 'IDR', l10n.localeName),
        minHeight: 120,
        stacked: true,
      );
    }

    return SimpulPage(
      actions: [
        Semantics(
          identifier: SemanticsIds.demoStartNextButton,
          child: FilledButton(
            onPressed: _sending ? null : _next,
            child: Text(l10n.next),
          ),
        ),
        Semantics(
          identifier: SemanticsIds.demoStartLogoutButton,
          child: TextButton(
            onPressed: () =>
                ref.read(sessionControllerProvider.notifier).logout(),
            child: Text(l10n.logout),
          ),
        ),
      ],
      children: [
        // A picture of two cards: it scales as one and keeps its text size.
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: MediaQuery.withNoTextScaling(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 340,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: card('bca', 6200000),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -40),
                        child: card('gopay', 350000),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            l10n.demoStartTitle,
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.demoStartHint,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        _Choice(
          id: SemanticsIds.demoStartSampleItem,
          title: l10n.demoSample,
          hint: l10n.demoSampleHint,
          selected: _sample,
          onTap: () => setState(() => _sample = true),
        ),
        const SizedBox(height: 10),
        _Choice(
          id: SemanticsIds.demoStartEmptyItem,
          title: l10n.demoEmpty,
          hint: l10n.demoEmptyHint,
          selected: !_sample,
          onTap: () => setState(() => _sample = false),
        ),
        if (_error != null) ...[
          const SizedBox(height: 16),
          Text(
            rateLimitMessage(l10n, _error) ?? l10n.errorGeneric,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.id,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      identifier: id,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: selected
              ? BorderSide(color: colors.primary, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              spacing: 12,
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? colors.primary : colors.outline,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      Text(
                        hint,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
