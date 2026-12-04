import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

/// Checking for a saved session on startup.
class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  const Authenticated(this.user);
  final AppUser user;
  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {
  const Unauthenticated({this.submitting = false, this.error});
  final bool submitting;
  final String? error;
  @override
  List<Object?> get props => [submitting, error];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required WatchAuthState watchAuthState,
    required SignIn signIn,
    required SignUp signUp,
    required SignOut signOut,
  })  : _watch = watchAuthState,
        _signIn = signIn,
        _signUp = signUp,
        _signOut = signOut,
        super(const AuthLoading());

  final WatchAuthState _watch;
  final SignIn _signIn;
  final SignUp _signUp;
  final SignOut _signOut;
  StreamSubscription<AppUser?>? _sub;

  void start() {
    _sub = _watch().listen((user) {
      emit(user == null ? const Unauthenticated() : Authenticated(user));
    });
  }

  Future<void> signIn(String email, String password) =>
      _run(() => _signIn(email: email, password: password));

  Future<void> signUp(String name, String email, String password) =>
      _run(() => _signUp(name: name, email: email, password: password));

  Future<void> signOut() => _signOut();

  Future<void> _run(Future<void> Function() action) async {
    emit(const Unauthenticated(submitting: true));
    try {
      await action();
      // On success the auth stream emits Authenticated.
    } on AuthFailure catch (e) {
      emit(Unauthenticated(error: e.message));
    } catch (_) {
      emit(const Unauthenticated(error: 'Something went wrong. Try again.'));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
