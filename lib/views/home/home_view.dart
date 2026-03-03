// lib/views/home/home_view.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../repositories/expense_controller.dart';
import '../../repositories/auth_controller.dart';
import '../../repositories/notification_controller.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/add_expense_modal.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/app_bottom_navbar.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool _showBalance = false;

  Future<void> _handleRefresh(BuildContext context) async {
    await Future.wait([
      context.read<ExpenseController>().loadExpenses(),
      context.read<NotificationController>().fetchUnreadCount(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final controller = context.watch<ExpenseController>();

    if (!authController.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => Navigator.pushReplacementNamed(context, '/login'),
      );
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final format = NumberFormat.simpleCurrency(locale: 'pt_BR');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? const Color(0xFF1F2937)
        : const Color(0xFFE8E8EC);

    return Scaffold(
      appBar: const AppHeader(title: ''),
      drawer: const AppSidebar(),
      bottomNavigationBar:
          const AppBottomNavbar(),
      body: RefreshIndicator(
        color: const Color(0xFFCC0000),
        onRefresh: () => _handleRefresh(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(
            top: 20,
            bottom: 100,
          ),
          children: [
            controller.isLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: ShimmerLoading(width: double.infinity, height: 120),
                  )
                : _buildSantanderBalance(controller, format),
            const SizedBox(height: 24),
            _buildSectionTitle('Filtrar Período', isDark),
            _buildPeriodFilter(controller, isDark, borderColor),
            const SizedBox(height: 24),
            _buildSectionTitle('Resumo de Gastos', isDark),
            controller.isLoading
                ? _buildShimmerHighlights()
                : _buildHighlights(controller, format, isDark, borderColor),
            const SizedBox(height: 24),
            _buildSectionTitle('Últimas Transações', isDark),
            controller.isLoading
                ? _buildShimmerList()
                : _buildSantanderList(controller, format, isDark, borderColor),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFCC0000),
        elevation: 4,
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const Dialog(child: AddExpenseModal()),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildShimmerHighlights() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.only(left: 16),
    child: Row(
      children: List.generate(
        2,
        (i) => const Padding(
          padding: EdgeInsets.only(right: 12),
          child: ShimmerLoading(width: 160, height: 80),
        ),
      ),
    ),
  );

  Widget _buildShimmerList() => Column(
    children: List.generate(
      4,
      (i) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: ShimmerLoading(width: double.infinity, height: 70),
      ),
    ),
  );

  Widget _buildPeriodFilter(
    ExpenseController controller,
    bool isDark,
    Color borderColor,
  ) {
    final filters = [
      {'label': 'Tudo', 'days': 0},
      {'label': '7 dias', 'days': 7},
      {'label': '30 dias', 'days': 30},
      {'label': '6 meses', 'days': 180},
      {'label': '1 ano', 'days': 365},
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: filters.map((f) {
          final isSelected = controller.daysFilter == f['days'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f['label'] as String),
              selected: isSelected,
              onSelected: (_) => controller.setDaysFilter(f['days'] as int),
              selectedColor: const Color(0xFFCC0000),
              labelStyle: TextStyle(
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black87),
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: isDark ? const Color(0xFF111827) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: isSelected ? Colors.transparent : borderColor,
                ),
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSantanderBalance(
    ExpenseController controller,
    NumberFormat format,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFCC0000),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Saldo em conta',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              IconButton(
                onPressed: () => setState(() => _showBalance = !_showBalance),
                icon: Icon(
                  _showBalance
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          Text(
            _showBalance ? format.format(controller.totalAmount) : '••••••••',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white70 : Colors.black87,
      ),
    ),
  );

  Widget _buildHighlights(
    ExpenseController controller,
    NumberFormat format,
    bool isDark,
    Color borderColor,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 16),
      child: Row(
        children: [
          _buildMiniCard(
            'Média por item',
            format.format(
              controller.expenses.isEmpty
                  ? 0
                  : controller.totalAmount / controller.expenses.length,
            ),
            isDark,
            borderColor,
          ),
          const SizedBox(width: 12),
          _buildMiniCard(
            'Total de itens',
            '${controller.expenses.length}',
            isDark,
            borderColor,
          ),
        ],
      ),
    );
  }

  Widget _buildMiniCard(
    String label,
    String value,
    bool isDark,
    Color borderColor,
  ) => Container(
    width: 160,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF111827) : Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: borderColor),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    ),
  );

  Widget _buildSantanderList(
    ExpenseController controller,
    NumberFormat format,
    bool isDark,
    Color borderColor,
  ) {
    if (controller.expenses.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text(
            "Nenhuma transação registrada.",
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }
    return Column(
      children: controller.expenses
          .map(
            (e) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111827) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: Container(
                  width: 4,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCC0000),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                title: Text(
                  e.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                subtitle: Text(
                  DateFormat('dd/MM/yyyy').format(e.date),
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Text(
                  format.format(e.amount),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFCC0000),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
