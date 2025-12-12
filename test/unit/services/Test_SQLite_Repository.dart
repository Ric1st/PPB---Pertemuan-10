// test/unit/local/task_local_db_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:latihan_supabase/local/task_local_db.dart';
import 'package:latihan_supabase/models/task.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late TaskLocalDb localDb;

  setUp(() async {
    localDb = TaskLocalDb.instance;
    await localDb.clearAll();
  });

  group("TaskLocalDb Tests", () {
    test("Insert task", () async {
      final task = Task(
        title: "Test Task",
        description: "Desc",
        userId: "user1",
      );

      final id = await localDb.insertTask(task);

      expect(id, isNonZero);
    });

    test("Get all tasks", () async {
      final task1 = Task(title: "A", userId: "user1");
      final task2 = Task(title: "B", userId: "user1");

      await localDb.insertTask(task1);
      await localDb.insertTask(task2);

      final tasks = await localDb.getAllTasks();

      expect(tasks.length, 2);
      expect(tasks.first.title, anyOf("A", "B"));
    });

    test("Get unsynced tasks", () async {
      final t1 = Task(title: "Unsynced", userId: "u1", isSynced: false);
      final t2 = Task(title: "Synced", userId: "u1", isSynced: true);

      await localDb.insertTask(t1);
      await localDb.insertTask(t2);

      final unsynced = await localDb.getUnsyncedTasks();

      expect(unsynced.length, 1);
      expect(unsynced.first.title, "Unsynced");
    });

    test("Update task", () async {
      final task = Task(title: "Old", userId: "u1");
      final id = await localDb.insertTask(task);

      final updated = task.copyWith(
        localId: id,
        title: "Updated",
      );

      final rows = await localDb.updateTask(updated);
      expect(rows, 1);

      final tasks = await localDb.getAllTasks();
      expect(tasks.first.title, "Updated");
    });

    test("Delete task", () async {
      final task = Task(title: "Delete", userId: "u1");
      final id = await localDb.insertTask(task);

      final deleted = await localDb.deleteTask(id);
      expect(deleted, 1);

      final tasks = await localDb.getAllTasks();
      expect(tasks.isEmpty, true);
    });

    test("replaceAllTasks", () async {
      final t1 = Task(title: "Old1", userId: "u");
      final t2 = Task(title: "Old2", userId: "u");

      await localDb.insertTask(t1);
      await localDb.insertTask(t2);

      final newData = [
        Task(title: "New1", userId: "u"),
        Task(title: "New2", userId: "u"),
      ];

      await localDb.replaceAllTasks(newData);

      final tasks = await localDb.getAllTasks();

      expect(tasks.length, 2);
      expect(tasks.first.title, anyOf("New1", "New2"));
    });

    test("clearAll", () async {
      await localDb.insertTask(Task(title: "A", userId: "u"));
      await localDb.insertTask(Task(title: "B", userId: "u"));

      await localDb.clearAll();

      final tasks = await localDb.getAllTasks();
      expect(tasks, isEmpty);
    });
  });
}
