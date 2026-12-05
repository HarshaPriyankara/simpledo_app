import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../widgets/section_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: AppScope.read(context).userName);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _confirmReset() async {
    final state = AppScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset all data?'),
        content: const Text(
            'All tasks, projects and notes will be deleted. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) state.resetAll();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          children: [
            SectionCard(
              title: 'Profile',
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _name,
                      decoration: const InputDecoration(
                        labelText: 'Your name',
                        isDense: true,
                      ),
                      onSubmitted: state.setUserName,
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: () => state.setUserName(_name.text),
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Appearance',
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dark mode'),
                value: state.isDark,
                onChanged: (_) => state.toggleTheme(),
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Data',
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: state.completedCount == 0
                        ? null
                        : state.clearCompleted,
                    icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                    label: const Text('Clear completed tasks'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _confirmReset,
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent),
                    icon: const Icon(Icons.delete_forever_outlined, size: 18),
                    label: const Text('Reset all data'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
