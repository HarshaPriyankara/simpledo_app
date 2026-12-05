import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simpledo_app/app.dart';
import 'package:simpledo_app/services/storage_service.dart';
import 'package:simpledo_app/state/app_state.dart';

void main() {
  testWidgets('App starts on the dashboard', (tester) async {
    // Desktop-sized window, like the real app.
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final state = AppState(StorageService());
    await tester.runAsync(state.load);

    await tester.pumpWidget(TodoApp(state: state));
    await tester.pump();

    expect(find.text('Welcome back, Harsha'), findsOneWidget);
    expect(find.text('Active'), findsWidgets);
    expect(find.text('To Do'), findsOneWidget);

    // Remove the tree so the clock timer is cancelled before the test ends.
    await tester.pumpWidget(const SizedBox());
  });
}