import 'package:tangrao/data/database.dart';

class FinancialCalculations {
  final List<MyData> transactions;

  FinancialCalculations(this.transactions);

  // ────────── Bank Income ──────────
  double filterBankIncome() {
    double sum = 0;
    for (var element in transactions) {
      if (element.moneyType == 'income' && element.moneyList == 'bank') {
        sum += element.amount.toDouble();
      } else if (element.moneyType == 'transfer' &&
          element.moneyGroup == 'bank') {
        // transfer เข้า bank → เพิ่มยอด bank
        sum += element.amount.toDouble();
      }
    }
    return sum;
  }

  // ────────── Bank Expense ──────────
  double filterBankExpense() {
    double sum = 0;
    for (var element in transactions) {
      if (element.moneyType == 'expense' && element.moneyList == 'bank') {
        sum += element.amount.toDouble();
      } else if (element.moneyType == 'transfer' &&
          element.moneyList == 'bank') {
        // transfer ออกจาก bank → ลดยอด bank
        sum += element.amount.toDouble();
      }
    }
    return sum;
  }

  // ────────── Cash Income ──────────
  double filterCashIncome() {
    double sum = 0;
    for (var element in transactions) {
      if (element.moneyType == 'income' && element.moneyList == 'cash') {
        sum += element.amount.toDouble();
      } else if (element.moneyType == 'transfer' &&
          element.moneyGroup == 'cash') {
        // transfer เข้า cash → เพิ่มยอด cash
        sum += element.amount.toDouble();
      }
    }
    return sum;
  }

  // ────────── Cash Expense ──────────
  double filterCashExpense() {
    double sum = 0;
    for (var element in transactions) {
      if (element.moneyType == 'expense' && element.moneyList == 'cash') {
        sum += element.amount.toDouble();
      } else if (element.moneyType == 'transfer' &&
          element.moneyList == 'cash') {
        // transfer ออกจาก cash → ลดยอด cash
        sum += element.amount.toDouble();
      }
    }
    return sum;
  }

  // ────────── Group Income ──────────
  double groupIncome(String group) {
    return transactions
        .where((e) => e.moneyGroup == group && e.moneyType == 'income')
        .fold(
          0.0,
          (previousValue, element) => previousValue + element.amount.toDouble(),
        );
  }

  // ────────── Group Expense ──────────
  double groupExpense(String group) {
    return transactions
        .where((e) => e.moneyGroup == group && e.moneyType == 'expense')
        .fold(
          0.0,
          (previousValue, element) => previousValue + element.amount.toDouble(),
        );
  }

  // ────────── Income Group Total ──────────
  double incomeGroupTotal() {
    return transactions
        .where((e) => e.moneyType == 'income' && e.moneyGroup.isNotEmpty)
        .fold(0.0, (sum, e) => sum + e.amount.toDouble());
  }

  // ────────── Expense Group Total ──────────
  double expenseGroupTotal() {
    return transactions
        .where((e) => e.moneyType == 'expense' && e.moneyGroup.isNotEmpty)
        .fold(0.0, (sum, e) => sum + e.amount.toDouble());
  }

  // ────────── Bank Total ──────────
  double sumBank() {
    return filterBankIncome() - filterBankExpense();
  }

  // ────────── Cash Total ──────────
  double sumCash() {
    return filterCashIncome() - filterCashExpense();
  }

  // ────────── Income Total ──────────
  double income() {
    double sum = 0;
    for (var element in transactions) {
      if (element.moneyType == 'income') {
        sum += element.amount.toDouble();
      }
    }
    return sum;
  }

  // ────────── Expense Total ──────────
  double expense() {
    return filterBankExpense() + filterCashExpense();
  }

  // ────────── Total Balance ──────────
  double sumAll() {
    return sumBank() + sumCash();
  }

  // ────────── Group Balance ──────────
  double sumGroup(String group) {
    double base = groupIncome(group) - groupExpense(group);

    // transfer out
    double transferOut = transactions
        .where((e) => e.moneyType == 'transfer' && e.moneyList == group)
        .fold(0.0, (sum, e) => sum + e.amount.toDouble());

    // transfer in
    double transferIn = transactions
        .where((e) => e.moneyType == 'transfer' && e.moneyGroup == group)
        .fold(0.0, (sum, e) => sum + e.amount.toDouble());

    return base - transferOut + transferIn;
  }

  // ────────── Group Total ──────────
  double sumGroupAll() {
    return incomeGroupTotal() - expenseGroupTotal();
  }

  // ────────── Gap ──────────
  double gap() {
    return sumAll() - sumGroupAll();
  }

  // ────────── Group Percentage ──────────
  double calculateGroupPercentage(String group) {
    double groupTotal = sumGroupAll().toDouble();
    if (groupTotal <= 0) return 0.0;
    double groupAmount = sumGroup(group).toDouble();
    return (groupAmount / groupTotal) * 100.0;
  }

  // ────────── Unallocated Percentage ──────────
  double calculateUnallocatedPercentage() {
    double groupTotal = sumGroupAll().toDouble();
    if (groupTotal <= 0) return 0.0;
    double unallocated = gap().toDouble();
    return (unallocated / groupTotal) * 100.0;
  }

  // ────────── Group Count ──────────
  int groupCount(String group) {
    return transactions.where((e) => e.moneyGroup == group).length;
  }

  // ────────── Unallocated Amount ──────────
  double unallocatedAmount() {
    double base = transactions
        .where(
          (e) =>
              e.moneyGroup.isEmpty &&
              (e.moneyType == 'income' || e.moneyType == 'expense'),
        )
        .fold(
          0.0,
          (sum, e) =>
              sum + (e.moneyType == 'income' ? e.amount : -e.amount).toDouble(),
        );

    // transfer out CashBox → down
    double transferOut = transactions
        .where((e) => e.moneyType == 'transfer' && e.moneyList == 'CashBox')
        .fold(0.0, (sum, e) => sum + e.amount.toDouble());

    // transfer in CashBox → add
    double transferIn = transactions
        .where((e) => e.moneyType == 'transfer' && e.moneyGroup == 'CashBox')
        .fold(0.0, (sum, e) => sum + e.amount.toDouble());

    return base - transferOut + transferIn;
  }

  // ========== Monthly Calculations ==========

  // ────────── Monthly Income for Date ──────────
  double monthlyIncomeForDate(int year, int month) {
    return transactions
        .where(
          (e) =>
              e.moneyType == 'income' &&
              e.date != null &&
              e.date!.isNotEmpty &&
              _isMonthYear(e.date!, year, month),
        )
        .fold(0.0, (sum, e) => sum + e.amount.toDouble());
  }

  // ────────── Monthly Expense for Date ──────────
  double monthlyExpenseForDate(int year, int month) {
    return transactions
        .where(
          (e) =>
              e.moneyType == 'expense' &&
              e.date != null &&
              e.date!.isNotEmpty &&
              _isMonthYear(e.date!, year, month),
        )
        .fold(0.0, (sum, e) => sum + e.amount.toDouble());
  }

  // ────────── Monthly Net for Date ──────────
  double monthlyNetForDate(int year, int month) {
    return monthlyIncomeForDate(year, month) -
        monthlyExpenseForDate(year, month);
  }

  // ────────── Monthly Net Change Percentage ──────────
  /// Net (income - expense) of the current month compared to the previous
  /// month, in percent. Returns null when there is no previous-month net to
  /// compare against.
  double? monthlyNetChangePercentage() {
    final now = DateTime.now();
    final currentNet = monthlyNetForDate(now.year, now.month);
    final previousMonth = DateTime(now.year, now.month - 1, 1);
    final previousNet = monthlyNetForDate(previousMonth.year, previousMonth.month);
    if (previousNet == 0) return null;
    return ((currentNet - previousNet) / previousNet.abs()) * 100.0;
  }

  // ========== Helper Functions ==========

  // ────────── Is Month Year ──────────
  bool _isMonthYear(String dateStr, int year, int month) {
    try {
      List<String> parts = dateStr.split('-');
      if (parts.length != 3) return false;
      int dateYear = int.parse(parts[0]);
      int dateMonth = int.parse(parts[1]);
      return dateYear == year && dateMonth == month;
    } catch (e) {
      return false;
    }
  }
}

// ────────── Remaining Days in Month ──────────
int remainingDaysInMonth([DateTime? date]) {
  final now = date ?? DateTime.now();
  final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
  return daysInMonth - now.day + 1;
}

// ────────── Daily Spending Limit ──────────
/// Maximum amount that can still be spent today while staying within
/// [amount] spread evenly across the rest of the month.
double dailySpendingLimit(double amount, [DateTime? date]) {
  if (amount <= 0) return 0;
  return amount / remainingDaysInMonth(date);
}
