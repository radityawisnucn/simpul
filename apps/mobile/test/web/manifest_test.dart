import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _manifest() =>
    jsonDecode(File('web/manifest.json').readAsStringSync())
        as Map<String, Object?>;

void main() {
  // TKT-22: what a phone shows when the PWA is added to the home screen.
  test('the manifest names the app and starts on the page colour', () {
    final m = _manifest();

    expect(m['name'], 'Simpul');
    expect(m['short_name'], 'Simpul');
    expect(m['display'], 'standalone');
    expect(m['lang'], 'id');
    expect(m['id'], '.');
    expect(m['scope'], '.');
    expect(m['categories'], contains('finance'));
    // The boot cover of index.html, and the light page colour.
    expect(m['background_color'], '#F6F6F8');
    expect(m['theme_color'], '#F6F6F8');
    expect('${m['description']}', isNot(contains('Flutter')));
  });

  test('every icon the manifest lists exists, maskable ones included', () {
    final icons = (_manifest()['icons']! as List).cast<Map<String, Object?>>();

    expect(
      icons.where((i) => i['purpose'] == 'maskable'),
      isNotEmpty,
      reason: 'Android crops a plain icon into a white tile',
    );
    for (final i in icons) {
      expect(
        File('web/${i['src']}').existsSync(),
        isTrue,
        reason: '${i['src']}',
      );
    }
  });

  test('index.html tells iOS Safari to open it as an app', () {
    final html = File('web/index.html').readAsStringSync();

    expect(html, contains('name="apple-mobile-web-app-capable"'));
    expect(
      html,
      contains('name="apple-mobile-web-app-title" content="Simpul"'),
    );
    expect(html, isNot(contains('A new Flutter project')));
    expect(html, contains('rel="manifest"'));
  });
}
