// Drives AuthCubit with a fake AuthRepository. Proves the loading flag and the
// friendly-error path with no Firebase connection. This is the test to show if
// asked how you would test state management.
import 'package:bloc_test/bloc_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bridge/models/app_user.dart';
import 'package:bridge/repositories/auth_repository.dart';
import 'package:bridge/features/auth/auth_cubit.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;

  setUp(() {
    repo = MockAuthRepository();
    // The cubit subscribes to these the moment it is constructed.
    when(() => repo.authState()).thenAnswer((_) => const Stream<User?>.empty());
    when(() => repo.appUserStream(any())).thenAnswer((_) => const Stream<AppUser?>.empty());
  });

  blocTest<AuthCubit, AuthState>(
    'signIn toggles submitting true then false on success',
    build: () {
      when(() => repo.signIn(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async {});
      return AuthCubit(repo);
    },
    act: (cubit) => cubit.signIn('a@b.com', 'secret1'),
    expect: () => [
      isA<AuthState>().having((s) => s.submitting, 'submitting', true),
      isA<AuthState>().having((s) => s.submitting, 'submitting', false),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'signIn surfaces a friendly message on wrong password',
    build: () {
      when(() => repo.signIn(email: any(named: 'email'), password: any(named: 'password')))
          .thenThrow(Exception('wrong-password'));
      return AuthCubit(repo);
    },
    act: (cubit) => cubit.signIn('a@b.com', 'nope'),
    expect: () => [
      isA<AuthState>().having((s) => s.submitting, 'submitting', true),
      isA<AuthState>().having((s) => s.error, 'error', 'Wrong email or password.'),
    ],
  );
}
