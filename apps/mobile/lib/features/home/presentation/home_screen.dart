import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/session_transactions.dart';
import '../../auth/presentation/session_controller.dart';
import '../../fx/presentation/rate_caption.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../streak/presentation/streak_chip.dart';
import '../../wealth/domain/asset.dart' show WealthSummary;
import '../../wealth/presentation/net_worth.dart';
import '../../spaces/presentation/space_sheet.dart';
import 'active_card.dart';
import 'home_blocks.dart';

/// S19 to S21: balance, active card, this month, budgets and transactions.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// A Wallet id or [totalCard]; null until the user picks one.
  String? _card;

  final _menu = GlobalKey<PopupMenuButtonState<String>>();

  void _pickCard(String picked) => picked == manageWallets
      ? context.go('/wallet')
      : setState(() => _card = picked);

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(moneyViewProvider);
    final me = ref.watch(sessionControllerProvider).value;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
            child: SingleChildScrollView(
              // The tab bar floats over the content.
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Hero(
                    view: view,
                    converted: ref.watch(convertedTotalProvider),
                    name: me?.displayName ?? '',
                    space: me?.spaceName,
                    card: ActiveCard(
                      view: view,
                      selected: _card,
                      converted: ref.watch(convertedTotalProvider),
                      menu: _menu,
                      onPick: _pickCard,
                    ),
                    onSwitch: () => _menu.currentState?.showButtonMenu(),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: NetWorthCard(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (view.periodStart != null && view.periodEnd != null)
                          _PeriodLabel(view.periodStart!, view.periodEnd!),
                        HomeBlocks(
                          view: view.copyWith(
                            transactions: transactionsOf(
                              ref,
                              AppLocalizations.of(context),
                            ),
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
      ),
    );
  }
}

/// Which days Spent and Money in cover: the income period, not the month.
class _PeriodLabel extends StatelessWidget {
  const _PeriodLabel(this.start, this.end);

  final DateTime start;
  final DateTime end;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final day = DateFormat.MMMd(l10n.localeName);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Semantics(
        identifier: SemanticsIds.homePeriodText,
        child: Text(
          l10n.homePeriod(day.format(start), day.format(end)),
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.view,
    required this.converted,
    required this.name,
    required this.space,
    required this.card,
    required this.onSwitch,
  });

  final MoneyView view;

  /// The total in the currency picked on the toggle, when that is not the base.
  final WealthSummary? converted;
  final String name;

  /// The Space on screen; null in the main one.
  final String? space;
  final Widget card;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final dark = theme.brightness == Brightness.dark;
    final colors = theme.colorScheme;
    final ink = colors.onSurface;
    final sub = colors.onSurfaceVariant;
    String money(int minor) =>
        formatMoney(minor, view.currency, l10n.localeName);
    final free = view.freeFundsMinor;
    final perDay = view.safePerDayMinor;
    final small = text.bodySmall!.copyWith(color: sub);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // A tint that ends in the page: amethyst is an accent here.
              colors: [
                dark ? Palet.amethyst900 : Palet.amethyst100,
                theme.scaffoldBackgroundColor,
              ],
            ),
          ),
          child: CustomPaint(
            painter: _Rings(colors.primary.withValues(alpha: 0.06)),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.paddingOf(context).top + 8,
                16,
                20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      Semantics(
                        identifier: SemanticsIds.homeAvatarButton,
                        child: IconButton(
                          tooltip: l10n.spacesTitle,
                          onPressed: () => showSpaceSheet(context),
                          style: IconButton.styleFrom(
                            backgroundColor: colors.primary,
                            fixedSize: const Size.square(44),
                          ),
                          icon: Text(
                            name.characters.take(1).toString().toUpperCase(),
                            textScaler: TextScaler.noScaling,
                            style: text.titleMedium!.copyWith(
                              color: colors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Semantics(
                          identifier: SemanticsIds.homeGreetingText,
                          child: Text(
                            l10n.homeGreeting(name),
                            style: text.titleMedium!.copyWith(color: ink),
                          ),
                        ),
                      ),
                      if (space != null)
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Semantics(
                              identifier: SemanticsIds.homeSpaceText,
                              child: HomeChip(space!),
                            ),
                          ),
                        ),
                      if (view.sample)
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: HomeChip(l10n.sampleData),
                          ),
                        ),
                      const StreakChip(),
                      Semantics(
                        identifier: SemanticsIds.homeOverviewButton,
                        child: IconButton(
                          tooltip: l10n.homeOverview,
                          onPressed: () => context.push('/overview'),
                          style: IconButton.styleFrom(
                            foregroundColor: ink,
                            backgroundColor: colors.surface,
                            fixedSize: const Size.square(44),
                          ),
                          icon: const Icon(Icons.dashboard_outlined, size: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.totalBalance,
                    textAlign: TextAlign.center,
                    style: small,
                  ),
                  Semantics(
                    identifier: SemanticsIds.homeTotalText,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        converted == null
                            ? money(view.totalMinor)
                            : formatMoney(
                                converted!.accountsMinor,
                                converted!.currency,
                                l10n.localeName,
                              ),
                        style: text.headlineLarge!.copyWith(color: ink),
                      ),
                    ),
                  ),
                  if ((converted == null ? view.fx : converted!.fx)
                      case final fx?)
                    RateCaption(
                      fx: fx,
                      rateId: SemanticsIds.homeRateText,
                      staleId: SemanticsIds.homeRateStaleText,
                      style: small,
                    ),
                  BaseCurrencyHint(style: small),
                  if (converted == null && view.totalLeavesOutForeign)
                    Semantics(
                      identifier: SemanticsIds.homeTotalNoteText,
                      child: Text(
                        l10n.fxTotalPartial,
                        textAlign: TextAlign.center,
                        style: small,
                      ),
                    ),
                  const SizedBox(height: 4),
                  if (free < 0)
                    Center(child: HomeChip(l10n.freeFundsShort(money(-free))))
                  else
                    Text(
                      perDay == null
                          ? l10n.freeFundsAmount(money(free))
                          : l10n.homeFreeLine(money(free), money(perDay)),
                      textAlign: TextAlign.center,
                      style: small,
                    ),
                  if (free > 0)
                    Center(
                      child: Semantics(
                        container: true,
                        identifier: SemanticsIds.homeAllocateButton,
                        child: TextButton(
                          style: TextButton.styleFrom(foregroundColor: ink),
                          onPressed: () => context.push('/allocate'),
                          child: Text(l10n.allocateAction),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.activeCard,
                        style: text.labelMedium!.copyWith(color: sub),
                      ),
                      Semantics(
                        identifier: SemanticsIds.homeSwitchCardButton,
                        child: TextButton.icon(
                          onPressed: onSwitch,
                          style: TextButton.styleFrom(
                            foregroundColor: ink,
                            textStyle: text.labelMedium,
                          ),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.expand_more),
                          label: Text(l10n.switchCard),
                        ),
                      ),
                    ],
                  ),
                  card,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ring of the mockup.
class _Rings extends CustomPainter {
  const _Rings(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    void ring(Offset centre, double diameter) => canvas.drawCircle(
      centre,
      diameter * 0.45,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = diameter * 0.1,
    );
    ring(Offset(size.width - 32, 27), 267);
  }

  @override
  bool shouldRepaint(_Rings old) => old.color != color;
}
