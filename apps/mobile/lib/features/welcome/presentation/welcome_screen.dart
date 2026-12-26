import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/locale_controller.dart';
import '../../../core/design/knot_art.dart';
import '../../../core/design/pair_switch.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/simpul_theme.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../setup/presentation/card_art.dart';
import '../../setup/presentation/setup_controller.dart';
import 'demo_notice_sheet.dart';
import 'intro_art.dart';
import 'welcome_controller.dart';

const _playDuration = Duration(milliseconds: 1400);

/// The knot is tied and becomes the logo: two movements.
const _knotDuration = Duration(milliseconds: 3000);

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
      duration: i == 0 ? _knotDuration : _playDuration,
    ),
  );
  var _index = 0;

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slides = [
      (KnotArt(t: _plays[0]), l10n.welcomeHeadline, l10n.welcomeBody),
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
      (IntroBankArt(t: _plays[4]), l10n.introBankTitle, l10n.introBankBody),
    ];

    return Scaffold(
      body: SafeArea(
        // The panel keeps its own distance from the edge.
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
            child: LayoutBuilder(
              builder: (context, box) {
                final words = _wordsHeight(slides, box.maxWidth - 32);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Align(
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
                                  // The last slide's facts exist only in its drawing.
                                  readable: i == _slides - 1,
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
  }

  /// The tallest title and text of all slides: the drawings get the rest, and
  /// the title does not jump from slide to slide.
  double _wordsHeight(List<(Widget, String, String)> slides, double width) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    double height(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textAlign: TextAlign.center,
        textScaler: scaler,
      )..layout(maxWidth: width);
      final h = painter.height;
      painter.dispose();
      return h;
    }

    return slides
        .map(
          (s) =>
              height(s.$2, theme.textTheme.headlineSmall!) +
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
    required this.readable,
  });

  final int index;
  final PageController pages;
  final Widget art;
  final String title;
  final String body;
  final double wordsHeight;
  final bool readable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                animation: pages,
                // The drawing trails the swipe a little.
                builder: (context, child) {
                  final page = pages.hasClients && pages.position.haveDimensions
                      ? pages.page!
                      : 0.0;
                  return Transform.translate(
                    offset: Offset((page - index) * 56, 0),
                    child: child,
                  );
                },
                child: ExcludeSemantics(
                  excluding: !readable,
                  // Painted once and moved, not redrawn on every frame.
                  child: RepaintBoundary(child: FittedBox(child: art)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: _titleGap),
            Text(body, textAlign: TextAlign.center, style: introBody(theme)),
          ],
        ),
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({
    required this.index,
    required this.slides,
    required this.onDot,
    required this.reduceMotion,
  });

  final int index;
  final int slides;
  final ValueChanged<int> onDot;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(welcomeControllerProvider);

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
                        // As close as under the goals, wide enough to hit.
                        width: i == index ? 36 : 24,
                        height: 48,
                        child: Center(
                          child: AnimatedContainer(
                            duration: reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 200),
                            width: i == index ? 24 : 8,
                            height: 8,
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
          if (state.hasError)
            Semantics(
              identifier: SemanticsIds.welcomeErrorText,
              child: Text(
                demoMessage(l10n, state.error!),
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          Semantics(
            identifier: SemanticsIds.welcomeStartButton,
            child: FilledButton(
              onPressed: () => context.go('/setup/income'),
              child: Text(l10n.welcomeStart),
            ),
          ),
          Semantics(
            identifier: SemanticsIds.welcomeTryDemoButton,
            child: FilledButton(
              // A second way in, quieter than Get started.
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.surface,
                foregroundColor: theme.colorScheme.onSurface,
              ),
              onPressed: state.isLoading
                  ? null
                  : () async {
                      final controller = ref.read(
                        welcomeControllerProvider.notifier,
                      );
                      if (await showDemoNoticeSheet(context)) {
                        // What was filled in before is not part of this one.
                        ref.read(setupControllerProvider.notifier).drop();
                        controller.startDemo();
                      }
                    },
              child: Text(l10n.welcomeTryDemo),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.welcomeHaveAccount, style: introBody(theme)),
              Semantics(
                identifier: SemanticsIds.welcomeLoginButton,
                child: TextButton(
                  onPressed: () {
                    ref.read(setupControllerProvider.notifier).drop();
                    context.push('/login');
                  },
                  child: Text(l10n.login),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
