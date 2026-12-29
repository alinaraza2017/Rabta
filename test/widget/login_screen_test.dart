import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/core/theme/app_theme.dart';
import 'package:rabta/features/auth/domain/auth_repository.dart';
import 'package:rabta/features/auth/presentation/auth_providers.dart';
import 'package:rabta/features/auth/presentation/login_screen.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repo;
  setUp(() => repo = _MockAuthRepository());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
    ),
  );

  testWidgets('empty form shows validation errors', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    verifyZeroInteractions(repo);
  });

  testWidgets('failed login shows the friendly message', (tester) async {
    when(() => repo.logIn(any(), any()))
        .thenThrow(AuthException.fromCode('wrong-password'));
    await pump(tester);
    await tester.enterText(find.byKey(const Key('login_email')), 'a@b.pk');
    await tester.enterText(find.byKey(const Key('login_password')), 'x');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Email or password is incorrect.'), findsOneWidget);
  });
}
