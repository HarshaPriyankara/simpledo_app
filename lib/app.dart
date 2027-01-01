import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'screens/app_shell.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';

class TodoApp extends StatelessWidget {
  const TodoApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: Builder(
        builder: (context) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SimpleDo',
          themeMode: AppScope.of(context).isDark ? ThemeMode.dark : ThemeMode.light,
          theme: AppTheme.light.copyWith(
            extensions: [AppForeground(isLight: state.isLightForeground)],
          ),
          darkTheme: AppTheme.dark.copyWith(
            extensions: [AppForeground(isLight: state.isLightForeground)],
          ),
          home: const AppShell(),
        ),
      ),
    );
  }
}
