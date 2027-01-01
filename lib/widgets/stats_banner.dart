import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Purple banner with Active / Completed / Overdue numbers.
class StatsBanner extends StatelessWidget {
  const StatsBanner({
    super.key,
    required this.active,
    required this.completed,
    required this.overdue,
  });

  final int active;
  final int completed;
  final int overdue;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            AppColors.bannerStart.withValues(alpha: 0.88),
            AppColors.bannerEnd.withValues(alpha: 0.88),
          ],
        ),
      ),
      child: Row(
        children: [
          _StatCard(value: active, label: 'Active'),
          const SizedBox(width: 10),
          _StatCard(value: completed, label: 'Completed'),
          const SizedBox(width: 10),
          _StatCard(value: overdue, label: 'Overdue'),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.statCard.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
