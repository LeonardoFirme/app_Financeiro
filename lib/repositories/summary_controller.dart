// lib/repositories/summary_controller.dart

import 'package:flutter/material.dart';
import '../models/expense_model.dart';

class SummaryController extends ChangeNotifier {
  List<ExpenseModel> _allExpenses = [];
  List<ExpenseModel> _filteredExpenses = [];

  DateTimeRange? _selectedDateRange;
  String _selectedCategory = 'Todas';

  List<ExpenseModel> get filteredExpenses => _filteredExpenses;
  DateTimeRange? get selectedDateRange => _selectedDateRange;
  String get selectedCategory => _selectedCategory;

  double get totalAmount =>
      _filteredExpenses.fold(0, (sum, item) => sum + item.amount);

  void setInitialData(List<ExpenseModel> expenses) {
    _allExpenses = expenses;
    _applyFilters();
  }

  void updateDateRange(DateTimeRange? range) {
    _selectedDateRange = range;
    _applyFilters();
  }

  void updateCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredExpenses = _allExpenses.where((expense) {
      final matchesCategory =
          _selectedCategory == 'Todas' || expense.category == _selectedCategory;

      bool matchesDate = true;
      if (_selectedDateRange != null) {
        matchesDate =
            expense.date.isAfter(
              _selectedDateRange!.start.subtract(const Duration(seconds: 1)),
            ) &&
            expense.date.isBefore(
              _selectedDateRange!.end.add(const Duration(days: 1)),
            );
      }

      return matchesCategory && matchesDate;
    }).toList();

    // Ordenar por data e hora (mais recentes primeiro)
    _filteredExpenses.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  void clearFilters() {
    _selectedDateRange = null;
    _selectedCategory = 'Todas';
    _applyFilters();
  }
}
