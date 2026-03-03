// lib/repositories/auth_repository.dart

import '../core/database/database_helper.dart';

class AuthRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> registerUser(String name, String email, String password) async {
    final db = await dbHelper.database;
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (existing.isNotEmpty) throw Exception('Este e-mail já está cadastrado.');

    return await db.insert('users', {
      'name': name,
      'email': email,
      'password': password,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    return maps.isNotEmpty ? maps.first : null;
  }

  Future<int> updateUser(
    int id,
    String name,
    String email, {
    String? avatar,
  }) async {
    final db = await dbHelper.database;
    return await db.update(
      'users',
      {'name': name, 'email': email, 'avatar': avatar},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updatePassword(int id, String newPassword) async {
    final db = await dbHelper.database;
    return await db.update(
      'users',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteUserAndData(int id) async {
    final db = await dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete('expenses');
      await txn.delete('users', where: 'id = ?', whereArgs: [id]);
    });
  }
}
