// lib/repositories/auth_controller.dart

import 'package:flutter/material.dart';
import 'auth_repository.dart';

class AuthController extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();
  bool _isLoading = false;
  Map<String, dynamic>? _currentUser;

  bool get isLoading => _isLoading;
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<void> checkAuthStatus() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    notifyListeners();
  }

  Future<bool> register(String name, String email, String password) async {
    if (name.isEmpty || email.isEmpty || password.isEmpty) return false;
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.registerUser(name, email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await _repository.loginUser(email, password);
      if (user != null) {
        _currentUser = Map<String, dynamic>.from(user);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? email,
    String? avatarPath,
  }) async {
    if (_currentUser == null) return false;
    _isLoading = true;
    notifyListeners();
    try {
      final updatedName = name ?? _currentUser!['name'];
      final updatedEmail = email ?? _currentUser!['email'];
      final updatedAvatar = avatarPath ?? _currentUser!['avatar'];

      await _repository.updateUser(
        _currentUser!['id'],
        updatedName,
        updatedEmail,
        avatar: updatedAvatar,
      );

      _currentUser = {
        ..._currentUser!,
        'name': updatedName,
        'email': updatedEmail,
        'avatar': updatedAvatar,
      };

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> changePassword(String currentPwd, String newPwd) async {
    if (_currentUser == null) throw Exception('Sessão inválida');

    if (_currentUser!['password'].toString() != currentPwd) {
      throw Exception('A senha atual está incorreta');
    }

    _isLoading = true;
    notifyListeners();
    try {
      await _repository.updatePassword(_currentUser!['id'], newPwd);
      _currentUser = {..._currentUser!, 'password': newPwd};
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteAccount() async {
    if (_currentUser == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.deleteUserAndData(_currentUser!['id']);
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
