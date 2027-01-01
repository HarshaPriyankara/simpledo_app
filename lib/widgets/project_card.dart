import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/project.dart';

/// Coloured "All Main work" card with counts and a progress ring.
/// Tap the ring (or use the menu) to change the card colour.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.active,
    required this.completed,
    required this.progress,
    required this.selected,
    required this.onTap,
    required this.onPickColor,
    this.onDelete,
  });

  final Project project;
  final int active;
  final int completed;
  final double progress;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onPickColor;
  final VoidCallback? onDelete; // null = cannot delete (last project)

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardSurface(Color(project.colorValue)),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: selected
            ? const BorderSide(color: Colors.black87, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: DefaultTextStyle(
            style: const TextStyle(color: Colors.black87, fontSize: 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        project.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        iconSize: 16,
                        icon: const Icon(Icons.more_vert,
                            size: 16, color: Colors.black54),
                        onSelected: (value) {
                          if (value == 'color') onPickColor();
                          if (value == 'delete') onDelete?.call();
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'color',
                            child: Text('Change color'),
                          ),
                          if (onDelete != null)
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete project'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  project.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 9, color: Colors.black54),
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Count(active, 'Active'),
                        const SizedBox(height: 2),
                        _Count(completed, 'Completed'),
                      ],
                    ),
                    const Spacer(),
                                        Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 3,
                          color: Colors.deepPurple,
                          backgroundColor: Colors.black12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.value, this.label);

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(children: [
        TextSpan(
          text: '$value  ',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        TextSpan(text: label),
      ]),
    );
  }
}
