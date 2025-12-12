import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:latihan_supabase/screens/add_task_screen.dart';
import 'package:latihan_supabase/providers/task_provider.dart';

// Generate mock dengan: flutter pub run build_runner build
@GenerateMocks([TaskProvider])
import 'task_add_screen_test.mocks.dart';

void main() {
  late MockTaskProvider mockTaskProvider;

  setUp(() {
    mockTaskProvider = MockTaskProvider();
    when(mockTaskProvider.isLoading).thenReturn(false);
    when(mockTaskProvider.errorMessage).thenReturn(null);
  });

  Widget createWidgetUnderTest() {
    return ChangeNotifierProvider<TaskProvider>.value(
      value: mockTaskProvider,
      child: MaterialApp(
        home: AddTaskScreen(),
      ),
    );
  }

  group('AddTaskScreen Widget Tests', () {
    testWidgets('should display add task form with all elements',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Add Task'), findsNWidgets(2)); // AppBar + Button
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('should validate empty title field',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Tap save button without filling title
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('Title harus diisi'), findsOneWidget);
    });

    testWidgets('should validate title with only whitespace',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Enter whitespace only
      await tester.enterText(find.byType(TextFormField).first, '   ');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('Title harus diisi'), findsOneWidget);
    });

    testWidgets('should allow empty description', (WidgetTester tester) async {
      when(mockTaskProvider.addTask(any, any)).thenAnswer((_) async => true);

      await tester.pumpWidget(createWidgetUnderTest());

      // Enter title only
      await tester.enterText(find.byType(TextFormField).first, 'New Task');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      verify(mockTaskProvider.addTask('New Task', '')).called(1);
    });

    testWidgets('should add task with valid title and description',
        (WidgetTester tester) async {
      when(mockTaskProvider.addTask(any, any)).thenAnswer((_) async => true);

      await tester.pumpWidget(createWidgetUnderTest());

      // Enter title and description
      await tester.enterText(find.byType(TextFormField).first, 'New Task');
      await tester.enterText(
          find.byType(TextFormField).last, 'Task Description');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      verify(mockTaskProvider.addTask('New Task', 'Task Description'))
          .called(1);
    });

    testWidgets('should save task when Save button in AppBar tapped',
        (WidgetTester tester) async {
      when(mockTaskProvider.addTask(any, any)).thenAnswer((_) async => true);

      await tester.pumpWidget(createWidgetUnderTest());

      // Enter title
      await tester.enterText(find.byType(TextFormField).first, 'New Task');

      // Tap Save button in AppBar
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      verify(mockTaskProvider.addTask('New Task', '')).called(1);
    });

    testWidgets('should trim title and description before saving',
        (WidgetTester tester) async {
      when(mockTaskProvider.addTask(any, any)).thenAnswer((_) async => true);

      await tester.pumpWidget(createWidgetUnderTest());

      // Enter with whitespace
      await tester.enterText(find.byType(TextFormField).first, '  New Task  ');
      await tester.enterText(
          find.byType(TextFormField).last, '  Description  ');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      verify(mockTaskProvider.addTask('New Task', 'Description')).called(1);
    });

    testWidgets('should pop screen when task added successfully',
        (WidgetTester tester) async {
      when(mockTaskProvider.addTask(any, any)).thenAnswer((_) async => true);

      await tester.pumpWidget(createWidgetUnderTest());

      // Enter title
      await tester.enterText(find.byType(TextFormField).first, 'New Task');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Screen should be popped
      expect(find.byType(AddTaskScreen), findsNothing);
    });

    testWidgets('should show error snackbar when add task fails',
        (WidgetTester tester) async {
      when(mockTaskProvider.addTask(any, any)).thenAnswer((_) async => false);
      when(mockTaskProvider.errorMessage).thenReturn('Network error');

      await tester.pumpWidget(createWidgetUnderTest());

      // Enter title
      await tester.enterText(find.byType(TextFormField).first, 'New Task');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('Network error'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('should show default error message when no error message',
        (WidgetTester tester) async {
      when(mockTaskProvider.addTask(any, any)).thenAnswer((_) async => false);
      when(mockTaskProvider.errorMessage).thenReturn(null);

      await tester.pumpWidget(createWidgetUnderTest());

      // Enter title
      await tester.enterText(find.byType(TextFormField).first, 'New Task');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('Gagal menambah task'), findsOneWidget);
    });

    testWidgets('should show loading indicator when isLoading is true',
        (WidgetTester tester) async {
      when(mockTaskProvider.isLoading).thenReturn(true);

      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('should disable save during loading',
        (WidgetTester tester) async {
      when(mockTaskProvider.isLoading).thenReturn(true);

      await tester.pumpWidget(createWidgetUnderTest());

      // Loading indicator shown, button hidden
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Add Task'), findsNothing);
    });

    testWidgets('description field should support multiline',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      final textFieldWidget =
          tester.widget<TextField>(find.byType(TextField).at(1));

      expect(textFieldWidget.maxLines, 3);
    });

    testWidgets('should not submit form on validation failure',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Try to save without title
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // addTask should not be called
      verifyNever(mockTaskProvider.addTask(any, any));
    });

    testWidgets('should handle multiple rapid save button taps',
        (WidgetTester tester) async {
      when(mockTaskProvider.addTask(any, any)).thenAnswer((_) async => true);

      await tester.pumpWidget(createWidgetUnderTest());

      // Enter title
      await tester.enterText(find.byType(TextFormField).first, 'New Task');

      // Warning di sini karena duplikasi untuk rapid taps
      await tester.tap(find.byType(ElevatedButton));
      await tester.tap(find.byType(ElevatedButton));
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Should only call once (or at most twice if very fast)
      // Since the screen pops after first success
      verify(mockTaskProvider.addTask('New Task', '')).called(1);
    });

    testWidgets('should maintain text in fields after validation error',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Enter description without title
      await tester.enterText(
          find.byType(TextFormField).last, 'Some description');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Description should still be there
      expect(find.text('Some description'), findsOneWidget);
      expect(find.text('Title harus diisi'), findsOneWidget);
    });

    testWidgets('should accept long title and description',
        (WidgetTester tester) async {
      when(mockTaskProvider.addTask(any, any)).thenAnswer((_) async => true);

      await tester.pumpWidget(createWidgetUnderTest());

      final longTitle = 'A' * 100;
      final longDescription = 'B' * 500;

      await tester.enterText(find.byType(TextFormField).first, longTitle);
      await tester.enterText(find.byType(TextFormField).last, longDescription);
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      verify(mockTaskProvider.addTask(longTitle, longDescription)).called(1);
    });
  });
}
