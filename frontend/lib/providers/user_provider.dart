import 'package:flutter/foundation.dart';

import '../domain/budget_accounting.dart';
import '../models/onboarding_data.dart';
import '../models/transaction_model.dart';

/// Global dashboard state: setup values, ledger, budget math, coach nudges.
class UserProvider extends ChangeNotifier {
  double _monthlyIncome = 0;
  double _monthlySavingsGoal = 0;
  String _lifeStage = '';
  List<String> _topCategories = [];
  final List<TransactionModel> _transactions = [];
  bool _signupSession = false;
  String? _pendingCoachBudgetWarning;

  double get monthlyIncome => _monthlyIncome;
  double get monthlySavingsGoal => _monthlySavingsGoal;
  String get lifeStage => _lifeStage;
  List<String> get topCategories => List.unmodifiable(_topCategories);
  bool get signupSession => _signupSession;

  List<TransactionModel> get transactions => List.unmodifiable(_transactions);

  double get totalSpendBudget =>
      BudgetAccounting.totalSpendBudget(_monthlyIncome, _monthlySavingsGoal);

  double get netSpent => BudgetAccounting.netSpentFromTransactions(_transactions);

  double get remainingSpend =>
      BudgetAccounting.remainingSpend(totalSpendBudget, netSpent);

  double get remainingFraction =>
      BudgetAccounting.remainingFraction(totalSpendBudget, remainingSpend);

  /// Spend budget exhausted or overspent (cap is positive).
  bool get isBudgetDepleted => totalSpendBudget > 0 && remainingSpend <= 0;

  /// One-shot warning for the AI Coach when the user first hits 0 remaining.
  String? consumeCoachBudgetWarning() {
    final w = _pendingCoachBudgetWarning;
    _pendingCoachBudgetWarning = null;
    return w;
  }

  /// Last three transactions (most recent first) for API context.
  List<TransactionModel> get lastThreeTransactions {
    if (_transactions.length <= 3) return List<TransactionModel>.from(_transactions);
    return _transactions.sublist(0, 3);
  }

  /// Log In: preserve prior demo-style experience (seed ledger + fixed numbers in provider only).
  void applyLegacyLoginSession() {
    _signupSession = false;
    _lifeStage = '';
    _monthlyIncome = 10000;
    _monthlySavingsGoal = 4000;
    _topCategories = ['Food', 'Travel', 'Misc'];
    _transactions
      ..clear()
      ..addAll(_legacySeedTransactions);
    _pendingCoachBudgetWarning = null;
    notifyListeners();
  }

  /// Before Sign Up → onboarding (avoid stale data).
  void resetForSignupOnboarding() {
    _signupSession = false;
    _lifeStage = '';
    _monthlyIncome = 0;
    _monthlySavingsGoal = 0;
    _topCategories = [];
    _transactions.clear();
    _pendingCoachBudgetWarning = null;
    notifyListeners();
  }

  /// Sign Up finished: real values from setup only — empty ledger, graph starts at 100%.
  void applyFromOnboarding(OnboardingData data) {
    _signupSession = true;
    _lifeStage = data.lifeStage;
    _monthlyIncome = data.monthlyIncome;
    _monthlySavingsGoal = data.monthlySavingsGoal;
    _topCategories = List<String>.from(data.topCategories);
    _transactions.clear();
    _pendingCoachBudgetWarning = null;
    notifyListeners();
  }

  void addTransaction(TransactionModel model) {
    final budget = totalSpendBudget;
    final wasRemaining = remainingSpend;
    _transactions.insert(0, model);
    final nowRemaining = remainingSpend;
    if (budget > 0 && wasRemaining > 0 && nowRemaining <= 0) {
      _pendingCoachBudgetWarning =
          'Your monthly spend budget is exhausted. Pause discretionary spending and review priorities with me here in Coach.';
    }
    notifyListeners();
  }

  void removeTransaction(String id) {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void insertTransactionAt(int index, TransactionModel model) {
    final at = index.clamp(0, _transactions.length);
    _transactions.insert(at, model);
    notifyListeners();
  }

  void clearTransactions() {
    _transactions.clear();
    notifyListeners();
  }

  static final List<TransactionModel> _legacySeedTransactions = [
    TransactionModel(
      id: 'seed-urban',
      title: 'Urban Store',
      category: 'Shopping',
      amount: 1500,
      date: DateTime.now(),
      isIncome: false,
    ),
    TransactionModel(
      id: 'seed-rent',
      title: 'Rent Payment',
      category: 'Housing',
      amount: 3000,
      date: DateTime.now().subtract(const Duration(days: 1)),
      isIncome: false,
    ),
  ];
}
