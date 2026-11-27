import 'package:flutter/material.dart';
import '../models/entry.dart';
import '../utils/storage.dart';
import '../widgets/empty_message.dart';
import '../widgets/entry_card.dart';
import 'create_entry_screen.dart';
import 'entry_detail_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Entry> _entries = [];

  String _searchQuery = '';

  String? _expandedId;

  @override
  void initState() {
    super.initState();
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    final saved = await loadEntries();
    setState(() => _entries = saved);
  }

  void _toggleExpanded(String id) {
    setState(() {
      _expandedId = _expandedId == id ? null : id;
    });
  }

  void _collapse() {
    if (_expandedId != null) {
      setState(() => _expandedId = null);
    }
  }

  void _updateEntry(Entry updated) {
    final index = _entries.indexWhere((e) => e.id == updated.id);
    if (index == -1) return;

    setState(() {
      _entries[index] = updated;
      _entries.sort((a, b) => b.date.compareTo(a.date));
    });
    saveEntries(_entries);
  }

  void _openDetail(Entry entry) {
    _collapse();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EntryDetailScreen(
          entry: entry,
          onEdited: _updateEntry,
        ),
      ),
    );
  }

  Future<void> _openCreateScreen() async {
    _collapse();
    final newEntry = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (context) => const CreateEntryScreen()),
    );

    if (newEntry != null) {
      setState(() {
        _entries.insert(0, newEntry);
        _entries.sort((a, b) => b.date.compareTo(a.date));
      });
      saveEntries(_entries);
    }
  }

  List<Entry> get _filteredEntries {
    if (_searchQuery.isEmpty) return _entries;
    final query = _searchQuery.toLowerCase();
    return _entries.where((entry) {
      return entry.title.toLowerCase().contains(query) ||
          entry.text.toLowerCase().contains(query) ||
          (entry.location ?? '').toLowerCase().contains(query);
    }).toList();
  }

  Widget _buildFeed() {
    final entries = _filteredEntries;

    if (entries.isEmpty && _searchQuery.isEmpty) {
      return EmptyMessage(
        icon: Icons.photo_album_outlined,
        title: 'Your journal is empty.',
        subtitle: 'Save your best moments before you forget them!',
        action: TextButton(
          onPressed: _openCreateScreen,
          child: const Text('Create your first memory'),
        ),
      );
    }

    if (entries.isEmpty) {
      return EmptyMessage(
        icon: Icons.search_off,
        title: 'No results',
        subtitle: 'No memories match "$_searchQuery".',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return Dismissible(
          key: ValueKey(entry.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (direction) async {
            return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Delete entry?'),
                content: const Text('This cannot be undone.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ) ??
                false;
          },
          onDismissed: (direction) {
            final originalIndex = _entries.indexOf(entry);
            setState(() => _entries.removeAt(originalIndex));
            saveEntries(_entries);
          },
          child: EntryCard(
            entry: entry,
            isExpanded: _expandedId == entry.id,
            onTap: () => _openDetail(entry),
            onToggleExpand: () => _toggleExpanded(entry.id),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Memory Cards (${_entries.length})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              _collapse();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search memories...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onTap: _collapse,
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _collapse,
              child: _buildFeed(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        tooltip: 'Write a new memory',
        onPressed: _openCreateScreen,
        icon: const Icon(Icons.add),
        label: const Text('New memory'),
      ),
    );
  }
}