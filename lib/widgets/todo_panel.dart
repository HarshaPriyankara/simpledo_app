import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../models/task.dart';
import '../state/app_scope.dart';
import 'todo_tile.dart';

/// Right-hand "To Do" column on the dashboard: add field + task list.
class TodoPanel extends StatefulWidget {
  const TodoPanel({super.key});

  @override
  State<TodoPanel> createState() => _TodoPanelState();
}

class _TodoPanelState extends State<TodoPanel> {
  final _controller = TextEditingController();
  DateTime? _dueDate;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final state = AppScope.read(context);
    if (_controller.text.trim().isEmpty || state.projects.isEmpty) return;
    final projectId = state.selectedProjectId ?? state.projects.first.id;
    state.addTask(_controller.text, projectId: projectId, dueDate: _dueDate);
    _controller.clear();
    setState(() => _dueDate = null);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final tasks = state.visibleTasks;
    final inputForeground = context.isDark ? Colors.white : Colors.black87;
    final target = state.selectedProject ??
        (state.projects.isEmpty ? null : state.projects.first);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'To Do',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: context.textColor,
              ),
            ),
            const SizedBox(width: 8),
            if (state.selectedProject != null)
              InputChip(
                visualDensity: VisualDensity.compact,
                label: Text(state.selectedProject!.name,
                    style: const TextStyle(fontSize: 11)),
                onDeleted: () => state.selectProject(null),
              ),
            const Spacer(),
            if (state.completedCount > 0)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: context.textColor),
                onPressed: state.clearCompleted,
                child: const Text('Clear done', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        // ---- add task field
        Container(
          padding: const EdgeInsets.only(left: 12, right: 2),
          decoration: BoxDecoration(
            color: AppColors.cardSurface(context.panelColor),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.38),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _submit(),
                  style: TextStyle(fontSize: 13, color: inputForeground),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Add to ${target?.name ?? 'project'}…',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: inputForeground.withValues(alpha: 0.72),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Due date',
                onPressed: _pickDate,
                icon: Icon(
                  Icons.event,
                  size: 20,
                  color: _dueDate == null ? inputForeground : AppColors.accent,
                ),
              ),
              IconButton(
                tooltip: 'Add task',
                onPressed: _submit,
                icon: const Icon(Icons.add_circle,
                    size: 22, color: AppColors.accent),
              ),
            ],
          ),
        ),
        if (_dueDate != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: InputChip(
              visualDensity: VisualDensity.compact,
              avatar: const Icon(Icons.event, size: 14),
              label: Text('Due ${formatDate(_dueDate!)}',
                  style: const TextStyle(fontSize: 11)),
              onDeleted: () => setState(() => _dueDate = null),
            ),
          ),
        const SizedBox(height: 10),
        // ---- task list
        Expanded(
          child: tasks.isEmpty
              ? Center(
                  child: Text(
                    'No tasks yet.\nAdd one above to get started!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: context.mutedColor),
                  ),
                )
              : ListView.separated(
                  itemCount: tasks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final task = tasks[i];
                    final project = state.projectById(task.projectId);
                    return TodoTile(
                      key: ValueKey(task.id),
                      task: task,
                      color: Color(project?.colorValue ?? AppColors.peach.toARGB32()),
                      onToggle: () => state.toggleTask(task.id),
                      onEdit: () => showDialog<void>(
                        context: context,
                        builder: (_) => _EditTaskDialog(task: task),
                      ),
                      onFavorite: () => state.toggleFavorite(task.id),
                      onDelete: () => state.deleteTask(task.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _EditTaskDialog extends StatefulWidget {
  const _EditTaskDialog({required this.task});

  final Task task;

  @override
  State<_EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<_EditTaskDialog> {
  late final TextEditingController _title;
  late String _projectId;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.task.title);
    _projectId = widget.task.projectId;
    _dueDate = widget.task.dueDate;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _save() {
    if (_title.text.trim().isEmpty) return;
    AppScope.read(context).updateTask(
      widget.task.id,
      title: _title.text,
      projectId: _projectId,
      dueDate: _dueDate,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final projects = AppScope.of(context).projects;
    return AlertDialog(
      title: const Text('Edit task'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Task',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _projectId,
              decoration: const InputDecoration(
                labelText: 'Project',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final project in projects)
                  DropdownMenuItem(
                    value: project.id,
                    child: Text(project.name),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _projectId = value);
              },
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event_outlined, size: 18),
                  label: Text(
                    _dueDate == null
                        ? 'Add due date'
                        : 'Due ${formatDate(_dueDate!)}',
                  ),
                ),
                if (_dueDate != null)
                  IconButton(
                    tooltip: 'Remove due date',
                    onPressed: () => setState(() => _dueDate = null),
                    icon: const Icon(Icons.close, size: 18),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save changes')),
      ],
    );
  }
}
