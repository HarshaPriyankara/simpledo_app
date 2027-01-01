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
