import 'dart:math' as math;

import '../models/transaction_model.dart';

/// Pure budget math — no Flutter / UI.
abstract final class BudgetAccounting {
  /// Spendable pool after savings allocation: income − savings goal (floored at 0).
  static double totalSpendBudget(double monthlyIncome, double monthlySavingsGoal) {
    return math.max(0, monthlyIncome - monthlySavingsGoal);
  }

  /// Net outflow: expenses add, income (credits) subtract.
  static double netSpentFromTransactions(List<TransactionModel> transactions) {
    var s = 0.0;
    for (final t in transactions) {
      if (t.isIncome) {
        s -= t.amount;
      } else {
        s += t.amount;
      }
    }
    return s;
  }

  static double remainingSpend(double totalSpendBudget, double netSpent) {
    return math.max(0, totalSpendBudget - netSpent);
  }

  /// 1.0 = full budget left, 0.0 = exhausted (or no budget cap).
  static double remainingFraction(double totalSpendBudget, double remainingSpend) {
    if (totalSpendBudget <= 0) return 0;
    return (remainingSpend / totalSpendBudget).clamp(0.0, 1.0);
  }

  static Map<String, double> expenseTotalsByCategory(List<TransactionModel> transactions) {
    final m = <String, double>{};
    for (final t in transactions) {
      if (t.isIncome) continue;
      m[t.category] = (m[t.category] ?? 0) + t.amount;
    }
    return m;
  }
}
