import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // =========================
  // REGISTER
  // =========================

  Future<String?> signUp({

    required String name,
    required String email,
    required String password,

  }) async {

    try {

      UserCredential result =
          await _auth
              .createUserWithEmailAndPassword(

        email: email,
        password: password,
      );

      User? user = result.user;

      if (user != null) {

        await _firestore
            .collection('users')
            .doc(user.uid)
            .set({

          'name': name,

          'email': email,

          'createdAt':
              Timestamp.now(),

        });
      }

      return null;

    } on FirebaseAuthException catch (e) {

      return e.message;

    } catch (e) {

      return e.toString();
    }
  }

  // =========================
  // LOGIN
  // =========================

  Future<String?> login({

    required String email,
    required String password,

  }) async {

    try {

      await _auth
          .signInWithEmailAndPassword(

        email: email,
        password: password,
      );

      return null;

    } on FirebaseAuthException catch (e) {

      return e.message;

    } catch (e) {

      return e.toString();
    }
  }

  // =========================
  // LOGOUT
  // =========================

  Future<void> logout() async {

    await _auth.signOut();
  }
}