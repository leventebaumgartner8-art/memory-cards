import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'utils/notification_service.dart';
import 'utils/theme_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  await loadThemeMode();
  runApp(const MemoryCardsApp());
}

class MemoryCardsApp extends StatelessWidget {
  const MemoryCardsApp({super.key});

  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color accentColor = Color(0xFF263238);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, themeMode, child) {
        return MaterialApp(
          title: 'Memory Cards',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: accentColor,
              primary: accentColor,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            scaffoldBackgroundColor: backgroundColor,
            cardTheme: const CardThemeData(
              elevation: 2,
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            appBarTheme: const AppBarTheme(
              centerTitle: false,
              elevation: 0,
              backgroundColor: backgroundColor,
              foregroundColor: accentColor,
              surfaceTintColor: Colors.transparent,
              titleTextStyle: TextStyle(
                color: accentColor,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: accentColor,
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
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}