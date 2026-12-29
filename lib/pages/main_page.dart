import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../data/note_database.dart';
import '../models/note.dart';
import '../router/app_router.dart';

@RoutePage()
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final _database = NoteDatabase.instance;
  List<Note> _notes = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      final notes = await _database.getAllNotes();
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openEditor([Note? note]) async {
    final draft =
        note ?? Note(title: '', description: '', createdAt: DateTime.now());
    await context.router.push(EditorRoute(note: draft));
    if (mounted) await _loadNotes();
  }

  Future<void> _confirmDelete(Note note) async {
    if (note.id == null) return;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const CircleAvatar(
          backgroundColor: Color(0xFFFFEDF1),
          child: Icon(Icons.delete_outline, color: Color(0xFFF34F75)),
        ),
        title: const Text('Удалить заметку?', textAlign: TextAlign.center),
        content: Text('Удалить «${note.title}»?', textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Нет'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF34F75),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Да'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;
    try {
      await _database.deleteNote(note.id!);
      if (mounted) await _loadNotes();
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error.toString())));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? _errorState()
            : _notes.isEmpty
            ? _emptyState()
            : _notesList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        backgroundColor: const Color(0xFF7546F5),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _notesList() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Мои заметки',
                style: TextStyle(
                  color: Color(0xFF201D2A),
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFECE5FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${_notes.length}',
                style: const TextStyle(
                  color: Color(0xFF7546F5),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          itemCount: _notes.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final note = _notes[index];
            return _NoteCard(
              note: note,
              index: index,
              onTap: () => _openEditor(note),
              onDelete: () => _confirmDelete(note),
            );
          },
        ),
      ),
    ],
  );

  Widget _emptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 38),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: const BoxDecoration(
              color: Color(0xFFECE5FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.note_alt_outlined,
              color: Color(0xFF7546F5),
              size: 46,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Пока нет заметок',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Нажмите +, чтобы добавить первую заметку',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF9691A1), fontSize: 13),
          ),
        ],
      ),
    ),
  );

  Widget _errorState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: _loadNotes, child: const Text('Повторить')),
        ],
      ),
    ),
  );
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  final Note note;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final background = index.isOdd ? const Color(0xFFF0EAFF) : Colors.white;
    final accents = [
      const Color(0xFF7546F5),
      const Color(0xFF55B9A2),
      const Color(0xFFFF8B68),
    ];
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 56,
              margin: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                color: accents[index % accents.length],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF282431),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      note.description.isEmpty
                          ? _formatDate(note.createdAt)
                          : note.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF7C7787),
                        fontSize: 11,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Удалить заметку',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: Color(0xFFF34F75)),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
}
