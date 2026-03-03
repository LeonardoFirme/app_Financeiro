// lib/models/expense_model.dart

import 'package:flutter/material.dart';

class ExpenseModel {
  final int? id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;

  ExpenseModel({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });

  static Map<String, dynamic> getCategoryStyle(String category) {
    switch (category) {
      case 'Alimentação':
        return {'icon': Icons.restaurant, 'color': Colors.orange[400]};
      case 'Transporte':
        return {'icon': Icons.directions_car, 'color': Colors.blue[400]};
      case 'Lazer':
        return {'icon': Icons.celebration, 'color': Colors.purple[400]};
      case 'Educação':
        return {'icon': Icons.book, 'color': Colors.teal[400]};
      default:
        return {'icon': Icons.payments, 'color': Colors.grey[400]};
    }
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      category: map['category'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'category': category,
    };
  }
}