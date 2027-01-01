import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/hide_money.dart';
import '../../../core/design/fit_line.dart';
import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/motion.dart';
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
  final _scroll = ScrollController();
  final _tiles = GlobalKey();

  /// Room under the page, so the tiles can be scrolled clear of the sheet that
  /// picks them.
  var _picking = false;
  var _before = 0.0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _pickCard(String picked) => picked == manageWallets
      ? context.go('/wallet')
      : ref.read(activeCardProvider.notifier).pick(picked);

  Future<void> _goTo(double offset) async {
    if (MediaQuery.disableAnimationsOf(context)) return _scroll.jumpTo(offset);
    await _scroll.animateTo(offset, duration: motionTime, curve: motionCurve);
  }

  /// The tiles go to the top while their sheet is open, and back after it.
  Future<void> _onPicking(bool picking) async {
    if (!picking) {
      await _goTo(_before);
      if (mounted) setState(() => _picking = false);
      return;
    }
    _before = _scroll.offset;
    setState(() => _picking = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final box = _tiles.currentContext!.findRenderObject()!;
    final top = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
    await _goTo(
      (top - MediaQuery.paddingOf(context).top - 8).clamp(
        0,
        _scroll.position.maxScrollExtent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(moneyViewProvider);
    final me = ref.watch(sessionControllerProvider).value;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final picked = ref.watch(activeCardProvider);
    final card = walletOf(view, picked);

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
            child: SingleChildScrollView(
              controller: _scroll,
              // The tab bar floats over the content.
              padding: EdgeInsets.only(
                bottom:
                    MediaQuery.paddingOf(context).bottom +
                    16 +
                    (_picking ? MediaQuery.sizeOf(context).height : 0),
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
                      selected: picked,
                      converted: ref.watch(convertedTotalProvider),
                      onPick: _pickCard,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: NetWorthCard(),
                  ),
                  const SizedBox(height: 12),
                  HomeTiles(
                    key: _tiles,
                    view: view,
                    card: card,
                    onPicking: _onPicking,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const HomeFlowCard(),
                        HomeTransactions(account: card?.id),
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

    final menu = _MenuButton(name: name, space: space);
    // A label beside the avatar gets a line of its own when it needs one. A
    // greeting does not: it is left out instead.
    final stacked = largeText(context) && (space != null || view.sample);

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
                  if (stacked)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: menu,
                    ),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        // The avatar and the mark on top of a half of the room.
                        flex: view.sample && !stacked ? 2 : 1,
                        child: stacked
                            ? const SizedBox.shrink()
                            : Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: menu,
                              ),
                      ),
                      if (view.sample)
                        Flexible(
                          flex: stacked ? 4 : 1,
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

/// The avatar with the greeting, or the Space on screen, and a mark that says
/// it opens: one button (ADR-0065).
class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.name, required this.space});

  final String name;
  final String? space;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = theme.textTheme.titleMedium!;
    return MergeSemantics(
      child: Semantics(
        identifier: SemanticsIds.homeAvatarButton,
        button: true,
        label: l10n.homeMenuOpen,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => showSpaceMenu(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  // On the avatar: beside the name it would take its room.
                  child: Stack(
                    alignment: AlignmentDirectional.bottomEnd,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        margin: const EdgeInsets.all(2),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          name.characters.take(1).toString().toUpperCase(),
                          textScaler: TextScaler.noScaling,
                          style: style.copyWith(color: colors.onPrimary),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.expand_more,
                          size: 18,
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    // One of the two: the switch needs the room.
                    child: space == null
                        // Not a stump of a word where there is little room.
                        ? LayoutBuilder(
                            builder: (context, box) =>
                                box.maxWidth <
                                    MediaQuery.textScalerOf(context).scale(48)
                                ? const SizedBox.shrink()
                                : WholeWords(
                                    l10n.homeGreeting(name),
                                    maxLines: 2,
                                    style: style.copyWith(
                                      color: colors.onSurface,
                                    ),
                                  ),
                          )
                        : HomeChip(space!),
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
