import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/tokens.g.dart';

import '../../../tool/gen_tokens.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, t, amplop) in [
    ('light', simpulLight, simpulAmplopLight),
    ('dark', simpulDark, simpulAmplopDark),
  ]) {
    group('$name contrast', () {
      final text = {
        'onPrimary/primary': (t.onPrimary, t.primary),
        'onPrimaryContainer/primaryContainer': (
          t.onPrimaryContainer,
          t.primaryContainer,
        ),
        'onOverspentContainer/overspentContainer': (
          t.onOverspentContainer,
          t.overspentContainer,
        ),
        'onWarningContainer/warningContainer': (
          t.onWarningContainer,
          t.warningContainer,
        ),
        'onAccent/accent': (t.onAccent, t.accent),
        'onHero/hero': (t.onHero, t.hero),
        'accent/hero': (t.accent, t.hero),
        'onHeroAction/heroAction': (t.onHeroAction, t.heroAction),
        'onNavBar/navBar': (t.onNavBar, t.navBar),
        'accent/navBar': (t.accent, t.navBar),
        'onPrimaryContainer/primaryContainer (stat tile)': (
          t.onPrimaryContainer,
          t.primaryContainer,
        ),
        for (final (bgName, bg) in [
          ('background', t.background),
          ('surface', t.surface),
        ]) ...{
          'primary/$bgName': (t.primary, bg),
          'textPrimary/$bgName': (t.textPrimary, bg),
          'textSecondary/$bgName': (t.textSecondary, bg),
          'amountIn/$bgName': (t.amountIn, bg),
          'overspent/$bgName': (t.overspent, bg),
          'warning/$bgName': (t.warning, bg),
        },
        'textPrimary/surfaceContainer': (t.textPrimary, t.surfaceContainer),
        'textSecondary/surfaceContainer': (t.textSecondary, t.surfaceContainer),
      };
      text.forEach((pair, c) {
        test('$pair >= 4.5', () {
          expect(contrast(c.$1, c.$2), greaterThanOrEqualTo(4.5));
        });
      });

      test('outline >= 3 on background and surface', () {
        expect(contrast(t.outline, t.background), greaterThanOrEqualTo(3));
        expect(contrast(t.outline, t.surface), greaterThanOrEqualTo(3));
      });

      test('8 Amplop colors, initials >= 4.5, fill vs surface >= 3', () {
        expect(amplop, hasLength(8));
        for (final fill in amplop) {
          expect(contrast(t.onAmplop, fill), greaterThanOrEqualTo(4.5));
          expect(contrast(fill, t.surface), greaterThanOrEqualTo(3));
        }
      });
    });
  }

  test('five-color palette (D-60): indigo, yellow accent, ink, paper', () {
    expect(simpulLight.primary, const Color(0xFF3020F2));
    expect(simpulLight.accent, const Color(0xFFFAFF01));
    expect(simpulLight.textPrimary, const Color(0xFF0A0B12));
    expect(simpulLight.background, const Color(0xFFF6F6F6));
    expect(simpulDark.hero, const Color(0xFF3020F2));
  });

  test('yellow never sits on a light surface: accent vs surface < 1.5', () {
    // Documents the rule in DESIGN.md: accent is for indigo or ink only.
    expect(contrast(simpulLight.accent, simpulLight.surface), lessThan(1.5));
  });

  test('money styles use tabular figures', () {
    for (final s in [
      SimpulType.moneyHero,
      SimpulType.moneyLarge,
      SimpulType.moneyRow,
    ]) {
      expect(s.fontFeatures, contains(const FontFeature.tabularFigures()));
    }
  });

  test('body follows HIG: 17 pt, Plus Jakarta Sans', () {
    expect(SimpulType.body.fontSize, 17);
    expect(SimpulType.body.fontFamily, 'Plus Jakarta Sans');
  });

  test('tokens.g.dart matches docs/design/tokens.json (run make generate)', () {
    final json =
        jsonDecode(File('../../docs/design/tokens.json').readAsStringSync())
            as Map<String, dynamic>;
    final tmp = File('${Directory.systemTemp.createTempSync().path}/t.dart')
      ..writeAsStringSync(renderTokens(json));
    final fmt = Process.runSync('dart', ['format', tmp.path]);
    expect(fmt.exitCode, 0, reason: '${fmt.stderr}');
    expect(
      tmp.readAsStringSync(),
      File('lib/core/design/tokens.g.dart').readAsStringSync(),
    );
  });
}
