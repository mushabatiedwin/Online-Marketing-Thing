import 'package:flutter/foundation.dart';

class Budget {
  final String categoryId;
  final String categoryName;
  final double limit;
  double spent;

  Budget({
    required this.categoryId,
    required this.categoryName,
    required this.limit,
    this.spent = 0.0,
  });

  double get remaining => limit - spent;
  
  bool get isOverBudget => spent > limit;

  double get percentageUsed => (spent / limit) * 100;
}

class BudgetProvider with ChangeNotifier {
  final Map<String, Budget> _budgets = {};

  Map<String, Budget> get budgets => {..._budgets};

  void setBudget(String categoryId, String categoryName, double limit) {
    _budgets[categoryId] = Budget(
      categoryId: categoryId,
      categoryName: categoryName,
      limit: limit,
    );
    notifyListeners();
  }

  void addExpense(String categoryId, double amount) {
    if (_budgets.containsKey(categoryId)) {
      _budgets[categoryId]!.spent += amount;
      notifyListeners();
    }
  }

  void resetBudget(String categoryId) {
    if (_budgets.containsKey(categoryId)) {
      _budgets[categoryId]!.spent = 0.0;
      notifyListeners();
    }
  }

  bool isOverBudget(String categoryId) {
    if (_budgets.containsKey(categoryId)) {
      return _budgets[categoryId]!.isOverBudget;
    }
    return false;
  }

  double getRemainingBudget(String categoryId) {
    if (_budgets.containsKey(categoryId)) {
      return _budgets[categoryId]!.remaining;
    }
    return 0.0;
  }

  void removeBudget(String categoryId) {
    _budgets.remove(categoryId);
    notifyListeners();
  }
}