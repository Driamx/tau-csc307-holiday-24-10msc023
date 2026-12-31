import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'note.dart';

const paper = Color(0xFFFFFBF2);
const cardColors = [
  Color(0xFFFFF0A8),
  Color(0xFFFFD6D6),
  Color(0xFFD4F4DD),
  Color(0xFFD6E8FF),
  Color(0xFFEBDCFF),
];

void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.amber,
        scaffoldBackgroundColor: paper,
      ),
      home: const NotesScreen(),
    ));

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Note> notes = [];
  String query = '';

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('notes');
    if (data == null || !mounted) return;
    setState(() {
      notes = (jsonDecode(data) as List).map((e) => Note.fromJson(e)).toList();
    });
  }

  Future<void> saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'notes', jsonEncode(notes.map((n) => n.toJson()).toList()));
  }

  void change(VoidCallback action) {
    setState(action);
    saveNotes();
  }

  Future<void> openEditor([Note? note]) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => EditScreen(note: note)),
    );
    if (result == null) return;
    change(() {
      if (note == null) {
        notes.add(result);
      } else {
        notes[notes.indexOf(note)] = result;
      }
    });
  }

  Widget noteCard(Note n) {
    final line = n.done ? TextDecoration.lineThrough : null;
    return Card(
      color: cardColors[n.title.length % cardColors.length],
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => openEditor(n),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(n.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      decoration: line)),
              const SizedBox(height: 6),
              Expanded(
                child: Text(n.body,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(decoration: line)),
              ),
              Text(n.time.toString().substring(0, 16),
                  style: const TextStyle(fontSize: 12)),
              Row(
                children: [
                  Checkbox(
                    value: n.done,
                    onChanged: (v) => change(() => n.done = v!),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                        n.pinned ? Icons.push_pin : Icons.push_pin_outlined),
                    onPressed: () => change(() => n.pinned = !n.pinned),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => change(() => notes.remove(n)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shown = notes
        .where((n) => '${n.title} ${n.body}'
            .toLowerCase()
            .contains(query.toLowerCase()))
        .toList();
    shown.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.time.compareTo(a.time);
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: paper,
        title: const Text('My Notepad',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search your notes',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_note, size: 80, color: Colors.amber),
                        Text('No notes here yet'),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 320,
                      mainAxisExtent: 220,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: shown.length,
                    itemBuilder: (context, index) => noteCard(shown[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openEditor(),
        icon: const Icon(Icons.edit),
        label: const Text('New note'),
      ),
    );
  }
}

class EditScreen extends StatefulWidget {
  final Note? note;
  const EditScreen({super.key, this.note});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late final title = TextEditingController(text: widget.note?.title);
  late final body = TextEditingController(text: widget.note?.body);
  String? error;

  void save() {
    if (title.text.trim().isEmpty) {
      setState(() => error = 'Enter a title');
      return;
    }
    Navigator.pop(
      context,
      Note(
        title: title.text.trim(),
        body: body.text.trim(),
        time: DateTime.now(),
        pinned: widget.note?.pinned ?? false,
        done: widget.note?.done ?? false,
      ),
    );
  }

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: paper,
        title: Text(widget.note == null ? 'New note' : 'Edit note'),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: save),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: title,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                  hintText: 'Title',
                  errorText: error,
                  border: InputBorder.none),
            ),
            const Divider(),
            Expanded(
              child: TextField(
                controller: body,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(fontSize: 18, height: 1.6),
                decoration: const InputDecoration(
                    hintText: 'Start writing...', border: InputBorder.none),
              ),
            ),
          ],
        ),
      ),
    );
  }
}