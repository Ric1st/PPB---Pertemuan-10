import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:latihan_supabase/providers/task_provider.dart';
import 'package:latihan_supabase/models/task.dart';
import 'package:latihan_supabase/api/task_api.dart';
import 'package:latihan_supabase/local/task_local_db.dart';

class MockTaskApiService extends Mock implements TaskApiService {}

class MockTaskLocalDb extends Mock implements TaskLocalDb {}

class FakeTask extends Fake implements Task {}

class FakeTaskProvider extends TaskProvider {
  String? fakeUserId;

  FakeTaskProvider(super.api, super.localDb);

  @override
  String? get userId => fakeUserId;

  void setFakeUser(String? id) {
    fakeUserId = id;
  }
}

void main() {
  late FakeTaskProvider provider;
  late MockTaskApiService api;
  late MockTaskLocalDb db;

  setUpAll(() {
    registerFallbackValue(FakeTask());
  });

  setUp(() {
    api = MockTaskApiService();
    db = MockTaskLocalDb();
    provider = FakeTaskProvider(api, db);
  });

  test("Load task", () async {
    when(() => api.login("test@mail.com", "123456")).thenAnswer(
      (_) async => {
        "user": {"email": "test@mail.com", "id": "user123"}
      },
    );

    when(() => db.getAllTasks()).thenAnswer((_) async => []);
    when(() => api.getTasks()).thenAnswer((_) async => []);
    when(() => db.replaceAllTasks(any())).thenAnswer((_) async => {});

    final success = await provider.login("test@mail.com", "123456");

    provider.setFakeUser("user123");

    expect(success, true);
    expect(provider.isAuthenticated, true);
    expect(provider.email, "test@mail.com");
    expect(provider.userId, "user123");
  });

  test("Add task", () async {
    when(() => api.login(any(), any())).thenAnswer(
      (_) async => {
        "user": {"email": "test@mail.com", "id": "user123"}
      },
    );
    when(() => db.getAllTasks()).thenAnswer((_) async => []);
    when(() => api.getTasks()).thenAnswer((_) async => []);
    when(() => db.replaceAllTasks(any())).thenAnswer((_) async => {});

    await provider.login("test@mail.com", "123456");
    provider.setFakeUser("user123");

    when(() => db.insertTask(any())).thenAnswer((_) async => 1);
    when(() => db.updateTask(any())).thenAnswer((_) async => 1);
    when(() => api.createTask(any())).thenAnswer(
      (_) async => Task(
        localId: 1,
        serverId: 99,
        title: "Test",
        description: "Desc",
        userId: "user123",
        completed: false,
        isSynced: true,
        createdAt: DateTime.now(),
      ),
    );

    final result = await provider.addTask("Test", "Desc");

    expect(result, true);
    expect(provider.tasks.length, 1);
    expect(provider.tasks.first.serverId, 99);
  });

  test("Updates task", () async {
    provider.setFakeUser("u1");

    final task = Task(
      localId: 10,
      serverId: 50,
      title: "Test",
      description: "",
      userId: "u1",
      completed: false,
      isSynced: true,
      createdAt: DateTime.now(),
    );

    provider.tasks.add(task);

    when(() => db.updateTask(any())).thenAnswer((_) async => 1);
    when(() => api.updateTask(any())).thenAnswer((_) async => true);

    final result = await provider.toggleTask(task);

    expect(result, true);
    expect(provider.tasks.first.completed, true);
    expect(provider.tasks.first.isSynced, true);
  });

  test("Delete task", () async {
    provider.setFakeUser("u1");

    final task = Task(
      localId: 1,
      serverId: 50,
      title: "Test",
      description: "",
      userId: "u1",
      completed: false,
      createdAt: DateTime.now(),
    );

    provider.tasks.add(task);

    when(() => db.deleteTask(1)).thenAnswer((_) async => 1);
    when(() => api.deleteTask(50)).thenAnswer((_) async => true);

    final result = await provider.deleteTask(task);

    expect(result, true);
    expect(provider.tasks.isEmpty, true);
  });

  test('Authentication state transitions', () async {
    // Login
    when(() => api.login('ric@mail.com', 'Ric123')).thenAnswer(
      (_) async => {
        'user': {'email': 'ric@mail.com', 'id': 'U1'}
      },
    );
    provider.setFakeUser('U1');
    final loggedin = await provider.login('ric@mail.com', 'Ric123');

    expect(loggedin, true);
    expect(provider.isAuthenticated, true);
    expect(provider.email, 'ric@mail.com');
    expect(provider.userId, 'U1');

    // Register
    when(() => api.register('new@mail.com', 'New123')).thenAnswer(
      (_) async => {
        'user': {'email': 'new@mail.com', 'id': 'User2'}
      },
    );

    when(() => api.loadSession()).thenAnswer((_) async => null);
    when(() => db.getAllTasks()).thenAnswer((_) async => []);

    final registered = await provider.register('new@mail.com', 'New123');

    expect(registered, true);
    expect(provider.isAuthenticated, true);
    expect(provider.email, 'new@mail.com');
    expect(provider.userId, 'U1');

    // Logout
    when(() => api.logout()).thenAnswer((_) async {});
    when(() => db.clearAll()).thenAnswer((_) async {});

    provider.setFakeUser(null);
    await provider.logout();

    expect(provider.isAuthenticated, false);
    expect(provider.email, null);
    expect(provider.userId, null);
    expect(provider.tasks, isEmpty);
  });

  test('Error handling dan loading states', () async {
    when(() => api.login(any(), any())).thenThrow(Exception("Invalid"));

    expect(() async {
      await provider.login("mail@mail.com", "wrong");
    }, throwsException);

    expect(provider.isAuthenticated, false);

    await provider.loadTasksOfflineFirst();

    expect(provider.errorMessage, null);
    expect(provider.tasks.isEmpty, true);
    expect(provider.isTaskLoading, false);
  });

  test('Data validation', () async {
    final success = await provider.addTask("", "desc");
    expect(success, false);

    when(() => db.updateTask(any())).thenAnswer((_) async => 0);

    final t = Task(title: "A", description: "B", userId: "User1");
    final upCek = await db.updateTask(t);
    expect(upCek, 0);
  });
}
