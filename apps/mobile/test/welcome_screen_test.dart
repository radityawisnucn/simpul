import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/core/semantics_ids.dart';

void main() {
  testWidgets('welcome shows try demo button and notice in Indonesian', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: SimpulApp(locale: Locale('id'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coba tanpa akun'), findsOneWidget);
    expect(
      find.text(
        'Pencatat keuangan pribadi. Bukan bank. Tidak ada uang yang berpindah.',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsIdentifier(SemanticsIds.welcomeTryDemoButton),
      findsOneWidget,
    );
    expect(
      find.bySemanticsIdentifier(SemanticsIds.welcomeNoticeText),
      findsOneWidget,
    );
  });

  testWidgets('welcome shows English copy for en locale', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: SimpulApp(locale: Locale('en'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Try without an account'), findsOneWidget);
  });

  testWidgets('debug builds link from Welcome to the design gallery', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: SimpulApp(locale: Locale('id'))),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.bySemanticsIdentifier(SemanticsIds.welcomeGalleryButton),
    );
    await tester.pumpAndSettle();
    expect(find.text('Galeri desain'), findsOneWidget);
  });
}
