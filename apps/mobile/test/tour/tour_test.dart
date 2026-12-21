import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/tour/domain/tour.dart';

void main() {
  test('every step shows when there is something to show', () {
    expect(tourStepsFor(hasWallets: true, hasBudgets: true, hasBills: true), [
      TourStep.record,
      TourStep.budgets,
      TourStep.bills,
    ]);
  });

  test('a step with nothing to show is left out (ADR-0018 R4)', () {
    expect(tourStepsFor(hasWallets: true, hasBudgets: true, hasBills: false), [
      TourStep.record,
      TourStep.budgets,
    ]);
    expect(tourStepsFor(hasWallets: true, hasBudgets: false, hasBills: true), [
      TourStep.record,
      TourStep.bills,
    ]);
  });

  test('without a Wallet there is no tour at all', () {
    expect(
      tourStepsFor(hasWallets: false, hasBudgets: true, hasBills: true),
      isEmpty,
    );
  });

  test('targets follow budgets, and only when there is a target', () {
    expect(
      tourStepsFor(
        hasWallets: true,
        hasBudgets: true,
        hasBills: true,
        hasTargets: true,
      ),
      [TourStep.record, TourStep.budgets, TourStep.targets, TourStep.bills],
    );
    expect(
      tourStepsFor(hasWallets: true, hasBudgets: true, hasBills: true),
      isNot(contains(TourStep.targets)),
    );
  });

  test('without a Wallet a target alone gives no tour', () {
    expect(
      tourStepsFor(
        hasWallets: false,
        hasBudgets: true,
        hasBills: false,
        hasTargets: true,
      ),
      isEmpty,
    );
  });
}
