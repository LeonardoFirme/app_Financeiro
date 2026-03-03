// lib/widgets/category_chart.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense_model.dart';

class CategoryChart extends StatelessWidget {
  final List<ExpenseModel> expenses;
  final double total;

  const CategoryChart({super.key, required this.expenses, required this.total});

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty || total == 0) return const SizedBox();

    final format = NumberFormat.simpleCurrency(locale: 'pt_BR');
    final Map<String, double> groupedData = {};
    for (var exp in expenses) {
      groupedData[exp.category] = (groupedData[exp.category] ?? 0) + exp.amount;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? const Color(0xFF1F2937)
        : const Color(0xFFE8E8EC);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Gastos por Categoria',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              Icon(
                Icons.pie_chart_outline_rounded,
                size: 18,
                color: Colors.grey[400],
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...groupedData.entries.map((entry) {
            final percentage = entry.value / total;
            final style = ExpenseModel.getCategoryStyle(entry.key);

            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              // CORREÇÃO: Padrão .withValues para opacidade do fundo do ícone
                              color: (style['color'] as Color).withValues(
                                alpha: 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              style['icon'] as IconData,
                              size: 14,
                              color: style['color'] as Color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            entry.key,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            format.format(entry.value),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${(percentage * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: percentage,
                      minHeight: 8,
                      backgroundColor: isDark
                          ? const Color(0xFF1F2937)
                          : const Color(0xFFF3F4F6),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        style['color'] as Color,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
