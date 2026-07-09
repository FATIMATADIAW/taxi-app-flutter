import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get utilisateurConnecte => _auth.authStateChanges();

  User? get utilisateurActuel => _auth.currentUser;

  Future<String?> inscription({
    required String email,
    required String motDePasse,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: motDePasse,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _traduireErreur(e.code);
    }
  }

  Future<String?> connexion({
    required String email,
    required String motDePasse,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: motDePasse,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _traduireErreur(e.code);
    }
  }

  Future<void> deconnexion() async {
    await _auth.signOut();
  }

  String _traduireErreur(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Cette adresse email est déjà utilisée.';
      case 'invalid-email':
        return 'Adresse email invalide.';
      case 'weak-password':
        return 'Le mot de passe doit contenir au moins 6 caractères.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ou mot de passe incorrect.';
      default:
        return 'Une erreur est survenue. Veuillez réessayer.';
    }
  }
}