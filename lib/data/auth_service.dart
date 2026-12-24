import 'package:firebase_auth/firebase_auth.dart';

/// Register, log in and log out with Firebase (email and password).
class AuthService {
  AuthService._();

  static FirebaseAuth get _auth => FirebaseAuth.instance;

  static bool get isLoggedIn => _auth.currentUser != null;
  static String? get uid => _auth.currentUser?.uid;
  static String? get email => _auth.currentUser?.email;

  /// Firebase also logs the new user in.
  static Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
  }

  static Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  static Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  static Future<void> logout() => _auth.signOut();

  /// Firebase asks for the password again before an account can be deleted.
  static Future<void> confirmPassword(String password) async {
    final user = _auth.currentUser!;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: password),
    );
  }

  static Future<void> deleteLogin() async => _auth.currentUser?.delete();

  /// Turns a Firebase error into a message the user can read.
  static String messageFor(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'This email already has an account. Log in instead.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Use a stronger password with at least 6 characters.';
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'The email or password is incorrect.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a few minutes and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check it and try again.';
      case 'operation-not-allowed':
      case 'configuration-not-found':
        return 'Email login is not turned on in the Firebase console.';
      default:
        return 'Could not complete the login step. Please try again.';
    }
  }
}
