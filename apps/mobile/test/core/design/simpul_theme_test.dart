import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';

void main() {
  test('light theme uses light tokens', () {
    final t = simpulTheme(Brightness.light);
    expect(t.brightness, Brightness.light);
    expect(t.colorScheme.primary, const Color(0xFF3020F2));
    expect(t.scaffoldBackgroundColor, const Color(0xFFF6F6F6));
    expect(t.colorScheme.error, const Color(0xFFC2362F));
  });

  test('dark theme uses dark tokens', () {
    final t = simpulTheme(Brightness.dark);
    expect(t.brightness, Brightness.dark);
    expect(t.colorScheme.primary, const Color(0xFFA9A3FF));
    expect(t.scaffoldBackgroundColor, const Color(0xFF0A0B12));
    expect(t.colorScheme.onSurface, const Color(0xFFF6F6F6));
  });

  test('SimpulColors extension carries money tokens and 8 Amplop colors', () {
    final c = simpulTheme(Brightness.dark).extension<SimpulColors>()!;
    expect(c.tokens.amountIn, const Color(0xFF4CC38A));
    expect(c.amplop, hasLength(8));
  });

  test('filled buttons are 52 tall with radius 16 (DESIGN.md 7)', () {
    final style = simpulTheme(Brightness.light).filledButtonTheme.style!;
    expect(style.minimumSize!.resolve({})!.height, 52);
    final shape = style.shape!.resolve({})! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(16));
  });

  test('outlined buttons share height and use the outline color', () {
    final style = simpulTheme(Brightness.light).outlinedButtonTheme.style!;
    expect(style.minimumSize!.resolve({})!.height, 52);
    expect(style.side!.resolve({})!.color, const Color(0xFF8A8A94));
  });

  test('text theme maps HIG roles', () {
    final tt = simpulTheme(Brightness.light).textTheme;
    expect(tt.bodyLarge!.fontSize, 17);
    expect(tt.headlineMedium!.fontSize, 32);
    expect(tt.bodyLarge!.color, const Color(0xFF0A0B12));
  });
}
