import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  GoogleAuthService._();

  static final GoogleAuthService instance = GoogleAuthService._();

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      debugPrint("========== STEP 1 ==========");
      debugPrint("Starting Google Sign In");

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      debugPrint("========== STEP 2 ==========");
      debugPrint("Google User: ${googleUser?.email}");

      if (googleUser == null) {
        debugPrint("USER CANCELLED LOGIN");
        return null;
      }

      debugPrint("========== STEP 3 ==========");
      debugPrint("Getting Authentication");

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      debugPrint("Access Token Exists: ${googleAuth.accessToken != null}");
      debugPrint("ID Token Exists: ${googleAuth.idToken != null}");

      debugPrint("========== STEP 4 ==========");
      debugPrint("Creating Credential");

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      debugPrint("========== STEP 5 ==========");
      debugPrint("Firebase Sign In");

      final userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);

      debugPrint("========== STEP 6 ==========");
      debugPrint("Firebase Login Success");

      final user = userCredential.user;

      debugPrint("UID: ${user?.uid}");
      debugPrint("EMAIL: ${user?.email}");

      if (user == null) {
        debugPrint("USER IS NULL");
        return null;
      }

      return {
        'id': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'photoUrl': user.photoURL,
      };
    } on FirebaseAuthException catch (e, s) {
      debugPrint("========== FIREBASE ERROR ==========");
      debugPrint("CODE: ${e.code}");
      debugPrint("MESSAGE: ${e.message}");
      debugPrint("ERROR: $e");
      debugPrint("STACK: $s");
      return null;
    } catch (e, s) {
      debugPrint("========== GENERAL ERROR ==========");
      debugPrint("ERROR TYPE: ${e.runtimeType}");
      debugPrint("ERROR: $e");
      debugPrint("STACK: $s");
      return null;
    }
  }
  Future<void> signOut() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseAuth.instance.signOut();
      }
    } catch (e) {
      debugPrint("SignOut Firebase Error: $e");
    }
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint("SignOut Google Error: $e");
    }
  }
}
