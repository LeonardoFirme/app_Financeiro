// lib/views/notifications/notification_view.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/app_bottom_navbar.dart';
import '../../repositories/notification_controller.dart';

class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  static const santanderRed = Color(0xFFCC0000);

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NotificationController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? const Color(0xFF1F2937)
        : const Color(0xFFE8E8EC);

    return Scaffold(
      appBar: const AppHeader(title: 'Notificações'),
      drawer: const AppSidebar(),
      bottomNavigationBar: const AppBottomNavbar(),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: controller.getAllNotifications(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 48,
                    color: borderColor,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Nenhuma notificação encontrada',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(
              top: 16,
              left: 16,
              right: 16,
              bottom: 100,
            ),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final item = snapshot.data![index];
              final bool isRead = item['is_read'] == 1;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF111827) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all( 
                    color: isRead
                        ? borderColor
                        : santanderRed.withValues(alpha: 0.5),
                  ),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: isRead ? Colors.grey : santanderRed,
                  ),
                  title: Text(
                    item['title'],
                    style: TextStyle(
                      fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                      fontSize: 14,
                      color: isRead
                          ? (isDark ? Colors.white70 : Colors.black87)
                          : (isDark ? Colors.white : Colors.black),
                    ),
                  ),
                  subtitle: Text(
                    item['message'],
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: !isRead
                      ? const Icon(Icons.circle, size: 8, color: santanderRed)
                      : const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: Colors.grey,
                        ),
                  onTap: () async {
                    await controller.markAsRead(item['id']);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
