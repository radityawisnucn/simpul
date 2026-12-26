import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../../report/domain/category_report.dart';
import '../../report/domain/month_report.dart';
import '../../report/presentation/foreign_note.dart';
import '../../report/presentation/report_screen.dart' show monthReportProvider;
import '../../report/presentation/trend_card.dart' show Month;
import '../../setup/domain/money.dart';
import '../../wealth/domain/asset.dart' show formatPercent;
import 'category_sheet.dart';

/// A month of one account with its Pockets; null is every account.
typedef MonthOf = (Month, String?);

/// Watches what makes a report old: a journal just recorded.
void watchMoney(Ref ref) {
  final user = ref.watch(serverUserProvider);
  if (user != null) {
    ref.watch(serverMoneyProvider(user).select((m) => m.value));
  }
}

final categoryReportProvider = FutureProvider.autoDispose
    .family<CategoryReport, MonthOf>((ref, of) {
      watchMoney(ref);
      final ((year, month), account) = of;
      return ref
          .watch(moneyRepositoryProvider)
          .categoryReport(year, month, accountId: account);
    }, retry: (_, _) => null);

/// In and out of one account in a month.
final accountFlowProvider = FutureProvider.autoDispose
    .family<MonthReport, MonthOf>((ref, of) {
      watchMoney(ref);
      final ((year, month), account) = of;
      return ref
          .watch(moneyRepositoryProvider)
          .flow(
            DateTime(year, month),
            DateTime(year, month + 1, 0),
            accountId: account,
          );
    }, retry: (_, _) => null);

/// Four hues checked for colour blindness and contrast on the card surface;
/// the rest together is grey. Every part also has its name beside it.
const _light = [
  Color(0xFF5B32E0),
  Color(0xFF0E9ACB),
  Color(0xFFB0307A),
  Color(0xFF10A37F),
];
const _dark = [
  Color(0xFF8265EE),
  Color(0xFF1E9CC4),
  Color(0xFFC94F94),
  Color(0xFF2FA36B),
];

List<Color> chartHues(Brightness b) => b == Brightness.dark ? _dark : _light;

/// This month: where the money went, and what came in and out, of one account
/// or of all of them.
class SpendingChart extends ConsumerWidget {
  const SpendingChart({super.key, this.account});

  final String? account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(moneyViewProvider);
    final now = DateTime.now();
    final month = (now.year, now.month);
    String money(int minor, String currency) =>
        formatMoney(minor, currency, l10n.localeName);

    Widget ring(
      List<Slice> slices,
      String currency, {
      Future<void> Function(Slice)? onOpen,
    }) => RingCard(
      title: l10n.activitySpentIn(DateFormat.MMMM(l10n.localeName).format(now)),
      slices: slices,
      currency: currency,
      sliceId: SemanticsIds.activitySliceItem,
      empty: l10n.activityNoSpending,
      onOpen: onOpen,
    );

    // The sample never calls the server (D-75): it knows Budgets, not
    // categories.
    if (ref.watch(serverUserProvider) == null) {
      final parts = <Slice>[
        for (final b in envelopesOf(view))
          if (!b.target)
            (label: b.name, minor: b.limitMinor - b.remainingMinor),
      ];
      return Column(
        children: [
          ring(slicesOf(parts), view.currency),
          const SizedBox(height: 12),
          _Stats(
            spent: money(view.spentMinor, view.currency),
            income: money(view.incomeMinor, view.currency),
            average: money(view.spentMinor ~/ now.day, view.currency),
          ),
        ],
      );
    }

    final report = ref.watch(categoryReportProvider((month, account)));
    final flow = account == null
        ? ref.watch(monthReportProvider(month)).value
        : ref.watch(accountFlowProvider((month, account))).value;
    final r = report.value;
    if (r == null) {
      return SimpulCard(
        child: SizedBox(
          height: 180,
          child: Center(
            child: report.isLoading
                ? const CircularProgressIndicator()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.activityChartFailed),
                      Semantics(
                        identifier: SemanticsIds.activityChartRetryButton,
                        child: TextButton(
                          onPressed: () => ref.invalidate(
                            categoryReportProvider((month, account)),
                          ),
                          child: Text(l10n.moneyRetry),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
    }
    final slices = slicesOf([
      for (final i in r.items)
        (label: categoryLabel(l10n, i.code), minor: i.spentMinor),
    ]);
    final named = {for (final s in slices) s.label};
    return Column(
      children: [
        ring(
          slices,
          r.currency,
          onOpen: (part) => showSimpulSheet<void>(
            context,
            (_) => CategorySheet(
              month: month,
              account: account,
              codes: [
                for (final i in r.items)
                  if (part.label == null
                      ? !named.contains(categoryLabel(l10n, i.code))
                      : categoryLabel(l10n, i.code) == part.label)
                    i.code,
              ],
            ),
          ),
        ),
        ForeignNote(
          excluded: r.foreignExcluded,
          count: r.excludedCount,
          approximated: r.approximated,
        ),
        if (flow != null) ...[
          const SizedBox(height: 12),
          _Stats(
            spent: money(flow.outflowMinor, flow.currency),
            income: money(flow.inflowMinor, flow.currency),
            average: money(flow.outflowMinor ~/ now.day, flow.currency),
          ),
        ],
      ],
    );
  }
}

/// The ring and its legend. Tapping a part shows it in the middle, and opens
/// it when there is something behind it.
class RingCard extends StatefulWidget {
  const RingCard({
    super.key,
    required this.title,
    required this.slices,
    required this.currency,
    required this.sliceId,
    required this.empty,
    this.onOpen,
  });

  final String title;
  final List<Slice> slices;
  final String currency;

  /// Prefix of the parts' identifiers.
  final String sliceId;

  /// Said when there is no part.
  final String empty;

  /// Opens what a part is made of; done when that is closed.
  final Future<void> Function(Slice)? onOpen;

  @override
  State<RingCard> createState() => _RingCardState();
}

class _RingCardState extends State<RingCard> {
  int? _picked;

  @override
  void didUpdateWidget(RingCard old) {
    super.didUpdateWidget(old);
    if (old.slices.length != widget.slices.length) _picked = null;
  }

  Future<void> _pick(int i) async {
    final open = widget.onOpen;
    if (open == null) {
      return setState(() => _picked = _picked == i ? null : i);
    }
    setState(() => _picked = i);
    await open(widget.slices[i]);
    if (mounted) setState(() => _picked = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final slices = widget.slices;
    final total = slices.fold(0, (sum, s) => sum + s.minor);
    final hues = chartHues(theme.brightness);
    String money(int minor) =>
        formatMoney(minor, widget.currency, l10n.localeName);
    // Tenths of a percent in BigInt: a month in rupiah times 1000 can pass
    // 2^53 on web.
    String percent(int minor) => formatPercent(
      (BigInt.from(minor) * BigInt.from(1000) ~/ BigInt.from(total)).toInt(),
      l10n.localeName,
      signed: false,
    );
    Color hue(int i) => slices[i].label == null
        ? colors.onSurfaceVariant
        : hues[i % hues.length];
    String name(Slice s) => s.label ?? l10n.activityOther;
    final picked = _picked == null ? null : slices[_picked!];
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );

    return SimpulCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(widget.title, style: theme.textTheme.titleMedium),
            ),
            const SizedBox(height: 16),
            if (slices.isEmpty)
              Text(widget.empty, style: muted)
            else ...[
              Center(
                child: ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: 208,
                    child: TweenAnimationBuilder(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 650),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, child) => GestureDetector(
                        onTapUp: (d) {
                          final i = ringHit(d.localPosition, 208, [
                            for (final s in slices) s.minor / total,
                          ]);
                          if (i != null) _pick(i);
                        },
                        child: CustomPaint(
                          painter: _Ring(
                            shares: [for (final s in slices) s.minor / total],
                            colors: [
                              for (var i = 0; i < slices.length; i++) hue(i),
                            ],
                            picked: _picked,
                            t: t,
                          ),
                          child: child,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: Column(
                            key: ValueKey(_picked),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FittedBox(
                                child: Text(
                                  money(picked?.minor ?? total),
                                  textScaler: TextScaler.noScaling,
                                  style: theme.textTheme.titleLarge,
                                ),
                              ),
                              Text(
                                picked == null ? l10n.billsTotal : name(picked),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                textScaler: TextScaler.noScaling,
                                overflow: TextOverflow.ellipsis,
                                style: muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (final (i, s) in slices.indexed)
                Semantics(
                  identifier: '${widget.sliceId}.$i',
                  button: true,
                  selected: i == _picked,
                  label: l10n.activitySlice(
                    money(s.minor),
                    name(s),
                    percent(s.minor),
                  ),
                  excludeSemantics: true,
                  onTap: () => _pick(i),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _pick(i),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: i == _picked ? colors.secondaryContainer : null,
                      ),
                      child: Row(
                        spacing: 8,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: hue(i),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          Expanded(
                            flex: 5,
                            child: Text(
                              name(s),
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          Text(percent(s.minor), style: muted),
                          Expanded(
                            flex: 4,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                money(s.minor),
                                style: theme.textTheme.bodyMedium!.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          if (widget.onOpen != null)
                            Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: colors.onSurfaceVariant,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

const _stroke = 24.0;

/// Which part of a ring [size] wide lies under [at]; null beside the ring.
int? ringHit(Offset at, double size, List<double> shares) {
  final v = at - Offset(size / 2, size / 2);
  final r = size / 2;
  // A finger is wider than the stroke.
  if (v.distance < r - _stroke - 12 || v.distance > r + 8) return null;
  var turn = (math.atan2(v.dy, v.dx) + math.pi / 2) / (2 * math.pi);
  if (turn < 0) turn += 1;
  var sum = 0.0;
  for (var i = 0; i < shares.length; i++) {
    sum += shares[i];
    if (turn < sum) return i;
  }
  return shares.length - 1;
}

class _Ring extends CustomPainter {
  const _Ring({
    required this.shares,
    required this.colors,
    required this.picked,
    required this.t,
  });

  final List<double> shares;
  final List<Color> colors;
  final int? picked;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.width - _stroke) / 2;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    // Round ends stick out half a stroke on each side; the gap comes on top.
    const cap = _stroke / 4;
    final inset = shares.length == 1 ? 0.0 : (cap + 2) / radius;
    var from = -math.pi / 2;
    for (var i = 0; i < shares.length; i++) {
      final sweep = shares[i] * 2 * math.pi * t;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..color = picked == null || picked == i
            ? colors[i]
            : colors[i].withValues(alpha: 0.35);
      // Drawn as a filled band with small rounded corners.
      final length = math.max(sweep - 2 * inset, 0.004);
      final start = sweep > 2 * inset ? from + inset : from + sweep / 2;
      canvas.drawArc(
        rect,
        start,
        length,
        false,
        paint
          ..strokeWidth = _stroke - 2 * cap
          ..strokeCap = StrokeCap.butt,
      );
      _band(canvas, rect, start, length, paint.color, cap);
      from += sweep;
    }
  }

  /// The part as an outline with round joins, which rounds its corners.
  void _band(
    Canvas canvas,
    Rect rect,
    double start,
    double sweep,
    Color color,
    double cap,
  ) {
    final half = _stroke / 2 - cap;
    final outer = rect.inflate(half);
    final inner = rect.deflate(half);
    final path = Path()
      ..arcTo(outer, start, sweep, true)
      ..arcTo(inner, start + sweep, -sweep, false)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = cap * 2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.t != t ||
      old.picked != picked ||
      !identical(old.shares, shares) ||
      old.colors != colors;
}

class _Stats extends StatelessWidget {
  const _Stats({
    required this.spent,
    required this.income,
    required this.average,
  });

  final String spent;
  final String income;
  final String average;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget tile(String label, String value, [String? id]) => Expanded(
      child: SimpulCard(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Semantics(
                identifier: id,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(value, style: theme.textTheme.labelMedium),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          tile(l10n.activityKindExpense, spent, SemanticsIds.activitySpentText),
          tile(
            l10n.activityIncomeTotal,
            income,
            SemanticsIds.activityIncomeText,
          ),
          tile(l10n.activityDailyAverage, average),
        ],
      ),
    );
  }
}
