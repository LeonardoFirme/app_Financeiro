// lib/widgets/app_sidebar.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/auth_controller.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authController = context.read<AuthController>();

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF030712) : Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 60),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet,
                  color: Color(0xFFCC0000),
                  size: 30,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Menu Financeiro',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _buildMenuItem(
            Icons.grid_view_rounded,
            'Início',
            true,
            isDark,
            () => Navigator.pushReplacementNamed(context, '/home'),
          ),
          _buildMenuItem(
            Icons.person_outline_rounded,
            'Perfil',
            false,
            isDark,
            () => Navigator.pushNamed(context, '/profile'),
          ),
          _buildMenuItem(
            Icons.bar_chart_outlined,
            'Resumo Detalhado',
            false,
            isDark,
            () => Navigator.pushNamed(context, '/summary'),
          ),
          _buildMenuItem(
            Icons.notifications_none_outlined,
            'Notificações',
            false,
            isDark,
            () => Navigator.pushNamed(context, '/notifications'),
          ),
          _buildMenuItem(
            Icons.settings_outlined,
            'Ajustes',
            false,
            isDark,
            () => Navigator.pushNamed(context, '/settings'),
          ),
          const Spacer(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
            leading: const Icon(Icons.logout_rounded, color: Colors.grey),
            title: const Text(
              'Sair do App',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
            ),
            onTap: () => authController.logout(),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    bool isActive,
    bool isDark,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Icon(
        icon,
        color: isActive ? const Color(0xFFCC0000) : Colors.grey,
        size: 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
          color: isActive
              ? (isDark ? Colors.white : Colors.black)
              : Colors.grey,
        ),
      ),
      onTap: onTap,
    );
  }
}
