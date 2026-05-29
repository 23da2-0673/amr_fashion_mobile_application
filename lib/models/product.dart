import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final String description;
  final List<String> colors;
  final List<String> sizes;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.description,
    this.colors = const [],
    this.sizes = const [],
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {

    final data = doc.data() as Map<String, dynamic>;

    return Product(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      description: data['description'] ?? '',
      // SAFELY PARSE — handles both array and comma string
      colors: _parseStringList(data['colors']),
      sizes: _parseStringList(data['sizes']),
    );
  }

  // HANDLES: ["Black","Blue"], "Black, Blue", or null
  static List<String> _parseStringList(dynamic value) {

    if (value == null) return [];

    // ALREADY A LIST — standard Firestore array
    if (value is List) {
      return value
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    // STORED AS A COMMA-SEPARATED STRING — fix legacy data
    if (value is String && value.isNotEmpty) {
      return value
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return [];
  }
}

class CartItem {
  final Product product;
  int quantity;
  String selectedSize;
  String selectedColor;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedSize = 'M',
    this.selectedColor = 'Black',
  });

  double get total => product.price * quantity;
}

class WishlistItem {
  final Product product;
  final String size;
  final String color;

  WishlistItem({
    required this.product,
    required this.size,
    required this.color,
  });
}
