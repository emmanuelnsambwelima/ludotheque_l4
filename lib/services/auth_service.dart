import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Stream pour suivre l'état de l'utilisateur en temps réel (Persistance)
  Stream<User?> get user {
    return _auth.authStateChanges();
  }

  // --- NOUVELLE FONCTION : CONNEXION GOOGLE (Exigence Canevas Point 1) ---
  Future<User?> signInWithGoogle() async {
    try {
      // 1. Déclencher le flux d'authentification Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // L'utilisateur a annulé

      // 2. Obtenir les détails d'authentification de la demande
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 3. Créer un nouvel identifiant pour Firebase
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 4. Se connecter à Firebase avec l'identifiant Google
      UserCredential result = await _auth.signInWithCredential(credential);
      print("Connecté avec Google : ${result.user?.displayName}");
      return result.user;
    } catch (e) {
      print("Erreur lors de la connexion Google: ${e.toString()}");
      return null;
    }
  }

  // Fonction d'inscription avec Email et Mot de passe
  Future<User?> registerWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        print("Erreur : Cet email est déjà utilisé.");
      } else if (e.code == 'weak-password') {
        print("Erreur : Le mot de passe est trop court.");
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Fonction de connexion avec Email et Mot de passe
  Future<User?> loginWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      print("Erreur de connexion Firebase: ${e.message}");
      return null;
    } catch (e) {
      return null;
    }
  }

  // Fonction de déconnexion améliorée
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut(); // Déconnecter aussi de Google
      await _auth.signOut();
      print("Déconnexion réussie");
    } catch (e) {
      print("Erreur de déconnexion: ${e.toString()}");
    }
  }
}