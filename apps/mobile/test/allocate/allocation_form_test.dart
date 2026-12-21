import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/allocate/domain/allocation.dart';
import 'package:simpul/features/allocate/domain/allocation_form.dart';

void main() {
  const free = 2450000;

  test('total and left follow the lines', () {
    final form = const AllocationForm(
      freeMinor: free,
    ).set('e1', 1800000).set('e2', 600000);

    expect(form.totalMinor, 2400000);
    expect(form.leftMinor, 50000);
    expect(form.error, isNull);
    expect(form.canSave, isTrue);
    expect(form.lines, const [
      BudgetShare(budgetId: 'e1', amountMinor: 1800000),
      BudgetShare(budgetId: 'e2', amountMinor: 600000),
    ]);
  });

  test('zero or null removes a line', () {
    final form = const AllocationForm(
      freeMinor: free,
    ).set('e1', 5).set('e2', 7);

    expect(form.set('e1', 0).lines.map((l) => l.budgetId), ['e2']);
    expect(form.set('e2', null).lines.map((l) => l.budgetId), ['e1']);
  });

  test('a total above Free Funds is over and cannot save', () {
    final form = const AllocationForm(freeMinor: free).set('e1', free + 1);

    expect(form.leftMinor, -1);
    expect(form.error, AllocationError.over);
    expect(form.canSave, isFalse);
  });

  test('a total equal to Free Funds can save', () {
    final form = const AllocationForm(freeMinor: free).set('e1', free);

    expect(form.leftMinor, 0);
    expect(form.canSave, isTrue);
  });

  test('31 lines is tooMany even when the total fits', () {
    var form = const AllocationForm(freeMinor: 1000);
    for (var i = 0; i < 31; i++) {
      form = form.set('e$i', 1);
    }

    expect(form.error, AllocationError.tooMany);
    expect(form.canSave, isFalse);
  });

  test('30 lines can save', () {
    var form = const AllocationForm(freeMinor: 1000);
    for (var i = 0; i < 30; i++) {
      form = form.set('e$i', 1);
    }

    expect(form.error, isNull);
    expect(form.canSave, isTrue);
  });

  test('nothing filled cannot save', () {
    const form = AllocationForm(freeMinor: free);

    expect(form.canSave, isFalse);
    expect(form.error, isNull);
  });

  test('replace swaps every line', () {
    final form = const AllocationForm(freeMinor: free).set('e1', 100).replace(
      const [BudgetShare(budgetId: 'e2', amountMinor: 200)],
    );

    expect(form.lines, const [BudgetShare(budgetId: 'e2', amountMinor: 200)]);
  });

  test('lines and requestKey do not depend on the order typed', () {
    final a = const AllocationForm(freeMinor: free).set('e2', 7).set('e1', 5);
    final b = const AllocationForm(freeMinor: free).set('e1', 5).set('e2', 7);

    expect(a.lines, b.lines);
    expect(a.lines.map((l) => l.budgetId), ['e1', 'e2']);
    expect(a.requestKey('p1'), b.requestKey('p1'));
    expect(a.requestKey('p1'), isNot(a.requestKey('p2')));
    expect(a.requestKey('p1'), isNot(a.set('e1', 6).requestKey('p1')));
  });

  test('an invalid line blocks saving until it is set again', () {
    final form = const AllocationForm(
      freeMinor: free,
    ).set('e1', 5).markInvalid('e2');

    expect(form.error, AllocationError.invalid);
    expect(form.canSave, isFalse);
    expect(form.lines.map((l) => l.budgetId), ['e1']);
    expect(form.set('e2', 7).error, isNull);
    expect(form.set('e2', null).canSave, isTrue);
  });
}
