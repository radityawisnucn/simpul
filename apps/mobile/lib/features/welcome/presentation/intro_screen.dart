import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'intro_art.dart';
import 'intro_seen.dart';

const _playDuration = Duration(milliseconds: 1400);

/// Four slides before Welcome, shown once per device (ADR-0023).
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen>
    with TickerProviderStateMixin {
  final _pages = PageController();
  // One clock per slide; a drawing plays the first time its slide shows.
  late final _plays = List.generate(
    4,
    (_) => AnimationController(vsync: this, duration: _playDuration),
  );
  var _index = 0;
  var _started = false;
  var _leaving = false;

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduceMotion) {
      for (final play in _plays) {
        play.value = 1;
      }
    } else if (!_started) {
      _started = true;
      _plays[0].forward();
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

  void _onPage(int i) {
    setState(() => _index = i);
    if (_plays[i].value == 0) _plays[i].forward();
  }

  void _next() {
    if (_index == _plays.length - 1) {
      _finish();
      return;
    }
    if (_reduceMotion) {
      _pages.jumpToPage(_index + 1);
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _finish() async {
    if (_leaving) return;
    _leaving = true;
    await ref.read(introSeenProvider.notifier).markSeen();
    if (mounted) context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // The last slide's facts exist only in its drawing, so it stays readable.
    final slides = [
      (
        IntroCardsArt(t: _plays[0]),
        l10n.introCardsTitle,
        l10n.introCardsBody,
        true,
      ),
      (
        IntroBudgetsArt(t: _plays[1]),
        l10n.introBudgetsTitle,
        l10n.introBudgetsBody,
        true,
      ),
      (
        IntroRecordArt(t: _plays[2]),
        l10n.introRecordTitle,
        l10n.introRecordBody,
        true,
      ),
      (
        IntroBankArt(t: _plays[3]),
        l10n.introBankTitle,
        l10n.introBankBody,
        false,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Semantics(
                      identifier: SemanticsIds.introSkipButton,
                      child: TextButton(
                        onPressed: _finish,
                        child: Text(l10n.introSkip),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: _onPage,
                    children: [
                      for (final (i, (art, title, body, decorative))
                          in slides.indexed)
                        LayoutBuilder(
                          builder: (context, box) => SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: box.maxHeight - 16,
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(
                                    height: math.max(240, box.maxHeight * 0.55),
                                    child: AnimatedBuilder(
                                      animation: _pages,
                                      // The drawing trails the swipe a little.
                                      builder: (context, child) {
                                        final page =
                                            _pages.hasClients &&
                                                _pages.position.haveDimensions
                                            ? _pages.page!
                                            : _index.toDouble();
                                        return Transform.translate(
                                          offset: Offset((page - i) * 56, 0),
                                          child: child,
                                        );
                                      },
                                      child: ExcludeSemantics(
                                        excluding: decorative,
                                        child: FittedBox(child: art),
                                      ),
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Semantics(
                                        header: true,
                                        child: Text(
                                          title,
                                          style: theme.textTheme.headlineMedium,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        body,
                                        style: theme.textTheme.bodyLarge!
                                            .copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Semantics(
                  label: l10n.introPageOf(_index + 1, slides.length),
                  liveRegion: true,
                  excludeSemantics: true,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8,
                    children: [
                      for (var i = 0; i < slides.length; i++)
                        AnimatedContainer(
                          duration: _reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 200),
                          width: i == _index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: i == _index
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline,
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: Semantics(
                      identifier: SemanticsIds.introNextButton,
                      child: FilledButton(
                        onPressed: _next,
                        child: Text(l10n.introNext),
                      ),
                    ),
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
