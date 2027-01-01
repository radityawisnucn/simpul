import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/budgets/domain/target_form.dart';

final _today = DateTime(2026, 12, 22);

TargetForm _form({
  String name = 'Liburan',
  int? target = 8000000,
  DateTime? date,
  String? account = 'a1',
  int? amount = 100000,
}) => TargetForm(
  name: name,
  targetMinor: target,
  targetDate: date ?? DateTime(2027, 6, 30),
  accountKey: account,
  amountMinor: amount,
);

Set<TargetError> _check(
  TargetForm form, {
  int free = 200000,
  Set<String> taken = const {},
}) => form.validate(today: _today, freeFundsMinor: free, takenNames: taken);

void main() {
  test('a complete form has no error', () {
    expect(_check(_form()), isEmpty);
  });

  test('the name is 1 to 40 characters once trimmed', () {
    expect(_check(_form(name: '   ')), {TargetError.name});
    expect(_check(_form(name: 'x' * 41)), {TargetError.name});
    expect(_check(_form(name: 'x' * 40)), isEmpty);
  });

  test('a name in use is taken, whatever its case', () {
    expect(_check(_form(name: ' liburan '), taken: {'Liburan'}), {
      TargetError.nameTaken,
    });
  });

  test('the target is 1 to 999999999999', () {
    expect(_check(_form(target: null)), {TargetError.target});
    expect(_check(_form(target: 0)), {TargetError.target});
    expect(_check(_form(target: 1000000000000)), {TargetError.target});
    expect(_check(_form(target: 999999999999)), isEmpty);
  });

  test('the date is after today', () {
    expect(_check(_form(date: _today)), {TargetError.date});
    expect(_check(_form(date: DateTime(2026, 12, 21))), {TargetError.date});
    expect(_check(_form(date: DateTime(2026, 12, 23))), isEmpty);
    expect(
      const TargetForm(
        name: 'x',
        targetMinor: 1,
        targetDate: null,
        accountKey: 'a1',
        amountMinor: 1,
      ).validate(today: _today, freeFundsMinor: 1, takenNames: {}),
      {TargetError.date},
    );
  });

  test('the first amount is optional and at most Free Funds (R2)', () {
    expect(_check(_form(amount: null)), {TargetError.amount});
    expect(_check(_form(amount: 0)), isEmpty);
    expect(_check(_form(amount: 200001)), {TargetError.over});
    expect(_check(_form(amount: 200000)), isEmpty);
  });

  test('without an account there is nothing to take from', () {
    expect(_check(_form(account: null)), {TargetError.account});
    expect(_check(_form(account: null, amount: 0)), isEmpty);
  });

  test('the request is the same value while the form is', () {
    expect(_form().request, _form().request);
    expect(_form().request, isNot(_form(amount: 5).request));
  });
}
