import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../state/app_scope.dart';

/// Clock + notification bell + profile avatar (top right of the design).
class TopBarActions extends StatefulWidget {
  const TopBarActions({super.key, required this.onProfileTap});

  final VoidCallback onProfileTap;

  @override
  State<TopBarActions> createState() => _TopBarActionsState();
}

class _TopBarActionsState extends State<TopBarActions> {
  late final Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _showOverdue(int count) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(count == 0
            ? 'No overdue tasks. Nice work!'
            : 'You have $count overdue task${count == 1 ? '' : 's'}.'),
      ));
  }

  Future<void> _showCalendar() => showDialog<void>(
        context: context,
        builder: (_) => const _TaskCalendarDialog(),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final overdue = state.overdueCount;
    final initial =
        state.userName.isEmpty ? '?' : state.userName[0].toUpperCase();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatTime(_now),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: context.textColor,
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: state.isLightForeground
              ? 'Switch text and icons to black'
              : 'Switch text and icons to white',
          onPressed: state.toggleForegroundColor,
          icon: Icon(Icons.contrast, color: context.textColor),
        ),
        IconButton(
          tooltip: 'Calendar',
          onPressed: _showCalendar,
          icon: Icon(Icons.calendar_month_outlined, color: context.textColor),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => _showOverdue(overdue),
          icon: Badge(
            isLabelVisible: overdue > 0,
            label: Text('$overdue'),
            child: Icon(Icons.notifications_none, color: context.textColor),
          ),
        ),
        InkWell(
          customBorder: const CircleBorder(),
          onTap: widget.onProfileTap,
          child: CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.lavender,
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TaskCalendarDialog extends StatefulWidget {
  const _TaskCalendarDialog();

  @override
  State<_TaskCalendarDialog> createState() => _TaskCalendarDialogState();
}

class _TaskCalendarDialogState extends State<_TaskCalendarDialog> {
  DateTime _selectedDate = DateTime.now();

  bool _sameDay(DateTime? date) =>
      date != null &&
      date.year == _selectedDate.year &&
      date.month == _selectedDate.month &&
      date.day == _selectedDate.day;

  @override
  Widget build(BuildContext context) {
    final tasks = AppScope.of(context).allTasks
        .where((task) => _sameDay(task.dueDate))
        .toList();
    final now = DateTime.now();

    return Dialog(
      child: SizedBox(
        width: 390,
        height: 540,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Calendar',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: context.textColor),
                  ),
                ],
              ),
              CalendarDatePicker(
                initialDate: _selectedDate,
                firstDate: DateTime(now.year - 5),
                lastDate: DateTime(now.year + 5),
                onDateChanged: (date) => setState(() => _selectedDate = date),
              ),
              Divider(color: context.borderColor),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Tasks due on ${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: context.textColor,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Text(
                          'No tasks due on this day.',
                          style: TextStyle(color: context.mutedColor),
                        ),
                      )
                    : ListView.separated(
                        itemCount: tasks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cardSurface(context.panelColor),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  task.isCompleted
                                      ? Icons.check_circle_outline
                                      : Icons.radio_button_unchecked,
                                  size: 18,
                                  color: task.isCompleted
                                      ? Colors.green
                                      : context.textColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    task.title,
                                    style: TextStyle(
                                      color: context.textColor,
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
