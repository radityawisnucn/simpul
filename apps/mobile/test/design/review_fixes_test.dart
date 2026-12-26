import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/core/design/knot_art.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

double _contrast(Color a, Color b) {
  final high = a.computeLuminance() + 0.05;
  final low = b.computeLuminance() + 0.05;
  return high > low ? high / low : low / high;
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

Future<void> _openCodeStep(WidgetTester tester) async {
  await pumpApp(tester, FakeAuthRepository());
  await _tap(tester, SemanticsIds.welcomeLoginButton);
  await _tap(tester, SemanticsIds.loginForgotPasswordButton);
  await enter(tester, SemanticsIds.forgotPasswordEmailInput, 'a@example.com');
  await _tap(tester, SemanticsIds.forgotPasswordSendButton);
}

TextEditingController _code(WidgetTester tester) => tester
    .widget<TextField>(
      find.descendant(
        of: byId(SemanticsIds.forgotPasswordCodeInput),
        matching: find.byType(TextField),
      ),
    )
    .controller!;

void main() {
  test('dark text buttons pass WCAG AA on background and cards', () {
    final theme = simpulTheme(Brightness.dark);
    final color = theme.textButtonTheme.style!.foregroundColor!.resolve({})!;

    expect(
      _contrast(color, theme.scaffoldBackgroundColor),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(color, theme.colorScheme.surface),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('a focused or failing input has a visible outline', () {
    for (final brightness in Brightness.values) {
      final theme = simpulTheme(brightness);
      final inputs = theme.inputDecorationTheme;
      final focused = inputs.focusedBorder! as OutlineInputBorder;
      final error = inputs.errorBorder! as OutlineInputBorder;

      expect(focused.borderSide.color, theme.colorScheme.primary);
      expect(focused.borderSide.width, 2);
      expect(error.borderSide.color, theme.colorScheme.error);
    }
  });

  testWidgets('screen readers hear the field labels', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    await _tap(tester, SemanticsIds.welcomeLoginButton);

    for (final (id, label) in [
      (SemanticsIds.loginEmailInput, 'Email'),
      (SemanticsIds.loginPasswordInput, 'Kata sandi'),
    ]) {
      final field = find.descendant(
        of: byId(id),
        matching: find.byType(EditableText),
      );
      expect(tester.getSemantics(field).label, contains(label));

      // Still named once something is typed.
      await enter(tester, id, 'x');
      await tester.pumpAndSettle();
      expect(tester.getSemantics(field).label, contains(label));
    }
  });

  testWidgets('tapping a code box keeps the caret at the end', (tester) async {
    await _openCodeStep(tester);
    await enter(tester, SemanticsIds.forgotPasswordCodeInput, '123456');
    await tester.pumpAndSettle();

    await tester.tapAt(tester.getCenter(find.byKey(const ValueKey('otpBox1'))));
    await tester.pumpAndSettle();

    expect(_code(tester).selection, const TextSelection.collapsed(offset: 6));
  });

  testWidgets('resending clears the old code', (tester) async {
    await _openCodeStep(tester);
    await enter(tester, SemanticsIds.forgotPasswordCodeInput, '123456');
    await tester.pump(const Duration(seconds: 61));

    await _tap(tester, SemanticsIds.forgotPasswordResendButton);

    expect(_code(tester).text, isEmpty);
  });

  testWidgets('knot labels never cover their dots in English', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(child: KnotArt(t: AlwaysStoppedAnimation(0.5))),
        ),
      ),
    );
    final left = tester.getTopLeft(find.byType(KnotArt)).dx;

    // Left edges of the right-hand dots inside the art.
    expect(tester.getRect(find.text('Pocket')).right - left, lessThan(318));
    expect(tester.getRect(find.text('Assets')).right - left, lessThan(314));
  });
}
