import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/wealth/domain/asset.dart';
import 'package:simpul/features/wealth/presentation/wealth_controller.dart';

class _User extends Notifier<String> {
  @override
  String build() => 'me';

  void become(String id) => state = id;
}

final _user = NotifierProvider<_User, String>(_User.new);

class _Page extends ConsumerStatefulWidget {
  const _Page();

  @override
  ConsumerState<_Page> createState() => _PageState();
}

class _PageState extends ConsumerState<_Page> with KeepsSummary {
  @override
  Widget build(BuildContext context) => Text(
    '${watchSummary().value?.currency}',
    textDirection: TextDirection.ltr,
  );
}

void main() {
  testWidgets('the last summary stays for the next currency, not for the next '
      'user', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionUserProvider.overrideWith((ref) => ref.watch(_user)),
          shownCurrencyProvider.overrideWith(
            (ref) => ref.watch(displayCurrencyProvider) ?? 'IDR',
          ),
          // Only rupiah ever arrives.
          wealthSummaryProvider.overrideWith(
            (ref, currency) async => currency == 'IDR'
                ? const WealthSummary(
                    currency: 'IDR',
                    accountsMinor: 1,
                    investmentsMinor: 0,
                    debtsMinor: 0,
                    netMinor: 1,
                  )
                : await Completer<WealthSummary>().future,
          ),
        ],
        child: const _Page(),
      ),
    );
    await tester.pump();
    expect(find.text('IDR'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(_Page)),
    );
    container.read(displayCurrencyProvider.notifier).pick('USD');
    await tester.pump();
    expect(find.text('IDR'), findsOneWidget);
    container.read(_user.notifier).become('someone else');
    await tester.pump();
    expect(find.text('null'), findsOneWidget);
  });

  testWidgets(
    'a value the provider itself kept is not shown to the next user',
    (tester) async {
      var gate = Completer<void>()..complete();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionUserProvider.overrideWith((ref) => ref.watch(_user)),
            shownCurrencyProvider.overrideWithValue('IDR'),
            // As the real one: it loads again for the next user and keeps the
            // last value meanwhile.
            wealthSummaryProvider.overrideWith((ref, currency) async {
              ref.watch(_user);
              await gate.future;
              return const WealthSummary(
                currency: 'IDR',
                accountsMinor: 1,
                investmentsMinor: 0,
                debtsMinor: 0,
                netMinor: 1,
              );
            }),
          ],
          child: const _Page(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('IDR'), findsOneWidget);
      gate = Completer();
      ProviderScope.containerOf(
        tester.element(find.byType(_Page)),
      ).read(_user.notifier).become('someone else');
      await tester.pump();
      expect(find.text('null'), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('IDR'), findsOneWidget);
    },
  );
}
