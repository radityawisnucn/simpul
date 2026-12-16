import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/setup/domain/institutions.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';

/// Row shape shared by both lists: code|name|TYPE|currency|budgeted.
String _row(String code, String name, String type, String currency, bool b) =>
    '$code|$name|$type|$currency|$b';

List<String> _apiRows() {
  final raw = File('../api/internal/catalog/catalog.json').readAsStringSync();
  return [
    for (final e in jsonDecode(raw) as List<dynamic>)
      _row(
        e['code'] as String,
        e['name'] as String,
        e['type'] as String,
        e['currency'] as String,
        e['budgeted'] as bool,
      ),
  ];
}

List<String> _appRows() => [
  for (final i in institutions)
    _row(
      i.code,
      i.name,
      switch (i.type) {
        WalletType.bank => 'BANK',
        WalletType.ewallet => 'EWALLET',
        WalletType.cash => 'CASH',
      },
      i.currency,
      i.budgeted,
    ),
];

List<String> _duplicates(List<String> codes) {
  final seen = <String>{};
  return {
    for (final c in codes)
      if (!seen.add(c)) c,
  }.toList();
}

String _code(String row) => row.split('|').first;

void main() {
  final api = _apiRows();
  final app = _appRows();

  test('no institution code is duplicated on either side', () {
    expect(
      _duplicates(api.map(_code).toList()),
      isEmpty,
      reason: 'duplicate codes in apps/api/internal/catalog/catalog.json',
    );
    expect(
      _duplicates(app.map(_code).toList()),
      isEmpty,
      reason: 'duplicate codes in institutions.dart',
    );
  });

  test('the institution list matches the API catalog, in order', () {
    final apiCodes = api.map(_code).toList();
    final appCodes = app.map(_code).toList();
    final onlyApi = apiCodes.where((c) => !appCodes.contains(c)).toList();
    final onlyApp = appCodes.where((c) => !apiCodes.contains(c)).toList();
    final differing = [
      for (var i = 0; i < api.length && i < app.length; i++)
        if (api[i] != app[i])
          '${_code(api[i])} (api ${api[i]} / app ${app[i]})',
    ];
    expect(
      [...onlyApi, ...onlyApp, ...differing],
      isEmpty,
      reason:
          'only in the API catalog: $onlyApi; only in institutions.dart: '
          '$onlyApp; differing or out of order: $differing',
    );
    expect(app.length, api.length);
  });
}
