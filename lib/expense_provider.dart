
import 'package:flutter/material.dart';
import 'expense_model.dart'; // 🛑 يجب أن يكون هكذا
import 'api_service.dart';           // ✅ مسار مباشر



class ExpenseProvider extends ChangeNotifier {
  List<Expense> _expenses = [];
  bool _isLoading = false;
  bool isDarkMode = false;
  final ApiService _apiService = ApiService(); 

  List<String> availableCategories = [
    'Food', 
    'Transport', 
    'Bills', 
    'Entertainment', 
    'Other'
  ];

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;

  void toggleTheme(bool value) {
    isDarkMode = value;
    notifyListeners();
  }

  // 1. جلب المصاريف
  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners(); 
    try {
      _expenses = await _apiService.fetchExpenses();
    } catch (e) {
      // ✅ debugPrint يعمل الآن
      debugPrint("Error loading expenses: $e"); 
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. إضافة مصروف
  Future<void> addExpense(String title, double amount, String category) async {
    final newExp = Expense(
      title: title,
      amount: amount,
      category: category,
      date: DateTime.now(),
    );
    try {
      await _apiService.createExpense(newExp);
      await loadExpenses(); 
    } catch (e) {
      debugPrint("Error adding expense: $e");
      rethrow; 
    }
  }

  // 3. حذف مصروف
  Future<void> deleteExpense(String id) async { 
    try {
      await _apiService.deleteExpense(id);
      _expenses.removeWhere((e) => e.id == id); 
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting expense: $e");
    }
  }

  // 4. إجمالي اليوم
  double get todayTotal {
    final now = DateTime.now();
    return _expenses
        .where((e) => 
            e.date.day == now.day && 
            e.date.month == now.month && 
            e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  // 5. الفئات المستخدمة للفلترة
  List<String> get usedCategories => 
      _expenses.map((e) => e.category).toSet().toList();

  // 6. إجمالي المصاريف حسب الفئة (للإحصائيات)
  Map<String, double> totalsByCategory() {
    Map<String, double> totals = {};
    for (var expense in _expenses) {
      if (totals.containsKey(expense.category)) {
        totals[expense.category] = totals[expense.category]! + expense.amount;
      } else {
        totals[expense.category] = expense.amount;
      }
    }
    return totals;
  }
}