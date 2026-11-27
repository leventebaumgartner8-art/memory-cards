import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../utils/theme_service.dart';
import 'create_entry_screen.dart';

class EntryDetailScreen extends StatefulWidget {
  final Entry entry;
  final ValueChanged<Entry>? onEdited;

  const EntryDetailScreen({super.key, required this.entry, this.onEdited});

  @override
  State<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends State<EntryDetailScreen> {
  late Entry _entry;
  int _currentImage = 0;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(
        builder: (context) => CreateEntryScreen(entry: _entry),
      ),
    );

    if (updated == null) return;

    setState(() {
      _entry = updated;
      _currentImage = 0;
    });
    widget.onEdited?.call(updated);
  }

  @override
  Widget build(BuildContext context) {
    final entry = _entry;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final appearance = appearanceNotifier.value;
    final hasText = entry.text.isNotEmpty;
    final hasLocation = (entry.location ?? '').isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: _edit,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (entry.imagePaths.isNotEmpty) ...[
            SizedBox(
              height: 300,
              child: PageView.builder(
                key: ValueKey(entry.imagePaths.join('|')),
                itemCount: entry.imagePaths.length,
                onPageChanged: (index) {
                  setState(() => _currentImage = index);
                },
                itemBuilder: (context, index) {
                  return Image.file(
                    File(entry.imagePaths[index]),
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade300,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.broken_image_outlined,
                        size: 48,
                        color: Colors.grey,
                      ),
                    ),
                  );
                },
              ),
            ),
            if (entry.imagePaths.length > 1) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(entry.imagePaths.length, (index) {
                  final isActive = index == _currentImage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isActive ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive
                          ? colorScheme.primary
                          : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
          ],
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('EEEE, d MMMM yyyy').format(entry.date),
                      style: textTheme.bodyMedium?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
                if (hasLocation) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          entry.location!,
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (entry.tags.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: entry.tags.map((tag) {
                      return Chip(
                        label: Text(tag),
                        backgroundColor:
                        appearance.tagColor(tag).withValues(alpha: 0.2),
                        side: BorderSide(color: appearance.tagColor(tag)),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  hasText ? entry.text : 'No description',
                  style: textTheme.bodyLarge?.copyWith(
                    height: 1.5,
                    color: hasText ? null : Colors.grey,
                    fontStyle: hasText ? null : FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}