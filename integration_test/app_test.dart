import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';
import 'package:latihan_supabase/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Integration Test', () {
    testWidgets('Complete user flows', (WidgetTester tester) async {
      app.main();
      await tester.pump(Duration(seconds: 1));

      final emailField = find.byKey(Key('email_field'));
      final passwordField = find.byKey(Key('pass_field'));
      final loginButton = find.text('Login');

      await tester.enterText(emailField, 'test@example.com');
      await tester.enterText(passwordField, 'password123');
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      expect(find.text('Belum ada tasks'), findsOneWidget);

      for (int i = 1; i <= 3; i++) {
        await tester.tap(find.byIcon(Icons.add));
        await tester.pumpAndSettle();

        final titleField = find.byKey(Key('task_title_field'));
        final descField = find.byKey(Key('task_description_field'));
        final saveButton = find.text('Save');

        await tester.enterText(titleField, 'Task $i');
        await tester.enterText(descField, 'Desc $i');
        await tester.tap(saveButton);
        await tester.pumpAndSettle();

        expect(find.text('Task $i'), findsOneWidget);
      }

      final checkboxes = find.byType(Checkbox);
      for (var i = 0; i < 3; i++) {
        await tester.tap(checkboxes.at(i));
        await tester.pumpAndSettle();
      }

      final offlineButton = find.byKey(Key('simulate_offline'));
      await tester.tap(offlineButton);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(Key('task_title_field')), 'Offline Task');
      await tester.enterText(
          find.byKey(Key('task_description_field')), 'Desc offline');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Offline Task'), findsOneWidget);

      final onlineButton = find.byKey(Key('simulate_online'));
      await tester.tap(onlineButton);
      await tester.pumpAndSettle();

      expect(find.text('Offline Task'), findsOneWidget);

      final simulateErrorButton = find.byKey(Key('simulate_error'));
      await tester.tap(simulateErrorButton);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(Key('task_title_field')), 'Error Task');
      await tester.enterText(
          find.byKey(Key('task_description_field')), 'Desc error');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Gagal menambahkan task'), findsOneWidget);

      for (int i = 0; i < 3; i++) {
        await tester.tap(find.byKey(Key('task_popup_${i + 1}')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hapus').first);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key('dialog_confirm')));
        await tester.pumpAndSettle();
      }

      expect(find.text('Task 1'), findsNothing);
      expect(find.text('Task 2'), findsNothing);
      expect(find.text('Task 3'), findsNothing);

      await tester.tap(find.byKey(Key('appbar_popup')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Login'), findsOneWidget);
    });
  });
}
