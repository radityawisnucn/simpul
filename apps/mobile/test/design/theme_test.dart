import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';

void main() {
  test('tokens are the FigCraft export, unchanged', () {
    // Re-export from FigCraft and copy the file again; never edit tokens here.
    expect(
      File('lib/core/design/tokens.dart').readAsStringSync(),
      File('../../docs/design/colors/amethyst_colors.dart').readAsStringSync(),
    );
  });

  test('light and dark use their own primary and the bundled font', () {
    final light = simpulTheme(Brightness.light);
    final dark = simpulTheme(Brightness.dark);

    expect(light.colorScheme.primary, const Color(0xFF4A20D8));
    expect(dark.colorScheme.primary, const Color(0xFF6E4DE0));
    expect(light.scaffoldBackgroundColor, const Color(0xFFF6F6F8));
    expect(light.textTheme.bodyLarge!.fontFamily, 'PlusJakartaSans');
    expect(light.textTheme.headlineMedium!.fontSize, 28);
  });
}
