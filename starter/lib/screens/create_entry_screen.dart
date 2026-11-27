import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../data/sample_entries.dart';
import '../models/entry.dart';
import '../utils/location_service.dart';
import '../utils/theme_service.dart';

class CreateEntryScreen extends StatefulWidget {
  final Entry? entry;

  const CreateEntryScreen({super.key, this.entry});

  @override
  State<CreateEntryScreen> createState() => _CreateEntryScreenState();
}

class _CreateEntryScreenState extends State<CreateEntryScreen> {
  final _titleController = TextEditingController();
  final _textController = TextEditingController();
  final _locationController = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  final Set<String> _selectedTags = {};

  final List<String> _imagePaths = [];

  bool _detectingLocation = false;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();

    final existing = widget.entry;
    if (existing != null) {
      _titleController.text = existing.title;
      _textController.text = existing.text;
      _locationController.text = existing.location ?? '';
      _selectedDate = existing.date;
      _selectedTags.addAll(existing.tags);
      _imagePaths.addAll(existing.imagePaths);
    }

    _titleController.addListener(() {
      setState(() {});
    });

    if (!_isEditing) {
      _detectingLocation = true;
      _detectLocation(manual: false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _detectLocation({required bool manual}) async {
    final place = await detectPlaceName();
    if (!mounted) return;

    setState(() {
      _detectingLocation = false;
      if (place != null &&
          (manual || _locationController.text.trim().isEmpty)) {
        _locationController.text = place;
      }
    });

    if (place == null && manual) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not detect your location. Type it in manually.'),
        ),
      );
    }
  }

  void _onDetectPressed() {
    setState(() => _detectingLocation = true);
    _detectLocation(manual: true);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(now) ? now : _selectedDate,
      firstDate: DateTime(2020),
      lastDate: now,
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickPhotos() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) {
      setState(() {
        _imagePaths.addAll(picked.map((file) => file.path));
      });
    }
  }

  void _save() {
    final title = _titleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a title'),
          backgroundColor: Colors.red.shade400,
        ),
      );
      return;
    }

    final location = _locationController.text.trim();

    final savedEntry = Entry(
      id: widget.entry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      text: _textController.text.trim(),
      date: _selectedDate,
      tags: _selectedTags.toList(),
      imagePaths: List.of(_imagePaths),
      location: location.isEmpty ? null : location,
    );

    Navigator.pop(context, savedEntry);
  }

  @override
  Widget build(BuildContext context) {
    final appearance = appearanceNotifier.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Memory' : 'New Memory'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Give this memory a name',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${_titleController.text.length} characters',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What happened?',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _locationController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Location',
                hintText: 'Where did this happen?',
                prefixIcon: const Icon(Icons.location_on_outlined),
                border: const OutlineInputBorder(),
                suffixIcon: _detectingLocation
                    ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                    : IconButton(
                  icon: const Icon(Icons.my_location),
                  tooltip: 'Use current location',
                  onPressed: _onDetectPressed,
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(DateFormat('EEE, d MMM yyyy').format(_selectedDate)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tags',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: availableTags.map((tag) {
                return FilterChip(
                  label: Text(tag),
                  selected: _selectedTags.contains(tag),
                  selectedColor:
                  appearance.tagColor(tag).withValues(alpha: 0.3),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedTags.add(tag);
                      } else {
                        _selectedTags.remove(tag);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Photos',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_imagePaths.isNotEmpty) ...[
              SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _imagePaths.length,
                  separatorBuilder: (context, index) =>
                  const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(_imagePaths[index]),
                            width: 110,
                            height: 110,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 110,
                                  height: 110,
                                  color: Colors.grey.shade300,
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                    color: Colors.grey,
                                  ),
                                ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _imagePaths.removeAt(index));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: _pickPhotos,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(
                _imagePaths.isEmpty ? 'Add Photos' : 'Add more photos',
              ),
            ),
          ],
        ),
      ),
    );
  }
}