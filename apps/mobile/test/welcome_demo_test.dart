import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/welcome/data/demo_repository.dart';

class _FakeDemoRepository implements DemoRepository {
  _FakeDemoRepository(this._result);

  final Future<String> Function() _result;

  @override
  Future<String> startDemo() => _result();
}

Future<void> _pump(WidgetTester tester, DemoRepository repo) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [demoRepositoryProvider.overrideWithValue(repo)],
      child: const SimpulApp(locale: Locale('id')),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('demo button shows demo name', (tester) async {
    await _pump(tester, _FakeDemoRepository(() async => 'Demo'));

    await tester.tap(
      find.bySemanticsIdentifier(SemanticsIds.welcomeTryDemoButton),
    );
    await tester.pumpAndSettle();

    final name = find.bySemanticsIdentifier(SemanticsIds.welcomeDemoNameText);
    expect(name, findsOneWidget);
    expect(
      find.descendant(of: name, matching: find.text('Demo')),
      findsOneWidget,
    );
  });

  testWidgets('demo button shows error when API fails', (tester) async {
    await _pump(
      tester,
      _FakeDemoRepository(
        () async => throw DioException.connectionError(
          requestOptions: RequestOptions(path: '/auth/demo'),
          reason: 'refused',
        ),
      ),
    );

    await tester.tap(
      find.bySemanticsIdentifier(SemanticsIds.welcomeTryDemoButton),
    );
    await tester.pumpAndSettle();

    final error = find.bySemanticsIdentifier(SemanticsIds.welcomeErrorText);
    expect(error, findsOneWidget);
    expect(
      find.descendant(
        of: error,
        matching: find.text('Gagal terhubung ke server. Coba lagi.'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(
      button.onPressed,
      isNotNull,
      reason: 'button must not stay disabled after an error',
    );
  });
}
