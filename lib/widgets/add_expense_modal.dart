// lib/widgets/add_expense_modal.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/expense_model.dart';
import '../repositories/expense_controller.dart';
import '../core/utils/currency_formatter.dart';

class AddExpenseModal extends StatefulWidget {
  const AddExpenseModal({super.key});

  @override
  State<AddExpenseModal> createState() => _AddExpenseModalState();
}

class _AddExpenseModalState extends State<AddExpenseModal> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedCategory = 'Geral';

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Geral', 'icon': Icons.account_balance_wallet_outlined},
    {'name': 'Alimentação', 'icon': Icons.restaurant_outlined},
    {'name': 'Transporte', 'icon': Icons.directions_car_filled_outlined},
    {'name': 'Lazer', 'icon': Icons.sports_esports_outlined},
    {'name': 'Educação', 'icon': Icons.school_outlined},
  ];

  void _submitData() {
    final title = _titleController.text;
    String cleanedAmount = _amountController.text
        .replaceAll('R\$', '')
        .replaceAll('.', '')
        .replaceAll(',', '.')
        .trim();

    final amount = double.tryParse(cleanedAmount) ?? 0.0;

    if (title.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, preencha todos os campos corretamente.'),
          backgroundColor: Color(0xFFCC0000),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final newExpense = ExpenseModel(
      title: title,
      amount: amount,
      date: DateTime.now(),
      category: _selectedCategory,
    );

    context.read<ExpenseController>().addExpense(newExpense);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? const Color(0xFF1F2937)
        : const Color(0xFFE8E8EC);
    const santanderRed = Color(0xFFCC0000);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        padding: EdgeInsets.only(
          top: 20,
          left: 24,
          right: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 32,
        ),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF030712) : Colors.white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'O que você gastou?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 24),

            _buildFieldLabel('Descrição do gasto'),
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 16),
              decoration: _inputDecoration(
                'Ex: Supermercado',
                borderColor,
                santanderRed,
              ),
            ),
            const SizedBox(height: 20),

            _buildFieldLabel('Valor total'),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: santanderRed,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                CurrencyInputFormatter(),
              ],
              decoration: _inputDecoration(
                'R\$ 0,00',
                borderColor,
                santanderRed,
              ),
            ),
            const SizedBox(height: 20),

            _buildFieldLabel('Categoria'),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              icon: const Icon(Icons.expand_more_rounded),
              dropdownColor: isDark ? const Color(0xFF111827) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 15,
              ),
              decoration: _inputDecoration('', borderColor, santanderRed),
              items: _categories.map((cat) {
                return DropdownMenuItem(
                  value: cat['name'] as String,
                  child: Row(
                    children: [
                      Icon(
                        cat['icon'] as IconData,
                        size: 20,
                        color: santanderRed,
                      ),
                      const SizedBox(width: 12),
                      Text(cat['name'] as String),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val!),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: santanderRed,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _submitData,
                child: const Text(
                  'Confirmar lançamento',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    Color borderColor,
    Color focusColor,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
      filled: true,
      fillColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: focusColor, width: 2),
      ),
    );
  }
}
