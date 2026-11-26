import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'utils/notification_service.dart';
import 'utils/theme_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  await loadAppearance();
  runApp(const MemoryCardsApp());
}

class MemoryCardsApp extends StatelessWidget {
  const MemoryCardsApp({super.key});

  ThemeData _lightTheme(AppearanceSettings settings) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: settings.accent,
        primary: settings.accent,
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: settings.background,
      cardTheme: CardThemeData(
        color: settings.card,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: settings.background,
        foregroundColor: settings.accent,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: settings.accent,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  ThemeData _darkTheme(AppearanceSettings settings) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: settings.accent,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      cardTheme: const CardThemeData(
        elevation: 2,
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppearanceSettings>(
      valueListenable: appearanceNotifier,
      builder: (context, settings, child) {
        return MaterialApp(
          title: 'Memory Cards',
          debugShowCheckedModeBanner: false,
          themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: _lightTheme(settings),
          darkTheme: _darkTheme(settings),
          home: const HomeScreen(),
        );
      },
    );
  }
}