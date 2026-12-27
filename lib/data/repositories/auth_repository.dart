import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  User? get currentUser;

  Future<UserCredential> signUp(String email, String password);

  Future<UserCredential> signIn(String email, String password);

  Future<void> signOut();
}
