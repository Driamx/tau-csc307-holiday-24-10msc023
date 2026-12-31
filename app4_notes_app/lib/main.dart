import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const OfflineNotesApp());
}

class NoteItem {
  final String id;
  String title;
  String content;
  String category;
  bool isPinned;
  bool isCompleted;
  DateTime updatedAt;

  NoteItem({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.isPinned = false,
    this.isCompleted = false,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'content': content,
        'category': category,
        'isPinned': isPinned,
        'isCompleted': isCompleted,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NoteItem.fromMap(Map<String, dynamic> map) => NoteItem(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        content: map['content'] ?? '',
        category: map['category'] ?? 'General',
        isPinned: map['isPinned'] ?? false,
        isCompleted: map['isCompleted'] ?? false,
        updatedAt: DateTime.tryParse(map['updatedAt'] ?? '') ?? DateTime.now(),
      );
}

class OfflineNotesApp extends StatelessWidget {
  const OfflineNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B36B2),
          primary: const Color(0xFF5B36B2),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAFAFC),
      ),
      home: const NotesHomePage(),
    );
  }
}

class NotesHomePage extends StatefulWidget {
  const NotesHomePage({super.key});

  @override
  State<NotesHomePage> createState() => _NotesHomePageState();
}

class _NotesHomePageState extends State<NotesHomePage> {
  static const Color primaryPurple = Color(0xFF5B36B2);
  static const Color softPurple = Color(0xFFECE6F8);
  static const Color borderColor = Color(0xFFE5E7EB);
  static const Color textDark = Color(0xFF111827);
  static const Color textMuted = Color(0xFF6B7280);

  static const List<String> _categories = [
    'All',
    'General',
    'Study',
    'Work',
    'Personal',
    'Ideas',
  ];

  final List<NoteItem> _notes = [];
  String _selectedTab = 'Notes';
  String _selectedView = 'All notes';
  String _selectedCategory = 'All';
  String _sortBy = 'Last updated';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('offline_notes_v1');
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List;
      setState(() {
        _notes
          ..clear()
          ..addAll(decoded.map((e) => NoteItem.fromMap(Map<String, dynamic>.from(e))));
      });
    }
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_notes.map((n) => n.toMap()).toList());
    await prefs.setString('offline_notes_v1', encoded);
  }

  List<NoteItem> get _filteredNotes {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = _notes.where((note) {
      if (_selectedView == 'Pinned' && !note.isPinned) return false;
      if (_selectedView == 'Active' && note.isCompleted) return false;
      if (_selectedView == 'Completed' && !note.isCompleted) return false;
      if (_selectedCategory != 'All' && note.category != _selectedCategory) {
        return false;
      }
      if (q.isNotEmpty) {
        final matchTitle = note.title.toLowerCase().contains(q);
        final matchContent = note.content.toLowerCase().contains(q);
        final matchCat = note.category.toLowerCase().contains(q);
        if (!matchTitle && !matchContent && !matchCat) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      if (_sortBy == 'Title (A-Z)') {
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return filtered;
  }

  int _viewCount(String view) {
    switch (view) {
      case 'Pinned':
        return _notes.where((n) => n.isPinned).length;
      case 'Active':
        return _notes.where((n) => !n.isCompleted).length;
      case 'Completed':
        return _notes.where((n) => n.isCompleted).length;
      default:
        return _notes.length;
    }
  }

  int _categoryCount(String cat) {
    if (cat == 'All') return _notes.length;
    return _notes.where((n) => n.category == cat).length;
  }

  void _clearFilters() {
    setState(() {
      _selectedView = 'All notes';
      _selectedCategory = 'All';
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _openNoteDialog({NoteItem? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final contentCtrl = TextEditingController(text: existing?.content ?? '');
    String category = existing?.category ?? 'General';
    bool isPinned = existing?.isPinned ?? false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(existing == null ? 'New Note' : 'Edit Note'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contentCtrl,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Content',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: category,
                        decoration: InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: _categories
                            .where((c) => c != 'All')
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setDialogState(() => category = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilterChip(
                      selected: isPinned,
                      label: const Text('Pin'),
                      avatar: const Icon(Icons.push_pin_outlined, size: 16),
                      onSelected: (val) => setDialogState(() => isPinned = val),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: primaryPurple),
              onPressed: () {
                final title = titleCtrl.text.trim();
                final content = contentCtrl.text.trim();
                if (title.isEmpty && content.isEmpty) return;

                setState(() {
                  if (existing == null) {
                    _notes.insert(
                      0,
                      NoteItem(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: title.isEmpty ? 'Untitled Note' : title,
                        content: content,
                        category: category,
                        isPinned: isPinned,
                        updatedAt: DateTime.now(),
                      ),
                    );
                  } else {
                    existing.title = title.isEmpty ? 'Untitled Note' : title;
                    existing.content = content;
                    existing.category = category;
                    existing.isPinned = isPinned;
                    existing.updatedAt = DateTime.now();
                  }
                });
                _saveNotes();
                Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Save Note' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredNotes;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: SafeArea(
            child: Row(
              children: [
                const Text(
                  'Offline Notes',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                const Spacer(),
                _topTab('Notes'),
                const SizedBox(width: 24),
                _topTab('Flutter Code'),
                const SizedBox(width: 24),
                _topTab('What Changed'),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () => _openNoteDialog(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New Note'),
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;

          if (_selectedTab != 'Notes') {
            return Center(
              child: Container(
                margin: const EdgeInsets.all(32),
                padding: const EdgeInsets.all(32),
                constraints: const BoxConstraints(maxWidth: 640),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _selectedTab == 'Flutter Code'
                          ? Icons.code_rounded
                          : Icons.history_rounded,
                      size: 36,
                      color: primaryPurple,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _selectedTab,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedTab == 'Flutter Code'
                          ? 'Built with Flutter Material 3, local CRUD state, real-time search, category filtering, and shared_preferences offline persistence.'
                          : 'Reconstructed layout with sidebar Views/Categories, live counts, sort dropdown, dashed empty state, and pin/complete note actions.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: textMuted, height: 1.5),
                    ),
                  ],
                ),
              ),
            );
          }

          final sidebar = Container(
            width: isWide ? 240 : double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 10, bottom: 10),
                  child: Text(
                    'Views',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: textMuted,
                    ),
                  ),
                ),
                _sidebarItem(
                  icon: Icons.description_outlined,
                  label: 'All notes',
                  count: _viewCount('All notes'),
                  selected: _selectedView == 'All notes',
                  onTap: () => setState(() => _selectedView = 'All notes'),
                ),
                _sidebarItem(
                  icon: Icons.push_pin_outlined,
                  label: 'Pinned',
                  count: _viewCount('Pinned'),
                  selected: _selectedView == 'Pinned',
                  onTap: () => setState(() => _selectedView = 'Pinned'),
                ),
                _sidebarItem(
                  icon: Icons.checklist_outlined,
                  label: 'Active',
                  count: _viewCount('Active'),
                  selected: _selectedView == 'Active',
                  onTap: () => setState(() => _selectedView = 'Active'),
                ),
                _sidebarItem(
                  icon: Icons.check_circle_outline,
                  label: 'Completed',
                  count: _viewCount('Completed'),
                  selected: _selectedView == 'Completed',
                  onTap: () => setState(() => _selectedView = 'Completed'),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(color: borderColor, height: 1),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 10, bottom: 10),
                  child: Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: textMuted,
                    ),
                  ),
                ),
                ..._categories.map(
                  (cat) => _sidebarItem(
                    label: cat,
                    count: _categoryCount(cat),
                    selected: _selectedCategory == cat,
                    onTap: () => setState(() => _selectedCategory = cat),
                  ),
                ),
              ],
            ),
          );

          final mainContent = Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 32, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText: 'Search notes by title, content, or category...',
                            hintStyle: const TextStyle(color: textMuted, fontSize: 14),
                            prefixIcon: const Icon(Icons.search, color: textMuted, size: 20),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: borderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: primaryPurple),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _sortBy,
                            style: const TextStyle(
                              fontSize: 14,
                              color: textDark,
                              fontWeight: FontWeight.w500,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Last updated',
                                child: Text('Last updated'),
                              ),
                              DropdownMenuItem(
                                value: 'Title (A-Z)',
                                child: Text('Title (A-Z)'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _sortBy = val);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Expanded(
                    child: filtered.isEmpty
                        ? _buildEmptyState()
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (_, i) => _buildNoteCard(filtered[i]),
                          ),
                  ),
                ],
              ),
            ),
          );

          return isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [sidebar, mainContent],
                )
              : Column(children: [mainContent]);
        },
      ),
    );
  }

  Widget _topTab(String label) {
    final active = _selectedTab == label;
    return InkWell(
      onTap: () => setState(() => _selectedTab = label),
      child: Container(
        height: 68,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? primaryPurple : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? textDark : textMuted,
          ),
        ),
      ),
    );
  }

  Widget _sidebarItem({
    IconData? icon,
    required String label,
    required int count,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? softPurple : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 18,
                  color: selected ? primaryPurple : textMuted,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? primaryPurple : const Color(0xFF374151),
                  ),
                ),
              ),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: selected ? primaryPurple : textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: softPurple,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.description_outlined,
                color: primaryPurple,
                size: 26,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No matching notes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try adjusting your search query or clearing active filters.',
              style: TextStyle(fontSize: 14, color: textMuted),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: _clearFilters,
              style: OutlinedButton.styleFrom(
                foregroundColor: textDark,
                side: const BorderSide(color: borderColor),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Clear filters'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteCard(NoteItem note) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                note.isCompleted = !note.isCompleted;
                note.updatedAt = DateTime.now();
              });
              _saveNotes();
            },
            icon: Icon(
              note.isCompleted
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: note.isCompleted ? primaryPurple : textMuted,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        note.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textDark,
                          decoration: note.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: softPurple,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        note.category,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: primaryPurple,
                        ),
                      ),
                    ),
                  ],
                ),
                if (note.content.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    note.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: textMuted),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: note.isPinned ? 'Unpin' : 'Pin',
            onPressed: () {
              setState(() {
                note.isPinned = !note.isPinned;
                note.updatedAt = DateTime.now();
              });
              _saveNotes();
            },
            icon: Icon(
              note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              size: 19,
              color: note.isPinned ? primaryPurple : textMuted,
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            onPressed: () => _openNoteDialog(existing: note),
            icon: const Icon(Icons.edit_outlined, size: 19, color: textMuted),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () {
              setState(() => _notes.removeWhere((n) => n.id == note.id));
              _saveNotes();
            },
            icon: const Icon(Icons.delete_outline, size: 19, color: textMuted),
          ),
        ],
      ),
    );
  }
}