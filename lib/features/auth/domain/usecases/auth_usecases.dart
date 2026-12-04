import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class WatchAuthState {
  const WatchAuthState(this._repo);
  final AuthRepository _repo;
  Stream<AppUser?> call() => _repo.authStateChanges();
}

class SignIn {
  const SignIn(this._repo);
  final AuthRepository _repo;

  Future<void> call({required String email, required String password}) {
    if (email.trim().isEmpty || password.isEmpty) {
      throw const AuthFailure('Enter your email and password.');
    }
    return _repo.signIn(email: email.trim(), password: password);
  }
}

class SignUp {
  const SignUp(this._repo);
  final AuthRepository _repo;

  Future<void> call({
    required String name,
    required String email,
    required String password,
  }) {
    if (name.trim().isEmpty) throw const AuthFailure('Enter your name.');
    if (password.length < 6) {
      throw const AuthFailure('Password must be at least 6 characters.');
    }
    return _repo.signUp(name: name.trim(), email: email.trim(), password: password);
  }
}

class SignOut {
  const SignOut(this._repo);
  final AuthRepository _repo;
  Future<void> call() => _repo.signOut();
}
