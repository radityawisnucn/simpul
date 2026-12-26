import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs `web/boot.js` against a fake page under node; null when node is absent.
Map<String, Object?>? _run(String language, [String scenario = '']) {
  final r = Process.runSync('node', [
    'test/web/boot_harness.js',
    language,
    scenario,
  ]);
  if (r.exitCode != 0) fail('node failed: ${r.stderr}');
  return jsonDecode(r.stdout as String) as Map<String, Object?>;
}

bool get _hasNode => Process.runSync('which', ['node']).exitCode == 0;

void main() {
  // ADR-0027: Flutter generates no service worker, so the page asks for
  // version.json itself and offers a reload when the build changed.
  group('boot.js update prompt', () {
    test(
      'asks for version.json fresh, and only offers a reload on a new build',
      () {
        final out = _run('id-ID')!;

        expect(out['fetchedAtLoad'], 1);
        expect(out['fetchOptions'], {
          'url': 'version.json',
          'cache': 'no-store',
        });
        expect(out['barWhenSame'], 0);
        expect(out['askedWhileHidden'], 0);
        expect(out['barWhenNew'], 1);
        expect(out['role'], 'status');
        expect(out['text'], ['Versi baru tersedia.', 'Muat ulang']);
        expect(out['hasButton'], isTrue);
        expect(out['reloads'], 1);
        expect(out['barsAfterThird'], 1, reason: 'one bar, not a stack');
        expect(out['bootRemoved'], isTrue);
        // Flutter was early: the splash still gets its 1.7 s.
        expect(out['bootWait'], allOf(greaterThan(1000), lessThan(1701)));
        // The engine downloads at once and starts when the drawing rests.
        expect(out['wasm'], 'canvaskit/canvaskit.wasm');
        expect(out['preloads'], ['main.dart.js']);
        expect(out['startWaits'], isTrue);
        expect(out['alarmCleared'], isTrue);
        expect(out['intervals'], [30 * 60 * 1000]);
      },
      skip: _hasNode ? false : 'node is not installed',
    );

    test(
      'a page opened in a background tab still knows its own build',
      () {
        final out = _run('id-ID', 'hidden-at-load')!;

        expect(out['fetchedAtLoad'], 1);
        expect(out['barAfterBackgroundLoad'], 1);
      },
      skip: _hasNode ? false : 'node is not installed',
    );

    test(
      'an app that does not load says so, once, with a way to try again',
      () {
        final out = _run('id-ID', 'no-engine')!;

        expect(out['barAfterOther'], 0);
        expect(out['bars'], 1);
        expect(out['text'], ['Simpul belum bisa dibuka.', 'Muat ulang']);
        expect(out['barRemoved'], isTrue);
      },
      skip: _hasNode ? false : 'node is not installed',
    );

    test(
      'speaks English when the browser does',
      () {
        final out = _run('en-US')!;

        expect(out['text'], ['New version available.', 'Reload']);
      },
      skip: _hasNode ? false : 'node is not installed',
    );
  });

  test('the host never caches the page or version.json', () {
    final headers = File('web/_headers').readAsStringSync();

    for (final path in ['/', '/index.html', '/version.json']) {
      final stanza = RegExp(
        '^${RegExp.escape(path)}\\n(  .*\\n?)+',
        multiLine: true,
      ).firstMatch(headers);
      expect(stanza, isNotNull, reason: path);
      expect(stanza![0], contains('Cache-Control: no-store'), reason: path);
    }
  });
}
