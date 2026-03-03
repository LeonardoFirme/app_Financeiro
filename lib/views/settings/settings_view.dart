// lib/views/settings/settings_view.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/app_bottom_navbar.dart';
import '../../repositories/auth_controller.dart';
import '../../repositories/expense_controller.dart';
import '../../repositories/theme_controller.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  static const santanderRed = Color(0xFFCC0000);

  void _confirmDeleteAccount(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF030712) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Encerrar Conta',
          style: TextStyle(fontWeight: FontWeight.bold, color: santanderRed),
        ),
        content: const Text(
          'Ao confirmar, seu perfil e todo o histórico financeiro serão apagados permanentemente deste dispositivo.',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Manter conta',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: santanderRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final navigator = Navigator.of(context);
              final expenseRepo = context.read<ExpenseController>();

              await context.read<AuthController>().deleteAccount();

              if (!context.mounted) return;

              expenseRepo.loadExpenses();
              navigator.pushNamedAndRemoveUntil('/login', (route) => false);
            },
            child: const Text('Confirmar Exclusão'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<ThemeController>();
    final isDark = themeController.isDarkMode(context);
    final borderColor = isDark
        ? const Color(0xFF1F2937)
        : const Color(0xFFE8E8EC);

    return Scaffold(
      appBar: const AppHeader(title: 'Configurações'),
      drawer: const AppSidebar(),
      bottomNavigationBar: const AppBottomNavbar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('PREFERÊNCIAS DO APP', isDark),
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111827) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  _buildToggleTile(
                    icon: Icons.dark_mode_outlined,
                    title: 'Modo Escuro',
                    value: isDark,
                    onChanged: (val) => themeController.toggleTheme(val),
                    borderColor: borderColor,
                    isDark: isDark,
                  ),
                  _buildToggleTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Notificações Push',
                    value: themeController.notificationsEnabled,
                    onChanged: (val) =>
                        themeController.toggleNotifications(val),
                    borderColor: null,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader('SEGURANÇA E DADOS', isDark),
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111827) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                leading: const Icon(
                  Icons.delete_forever_outlined,
                  color: santanderRed,
                  size: 24,
                ),
                title: const Text(
                  'Excluir Conta e Dados',
                  style: TextStyle(
                    color: santanderRed,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                subtitle: const Text(
                  'Limpeza definitiva da base local',
                  style: TextStyle(fontSize: 12),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Colors.grey,
                ),
                onTap: () => _confirmDeleteAccount(context, isDark),
              ),
            ),
            const SizedBox(height: 40),
            Center(
              child: Text(
                'v0 Finance v1.0.5 - build_linux_stable',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white24 : Colors.black26,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white38 : Colors.black38,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildToggleTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color? borderColor,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: borderColor != null
            ? Border(bottom: BorderSide(color: borderColor))
            : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Icon(icon, size: 22, color: santanderRed),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        trailing: Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: santanderRed,
          activeThumbColor: Colors.white,
          inactiveTrackColor: isDark ? Colors.white10 : Colors.black12,
        ),
      ),
    );
  }
}
