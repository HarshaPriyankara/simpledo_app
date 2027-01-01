import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/note.dart';
import '../state/app_scope.dart';
import '../widgets/note_card.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String? _editingId; // null = creating a new note

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _clear() {
    _title.clear();
    _body.clear();
    setState(() => _editingId = null);
  }

  void _edit(Note note) {
    _title.text = note.title;
    _body.text = note.body;
    setState(() => _editingId = note.id);
  }

  void _submit() {
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.isEmpty && body.isEmpty) return;

    final state = AppScope.read(context);
    final finalTitle = title.isEmpty ? 'Untitled' : title;
    if (_editingId == null) {
      state.addNote(finalTitle, body);
    } else {
      state.updateNote(_editingId!, finalTitle, body);
    }
    _clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final notes = state.notes;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---- editor
          SizedBox(
            width: 300,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cardSurface(context.panelColor),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: TextField(
                      controller: _title,
                      cursorColor: context.textColor,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.textColor,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Title:',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: context.mutedColor,
                        ),
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: AppColors.accent.withValues(alpha: 0.28),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: TextField(
                        controller: _body,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        cursorColor: context.textColor,
                        style:
                            TextStyle(fontSize: 13, color: context.textColor),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Note:',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: context.mutedColor,
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          label: _editingId == null ? 'Clear' : 'Cancel',
                          color: AppColors.accent,
                          onPressed: _clear,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionButton(
                          label: _editingId == null ? 'Add' : 'Update',
                          color: AppColors.accent,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          // ---- saved notes
          Expanded(
            child: notes.isEmpty
                ? Center(
                    child: Text(
                      'No notes yet.\nWrite one on the left and press Add.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: context.mutedColor),
                    ),
                  )
                : GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 280,
                      mainAxisExtent: 130,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: notes.length,
                    itemBuilder: (context, i) {
                      final note = notes[i];
                      return NoteCard(
                        key: ValueKey(note.id),
                        note: note,
                        editing: note.id == _editingId,
                        onTap: () => _edit(note),
                        onDelete: () {
                          if (_editingId == note.id) _clear();
                          state.deleteNote(note.id);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
