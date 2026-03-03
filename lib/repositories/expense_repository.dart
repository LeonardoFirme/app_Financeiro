// lib/repositories/expense_repository.dart

import '../../models/expense_model.dart';
import '../core/database/database_helper.dart';

class ExpenseRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<void> create(ExpenseModel expense) async {
    final db = await dbHelper.database;
    await db.insert('expenses', {
      'title': expense.title,
      'amount': expense.amount,
      'date': expense.date.toIso8601String(),
      'category': expense.category,
    });
  }

  Future<List<ExpenseModel>> readAll() async {
    final db = await dbHelper.database;
    final result = await db.query('expenses', orderBy: 'date DESC');

    return result.map((json) => ExpenseModel(
      id: json['id'] as int,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      category: json['category'] as String,
    )).toList();
  }

  Future<double> getTotalExpenses() async {
    final db = await dbHelper.database;
    final result = await db.rawQuery('SELECT SUM(amount) as total FROM expenses');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<void> delete(int id) async {
    final db = await dbHelper.database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}