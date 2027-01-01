import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/message.dart';
import '../../../app/locale_controller.dart';
import '../../../core/design/accented.dart';
import '../../../core/design/big_button.dart';
import '../../../core/design/button_flight.dart';
import '../../../core/design/pair_switch.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/simpul_theme.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/account_choices.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../setup/domain/setup_draft.dart';
import '../../setup/presentation/card_art.dart';
import '../../setup/presentation/keep_art.dart';
import '../../setup/presentation/setup_controller.dart';
import 'cards_art.dart';
import 'intro_art.dart';
import 'welcome_controller.dart';

const _playDuration = Duration(milliseconds: 1400);

/// The knot of the splash flies into its place, then the app comes up under it.
const _heroDuration = Duration(milliseconds: 2600);

/// Everything but the button that was pressed goes.
const _leaveDuration = Duration(milliseconds: 240);

/// What the app in the first picture holds.
final _shown = const SetupDraft().copyWith(
  wallets: [
    for (final (code, name, minor) in const [
      ('jago', 'Jago', 16550000),
      ('bca', 'BCA', 12400000),
      ('gopay', 'GoPay', 850000),
    ])
      SetupWallet(
        id: code,
        name: name,
        institutionCode: code,
        institutionName: name,
        type: WalletType.bank,
        currency: 'IDR',
        budgeted: true,
        balanceMinor: minor,
      ),
  ],
);

/// Five slides above, the way in below: the actions never move (ADR-0023).
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with TickerProviderStateMixin {
  static const _slides = 5;

  final _pages = PageController();
  // One clock per drawing; it plays the first time you land
  // on its slide, not when you pass it on the way to another.
  late final _plays = List.generate(
    _slides,
    (i) => AnimationController(
      vsync: this,
      duration: i == 0 ? _heroDuration : _playDuration,
    ),
  );
  late final _leave = AnimationController(
    vsync: this,
    duration: _leaveDuration,
  );
  final _logo = GlobalKey();
  final _start = GlobalKey();
  var _index = 0;

  /// The knot is flying in: until it lands the rest of the page waits.
  late final bool _flies = ref.read(splashKnotProvider).take();

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _flies;
    // After the first frame, which can take long enough to skip the start.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_reduceMotion) _plays[0].forward();
      _loadCards();
    });
  }

  /// The pictures of the second slide, so they are there when it opens.
  Future<void> _loadCards() async {
    try {
      final art = await ref.read(cardArtProvider.future);
      for (final bank in introBanks) {
        final design = designFor(bank, null, art);
        if (design == null || !mounted) continue;
        await precacheImage(AssetImage(cardArtPath(design)), context);
      }
    } on Object {
      // The slide then loads them itself, or shows the plain cards.
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduceMotion) {
      for (final play in _plays) {
        play.value = 1;
      }
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    _leave.dispose();
    for (final play in _plays) {
      play.dispose();
    }
    super.dispose();
  }

  void _onPage(int i) => setState(() => _index = i);

  bool _onScrollEnd(ScrollEndNotification _) {
    if (_plays[_index].value == 0) _plays[_index].forward();
    return false;
  }

  void _goTo(int i) {
    if (_reduceMotion) {
      _pages.jumpToPage(i);
    } else {
      _pages.animateToPage(
        i,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// To setup, with the button as its Next (ADR-0074).
  Future<void> _begin() async {
    if (_leave.isAnimating) return;
    final router = GoRouter.of(context);
    if (!_reduceMotion) {
      await _leave.forward();
      if (!mounted) return;
      ButtonFlight.leave(
        _start.currentContext!,
        BigButton(
          id: '',
          label: AppLocalizations.of(context).next,
          main: true,
          onTap: () {},
        ),
      );
    }
    router.go('/setup/choose');
  }

  /// [child] waits for the knot and goes before the page does.
  Widget _around(Widget child) =>
      FadeTransition(opacity: ReverseAnimation(_leave), child: _later(child));

  Widget _later(Widget child) => !_flies
      ? child
      : FadeTransition(
          opacity: _plays[0].drive(CurveTween(curve: const Interval(0.3, 0.5))),
          child: child,
        );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slides = [
      (
        KeepArt(draft: _shown, t: _plays[0], logo: _flies ? _logo : null),
        l10n.welcomeHeadline,
        l10n.welcomeBody,
      ),
      (IntroCardsArt(t: _plays[1]), l10n.introCardsTitle, l10n.introCardsBody),
      (
        IntroBudgetsArt(t: _plays[2]),
        l10n.introBudgetsTitle,
        l10n.introBudgetsBody,
      ),
      (
        IntroRecordArt(t: _plays[3]),
        l10n.introRecordTitle,
        l10n.introRecordBody,
      ),
      (
        IntroGrowthArt(t: _plays[4]),
        l10n.introGrowthTitle,
        l10n.introGrowthBody,
      ),
    ];

    final page = Scaffold(
      body: SafeArea(
        // The panel keeps its own distance from the edge.
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
            child: LayoutBuilder(
              builder: (context, box) {
                final words = _wordsHeight(slides);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: _around(
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: PairSwitch(
                            id: SemanticsIds.welcomeLanguageButton,
                            label: l10n.welcomeLanguage,
                            options: (
                              ('id', 'ID', l10n.languageIndonesian),
                              ('en', 'EN', l10n.languageEnglish),
                            ),
                            selected: Localizations.localeOf(
                              context,
                            ).languageCode,
                            onChanged: (code) => ref
                                .read(localeControllerProvider.notifier)
                                .choose(Locale(code)),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      // A mouse can drag the slides on the web and desktop.
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          dragDevices: PointerDeviceKind.values.toSet(),
                        ),
                        child: NotificationListener<ScrollEndNotification>(
                          onNotification: _onScrollEnd,
                          child: PageView(
                            controller: _pages,
                            onPageChanged: _onPage,
                            children: [
                              for (final (i, (art, title, body))
                                  in slides.indexed)
                                _Slide(
                                  index: i,
                                  pages: _pages,
                                  art: art,
                                  title: title,
                                  body: body,
                                  wordsHeight: words,
                                  around: _around,
                                  grows: _flies ? _plays[0] : null,
                                  leave: _leave,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Taller than 60% of the screen (large text) it scrolls.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: box.maxHeight * 0.6,
                      ),
                      child: SingleChildScrollView(
                        child: _Actions(
                          index: _index,
                          slides: slides.length,
                          onDot: _goTo,
                          reduceMotion: _reduceMotion,
                          around: _around,
                          later: _later,
                          startKey: _start,
                          leave: _leave,
                          onStart: _begin,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    if (!_flies) return page;
    return Stack(
      children: [
        page,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _Flight(
                  _plays[0],
                  _logo,
                  from: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The tallest title and text of all slides: the drawings get the rest, and
  /// the title does not jump from slide to slide.
  double _wordsHeight(List<(Widget, String, String)> slides) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    double height(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final h = painter.height;
      painter.dispose();
      return h;
    }

    return slides
        .map(
          (s) =>
              height(Accented.plain(s.$2), theme.textTheme.headlineLarge!) +
              _titleGap +
              height(s.$3, introBody(theme)),
        )
        .reduce(math.max);
  }
}

const _titleGap = 10.0;

class _Slide extends StatelessWidget {
  const _Slide({
    required this.index,
    required this.pages,
    required this.art,
    required this.title,
    required this.body,
    required this.wordsHeight,
    required this.around,
    required this.grows,
    required this.leave,
  });

  final int index;
  final PageController pages;
  final Widget art;
  final String title;
  final String body;
  final double wordsHeight;
  final Widget Function(Widget) around;

  /// The picture comes up under the knot that flies in.
  final Animation<double>? grows;
  final Animation<double> leave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // One line each; large text gets as wide as the page.
    Widget line(Widget child) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: child,
    );
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Same height on every slide, so the title does not jump.
            SizedBox(
              height: math.max(
                140,
                box.maxHeight - 8 - 16 - wordsHeight.ceilToDouble(),
              ),
              child: AnimatedBuilder(
                animation: Listenable.merge([pages, grows, leave]),
                // The drawing trails the swipe a little.
                builder: (context, child) {
                  final page = pages.hasClients && pages.position.haveDimensions
                      ? pages.page!
                      : 0.0;
                  final up = index != 0 || grows == null
                      ? 1.0
                      : const Interval(
                          0.02,
                          0.24,
                          curve: Curves.easeOutCubic,
                        ).transform(grows!.value);
                  return Opacity(
                    opacity: up * (1 - leave.value),
                    child: Transform.translate(
                      offset: Offset((page - index) * 56, -30 * leave.value),
                      child: Transform.scale(
                        scale: 0.86 + 0.14 * up,
                        child: child,
                      ),
                    ),
                  );
                },
                child: ExcludeSemantics(
                  // Painted once and moved, not redrawn on every frame.
                  child: RepaintBoundary(child: Center(child: art)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            around(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  line(Semantics(header: true, child: Accented(title))),
                  const SizedBox(height: _titleGap),
                  line(Text(body, style: introBody(theme))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The knot on its way from the middle of the splash into the first picture:
/// smaller, and white once it is over it (ADR-0074).
class _Flight extends CustomPainter {
  _Flight(this.t, this.to, {required this.from}) : super(repaint: t);

  final Animation<double> t;
  final GlobalKey to;
  final Color from;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v >= KeepArt.landed) return;
    var end = CardsArt.endOn(size) & Size.zero;
    if (to.currentContext?.findRenderObject() case final RenderBox box
        when box.hasSize) {
      end = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
    }
    double part(double from, double to, Curve curve) =>
        curve.transform(((v - from) / (to - from)).clamp(0.0, 1.0));
    final way = part(0.06, KeepArt.landed, Curves.easeInOutCubic);
    KnotPainter(
      Color.lerp(from, Palet.putih, part(0.12, 0.18, Curves.linear))!,
      at: Offset.lerp(CardsArt.endOn(size), end.center, way),
      width: CardsArt.endWidth + (end.width - CardsArt.endWidth) * way,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_Flight old) => old.from != from;
}

class _Actions extends ConsumerWidget {
  const _Actions({
    required this.index,
    required this.slides,
    required this.onDot,
    required this.reduceMotion,
    required this.around,
    required this.later,
    required this.startKey,
    required this.leave,
    required this.onStart,
  });

  final Widget Function(Widget) around;
  final Widget Function(Widget) later;
  final GlobalKey startKey;
  final Animation<double> leave;
  final VoidCallback onStart;
  final int index;
  final int slides;
  final ValueChanged<int> onDot;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(welcomeControllerProvider);
    final quiet = TextButton.styleFrom(
      foregroundColor: theme.colorScheme.onSurfaceVariant,
      textStyle: theme.textTheme.labelLarge,
      padding: const EdgeInsets.symmetric(horizontal: 10),
    );

    Future<void> trySample() async {
      final messenger = ScaffoldMessenger.of(context);
      final container = ProviderScope.containerOf(context, listen: false);
      // What was filled in before is not part of this one.
      ref.read(setupControllerProvider.notifier).drop();
      await ref.read(welcomeControllerProvider.notifier).trySample();
      if (container.read(welcomeControllerProvider).hasError) return;
      // How long it lasts, on Home (FR-ONB-16).
      showMessage(
        messenger,
        l10n.welcomeSampleNote,
        body: l10n.welcomeSampleNoteBody,
        tone: MessageTone.info,
      );
    }

    return Padding(
      // Log in has 12 px of its own under the words: 24 in all, or just above
      // the home indicator.
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        math.max(12, MediaQuery.paddingOf(context).bottom - 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          around(
            Semantics(
              label: l10n.introPageOf(index + 1, slides),
              liveRegion: true,
              container: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slides; i++)
                    Semantics(
                      identifier: '${SemanticsIds.welcomeDotButton}.$i',
                      button: true,
                      label: l10n.welcomeGoToSlide(i + 1),
                      child: InkResponse(
                        onTap: () => onDot(i),
                        radius: 16,
                        child: SizedBox(
                          // Close together; a swipe does the same.
                          width: i == index ? 24 : 13,
                          height: 44,
                          child: Center(
                            child: AnimatedContainer(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 200),
                              width: i == index ? 18 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: i == index
                                    ? theme.colorScheme.onSurface
                                    : theme.colorScheme.outline,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (state.hasError)
            Semantics(
              identifier: SemanticsIds.welcomeErrorText,
              child: Text(
                demoMessage(l10n, state.error!),
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          around(
            GoogleChoice(
              enabled: !state.isLoading,
              onStart: ref.read(setupControllerProvider.notifier).drop,
            ),
          ),
          later(
            KeyedSubtree(
              key: startKey,
              child: AnimatedBuilder(
                animation: leave,
                builder: (context, _) => BigButton(
                  id: SemanticsIds.welcomeStartButton,
                  // It is Next as soon as it is pressed.
                  label: leave.value > 0 ? l10n.next : l10n.welcomeStart,
                  main: true,
                  onTap: state.isLoading ? null : onStart,
                ),
              ),
            ),
          ),
          around(
            // One quiet line: the two buttons are what the page is about.
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              children: [
                Semantics(
                  identifier: SemanticsIds.welcomeLoginButton,
                  child: TextButton(
                    style: quiet,
                    onPressed: () {
                      ref.read(setupControllerProvider.notifier).drop();
                      context.push('/login');
                    },
                    child: Text(l10n.welcomeLoginEmail),
                  ),
                ),
                Semantics(
                  identifier: SemanticsIds.welcomeTryDemoButton,
                  child: TextButton(
                    style: quiet,
                    onPressed: state.isLoading ? null : trySample,
                    child: state.isLoading
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.welcomeTryDemo),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
