import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_scope.dart';
import '../widgets/sidebar.dart';
import '../widgets/top_bar_actions.dart';
import '../widgets/window_title_bar.dart';
import 'dashboard_screen.dart';
import 'notes_screen.dart';
import 'settings_screen.dart';

/// Window frame: title bar + sidebar + header + the selected page.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final titles = ['Welcome back, ${state.userName}', 'Notes', 'Settings'];

    return Scaffold(
      body: Column(
        children: [
          const WindowTitleBar(),
          Expanded(
            child: Row(
              children: [
                Sidebar(
                  selectedIndex: _index,
                  collapsed: _collapsed,
                  onSelect: (i) => setState(() => _index = i),
                  onToggle: () => setState(() => _collapsed = !_collapsed),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                titles[_index],
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: context.textColor,
                                ),
                              ),
                            ),
                            TopBarActions(
                              onProfileTap: () => setState(() => _index = 2),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        // IndexedStack keeps the half-typed note when you
                        // switch pages.
                        child: IndexedStack(
                          index: _index,
                          children: const [
                            DashboardScreen(),
                            NotesScreen(),
                            SettingsScreen(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
