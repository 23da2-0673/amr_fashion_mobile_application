import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'product.dart';
import 'address.dart';

class AppProvider extends ChangeNotifier {

  // =========================
  // FIREBASE
  // =========================

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  // =========================
  // AUTH STATE
  // =========================

  String _userName = '';

  String _userEmail = '';

  String get userName => _userName;

  String get userEmail => _userEmail;

  User? get currentUser =>
      _auth.currentUser;

  bool get isLoggedIn =>
      _auth.currentUser != null;

  // LOAD USER DATA
  Future<void> loadUserData() async {

    User? user =
        _auth.currentUser;

    if (user == null) return;

    final doc =
        await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

    if (doc.exists) {

      final data = doc.data()!;

      _userName =
          data['name'] ?? '';

      _userEmail =
          data['email'] ??
              user.email ??
              '';

      notifyListeners();
    }
  }

  // UPDATE USER DATA
  Future<void> updateUserData({

    required String name,
    required String phone,

  }) async {

    User? user =
        _auth.currentUser;

    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({

      'name': name,
      'phone': phone,

    });

    _userName = name;

    notifyListeners();
  }

  // LOGOUT
  Future<void> logout() async {

    await _auth.signOut();

    clearLocalData();
  }

  // CLEAR LOCAL DATA
  void clearLocalData() {

    _userName = '';

    _userEmail = '';

    _cartItems.clear();

    _wishlist.clear();

    _address = null;

    notifyListeners();
  }

  // =========================
  // ADDRESS SYSTEM
  // =========================

  Address? _address;

  Address? get address =>
      _address;

  // SAVE ADDRESS
  Future<void> saveAddress(
    Address address,
  ) async {

    User? user =
        _auth.currentUser;

    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('address')
        .doc('main')
        .set(address.toMap());

    _address = address;

    notifyListeners();
  }

  // LOAD ADDRESS
  Future<void> loadAddress() async {

    User? user =
        _auth.currentUser;

    if (user == null) return;

    final doc =
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('address')
            .doc('main')
            .get();

    if (doc.exists) {

      _address =
          Address.fromMap(
            doc.data()!,
          );

      notifyListeners();
    }
  }

  // =========================
  // CART MANAGEMENT
  // =========================

  final List<CartItem>
      _cartItems = [];

  List<CartItem>
      get cartItems =>
          _cartItems;

  double get cartTotal =>
      _cartItems.fold(

        0,

        (total, item) =>
            total + item.total,
      );

  int get cartCount =>
      _cartItems.fold(

        0,

        (total, item) =>
            total + item.quantity,
      );

  // LOAD CART
  Future<void> loadCart() async {

    User? user =
        _auth.currentUser;

    if (user == null) return;

    final snapshot =
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('cart')
            .get();

    _cartItems.clear();

    for (var doc in snapshot.docs) {

      final data = doc.data();

      final product = Product(

        id:
            data['productId'],

        name:
            data['name'],

        category: '',

        price:
            (data['price'] as num)
                .toDouble(),

        imageUrl:
            data['imageUrl'],

        description: '',

        colors: [
          data['color']
        ],

        sizes: [
          data['size']
        ],
      );

      _cartItems.add(

        CartItem(

          product: product,

          selectedSize:
              data['size'],

          selectedColor:
              data['color'],

          quantity:
              data['quantity'],
        ),
      );
    }

    notifyListeners();
  }

  // ADD TO CART
  Future<void> addToCart(

    Product product,
    String size,
    String color,

  ) async {

    final existing =
        _cartItems.where(

      (item) =>

          item.product.id ==
              product.id &&

          item.selectedSize ==
              size &&

          item.selectedColor ==
              color,
    );

    if (existing.isNotEmpty) {

      existing.first.quantity++;

    } else {

      _cartItems.add(

        CartItem(

          product: product,

          selectedSize:
              size,

          selectedColor:
              color,
        ),
      );
    }

    notifyListeners();

    User? user =
        _auth.currentUser;

    if (user != null) {

      final docId =
          '${product.id}_${size}_$color';

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .doc(docId)
          .set({

        'productId':
            product.id,

        'name':
            product.name,

        'imageUrl':
            product.imageUrl,

        'price':
            product.price,

        'size':
            size,

        'color':
            color,

        'quantity':
            existing.isNotEmpty
                ? existing.first.quantity
                : 1,

        'createdAt':
            Timestamp.now(),
      });
    }
  }

  // REMOVE CART ITEM
  Future<void> removeFromCart(
    int index,
  ) async {

    final item =
        _cartItems[index];

    User? user =
        _auth.currentUser;

    if (user != null) {

      final docId =
          '${item.product.id}_${item.selectedSize}_${item.selectedColor}';

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .doc(docId)
          .delete();
    }

    _cartItems.removeAt(index);

    notifyListeners();
  }

  // UPDATE QUANTITY
  Future<void> updateQuantity(

    int index,
    int qty,

  ) async {

    final item =
        _cartItems[index];

    User? user =
        _auth.currentUser;

    if (qty <= 0) {

      await removeFromCart(index);

      return;
    }

    _cartItems[index].quantity =
        qty;

    notifyListeners();

    if (user != null) {

      final docId =
          '${item.product.id}_${item.selectedSize}_${item.selectedColor}';

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .doc(docId)
          .update({

        'quantity': qty,
      });
    }
  }

  // CLEAR CART
  Future<void> clearCart() async {

    User? user =
        _auth.currentUser;

    if (user != null) {

      final snapshot =
          await _firestore
              .collection('users')
              .doc(user.uid)
              .collection('cart')
              .get();

      for (var doc in snapshot.docs) {

        await doc.reference.delete();
      }
    }

    _cartItems.clear();

    notifyListeners();
  }

  // =========================
  // PLACE ORDER
  // =========================

  Future<void> placeOrder() async {

    User? user =
        _auth.currentUser;

    if (user == null) return;

    if (_address == null) {

      throw Exception(
        'Please add delivery address',
      );
    }

    if (_cartItems.isEmpty) {

      throw Exception(
        'Cart is empty',
      );
    }

    await _firestore
        .collection('orders')
        .add({

      'userId':
          user.uid,

      'userEmail':
          user.email,

      'total':
          cartTotal,

      'status':
          'Pending',

      'createdAt':
          Timestamp.now(),

      'items':
          _cartItems.map((item) => {

        'productId':
            item.product.id,

        'name':
            item.product.name,

        'price':
            item.product.price,

        'quantity':
            item.quantity,

        'imageUrl':
            item.product.imageUrl,

        'size':
            item.selectedSize,

        'color':
            item.selectedColor,

      }).toList(),

      'address': {

        'fullName':
            _address!.fullName,

        'phone':
            _address!.phone,

        'street':
            _address!.street,

        'city':
            _address!.city,

        'district':
            _address!.district,

        'postalCode':
            _address!.postalCode,
      }
    });

    await clearCart();
  }

  // =========================
  // WISHLIST MANAGEMENT
  // =========================

  final List<WishlistItem>
      _wishlist = [];

  List<WishlistItem>
      get wishlist =>
          _wishlist;

  bool isWishlisted(
    String productId,
  ) {

    return _wishlist.any(

      (wishlistItem) =>

          wishlistItem.product.id ==
          productId,
    );
  }

  // LOAD WISHLIST
  Future<void> loadWishlist() async {

    User? user =
        _auth.currentUser;

    if (user == null) return;

    final snapshot =
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('wishlist')
            .get();

    _wishlist.clear();

    for (var doc in snapshot.docs) {

      final data = doc.data();

      final product = Product(

        id:
            data['productId'],

        name:
            data['name'],

        category: '',

        price:
            (data['price'] as num)
                .toDouble(),

        imageUrl:
            data['imageUrl'],

        description: '',

        colors: [
          data['color']
        ],

        sizes: [
          data['size']
        ],
      );

      _wishlist.add(

        WishlistItem(

          product: product,

          size:
              data['size'],

          color:
              data['color'],
        ),
      );
    }

    notifyListeners();
  }

  // TOGGLE WISHLIST
  Future<void> toggleWishlist(

    Product product,
    String size,
    String color,

  ) async {

    User? user =
        _auth.currentUser;

    if (user == null) return;

    final docId =
        '${product.id}_${size}_$color';

    // REMOVE
    if (isWishlisted(product.id)) {

      _wishlist.removeWhere(

        (wishlistItem) =>

            wishlistItem.product.id ==
            product.id,
      );

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('wishlist')
          .doc(docId)
          .delete();
    }

    // ADD
    else {

      _wishlist.add(

        WishlistItem(

          product: product,

          size: size,

          color: color,
        ),
      );

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('wishlist')
          .doc(docId)
          .set({

        'productId':
            product.id,

        'name':
            product.name,

        'imageUrl':
            product.imageUrl,

        'price':
            product.price,

        'size':
            size,

        'color':
            color,

        'createdAt':
            Timestamp.now(),
      });
    }

    notifyListeners();
  }
}