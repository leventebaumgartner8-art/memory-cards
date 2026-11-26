import 'package:flutter/material.dart';
import '../utils/notification_service.dart';
import '../utils/theme_service.dart';
import 'appearance_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final service = NotificationService.instance;
    final enabled = await service.isReminderEnabled();
    final time = await service.getReminderTime();
    if (!mounted) return;
    setState(() {
      _reminderEnabled = enabled;
      _reminderTime = TimeOfDay(hour: time.hour, minute: time.minute);
    });
  }

  Future<void> _toggleReminder(bool enabled) async {
    final service = NotificationService.instance;
    if (enabled) {
      // Android 13+ asks the user to allow notifications
      final allowed = await service.requestPermission();
      if (!allowed) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please allow notifications for this app.')),
        );
        return; // keep the switch off
      }
      await service.scheduleReminder(_reminderTime.hour, _reminderTime.minute);
    } else {
      await service.cancelReminder();
    }
    if (!mounted) return;
    setState(() => _reminderEnabled = enabled);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (picked != null) {
      setState(() => _reminderTime = picked);
      await NotificationService.instance
          .scheduleReminder(picked.hour, picked.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appearance = appearanceNotifier.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: appearance.darkMode,
            onChanged: (value) {
              updateAppearance(appearance.copyWith(darkMode: value));
              setState(() {});
            },
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Colors'),
            subtitle: const Text('Accent, background, cards and tags'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AppearanceScreen(),
                ),
              );
            },
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Daily reminder'),
            subtitle: Text(
              _reminderEnabled
                  ? 'Reminder set for ${_reminderTime.format(context)}'
                  : 'Off',
            ),
            value: _reminderEnabled,
            onChanged: _toggleReminder,
          ),
          if (_reminderEnabled)
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Reminder time'),
              trailing: Text(_reminderTime.format(context)),
              onTap: _pickTime,
            ),
        ],
      ),
    );
  }
}