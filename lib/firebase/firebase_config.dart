import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Central access point for all Firebase instances.
/// Use this instead of calling FirebaseAuth.instance / 
/// FirebaseFirestore.instance directly across the app.
class FirebaseConfig {

  FirebaseConfig._();

  // =========================
  // FIREBASE INSTANCES
  // =========================

  static final FirebaseAuth auth =
      FirebaseAuth.instance;

  static final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  static final FirebaseStorage storage =
      FirebaseStorage.instance;

  // =========================
  // COLLECTION REFERENCES
  // =========================

  static CollectionReference get usersRef =>
      firestore.collection('users');

  static CollectionReference get productsRef =>
      firestore.collection('products');

  static CollectionReference get ordersRef =>
      firestore.collection('orders');

  static CollectionReference cartRef(String uid) =>
      usersRef.doc(uid).collection('cart');

  static CollectionReference wishlistRef(String uid) =>
      usersRef.doc(uid).collection('wishlist');

  static CollectionReference addressRef(String uid) =>
      usersRef.doc(uid).collection('address');

  // =========================
  // CURRENT USER HELPER
  // =========================

  static User? get currentUser => auth.currentUser;

  static String? get currentUid => auth.currentUser?.uid;

  static bool get isLoggedIn => auth.currentUser != null;

  // =========================
  // AUTH STATE STREAM
  // =========================

  static Stream<User?> get authStateChanges =>
      auth.authStateChanges();
}
