// lib/views/profile/profile_view.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/app_bottom_navbar.dart';
import '../../repositories/auth_controller.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  static const santanderRed = Color(0xFFCC0000);

  Future<void> _pickAvatar(BuildContext context) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null && result.files.single.path != null && context.mounted) {
      await context.read<AuthController>().updateProfile(
        avatarPath: result.files.single.path,
      );
    }
  }

  void _showEditModal(
    BuildContext context,
    Map<String, dynamic> user,
    bool isDark,
    Color borderColor,
  ) {
    final nameController = TextEditingController(text: user['name']);
    final emailController = TextEditingController(text: user['email']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF030712) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        title: const Text(
          'Dados Pessoais',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: SizedBox(
          width: 450,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: _inputStyle('Nome Completo', borderColor),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: _inputStyle('E-mail de Acesso', borderColor),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: santanderRed,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final success = await context
                  .read<AuthController>()
                  .updateProfile(
                    name: nameController.text,
                    email: emailController.text,
                  );
              if (success && context.mounted) Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _showPasswordModal(
    BuildContext context,
    bool isDark,
    Color borderColor,
  ) {
    final currentPwd = TextEditingController();
    final newPwd = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF030712) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        title: const Text(
          'Segurança',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: SizedBox(
          width: 450,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPwd,
                obscureText: true,
                decoration: _inputStyle('Senha Atual', borderColor),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: newPwd,
                obscureText: true,
                decoration: _inputStyle('Nova Senha', borderColor),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: santanderRed,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              try {
                await context.read<AuthController>().changePassword(
                  currentPwd.text,
                  newPwd.text,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Senha atualizada!'),
                      backgroundColor: Color(0xFF10B981),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                      backgroundColor: santanderRed,
                    ),
                  );
                }
              }
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  static InputDecoration _inputStyle(String label, Color borderColor) =>
      InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: santanderRed, width: 2),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final user = authController.currentUser!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? const Color(0xFF1F2937)
        : const Color(0xFFE8E8EC);

    return Scaffold(
      appBar: const AppHeader(title: 'Meu Perfil'),
      drawer: const AppSidebar(),
      bottomNavigationBar: const AppBottomNavbar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: 100,
        ),
        child: Column(
          children: [
            Center(
              child: GestureDetector(
                onTap: () => _pickAvatar(context),
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 130,
                      height: 130,
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: santanderRed,
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF030712)
                                : Colors.white,
                            width: 4,
                          ),
                          color: isDark
                              ? const Color(0xFF111827)
                              : const Color(0xFFF3F4F6),
                          image: user['avatar'] != null
                              ? DecorationImage(
                                  image: FileImage(File(user['avatar'])),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: user['avatar'] == null
                            ? Icon(
                                Icons.person_rounded,
                                color: isDark
                                    ? Colors.white24
                                    : Colors.grey[400],
                                size: 60,
                              )
                            : null,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 20,
                        color: santanderRed,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              user['name'] ?? 'Usuário',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 40),
            _buildSectionHeader('INFORMAÇÕES DA CONTA', isDark),
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111827) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  _buildProfileTile(
                    Icons.person_outline_rounded,
                    'Nome',
                    user['name'] ?? '',
                    borderColor,
                    onTap: () =>
                        _showEditModal(context, user, isDark, borderColor),
                  ),
                  _buildProfileTile(
                    Icons.alternate_email_rounded,
                    'E-mail',
                    user['email'] ?? '',
                    borderColor,
                    onTap: () =>
                        _showEditModal(context, user, isDark, borderColor),
                  ),
                  _buildProfileTile(
                    Icons.lock_open_rounded,
                    'Senha',
                    '••••••••',
                    null,
                    onTap: () =>
                        _showPasswordModal(context, isDark, borderColor),
                  ),
                ],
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
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white38 : Colors.black38,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildProfileTile(
    IconData icon,
    String label,
    String value,
    Color? borderColor, {
    VoidCallback? onTap,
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
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}
