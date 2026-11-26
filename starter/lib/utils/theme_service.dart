import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppearanceSettings {
  final bool darkMode;
  final Color accent;
  final Color background;
  final Color card;
  final Map<String, Color> tagColors;

  const AppearanceSettings({
    required this.darkMode,
    required this.accent,
    required this.background,
    required this.card,
    required this.tagColors,
  });

  static const Map<String, Color> defaultTagColors = {
    'Travel': Colors.blue,
    'Food': Colors.orange,
    'Erasmus': Colors.purple,
    'Ideas': Colors.green,
    'Culture': Colors.red,
    'Other': Colors.grey,
  };

  static const AppearanceSettings defaults = AppearanceSettings(
    darkMode: false,
    accent: Color(0xFF263238),
    background: Color(0xFFF5F5F5),
    card: Color(0xFFFFFFFF),
    tagColors: defaultTagColors,
  );

  Color tagColor(String tag) => tagColors[tag] ?? Colors.grey;

  AppearanceSettings copyWith({
    bool? darkMode,
    Color? accent,
    Color? background,
    Color? card,
    Map<String, Color>? tagColors,
  }) {
    return AppearanceSettings(
      darkMode: darkMode ?? this.darkMode,
      accent: accent ?? this.accent,
      background: background ?? this.background,
      card: card ?? this.card,
      tagColors: tagColors ?? this.tagColors,
    );
  }
}

final ValueNotifier<AppearanceSettings> appearanceNotifier =
ValueNotifier(AppearanceSettings.defaults);

const _darkModeKey = 'dark_mode';
const _accentKey = 'color_accent';
const _backgroundKey = 'color_background';
const _cardKey = 'color_card';
const _tagKeyPrefix = 'color_tag_';

Future<void> loadAppearance() async {
  final prefs = await SharedPreferences.getInstance();
  const defaults = AppearanceSettings.defaults;

  Color read(String key, Color fallback) {
    final value = prefs.getInt(key);
    return value == null ? fallback : Color(value);
  }

  final tagColors = <String, Color>{};
  defaults.tagColors.forEach((tag, color) {
    tagColors[tag] = read('$_tagKeyPrefix$tag', color);
  });

  appearanceNotifier.value = AppearanceSettings(
    darkMode: prefs.getBool(_darkModeKey) ?? false,
    accent: read(_accentKey, defaults.accent),
    background: read(_backgroundKey, defaults.background),
    card: read(_cardKey, defaults.card),
    tagColors: tagColors,
  );
}

Future<void> updateAppearance(AppearanceSettings settings) async {
  appearanceNotifier.value = settings;

  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_darkModeKey, settings.darkMode);
  await prefs.setInt(_accentKey, settings.accent.toARGB32());
  await prefs.setInt(_backgroundKey, settings.background.toARGB32());
  await prefs.setInt(_cardKey, settings.card.toARGB32());
  for (final tag in settings.tagColors.entries) {
    await prefs.setInt('$_tagKeyPrefix${tag.key}', tag.value.toARGB32());
  }
}