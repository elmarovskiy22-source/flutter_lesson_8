import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../data/note_database.dart';
import '../models/note.dart';

@RoutePage()
class EditorPage extends StatefulWidget {
  const EditorPage({super.key, required this.note});

  final Note note;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  final ValueNotifier<bool> _canSave = ValueNotifier<bool>(false);
  bool _isSaving = false;

  bool get _isEditing => widget.note.id != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _descriptionController = TextEditingController(
      text: widget.note.description,
    );
    _titleController.addListener(_updateSaveState);
    _updateSaveState();
  }

  void _updateSaveState() {
    _canSave.value = _titleController.text.trim().isNotEmpty && !_isSaving;
  }

  @override
  void dispose() {
    _titleController.removeListener(_updateSaveState);
    _titleController.dispose();
    _descriptionController.dispose();
    _canSave.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_canSave.value || _isSaving) return;
    setState(() => _isSaving = true);
    _updateSaveState();
    final now = DateTime.now();
    final updatedNote = widget.note.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      updatedAt: now,
    );
    try {
      if (_isEditing) {
        await NoteDatabase.instance.updateNote(updatedNote);
      } else {
        await NoteDatabase.instance.insertNote(updatedNote);
      }
      if (mounted) context.router.maybePop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _updateSaveState();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Назад',
          onPressed: () => context.router.maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        ),
        title: Text(
          _isEditing ? 'Редактировать заметку' : 'Новая заметка',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        children: [
          const _FieldLabel('Название'),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration('Введите название'),
          ),
          const SizedBox(height: 18),
          const _FieldLabel('Текст заметки'),
          const SizedBox(height: 8),
          TextField(
            controller: _descriptionController,
            minLines: 7,
            maxLines: 12,
            keyboardType: TextInputType.multiline,
            decoration: _inputDecoration('Запишите свою мысль...'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: ValueListenableBuilder<bool>(
          valueListenable: _canSave,
          builder: (context, enabled, _) => SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: enabled ? _save : null,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? 'Сохранить изменения' : 'Сохранить'),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFB1ADBA), fontSize: 13),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE9E5EF)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF7546F5), width: 1.2),
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: Color(0xFF817B8D),
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ),
  );
}
