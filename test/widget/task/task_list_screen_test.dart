import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:latihan_supabase/screens/task_list_screen.dart';
import 'package:latihan_supabase/models/task.dart';
import 'package:latihan_supabase/providers/task_provider.dart';

/// FakeTaskProvider: lightweight ChangeNotifier for widget tests
class FakeTaskProvider extends ChangeNotifier implements TaskProvider {
  bool _isAuthLoading = false;
  bool _isTaskLoading = false;
  String? _errorMessage;
  List<Task> _tasks = [];
  bool _isSyncing = false;
  int _unsyncedCount = 0;

  bool loadCalled = false;
  bool lastToggleCalled = false;
  bool lastDeleteCalled = false;

  // Getters
  @override
  bool get isAuthenticated => false;
  @override
  bool get isLoading => _isAuthLoading;
  @override
  bool get isAuthLoading => _isAuthLoading;
  @override
  bool get isTaskLoading => _isTaskLoading;
  @override
  bool get isSyncing => _isSyncing;
  @override
  String? get email => null;
  @override
  String? get userId => 'user-test';
  @override
  String? get errorMessage => _errorMessage;
  @override
  List<Task> get tasks => List.unmodifiable(_tasks);
  @override
  int get unsyncedCount => _unsyncedCount;

  // helpers for tests
  void setTasks(List<Task> t) {
    _tasks = List.from(t);
    notifyListeners();
  }

  void setTaskLoading(bool v) {
    _isTaskLoading = v;
    notifyListeners();
  }

  void setError(String? e) {
    _errorMessage = e;
    notifyListeners();
  }

  void setSyncing(bool v) {
    _isSyncing = v;
    notifyListeners();
  }

  void setUnsynced(int v) {
    _unsyncedCount = v;
    notifyListeners();
  }

  // Methods (minimal impl)
  @override
  Future<void> checkSession() async {}
  @override
  Future<bool> login(String email, String password) async => true;
  @override
  Future<bool> register(String email, String password) async => true;

  @override
  Future<void> loadTasksOfflineFirst() async {
    loadCalled = true;
    // keep lightweight (no delay)
    return;
  }

  @override
  Future<bool> addTask(String title, String description) async {
    final t = Task(
        id: _tasks.length + 1,
        title: title,
        description: description,
        userId: userId ?? 'u',
        createdAt: DateTime.now());
    _tasks.insert(0, t);
    notifyListeners();
    return true;
  }

  @override
  Future<bool> toggleTask(Task task) async {
    lastToggleCalled = true;
    // replace if found (Task is immutable -> use copyWith)
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx != -1) {
      _tasks[idx] = _tasks[idx].copyWith(completed: !_tasks[idx].completed);
      notifyListeners();
    }
    return true;
  }

  @override
  Future<bool> deleteTask(Task task) async {
    lastDeleteCalled = true;
    _tasks.removeWhere((t) => t.id == task.id);
    notifyListeners();
    return true;
  }

  @override
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  Future<void> logout() async {
    // clear and notify
    _tasks = [];
    notifyListeners();
  }
}

Widget _wrap(FakeTaskProvider provider) {
  return ChangeNotifierProvider<TaskProvider>.value(
    value: provider,
    child: MaterialApp(home: TaskListScreen()),
  );
}

void main() {
  group('TaskListScreen Widget Tests (final)', () {
    testWidgets('should display empty state when no tasks', (tester) async {
      final p = FakeTaskProvider();
      p.setTasks([]);
      p.setTaskLoading(false);
      await tester.pumpWidget(_wrap(p));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Belum ada tasks'), findsOneWidget);
      expect(find.text('Tap + untuk menambah task pertama'), findsOneWidget);
      expect(find.byIcon(Icons.task_alt), findsOneWidget);
    });

    testWidgets('should display loading indicator when loading',
        (tester) async {
      final p = FakeTaskProvider();
      p.setTasks([]);
      p.setTaskLoading(true);
      await tester.pumpWidget(_wrap(p));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should retry loading when retry button tapped',
        (tester) async {
      final p = FakeTaskProvider();
      p.setTasks([]);
      p.setError('Network error');
      p.loadCalled = false;

      await tester.pumpWidget(_wrap(p));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Network error'), findsOneWidget);
      await tester.tap(find.text('Coba Lagi'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(p.loadCalled, isTrue);
    });

    testWidgets('should display task list when tasks available',
        (tester) async {
      final p = FakeTaskProvider();
      p.setTasks([
        Task(
            id: 1,
            title: 'Task 1',
            description: 'D1',
            userId: 'u',
            isSynced: true),
        Task(
            id: 2,
            title: 'Task 2',
            description: 'D2',
            userId: 'u',
            isSynced: true),
      ]);

      await tester.pumpWidget(_wrap(p));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Task 1'), findsOneWidget);
      expect(find.text('Task 2'), findsOneWidget);
      expect(find.byType(TaskCard), findsNWidgets(2));
    });

    testWidgets('refresh icon triggers loadTasksOfflineFirst', (tester) async {
      final p = FakeTaskProvider();
      p.setTasks([]);
      p.loadCalled = false;

      await tester.pumpWidget(_wrap(p));
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump(const Duration(milliseconds: 50));

      expect(p.loadCalled, isTrue);
    });

    testWidgets('logout via appbar popup calls logout', (tester) async {
      final p = FakeTaskProvider();
      p.setTasks([]);

      await tester.pumpWidget(_wrap(p));
      await tester.pump(const Duration(milliseconds: 50));

      // open appbar popup by key (we added key "appbar_popup" in screen)
      final popupBtn = find.byKey(const Key('appbar_popup'));
      expect(popupBtn, findsOneWidget);

      await tester.tap(popupBtn);
      await tester.pump(const Duration(milliseconds: 100)); // allow overlay

      // now the menu item text should be visible in overlay
      final logoutText = find.text('Logout');
      expect(logoutText, findsOneWidget);

      // tap the center of that widget (safe)
      await tester.tapAt(tester.getCenter(logoutText));
      await tester.pump(const Duration(milliseconds: 50));

      // our fake logout clears tasks -> assert empty
      expect(p.tasks.isEmpty, isTrue);
    });

    testWidgets('toggle checkbox calls toggleTask', (tester) async {
      final p = FakeTaskProvider();
      p.setTasks([
        Task(
            id: 1,
            title: 'T',
            description: '',
            userId: 'u',
            completed: false,
            isSynced: true)
      ]);
      p.lastToggleCalled = false;

      await tester.pumpWidget(_wrap(p));
      await tester.pump(const Duration(milliseconds: 50));

      final checkbox = find.byType(Checkbox);
      expect(checkbox, findsOneWidget);

      await tester.tap(checkbox);
      await tester.pump(const Duration(milliseconds: 50));

      expect(p.lastToggleCalled, isTrue);
    });

    testWidgets('delete flow: open task popup, show dialog, confirm delete',
        (tester) async {
      final p = FakeTaskProvider();
      // IMPORTANT: give id so TaskCard key is predictable
      final t = Task(
          id: 1,
          title: 'Delete me',
          description: '',
          userId: 'u',
          completed: false,
          isSynced: true);
      p.setTasks([t]);
      p.lastDeleteCalled = false;

      await tester.pumpWidget(_wrap(p));
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpAndSettle();

      // open task popup button by the key we added in TaskCard: "task_popup_${task.id}"
      final taskPopupBtn = find.byKey(const Key('task_popup_1'));
      expect(taskPopupBtn, findsOneWidget);

      await tester.tap(taskPopupBtn);
      await tester.pumpAndSettle();

      final menuHapus = find.text('Hapus');
      expect(menuHapus, findsOneWidget);

      await tester.tapAt(tester.getCenter(menuHapus.first));
      await tester.pump();
      await tester.pumpAndSettle();

      // Dialog visible
      expect(find.byKey(const Key('delete_dialog')), findsOneWidget);

      // Confirm button text 'Hapus' exists (dialog button). We tap the last 'Hapus' which is dialog confirm
      final dialogHapus = find.byKey(const Key('dialog_confirm'));
      await tester.tap(dialogHapus);
      await tester.pump(const Duration(milliseconds: 50));

      // provider should have removed the task
      expect(p.lastDeleteCalled, isTrue);
      expect(p.tasks.isEmpty, isTrue);
    });

    testWidgets('delete cancelled does not call deleteTask', (tester) async {
      final p = FakeTaskProvider();
      final t = Task(
          id: 2,
          title: 'DontDelete',
          description: '',
          userId: 'u',
          completed: false,
          isSynced: true);
      p.setTasks([t]);
      p.lastDeleteCalled = false;

      await tester.pumpWidget(_wrap(p));
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpAndSettle();

      final taskPopupBtn = find.byKey(const Key('task_popup_2'));
      expect(taskPopupBtn, findsOneWidget);

      await tester.tap(taskPopupBtn);
      await tester.pumpAndSettle();

      // tap popup menu 'Hapus' (menu entry)
      final menuHapus = find.text('Hapus');
      expect(menuHapus, findsWidgets);
      await tester.tapAt(tester.getCenter(menuHapus.first));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('delete_dialog')), findsOneWidget);

      // tap 'Batal' in dialog
      final dialogbatal = find.text('Batal');
      expect(dialogbatal, findsOneWidget);
      await tester.tap(dialogbatal);
      await tester.pumpAndSettle();

      expect(p.lastDeleteCalled, isFalse);
      expect(p.tasks.length, 1);
    });
  });
}
