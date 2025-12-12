import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

// SESUAIKAN PATH INI dengan struktur project Anda
import 'package:latihan_supabase/screens/login_screen.dart';
import 'package:latihan_supabase/providers/task_provider.dart';

// Generate mock dengan: flutter pub run build_runner build
@GenerateMocks([TaskProvider])
import 'login_screen_test.mocks.dart';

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
        home: LoginScreen(),
      ),
    );
  }

  group('LoginScreen Widget Tests', () {
    testWidgets('should display login form with all elements',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Login'), findsNWidgets(2)); // AppBar + Button
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.text('Belum punya akun? Register'), findsOneWidget);
    });

    testWidgets('should toggle between login and register mode',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Login'), findsNWidgets(2)); // AppBar + Button
      expect(find.text('Belum punya akun? Register'), findsOneWidget);

      await tester.tap(find.text('Belum punya akun? Register'));
      await tester.pumpAndSettle();

      expect(find.text('Register'), findsNWidgets(2)); // AppBar + Button
      expect(find.text('Sudah punya akun? Login'), findsOneWidget);
    });

    testWidgets('should toggle password visibility', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      final passwordField = find.byType(TextFormField).last;
      final visibilityIcon = find.byIcon(Icons.visibility);

      expect(visibilityIcon, findsOneWidget);

      await tester.tap(visibilityIcon);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });

    testWidgets('should validate empty email field', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('Email harus diisi'), findsOneWidget);
    });

    testWidgets('should validate invalid email format',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(find.byType(TextFormField).first, 'invalidemail');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('Email tidak valid'), findsOneWidget);
    });

    testWidgets('should validate empty password field',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(
          find.byType(TextFormField).first, 'test@example.com');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('Password harus diisi'), findsOneWidget);
    });

    testWidgets('should validate password length', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(
          find.byType(TextFormField).first, 'test@example.com');
      await tester.enterText(find.byType(TextFormField).last, '12345');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('Password minimal 6 karakter'), findsOneWidget);
    });

    testWidgets('should call login with valid credentials',
        (WidgetTester tester) async {
      when(mockTaskProvider.login(any, any))
          .thenAnswer((_) async => true);

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(
          find.byType(TextFormField).first, 'test@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      verify(mockTaskProvider.login('test@example.com', 'password123'))
          .called(1);
    });

    testWidgets('should call register with valid credentials',
        (WidgetTester tester) async {
      when(mockTaskProvider.register(any, any))
          .thenAnswer((_) async => true);

      await tester.pumpWidget(createWidgetUnderTest());

      // Toggle to register mode
      await tester.tap(find.text('Belum punya akun? Register'));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byType(TextFormField).first, 'test@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      verify(mockTaskProvider.register('test@example.com', 'password123'))
          .called(1);
    });

    testWidgets('should show error snackbar on login failure',
        (WidgetTester tester) async {
      when(mockTaskProvider.login(any, any))
          .thenAnswer((_) async => false);
      when(mockTaskProvider.errorMessage).thenReturn('Login gagal');

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(
          find.byType(TextFormField).first, 'test@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('Login gagal'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('should show loading indicator when isLoading is true',
        (WidgetTester tester) async {
      when(mockTaskProvider.isLoading).thenReturn(true);

      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('should trim email input', (WidgetTester tester) async {
      when(mockTaskProvider.login(any, any))
          .thenAnswer((_) async => true);

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(
          find.byType(TextFormField).first, '  test@example.com  ');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      verify(mockTaskProvider.login('test@example.com', 'password123'))
          .called(1);
    });
  });
}