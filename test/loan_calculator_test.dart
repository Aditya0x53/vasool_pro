import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_pro/core/utils/formatters.dart';

void main() {
  group('LoanCalculator', () {
    test('calculates 1000 loan at 25% for 10 weeks', () {
      expect(LoanCalculator.totalRepayment(1000, 25), 1250);
      expect(LoanCalculator.weeklyInstallment(1000, 25, 10), 125);
    });

    test('calculates 2000 loan at 25% for 10 weeks', () {
      expect(LoanCalculator.totalRepayment(2000, 25), 2500);
      expect(LoanCalculator.weeklyInstallment(2000, 25, 10), 250);
    });

    test('generates 10 week schedule', () {
      final schedule = LoanCalculator.generateSchedule(
        principal: 1000,
        interestRate: 25,
        weeks: 10,
        startDate: DateTime(2026, 1, 1),
      );
      expect(schedule.length, 10);
      expect(schedule.first.weekNumber, 1);
      expect(schedule.last.weekNumber, 10);
    });
  });
}
