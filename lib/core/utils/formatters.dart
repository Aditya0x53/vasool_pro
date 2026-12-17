import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String format(num amount) => _formatter.format(amount);

  static String formatDecimal(num amount) {
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    ).format(amount);
  }
}

class DateFormatter {
  DateFormatter._();

  static final DateFormat _display = DateFormat('dd MMM yyyy');
  static final DateFormat _displayWithTime = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _iso = DateFormat('yyyy-MM-dd');
  static final DateFormat _timeOnly = DateFormat('hh:mm a');

  static String display(DateTime date) => _display.format(date);
  static String displayWithTime(DateTime date) => _displayWithTime.format(date);
  static String iso(DateTime date) => _iso.format(date);
  static String formatTime(DateTime date) => _timeOnly.format(date);
  static DateTime parseIso(String value) => _iso.parse(value);
}

class LoanCalculator {
  LoanCalculator._();

  /// Total Repayment = Loan Amount × (1 + interestRate/100)
  static double totalRepayment(double principal, double interestRate) {
    return principal * (1 + interestRate / 100);
  }

  static double interestAmount(double principal, double interestRate) {
    return totalRepayment(principal, interestRate) - principal;
  }

  static double weeklyInstallment(
    double principal,
    double interestRate,
    int weeks,
  ) {
    if (weeks <= 0) return 0;
    return totalRepayment(principal, interestRate) / weeks;
  }

  static List<InstallmentSchedule> generateSchedule({
    required double principal,
    required double interestRate,
    required int weeks,
    required DateTime startDate,
  }) {
    final weekly = weeklyInstallment(principal, interestRate, weeks);
    return List.generate(weeks, (index) {
      return InstallmentSchedule(
        weekNumber: index + 1,
        dueDate: startDate.add(Duration(days: 7 * (index + 1))),
        amount: weekly,
      );
    });
  }
}

class InstallmentSchedule {
  const InstallmentSchedule({
    required this.weekNumber,
    required this.dueDate,
    required this.amount,
  });

  final int weekNumber;
  final DateTime dueDate;
  final double amount;
}
