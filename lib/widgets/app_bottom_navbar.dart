// lib/widgets/app_bottom_navbar.dart

import 'package:flutter/material.dart';

class AppBottomNavbar extends StatelessWidget {
  const AppBottomNavbar({super.key});

  static const santanderRed = Color(0xFFCC0000);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentRoute = ModalRoute.of(context)?.settings.name;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF030712) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE8E8EC),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context,
                icon: Icons.grid_view_rounded,
                label: 'Início',
                isActive: currentRoute == '/home',
                onTap: () => _navigate(context, '/home'),
              ),
              _buildNavItem(
                context,
                icon: Icons.notifications_none_rounded,
                label: 'Avisos',
                isActive: currentRoute == '/notifications',
                onTap: () => _navigate(context, '/notifications'),
              ),
              _buildNavItem(
                context,
                icon: Icons.person_outline_rounded,
                label: 'Perfil',
                isActive: currentRoute == '/profile',
                onTap: () => _navigate(context, '/profile'),
              ),
              _buildNavItem(
                context,
                icon: Icons.bar_chart_outlined,
                label: 'Resumo',
                isActive: currentRoute == '/summary',
                onTap: () => _navigate(context, '/summary'),
              ),
              _buildNavItem(
                context,
                icon: Icons.settings_outlined,
                label: 'Ajustes',
                isActive: currentRoute == '/settings',
                onTap: () => _navigate(context, '/settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigate(BuildContext context, String route) {
    if (ModalRoute.of(context)?.settings.name != route) {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? santanderRed : Colors.grey, size: 26),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive ? santanderRed : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
