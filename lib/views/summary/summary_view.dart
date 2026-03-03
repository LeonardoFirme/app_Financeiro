// lib/views/summary/summary_view.dart

import 'package:app_finance/widgets/app_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../repositories/expense_controller.dart';
import '../../repositories/summary_controller.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_bottom_navbar.dart';
import '../../widgets/category_chart.dart';

class SummaryView extends StatefulWidget {
  const SummaryView({super.key});

  @override
  State<SummaryView> createState() => _SummaryViewState();
}

class _SummaryViewState extends State<SummaryView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final expenses = context.read<ExpenseController>().expenses;
      context.read<SummaryController>().setInitialData(expenses);
    });
  }

  @override
  Widget build(BuildContext context) {
    final summaryController = context.watch<SummaryController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? const Color(0xFF1F2937)
        : const Color(0xFFE8E8EC);
    const santanderRed = Color(0xFFCC0000);

    return Scaffold(
      appBar: const AppHeader(title: 'Resumo Detalhado'),
      drawer: const AppSidebar(),
      bottomNavigationBar: const AppBottomNavbar(),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          _buildFilterBar(
            context,
            summaryController,
            isDark,
            borderColor,
            santanderRed,
          ),
          CategoryChart(
            expenses: summaryController.filteredExpenses,
            total: summaryController.totalAmount,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'TRANSAÇÕES FILTRADAS (${summaryController.filteredExpenses.length})',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 1.1,
              ),
            ),
          ),
          _buildDetailedList(
            summaryController,
            isDark,
            borderColor,
            santanderRed,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(
    BuildContext context,
    SummaryController controller,
    bool isDark,
    Color borderColor,
    Color red,
  ) {
    final dateDisplay = controller.selectedDateRange == null
        ? 'Todo o período'
        : '${DateFormat('dd/MM').format(controller.selectedDateRange!.start)} - ${DateFormat('dd/MM').format(controller.selectedDateRange!.end)}';

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () async {
                final range = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  builder: (context, child) => Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.light(
                        primary: red,
                        onPrimary: Colors.white,
                      ),
                    ),
                    child: child!,
                  ),
                );
                controller.updateDateRange(range);
              },
              child: Row(
                children: [
                  Icon(Icons.calendar_month_outlined, size: 18, color: red),
                  const SizedBox(width: 8),
                  Text(
                    dateDisplay,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 1,
            height: 20,
            color: borderColor,
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),
          IconButton(
            icon: Icon(Icons.filter_list_rounded, color: red, size: 20),
            onPressed: () => _showCategoryPicker(context, controller, isDark),
          ),
        ],
      ),
    );
  }

  void _showCategoryPicker(
    BuildContext context,
    SummaryController controller,
    bool isDark,
  ) {
    final categories = [
      'Todas',
      'Alimentação',
      'Transporte',
      'Lazer',
      'Educação',
      'Geral',
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF030712) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Filtrar por Categoria',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: categories.map((cat) {
                final isSelected = controller.selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) {
                    controller.updateCategory(cat);
                    Navigator.pop(context);
                  },
                  selectedColor: const Color(0xFFCC0000),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedList(
    SummaryController controller,
    bool isDark,
    Color borderColor,
    Color red,
  ) {
    final currency = NumberFormat.simpleCurrency(locale: 'pt_BR');

    if (controller.filteredExpenses.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text('Nenhum gasto neste filtro.'),
        ),
      );
    }

    return Column(
      children: controller.filteredExpenses.map((exp) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF111827) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('dd').format(exp.date),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  DateFormat('MMM').format(exp.date).toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    color: red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            title: Text(
              exp.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Row(
              children: [
                Icon(Icons.access_time, size: 12, color: Colors.grey[400]),
                const SizedBox(width: 4),
                Text(
                  DateFormat('HH:mm').format(exp.date),
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(width: 12),
                Text(
                  '• ${exp.category}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            trailing: Text(
              currency.format(exp.amount),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: red,
                fontSize: 16,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
