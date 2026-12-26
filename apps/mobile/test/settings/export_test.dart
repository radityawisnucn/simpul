import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/file_sharer.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/export/data/export_repository.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

class _Export implements ExportRepository {
  Object? error;
  var calls = 0;

  @override
  Future<ExportFile> journalsCsv() async {
    calls++;
    if (error != null) throw error!;
    return ExportFile('simpul-journals-2026-12-22.csv', utf8.encode('a,b\n'));
  }
}

class _Sharer implements FileSharer {
  final shared = <(String, Uint8List, String)>[];
  ShareOutcome outcome = ShareOutcome.shared;

  @override
  Future<ShareOutcome> shareFile({
    required String name,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    shared.add((name, bytes, mimeType));
    return outcome;
  }
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

Future<(_Export, _Sharer)> _settings(
  WidgetTester tester, {
  bool sample = false,
}) async {
  final export = _Export();
  final sharer = _Sharer();
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    money: FakeMoneyRepository(serverView),
    overrides: [
      exportRepositoryProvider.overrideWithValue(export),
      fileSharerProvider.overrideWithValue(sharer),
    ],
  );
  if (sample) {
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();
  }
  await _tap(tester, SemanticsIds.homeAvatarButton);
  await _tap(tester, SemanticsIds.spaceMoreButton);
  await _tap(tester, SemanticsIds.moreSettingsButton);
  return (export, sharer);
}

void main() {
  testWidgets('Export CSV hands the file to the share sheet', (tester) async {
    final (export, sharer) = await _settings(tester);
    await _tap(tester, SemanticsIds.settingsExportButton);

    expect(export.calls, 1);
    expect(sharer.shared, hasLength(1));
    expect(sharer.shared.single.$1, 'simpul-journals-2026-12-22.csv');
    expect(utf8.decode(sharer.shared.single.$2), 'a,b\n');
    expect(sharer.shared.single.$3, 'text/csv');
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsNothing);
  });

  testWidgets('a failed export says so and can be tried again', (tester) async {
    final (export, sharer) = await _settings(tester);
    export.error = DioException(requestOptions: RequestOptions());
    await _tap(tester, SemanticsIds.settingsExportButton);

    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);
    expect(sharer.shared, isEmpty);

    export.error = null;
    await _tap(tester, SemanticsIds.settingsExportButton);

    expect(sharer.shared, hasLength(1));
  });

  testWidgets('an export on a rate limit says how long to wait', (
    tester,
  ) async {
    final (export, _) = await _settings(tester);
    export.error = problemError(429, 'RATE_LIMITED', retryAfter: '30');
    await _tap(tester, SemanticsIds.settingsExportButton);

    expect(
      find.text('Terlalu banyak percobaan. Coba lagi dalam 30 detik.'),
      findsOneWidget,
    );
  });

  testWidgets('a demo on sample data has nothing to export', (tester) async {
    await _settings(tester, sample: true);

    expect(byId(SemanticsIds.settingsExportButton), findsNothing);
  });
}
