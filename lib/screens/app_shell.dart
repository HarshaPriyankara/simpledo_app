import 'dart:io';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_scope.dart';
import '../widgets/sidebar.dart';
import '../widgets/top_bar_actions.dart';
import '../widgets/window_title_bar.dart';
import 'budget_screen.dart';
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
  bool _collapsed = true;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final titles = [
      'Welcome back, ${state.userName}',
      'Budget planner',
      'Notes',
      'Settings',
    ];

    final backgroundPath = state.backgroundImagePath;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (backgroundPath != null)
            Image.file(
              File(backgroundPath),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.expand(),
            ),
          Column(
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
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12, bottom: 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (backgroundPath != null)
                            ColoredBox(
                              color: Colors.black.withValues(alpha: 0.30),
                            ),
                          Column(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(24, 8, 24, 14),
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
                                      onProfileTap: () =>
                                          setState(() => _index = 3),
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
                                    BudgetScreen(),
                                    NotesScreen(),
                                    SettingsScreen(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
