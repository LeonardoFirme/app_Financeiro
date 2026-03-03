// lib/widgets/app_header.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/auth_controller.dart';
import '../repositories/notification_controller.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const AppHeader({super.key, required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final notificationController = context.watch<NotificationController>();
    final user = authController.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      toolbarHeight: 70,
      centerTitle: false,
      title: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/profile'),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFCC0000), width: 2),
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF1F2937),
                backgroundImage: (user != null && user['avatar'] != null)
                    ? FileImage(File(user['avatar']))
                    : null,
                child: (user == null || user['avatar'] == null)
                    ? const Icon(Icons.person, size: 20, color: Colors.white)
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Olá, ${user?['name']?.split(' ')[0] ?? 'Usuário'}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              const Text(
                'App Financeiro',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded, size: 26),
              onPressed: () => Navigator.pushNamed(context, '/notifications'),
            ),
            if (notificationController.unreadCount > 0)
              Positioned(
                right: 12,
                top: 18,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCC0000),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? const Color(0xFF030712) : Colors.white,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
