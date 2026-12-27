import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';

class AuthState {
  final User? user;
  final bool loading;
  final String? error;

  const AuthState({this.user, this.loading = false, this.error});
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;

  AuthCubit(this.repository) : super(AuthState(user: repository.currentUser));

  Future<void> signUp(String email, String password) async {
    if (password.length < 6) {
      emit(
        AuthState(
          user: state.user,
          error: 'Password must be at least 6 characters',
        ),
      );
      return;
    }

    emit(AuthState(user: state.user, loading: true));

    try {
      final result = await repository.signUp(email, password);
      emit(AuthState(user: result.user));
    } on FirebaseAuthException catch (e) {
      emit(
        AuthState(
          error: e.code == 'email-already-in-use'
              ? 'Email already registered'
              : e.message ?? 'Signup failed',
        ),
      );
    } catch (_) {
      emit(const AuthState(error: 'Signup failed. Try again.'));
    }
  }

  Future<void> signIn(String email, String password) async {
    if (password.length < 6) {
      emit(const AuthState(error: 'Password must be at least 6 characters'));
      return;
    }

    emit(AuthState(user: state.user, loading: true));

    try {
      final result = await repository.signIn(email, password);
      emit(AuthState(user: result.user));
    } on FirebaseAuthException catch (e) {
      emit(
        AuthState(
          error:
              e.code == 'invalid-credential' ||
                  e.code == 'wrong-password' ||
                  e.code == 'user-not-found'
              ? 'Wrong email or password'
              : e.message ?? 'Login failed',
        ),
      );
    } catch (_) {
      emit(const AuthState(error: 'Login failed. Try again.'));
    }
  }

  Future<void> signOut() async {
    await repository.signOut();
    emit(const AuthState());
  }
}
