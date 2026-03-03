// lib/repositories/expense_controller.dart

import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import 'expense_repository.dart';

class ExpenseController extends ChangeNotifier {
  final ExpenseRepository _repository = ExpenseRepository();

  List<ExpenseModel> _allExpenses = [];
  double _totalAmount = 0.0;
  bool _isLoading = false;
  String _searchQuery = '';
  String _filterCategory = 'Todas';
  int _daysFilter = 0;
  
  bool get isLoading => _isLoading;
  double get totalAmount => _totalAmount;
  String get filterCategory => _filterCategory;
  int get daysFilter => _daysFilter;

  List<ExpenseModel> get expenses {
    final now = DateTime.now();
    return _allExpenses.where((expense) {

      final matchesQuery = expense.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );

      final matchesCategory =
          _filterCategory == 'Todas' || expense.category == _filterCategory;

      bool matchesDate = true;
      if (_daysFilter > 0) {
        final filterDate = now.subtract(Duration(days: _daysFilter));
        matchesDate = expense.date.isAfter(filterDate);
      }

      return matchesQuery && matchesCategory && matchesDate;
    }).toList();
  }

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();

    try {
      _allExpenses = await _repository.readAll();
      _totalAmount = await _repository.getTotalExpenses();
    } catch (e) {
      debugPrint("Erro na operação: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addExpense(ExpenseModel expense) async {
    try {
      await _repository.create(expense);
      await loadExpenses();
    } catch (e) {
      debugPrint("Erro ao adicionar: $e");
    }
  }

  Future<void> deleteExpense(int id) async {
    try {
      await _repository.delete(id);
      await loadExpenses();
    } catch (e) {
      debugPrint("Erro ao deletar: $e");
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterCategory(String category) {
    _filterCategory = category;
    notifyListeners();
  }

  void setDaysFilter(int days) {
    _daysFilter = days;
    notifyListeners();
  }
}
