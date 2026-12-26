import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/hide_money.dart';
import '../../../core/design/fit_line.dart';
import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/quiet_tap.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../streak/presentation/streak_chip.dart';
import '../../wealth/domain/asset.dart' show FxStamp, WealthSummary;
import '../../wealth/presentation/net_worth.dart';
import '../../wealth/presentation/wealth_controller.dart';
import '../../wealth/presentation/wealth_widgets.dart' show rateText;
import '../../spaces/presentation/space_menu.dart';
import 'active_card.dart';
import 'home_blocks.dart';
import 'home_flow.dart';
import 'home_money.dart';
import 'home_tiles.dart';
import 'home_transactions.dart';

/// S19 to S21: balance, active card, this month, budgets and transactions.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// A Wallet id or [totalCard]; null until the user picks one.
  String? _card;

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
                      onPick: _pickCard,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: NetWorthCard(),
                  ),
                  const SizedBox(height: 12),
                  HomeTiles(view: view, card: walletOf(view, _card)),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [HomeFlowCard(), HomeTransactions()],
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

class _Hero extends ConsumerStatefulWidget {
  const _Hero({
    required this.view,
    required this.converted,
    required this.name,
    required this.space,
    required this.card,
  });

  final MoneyView view;

  /// The total in the currency picked on the toggle, when that is not the base.
  final WealthSummary? converted;
  final String name;

  /// The Space on screen; null in the main one.
  final String? space;
  final Widget card;

  @override
  ConsumerState<_Hero> createState() => _HeroState();
}

class _HeroState extends ConsumerState<_Hero> {
  /// The rate was asked for with a tap on the total (ADR-0050).
  var _rate = false;

  /// The total moves into a button and out of it as the currency changes, and
  /// has to be the same widget to change smoothly.
  final _total = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final _Hero(:view, :converted, :name, :space, :card) = widget;
    ref.listen(shownCurrencyProvider, (_, _) => setState(() => _rate = false));
    final server = ref.watch(serverUserProvider) != null;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final dark = theme.brightness == Brightness.dark;
    final colors = theme.colorScheme;
    final ink = colors.onSurface;
    final sub = colors.onSurfaceVariant;
    final money = ref.watch(homeMoneyProvider).format(l10n.localeName);
    final free = view.freeFundsMinor;
    final small = text.bodySmall!.copyWith(color: sub);
    // The one figure above the type scale (ADR-0050).
    final big = text.headlineLarge!.copyWith(fontSize: 36, height: 44 / 36);
    final fx =
        converted?.fx ??
        view.fx ??
        (server
            ? ref.watch(wealthSummaryProvider(view.currency)).value?.fx
            : null);
    final asks = converted?.fx != null;
    final total = FitLine(
      key: _total,
      style: big,
      alignment: Alignment.center,
      child: AmountText(
        formatMoney(
          converted?.accountsMinor ?? view.totalMinor,
          converted?.currency ?? view.currency,
          l10n.localeName,
        ),
        style: big,
        smooth: true,
        alignment: Alignment.center,
      ),
    );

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
                    spacing: 8,
                    children: [
                      Semantics(
                        identifier: SemanticsIds.homeAvatarButton,
                        child: Builder(
                          builder: (button) => IconButton(
                            tooltip: l10n.spacesTitle,
                            onPressed: () => showSpaceMenu(button),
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
                      ),
                      // One of the two: the switch needs the room.
                      Expanded(
                        child: space == null
                            ? Semantics(
                                identifier: SemanticsIds.homeGreetingText,
                                // Not a stump of a word on the smallest phones.
                                child: LayoutBuilder(
                                  builder: (context, box) => box.maxWidth < 48
                                      ? const SizedBox.shrink()
                                      : Text(
                                          l10n.homeGreeting(name),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: text.titleMedium!.copyWith(
                                            color: ink,
                                          ),
                                        ),
                                ),
                              )
                            : Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Semantics(
                                  identifier: SemanticsIds.homeSpaceText,
                                  child: HomeChip(space),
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
                      if (server)
                        const DisplayCurrencyToggle(
                          idPrefix: SemanticsIds.homeCurrencyItem,
                        )
                      else
                        OverviewButton(background: colors.surface),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.totalBalance,
                    textAlign: TextAlign.center,
                    style: small,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // As wide as the eye, so the figure stays in the middle.
                      const SizedBox(width: 44),
                      Expanded(
                        // Only the figure is the button, not the room beside it.
                        child: Center(
                          child: Semantics(
                            // The web engine drops the identifier of a node that
                            // turns into a button: another key, another node.
                            key: ValueKey(asks),
                            identifier: SemanticsIds.homeTotalText,
                            button: asks,
                            hint: asks ? l10n.homeRateHint : null,
                            child: asks
                                ? QuietTap(
                                    onTap: () => setState(() => _rate = !_rate),
                                    builder: (context, focused) => DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: focused
                                            ? Border.all(
                                                color: colors.primary,
                                                width: 2,
                                              )
                                            : null,
                                      ),
                                      child: total,
                                    ),
                                  )
                                : total,
                          ),
                        ),
                      ),
                      const HideMoneyButton(id: SemanticsIds.homeHideButton),
                    ],
                  ),
                  // Its room is always there: no card moves when it fills.
                  FitLine(
                    style: small,
                    alignment: Alignment.center,
                    child: _TotalLine(
                      fx: fx,
                      rate: _rate && asks,
                      inBase: ref.watch(totalInBaseProvider),
                      base: view.currency,
                      style: small,
                    ),
                  ),
                  if (converted == null && view.totalLeavesOutForeign)
                    Semantics(
                      identifier: SemanticsIds.homeTotalNoteText,
                      child: Text(
                        l10n.fxTotalPartial,
                        textAlign: TextAlign.center,
                        style: small,
                      ),
                    ),
                  // Only what needs doing: the rest is on Overview.
                  if (free < 0)
                    Center(child: HomeChip(l10n.freeFundsShort(money(-free)))),
                  const SizedBox(height: 8),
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

/// The line under the total: that it could not be converted, else the rate if
/// asked for, else that the rate is old (FR-FX-03). Mostly empty.
class _TotalLine extends StatelessWidget {
  const _TotalLine({
    required this.fx,
    required this.rate,
    required this.inBase,
    required this.base,
    required this.style,
  });

  final FxStamp? fx;
  final bool rate;
  final bool inBase;
  final String base;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stale = fx?.stale ?? false;
    final date = fx == null
        ? ''
        : DateFormat.MMMd(l10n.localeName).format(fx!.rateDate);
    final (id, text) = inBase
        ? (SemanticsIds.homeTotalHintText, l10n.totalShownIn(base))
        : rate
        ? (
            SemanticsIds.homeRateText,
            l10n.fxReference(date, rateText(fx!.rate, l10n.localeName)),
          )
        : stale
        ? (SemanticsIds.homeRateStaleText, l10n.fxStale(date))
        : (null, '');
    if (id == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        if (stale && !inBase)
          Icon(Icons.warning_amber_rounded, size: 16, color: style.color),
        Semantics(
          identifier: id,
          liveRegion: true,
          child: Text(text, style: style),
        ),
      ],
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
