import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:simpul_api/simpul_api.dart' show JournalListItem;

import '../../../app/locale_controller.dart' show localeStorageProvider;
import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/loading.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../../report/domain/category_report.dart';
import '../../report/domain/month_report.dart';
import '../../report/domain/span.dart';
import '../../report/presentation/foreign_note.dart';
import '../../setup/domain/money.dart';
import '../../wealth/domain/asset.dart' show formatPercent;
import '../../money/data/money_mapper.dart' show activityOf;
import 'account_history.dart';
import 'category_sheet.dart';
import 'day_groups.dart';
import 'session_transactions.dart';

/// Some days of one account with its Pockets; null is every account.
typedef SpanOf = (Span, String?);

/// Watches what makes a report old: a journal just recorded.
void watchMoney(Ref ref) {
  final user = ref.watch(serverUserProvider);
  if (user != null) {
    ref.watch(serverMoneyProvider(user).select((m) => m.value));
  }
}

/// As [SpanOf]; true is income instead of spending.
typedef CategoriesOf = (Span, String?, bool);

final categoryReportProvider = FutureProvider.autoDispose
    .family<CategoryReport, CategoriesOf>((ref, of) {
      watchMoney(ref);
      final ((from, to), account, income) = of;
      return ref
          .watch(moneyRepositoryProvider)
          .categoryReport(from, to, accountId: account, income: income);
    }, retry: (_, _) => null);

/// In and out over some days.
final flowProvider = FutureProvider.autoDispose.family<MonthReport, SpanOf>((
  ref,
  of,
) {
  watchMoney(ref);
  final ((from, to), account) = of;
  return ref.watch(moneyRepositoryProvider).flow(from, to, accountId: account);
}, retry: (_, _) => null);

/// The journals that moved money between two places, where it went and how
/// much.
final _movedProvider = FutureProvider.autoDispose
    .family<List<JournalListItem>, SpanOf>((ref, of) {
      watchMoney(ref);
      final (span, account) = of;
      return journalsIn(
        ref.watch(moneyRepositoryProvider),
        span,
        account: account,
      );
    }, retry: (_, _) => null);

/// The type of transaction Activity shows (ADR-0044).
enum FlowKind { all, expense, income, transfer }

/// [part] of [whole] in tenths of a percent, rounded half up.
int shareTenths(int part, int whole) =>
    // BigInt: a month in rupiah times 1000 can pass 2^53 on web.
    ((BigInt.from(part) * BigInt.from(2000) + BigInt.from(whole)) ~/
            (BigInt.from(whole) * BigInt.two))
        .toInt();

/// Four hues checked for colour blindness and contrast on the card surface;
/// the rest together is grey. Every part also has its name beside it.
const _light = [
  Warna.primary,
  Color(0xFF0E9ACB),
  Color(0xFFB0307A),
  Color(0xFF10A37F),
];
const _dark = [
  WarnaDark.primary,
  Color(0xFF1E9CC4),
  Color(0xFFC94F94),
  Color(0xFF2FA36B),
];

List<Color> chartHues(Brightness b) => b == Brightness.dark ? _dark : _light;

/// Whether the chart in Activity is folded away (ADR-0065), kept on the device.
class ChartFolded extends Notifier<bool> {
  static const _key = 'chart_folded';
  var _touched = false;

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(localeStorageProvider).read(key: _key);
      if (saved == null || _touched || !ref.mounted) return;
      state = true;
    } on Object {
      // Unreadable storage: open, as on a new device.
    }
  }

  Future<void> toggle() async {
    _touched = true;
    state = !state;
    try {
      final storage = ref.read(localeStorageProvider);
      if (state) {
        await storage.write(key: _key, value: 'true');
      } else {
        await storage.delete(key: _key);
      }
    } on Object {
      // The choice still holds for this session.
    }
  }
}

final chartFoldedProvider = NotifierProvider<ChartFolded, bool>(
  ChartFolded.new,
);

/// How a chart's card folds.
typedef Fold = ({bool open, VoidCallback onToggle});

/// Spending or income by category, or transfers by where they went, as a ring:
/// of one account or all of them, over [span] or this month. Above it, what
/// went out and what came in, which also pick what the ring shows (ADR-0049).
class SpendingChart extends ConsumerWidget {
  const SpendingChart({
    super.key,
    this.account,
    this.kind = FlowKind.all,
    required this.onKind,
    this.span,
    this.when,
    this.folds = false,
  });

  /// The header folds the ring away.
  final bool folds;

  final String? account;

  /// [FlowKind.all] is told by its spending.
  final FlowKind kind;
  final ValueChanged<FlowKind> onKind;

  /// Null is this calendar month.
  final Span? span;

  /// [span] in words.
  final String? when;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(moneyViewProvider);
    final now = DateTime.now();
    final days = span ?? monthSpan(now.year, now.month);
    final name = when ?? DateFormat.MMMM(l10n.localeName).format(now);
    final income = kind == FlowKind.income;
    final title = switch (kind) {
      FlowKind.income => l10n.activityEarnedIn(name),
      FlowKind.transfer => l10n.activityMovedIn(name),
      _ => l10n.activitySpentIn(name),
    };
    final Fold? fold = folds
        ? (
            open: !ref.watch(chartFoldedProvider),
            onToggle: ref.read(chartFoldedProvider.notifier).toggle,
          )
        : null;
    String money(int minor, String currency) =>
        formatMoney(minor, currency, l10n.localeName);

    /// Under the total: what a day cost on average.
    String? average(int? spent, String currency) =>
        spent == null || income || kind == FlowKind.transfer
        ? null
        : l10n.activityPerDay(
            money(spent ~/ daysSoFar(days, DateUtils.dateOnly(now)), currency),
          );

    Widget ring(
      List<Slice> slices,
      String currency, {
      Future<void> Function(Slice)? onOpen,
      int? spent,
    }) => RingCard(
      title: title,
      fold: fold,
      slices: slices,
      currency: currency,
      note: average(spent, currency),
      sliceId: SemanticsIds.activitySliceItem,
      empty: switch (kind) {
        FlowKind.income => l10n.activityNoIncome,
        FlowKind.transfer => l10n.activityNoTransfers,
        _ => l10n.activityNoSpending,
      },
      onOpen: onOpen,
    );

    // The sample never calls the server (D-75): it knows Budgets, not
    // categories.
    if (ref.watch(serverUserProvider) == null) {
      final parts = <Slice>[
        if (kind == FlowKind.income || kind == FlowKind.transfer)
          for (final t in view.transactions)
            if (kind == FlowKind.transfer
                ? t.transfer
                : t.counts && !t.transfer && t.amountMinor > 0)
              (label: t.title, minor: t.amountMinor.abs()),
        if (kind == FlowKind.all || kind == FlowKind.expense)
          for (final b in envelopesOf(view))
            if (!b.target)
              (label: b.name, minor: b.limitMinor - b.remainingMinor),
      ];
      return Column(
        children: [
          _FlowSwitch(
            spent: money(view.spentMinor, view.currency),
            income: money(view.incomeMinor, view.currency),
            kind: kind,
            onKind: onKind,
          ),
          const SizedBox(height: 12),
          ring(slicesOf(parts), view.currency, spent: view.spentMinor),
        ],
      );
    }

    final flow = ref.watch(flowProvider((days, account))).value;
    final Widget chart;
    if (kind == FlowKind.transfer) {
      final moved = ref.watch(_movedProvider((days, account)));
      final items = moved.value;
      chart = items == null
          ? _waiting(
              l10n,
              title,
              fold,
              moved,
              () => ref.invalidate(_movedProvider((days, account))),
            )
          : _transfers(
              context,
              l10n,
              view.currency,
              activityOf(items, view),
              ring,
            );
    } else {
      final key = (days, account, income);
      final report = ref.watch(categoryReportProvider(key));
      final r = report.value;
      chart = r == null
          ? _waiting(
              l10n,
              title,
              fold,
              report,
              () => ref.invalidate(categoryReportProvider(key)),
            )
          : _categories(
              context,
              l10n,
              days,
              when ?? DateFormat.yMMMM(l10n.localeName).format(now),
              r,
              (slices, currency, {onOpen}) => ring(
                slices,
                currency,
                onOpen: onOpen,
                spent: flow?.outflowMinor,
              ),
            );
    }
    return Column(
      children: [
        _FlowSwitch(
          spent: flow == null ? '…' : money(flow.outflowMinor, flow.currency),
          income: flow == null ? '…' : money(flow.inflowMinor, flow.currency),
          kind: kind,
          onKind: onKind,
        ),
        const SizedBox(height: 12),
        chart,
      ],
    );
  }

  /// A ring to come, or what failed with a retry.
  Widget _waiting(
    AppLocalizations l10n,
    String title,
    Fold? fold,
    AsyncValue<Object> load,
    VoidCallback retry,
  ) => _ChartCard(
    title: title,
    total: load.isLoading ? '…' : l10n.activityChartFailed,
    fold: fold,
    child: load.isLoading
        ? Loading(
            onRetry: retry,
            child: const Column(
              spacing: 16,
              children: [Bone.circle(168), Bone(), Bone(), Bone()],
            ),
          )
        : SizedBox(
            height: 180,
            width: double.infinity,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.activityChartFailed),
                  Semantics(
                    identifier: SemanticsIds.activityChartRetryButton,
                    child: TextButton(
                      onPressed: retry,
                      child: Text(l10n.moneyRetry),
                    ),
                  ),
                ],
              ),
            ),
          ),
  );

  Widget _categories(
    BuildContext context,
    AppLocalizations l10n,
    Span days,
    String when,
    CategoryReport r,
    Widget Function(List<Slice>, String, {Future<void> Function(Slice)? onOpen})
    ring,
  ) {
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
              span: days,
              when: when,
              account: account,
              income: kind == FlowKind.income,
              codes: [
                for (final i in r.items)
                  if (part.label == null
                      ? !named.contains(categoryLabel(l10n, i.code))
                      : categoryLabel(l10n, i.code) == part.label)
                    i.code,
              ],
            ),
            tall: true,
          ),
        ),
        ForeignNote(
          excluded: r.foreignExcluded,
          count: r.excludedCount,
          approximated: r.approximated,
        ),
      ],
    );
  }

  Widget _transfers(
    BuildContext context,
    AppLocalizations l10n,
    String currency,
    List<ActivityRecord> records,
    Widget Function(List<Slice>, String, {Future<void> Function(Slice)? onOpen})
    ring,
  ) {
    final moves = [
      for (final r in records)
        if (r.from != null && r.to != null && !r.voided) r,
    ];
    final own = [
      for (final r in moves)
        if (r.currency == currency) r,
    ];
    final sums = <String, int>{};
    for (final r in own) {
      sums.update(
        transferPlace(l10n, r),
        (sum) => sum + r.amountMinor,
        ifAbsent: () => r.amountMinor,
      );
    }
    final slices = slicesOf([
      for (final e in sums.entries) (label: e.key, minor: e.value),
    ]);
    final named = {for (final s in slices) s.label};
    return Column(
      children: [
        ring(
          slices,
          currency,
          onOpen: (part) => showSimpulSheet<void>(
            context,
            (_) => _MovesSheet(
              title: part.label ?? l10n.activityOther,
              currency: currency,
              records: [
                for (final r in own)
                  if (part.label == null
                      ? !named.contains(transferPlace(l10n, r))
                      : transferPlace(l10n, r) == part.label)
                    r,
              ],
            ),
            tall: true,
          ),
        ),
        ForeignNote(
          excluded: own.length < moves.length,
          count: moves.length - own.length,
        ),
      ],
    );
  }
}

/// Where a transfer went: a Budget when it only changed Budget, else the
/// account. An allocation goes to several Budgets at once and names just one
/// of them, so all of those are one part.
String transferPlace(AppLocalizations l10n, ActivityRecord r) =>
    r.kind == ActivityKind.allocation
    ? l10n.activityAllocation
    : r.from!.account == r.to!.account
    ? r.to!.budget ?? l10n.freeFunds
    : r.to!.account;

/// The transfers behind a part of the ring.
class _MovesSheet extends StatelessWidget {
  const _MovesSheet({
    required this.title,
    required this.currency,
    required this.records,
  });

  final String title;
  final String currency;
  final List<ActivityRecord> records;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.categoryCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
      ),
      children: [
        Semantics(
          identifier: SemanticsIds.categoryTotalText,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AmountText(
              formatMoney(
                records.fold(0, (sum, r) => sum + r.amountMinor),
                currency,
                l10n.localeName,
              ),
              style: theme.textTheme.headlineLarge!.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        DayGroups(sessionTransactions(records, l10n), currency: currency),
      ],
    );
  }
}

/// Grows and shrinks with [child], at once when animations are off.
class SmoothSize extends StatelessWidget {
  const SmoothSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      // AnimatedSize asserts in layout when its duration is zero.
      MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: child,
        );
}

/// The card of a chart under its title. With [fold] the title is a button that
/// leaves only itself and [total].
class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.total,
    required this.fold,
    required this.child,
  });

  final String title;

  /// Said beside the title while folded; open, the ring says it.
  final String total;
  final Fold? fold;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fold = this.fold;
    final name = Text(title, style: theme.textTheme.titleMedium);
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: child,
    );
    if (fold == null) {
      return SimpulCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Semantics(header: true, child: name),
            ),
            body,
          ],
        ),
      );
    }
    return SimpulCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Semantics(
              identifier: SemanticsIds.activityFoldButton,
              button: true,
              expanded: fold.open,
              child: InkWell(
                onTap: fold.onToggle,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 8,
                          children: [
                            name,
                            if (!fold.open)
                              Text(total, style: theme.textTheme.titleMedium),
                          ],
                        ),
                      ),
                      Icon(
                        fold.open ? Icons.expand_less : Icons.expand_more,
                        size: 20,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SmoothSize(
            child: fold.open ? body : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// The ring and its legend. A tap on the ring shows that part in the middle; a
/// tap on a row opens what is behind it, or does the same when nothing is.
class RingCard extends StatefulWidget {
  const RingCard({
    super.key,
    required this.title,
    required this.slices,
    required this.currency,
    required this.sliceId,
    required this.empty,
    this.note,
    this.onOpen,
    this.fold,
  });

  /// Null is a card that always shows its ring.
  final Fold? fold;

  final String title;
  final List<Slice> slices;
  final String currency;

  /// Prefix of the parts' identifiers.
  final String sliceId;

  /// Under the total in the middle; null says it is the total.
  final String? note;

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

  void _pick(int i) => setState(() => _picked = _picked == i ? null : i);

  void _row(int i) {
    final open = widget.onOpen;
    open == null ? _pick(i) : open(widget.slices[i]);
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
    String percent(int minor) => formatPercent(
      shareTenths(minor, total),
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

    return _ChartCard(
      title: widget.title,
      total: money(total),
      fold: widget.fold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                              picked == null
                                  ? widget.note ?? l10n.billsTotal
                                  : name(picked),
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
                onTap: () => _row(i),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _row(i),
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
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name(s),
                                  style: theme.textTheme.bodyMedium,
                                ),
                                Text(percent(s.minor), style: muted),
                              ],
                            ),
                          ),
                        ),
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

/// What went out and what came in, side by side; a tap makes the chart and the
/// list about that one, a second tap about both again.
class _FlowSwitch extends StatelessWidget {
  const _FlowSwitch({
    required this.spent,
    required this.income,
    required this.kind,
    required this.onKind,
  });

  final String spent;
  final String income;
  final FlowKind kind;
  final ValueChanged<FlowKind> onKind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    Widget half(FlowKind of, String label, String value) {
      // The ring tells the spending when nothing is picked.
      final on = kind == of || (kind == FlowKind.all && of == FlowKind.expense);
      return Expanded(
        child: MergeSemantics(
          child: Semantics(
            identifier: '${SemanticsIds.activityFlowItem}.${of.name}',
            button: true,
            selected: on,
            child: Material(
              color: on ? colors.secondaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onKind(kind == of ? FlowKind.all : of),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(value, style: theme.textTheme.titleMedium),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SimpulCard(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            half(FlowKind.expense, l10n.activityKindExpense, spent),
            half(FlowKind.income, l10n.activityIncomeTotal, income),
          ],
        ),
      ),
    );
  }
}
