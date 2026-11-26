import 'package:flutter/material.dart';
import '../utils/theme_service.dart';

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  static const List<Color> accentOptions = [
    Color(0xFF263238),
    Color(0xFF1565C0),
    Color(0xFF283593),
    Color(0xFF4527A0),
    Color(0xFF6A1B9A),
    Color(0xFFAD1457),
    Color(0xFFC62828),
    Color(0xFFD84315),
    Color(0xFF2E7D32),
    Color(0xFF00695C),
    Color(0xFF00838F),
    Color(0xFF4E342E),
  ];

  static const List<Color> backgroundOptions = [
    Color(0xFFF5F5F5),
    Color(0xFFFFFFFF),
    Color(0xFFECEFF1),
    Color(0xFFE3F2FD),
    Color(0xFFE8F5E9),
    Color(0xFFFFF8E1),
    Color(0xFFFCE4EC),
    Color(0xFFF3E5F5),
    Color(0xFFE0F2F1),
    Color(0xFFFBE9E7),
    Color(0xFFEFEBE9),
    Color(0xFFE8EAF6),
  ];

  static const List<Color> cardOptions = [
    Color(0xFFFFFFFF),
    Color(0xFFFAFAFA),
    Color(0xFFF5F5F5),
    Color(0xFFFFFDE7),
    Color(0xFFF1F8E9),
    Color(0xFFE3F2FD),
    Color(0xFFFCE4EC),
    Color(0xFFF3E5F5),
    Color(0xFFE0F7FA),
    Color(0xFFFFF3E0),
    Color(0xFFEFEBE9),
    Color(0xFFECEFF1),
  ];

  static const List<Color> tagOptions = [
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.green,
    Colors.red,
    Colors.grey,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
    Colors.amber,
    Colors.brown,
    Colors.cyan,
  ];

  Future<Color?> _pickColor(
      BuildContext context,
      String title,
      List<Color> options,
      Color current,
      ) {
    return showDialog<Color>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 280,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: options.map((color) {
              final isSelected = color.toARGB32() == current.toARGB32();
              return GestureDetector(
                onTap: () => Navigator.pop(ctx, color),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.black : Colors.black26,
                      width: isSelected ? 3 : 1,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                    Icons.check,
                    size: 20,
                    color: color.computeLuminance() > 0.5
                        ? Colors.black
                        : Colors.white,
                  )
                      : null,
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _colorTile({
    required String label,
    String? subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: Text(label),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black26),
        ),
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppearanceSettings>(
      valueListenable: appearanceNotifier,
      builder: (context, appearance, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Colors'),
          ),
          body: ListView(
            children: [
              _sectionTitle(context, 'App'),
              _colorTile(
                label: 'Accent color',
                subtitle: 'Buttons, card stripe, titles',
                color: appearance.accent,
                onTap: () async {
                  final picked = await _pickColor(
                    context,
                    'Accent color',
                    accentOptions,
                    appearance.accent,
                  );
                  if (picked != null) {
                    updateAppearance(
                      appearanceNotifier.value.copyWith(accent: picked),
                    );
                  }
                },
              ),
              _colorTile(
                label: 'Background',
                subtitle: 'Light mode only',
                color: appearance.background,
                onTap: () async {
                  final picked = await _pickColor(
                    context,
                    'Background',
                    backgroundOptions,
                    appearance.background,
                  );
                  if (picked != null) {
                    updateAppearance(
                      appearanceNotifier.value.copyWith(background: picked),
                    );
                  }
                },
              ),
              _colorTile(
                label: 'Cards',
                subtitle: 'Light mode only',
                color: appearance.card,
                onTap: () async {
                  final picked = await _pickColor(
                    context,
                    'Cards',
                    cardOptions,
                    appearance.card,
                  );
                  if (picked != null) {
                    updateAppearance(
                      appearanceNotifier.value.copyWith(card: picked),
                    );
                  }
                },
              ),
              _sectionTitle(context, 'Tags'),
              ...appearance.tagColors.entries.map((tag) {
                return _colorTile(
                  label: tag.key,
                  color: tag.value,
                  onTap: () async {
                    final picked = await _pickColor(
                      context,
                      '${tag.key} tag',
                      tagOptions,
                      tag.value,
                    );
                    if (picked != null) {
                      final tagColors = Map<String, Color>.from(
                        appearanceNotifier.value.tagColors,
                      );
                      tagColors[tag.key] = picked;
                      updateAppearance(
                        appearanceNotifier.value.copyWith(tagColors: tagColors),
                      );
                    }
                  },
                );
              }),
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset to default colors'),
                  onPressed: () {
                    updateAppearance(
                      AppearanceSettings.defaults.copyWith(
                        darkMode: appearanceNotifier.value.darkMode,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}