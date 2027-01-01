import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../models/task.dart';

/// One row of the To Do list (coloured with its project's colour).
class TodoTile extends StatelessWidget {
  const TodoTile({
    super.key,
    required this.task,
    required this.color,
    required this.onToggle,
    required this.onEdit,
    required this.onFavorite,
    required this.onDelete,
  });

  final Task task;
  final Color color;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final done = task.isCompleted;
    return Opacity(
      opacity: done ? 0.55 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardSurface(color),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            InkResponse(
              onTap: onToggle,
              child: Icon(
                done ? Icons.check_circle : Icons.circle_outlined,
                size: 18,
                color: Colors.black87,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (task.dueDate != null)
                    Text(
                      task.isOverdue
                          ? 'Overdue · ${formatDate(task.dueDate!)}'
                          : 'Due ${formatDate(task.dueDate!)}',
                      style: TextStyle(
                        fontSize: 10,
                        color: task.isOverdue
                            ? Colors.red.shade800
                            : Colors.black54,
                      ),
                    ),
                ],
              ),
            ),
            InkResponse(
              onTap: onFavorite,
              child: Icon(
                task.isFavorite ? Icons.star : Icons.star_border,
                size: 18,
                color: task.isFavorite ? Colors.orange.shade800 : Colors.black54,
              ),
            ),
            const SizedBox(width: 6),
            InkResponse(
              onTap: onEdit,
              child: const Icon(
                Icons.edit_outlined,
                size: 17,
                color: Colors.black54,
              ),
            ),
            const SizedBox(width: 8),
            InkResponse(
              onTap: onDelete,
              child: const Icon(Icons.delete_outline,
                  size: 18, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
