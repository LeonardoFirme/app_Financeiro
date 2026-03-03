// lib/repositories/notification_controller.dart

import 'dart:async';
import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';

class NotificationController extends ChangeNotifier {
  int _unreadCount = 0;
  Timer? _timer;

  int get unreadCount => _unreadCount;

  NotificationController() {
    _startPolling();
  }

  void _startPolling() {
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      fetchUnreadCount();
    });
  }

  Future<void> fetchUnreadCount() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM notifications WHERE is_read = 0',
      );

      int count = result.first['count'] as int;

      if (_unreadCount != count) {
        _unreadCount = count;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Erro ao buscar notificações: $e");
    }
  }

  Future<List<Map<String, dynamic>>> getAllNotifications() async {
    final db = await DatabaseHelper.instance.database;
    return await db.query('notifications', orderBy: 'created_at DESC');
  }

  Future<void> markAsRead(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
    await fetchUnreadCount();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
