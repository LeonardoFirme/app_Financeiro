// lib/widgets/search_filter_bar.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/expense_controller.dart';

class SearchFilterBar extends StatelessWidget {
  const SearchFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ExpenseController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categories = [
      'Todas',
      'Geral',
      'Alimentação',
      'Transporte',
      'Lazer',
      'Educação',
    ];

    final borderColor = isDark
        ? const Color(0xFF1F2937)
        : const Color(0xFFE8E8EC);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: (value) => controller.setSearchQuery(value),
            decoration: InputDecoration(
              hintText: 'Buscar despesa...',
              prefixIcon: const Icon(Icons.search, size: 20),
              filled: true,
              fillColor: isDark
                  ? const Color(0xFF111827)
                  : const Color(0xFFF9FAFB),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark ? Colors.white24 : Colors.black26,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = controller.filterCategory == cat;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) => controller.setFilterCategory(cat),
                  selectedColor: isDark
                      ? const Color(0xFFF9FAFB)
                      : const Color(0xFF1F2937),
                  backgroundColor: isDark
                      ? const Color(0xFF111827)
                      : const Color(0xFFF9FAFB),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: isSelected
                        ? (isDark ? Colors.black : Colors.white)
                        : (isDark ? Colors.white70 : Colors.black87),
                  ),
                  side: BorderSide(
                    color: isSelected ? Colors.transparent : borderColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  showCheckmark: false,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
