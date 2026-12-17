# Splash motion (SCR-M01)

Goal: the splash plays a short money-tracker intro in the style of the Claude Duet onboarding (line art drawn in stages, one accent dot, staged text reveal), using Simpul's own knot.

Decisions
- Reuse the welcome knot paths (`KnotPaths`): same shape as Welcome, drawn in one ink on the primary colour (Welcome uses four colours on the surface). No new logo (HANDOFF item 6).
- One `AnimationController`, 1.7 s, driven by a `CustomPainter`; text uses `FadeTransition` + `SlideTransition`. No blur: it costs a layer per frame for a 40 px word.
- No looping idle animation: a slow restore leaves the finished knot on screen.
- The router holds the session hand-off until the splash reports that its intro is done (`splashDoneProvider`; with reduce motion the splash reports at once). First version used a wall-clock hold and was skipped on the iPhone simulator; see ADR-0023.
- One frame moves the intro by at most 250 ms, so a stall while the app starts cannot jump it to the end.
- Exit fade skipped: with Navigator pages the old page is not reversed when a redirect replaces it.

Tests first (`test/splash_screen_test.dart`): wordmark hidden until the threads are drawn; reduce motion shows the end frame; the intro stops by itself; one semantics label; a fast restore still lets the intro finish.

Done when: `flutter analyze` and `flutter test` are clean; light and dark frames at 0.3, 0.7, 1.0, 1.3, 1.7 s match the FigCraft keyframes.
