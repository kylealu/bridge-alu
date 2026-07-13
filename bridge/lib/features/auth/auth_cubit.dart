import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/enums.dart';
import '../../models/app_user.dart';
import '../../repositories/auth_repository.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

// Single source of truth for the session. The whole app rebuilds off this.
class AuthState extends Equatable {
  final AuthStatus status;
  final AppUser? user;
  final bool submitting; // true while a sign-in/up call is in flight
  final String? error;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.submitting = false,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    bool? submitting,
    String? error,
    bool clearError = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        submitting: submitting ?? this.submitting,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [status, user, submitting, error];
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repo;
  StreamSubscription? _authSub;
  StreamSubscription? _userSub;

  AuthCubit(this._repo) : super(const AuthState()) {
    // Listen to Firebase auth changes. When signed in, also stream the user's
    // profile doc so role/name update live without a manual refresh.
    _authSub = _repo.authState().listen((fbUser) {
      _userSub?.cancel();
      if (fbUser == null) {
        emit(const AuthState(status: AuthStatus.unauthenticated));
      } else {
        _userSub = _repo.appUserStream(fbUser.uid).listen((appUser) {
          if (appUser != null) {
            emit(state.copyWith(status: AuthStatus.authenticated, user: appUser));
          }
        });
      }
    });
  }

  Future<void> signIn(String email, String password) =>
      _guard(() => _repo.signIn(email: email, password: password));

  Future<void> signUp(String name, String email, String password, UserRole role) =>
      _guard(() => _repo.signUp(name: name, email: email, password: password, role: role));

  Future<void> googleSignIn(UserRole roleIfNew) =>
      _guard(() => _repo.signInWithGoogle(roleIfNew));

  Future<void> signOut() => _repo.signOut();

  // Wraps any auth action in loading + error handling so every screen gets a
  // consistent submitting flag and a friendly message.
  Future<void> _guard(Future<void> Function() action) async {
    emit(state.copyWith(submitting: true, clearError: true));
    try {
      await action();
      emit(state.copyWith(submitting: false));
    } catch (e) {
      emit(state.copyWith(submitting: false, error: _friendly(e)));
    }
  }

  String _friendly(Object e) {
    final s = e.toString();
    if (s.contains('alu-domain-only')) {
      return 'Use your ALU email (@alustudent.com or @alueducation.com).';
    }
    if (s.contains('user-not-found')) return 'No account found for that email.';
    if (s.contains('wrong-password') || s.contains('invalid-credential')) {
      return 'Wrong email or password.';
    }
    if (s.contains('email-already-in-use')) return 'That email is already registered.';
    if (s.contains('weak-password')) return 'Password should be at least 6 characters.';
    if (s.contains('network')) return 'Network error. Check your connection.';
    return 'Something went wrong. Please try again.';
  }

  @override
  Future<void> close() {
    _authSub?.cancel();
    _userSub?.cancel();
    return super.close();
  }
}
