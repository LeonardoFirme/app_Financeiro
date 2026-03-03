// lib/main.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'repositories/expense_controller.dart';
import 'repositories/auth_controller.dart';
import 'repositories/notification_controller.dart';
import 'repositories/summary_controller.dart';
import 'repositories/theme_controller.dart';

import 'views/home/home_view.dart';
import 'views/auth/splash_view.dart';
import 'views/auth/login_view.dart';
import 'views/auth/register_view.dart';
import 'views/profile/profile_view.dart';
import 'views/settings/settings_view.dart';
import 'views/notifications/notification_view.dart';
import 'views/summary/summary_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(
          create: (_) => ExpenseController()..loadExpenses(),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationController()..fetchUnreadCount(),
        ),
        ChangeNotifierProvider(create: (_) => SummaryController()),
        ChangeNotifierProvider(create: (_) => ThemeController()),
      ],
      child: const AppFinance(),
    ),
  );
}

class AppFinance extends StatelessWidget {
  const AppFinance({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<ThemeController>();

    return MaterialApp(
      title: 'v0 Finance',
      debugShowCheckedModeBanner: false,

      themeMode: themeController.themeMode,

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF111827)),
          titleTextStyle: TextStyle(
            color: Color(0xFF1F2937),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        dividerTheme: const DividerThemeData(color: Color(0xFFE5E7EB)),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFCC0000),
          primary: const Color(0xFFCC0000),
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF030712),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF030712),
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFFF9FAFB)),
          titleTextStyle: TextStyle(
            color: Color(0xFFF9FAFB),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        dividerTheme: const DividerThemeData(color: Color(0xFF1F2937)),
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: const Color(0xFFCC0000),
          primary: const Color(0xFFCC0000),
          surface: const Color(0xFF111827),
        ),
      ),

      home: const SplashView(),

      routes: {
        '/login': (context) => const LoginView(),
        '/register': (context) => const RegisterView(),
        '/home': (context) => const HomeView(),
        '/profile': (context) => const ProfileView(),
        '/settings': (context) => const SettingsView(),
        '/notifications': (context) => const NotificationView(),
        '/summary': (context) => const SummaryView(),
      },
    );
  }
}
