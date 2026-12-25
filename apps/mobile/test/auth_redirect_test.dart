import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/auth_redirect.dart';
import 'package:simpul_api/simpul_api.dart';

import 'support/fake_auth_repository.dart';

void main() {
  final me = fakeMe();
  final rows = <(String, AsyncValue<Me?>, String, String?)>[
    ('loading goes to the splash', const AsyncLoading(), '/home', '/'),
    ('loading stays on the splash', const AsyncLoading(), '/', null),
    (
      'signed out off the public set',
      const AsyncData(null),
      '/home',
      '/welcome',
    ),
    ('signed out on the splash', const AsyncData(null), '/', '/welcome'),
    ('signed out on login', const AsyncData(null), '/login', null),
    ('signed out on register', const AsyncData(null), '/register', null),
    (
      'signed out on forgot password',
      const AsyncData(null),
      '/forgot-password',
      null,
    ),
    (
      'signed in on forgot password',
      AsyncData(me),
      '/forgot-password',
      '/home',
    ),
    ('signed in on welcome', AsyncData(me), '/welcome', '/home'),
    ('signed in on login', AsyncData(me), '/login', '/home'),
    ('signed in on the splash', AsyncData(me), '/', '/home'),
    ('signed in on home', AsyncData(me), '/home', null),
    (
      'restore error counts as signed out',
      AsyncError<Me?>(Exception('offline'), StackTrace.empty),
      '/home',
      '/welcome',
    ),
  ];

  for (final (name, session, location, want) in rows) {
    test(name, () {
      expect(authRedirect(session: session, location: location), want);
    });
  }

  test('a user who is not onboarded is kept in setup', () {
    final session = AsyncData(fakeMe(isOnboarded: false));
    for (final location in ['/', '/home', '/welcome', '/login']) {
      expect(
        authRedirect(session: session, location: location),
        '/setup/income',
      );
    }
    expect(authRedirect(session: session, location: '/setup/wallets'), isNull);
    expect(
      authRedirect(session: AsyncData(fakeMe()), location: '/setup/wallets'),
      '/home',
    );
  });

  test('an onboarded user restarting on the done screen goes Home', () {
    expect(
      authRedirect(session: AsyncData(fakeMe()), location: '/setup/done'),
      '/home',
    );
  });

  test('a new demo user starts at the data choice', () {
    final demo = AsyncData(fakeMe(isDemo: true, isOnboarded: false));
    for (final location in ['/', '/home', '/welcome']) {
      expect(authRedirect(session: demo, location: location), '/setup/start');
    }
    expect(authRedirect(session: demo, location: '/setup/start'), isNull);
    expect(authRedirect(session: demo, location: '/setup/income'), isNull);
    expect(
      authRedirect(
        session: AsyncData(fakeMe(isOnboarded: false)),
        location: '/setup/start',
      ),
      '/setup/income',
    );
  });

  test('setup is open before signing in, except its two ends', () {
    const out = AsyncData<Me?>(null);
    for (final open in ['income', 'wallets', 'review', 'keep']) {
      expect(authRedirect(session: out, location: '/setup/$open'), isNull);
    }
    for (final closed in ['start', 'done']) {
      expect(
        authRedirect(session: out, location: '/setup/$closed'),
        '/welcome',
      );
    }
  });

  test('signing in to keep a draft leads to the review', () {
    final session = AsyncData(fakeMe(isOnboarded: false));
    // The router reports the page under a sheet, not the sheet.
    for (final location in ['/setup/keep', '/welcome', '/login']) {
      expect(
        authRedirect(session: session, location: location, keeping: true),
        '/setup/review',
      );
    }
    expect(
      authRedirect(session: session, location: '/setup/wallets', keeping: true),
      isNull,
    );
    expect(
      authRedirect(
        session: AsyncData(fakeMe()),
        location: '/setup/keep',
        keeping: true,
      ),
      '/home',
    );
  });
}
