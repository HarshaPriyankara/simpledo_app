import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_scope.dart';
import '../widgets/add_project_dialog.dart';
import '../widgets/color_picker_dialog.dart';
import '../widgets/project_card.dart';
import '../widgets/stats_banner.dart';
import '../widgets/todo_panel.dart';
import 'budget_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatsBanner(
            active: state.activeCount,
            completed: state.completedCount,
            overdue: state.overdueCount,
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---- All Main work (projects)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'All Main work',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: context.textColor,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: context.textColor,
                            ),
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) => const AddBudgetEntryDialog(),
                            ),
                            icon: const Icon(Icons.payments_outlined, size: 18),
                            label: const Text('Expense'),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: context.textColor,
                            ),
                            onPressed: () => showDialog(
                              context: context,
                              builder: (_) => const AddProjectDialog(),
                            ),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('New',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 300,
                            mainAxisExtent: 118,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: state.projects.length,
                          itemBuilder: (context, i) {
                            final p = state.projects[i];
                            return ProjectCard(
                              project: p,
                              active: state.activeIn(p.id),
                              completed: state.completedIn(p.id),
                              progress: state.progressOf(p.id),
                              selected: state.selectedProjectId == p.id,
                              onTap: () => state.selectProject(p.id),
                              onPickColor: () async {
                                final picked = await showColorPickerDialog(
                                  context,
                                  current: Color(p.colorValue),
                                );
                                if (picked != null) {
                                  state.setProjectColor(
                                      p.id, picked.toARGB32());
                                }
                              },
                              onDelete: state.projects.length > 1
                                  ? () => state.deleteProject(p.id)
                                  : null,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                // ---- To Do
                const SizedBox(width: 320, child: TodoPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
