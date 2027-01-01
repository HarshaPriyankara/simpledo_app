import 'dart:io';

import 'package:file_picker/file_picker.dart';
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
  late final TextEditingController _backgroundPath;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    _name = TextEditingController(text: state.userName);
    _backgroundPath =
        TextEditingController(text: state.backgroundImagePath ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _backgroundPath.dispose();
    super.dispose();
  }

  void _applyBackground() {
    final path = _backgroundPath.text.trim();
    if (path.isEmpty || !File(path).existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image file path එක පරීක්ෂා කරන්න.')),
      );
      return;
    }
    AppScope.read(context).setBackgroundImagePath(path);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Background image එක සකස් කළා.')),
    );
  }

  Future<void> _browseBackground() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    final path = result?.files.single.path;
    if (path == null) return;
    _backgroundPath.text = path;
    _applyBackground();
  }

  void _clearBackground() {
    _backgroundPath.clear();
    AppScope.read(context).setBackgroundImagePath(null);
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
              title: 'Background image',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _backgroundPath,
                    decoration: const InputDecoration(
                      labelText: 'Image file path',
                      hintText: r'C:\Users\You\Pictures\background.jpg',
                      isDense: true,
                    ),
                    onSubmitted: (_) => _applyBackground(),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _browseBackground,
                        icon: const Icon(Icons.folder_open_outlined, size: 18),
                        label: const Text('Browse'),
                      ),
                      FilledButton(
                        onPressed: _applyBackground,
                        child: const Text('Apply image'),
                      ),
                      OutlinedButton(
                        onPressed: state.backgroundImagePath == null
                            ? null
                            : _clearBackground,
                        child: const Text('Remove image'),
                      ),
                    ],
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
