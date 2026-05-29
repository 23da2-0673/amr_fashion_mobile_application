import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// FirestoreSeeder pre-loads all products into Firestore.
/// Call seedProducts() once from the admin or from main.dart
/// during development to populate the products collection.
///
/// Usage (run once):
///   await FirestoreSeeder.seedProducts();
class FirestoreSeeder {

  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // =========================
  // SEED PRODUCTS
  // =========================

  static Future<void> seedProducts({bool forceReseed = false}) async {

    final collection = _firestore.collection('products');

    // FORCE RE-SEED: delete all existing products first
    if (forceReseed) {
      final existing = await collection.get();
      for (final doc in existing.docs) {
        await doc.reference.delete();
      }
      debugPrint('Old products cleared. Re-seeding...');
    } else {
      // CHECK IF ALREADY SEEDED
      final existing = await collection.limit(1).get();
      if (existing.docs.isNotEmpty) {
        debugPrint('Products already seeded. Skipping.');
        return;
      }
    }

    final products = _products();

    final batch = _firestore.batch();

    for (final product in products) {
      final docRef = collection.doc();
      batch.set(docRef, {
        ...product,
        'createdAt': Timestamp.now(),
      });
    }

    await batch.commit();

    debugPrint('✅ ${products.length} products seeded to Firestore.');
  }

  // =========================
  // PRODUCT DATA
  // =========================

  static List<Map<String, dynamic>> _products() {
    return [

      // ---- MEN ----
      {
        'name': 'Premium Chinese Pant',
        'category': 'men',
        'price': 129.99,
        'description':
            'A stylish Chinese pant for everyday wear. Made from premium breathable fabric.',
        'imageUrl':
            'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=400',
        'colors': ['Black', 'Blue'],
        'sizes': ['S', 'M', 'L', 'XL'],
        'isFeatured': true,
      },
      {
        'name': 'Mens Puffer Jacket',
        'category': 'men',
        'price': 159.99,
        'description':
            'Comfortable puffer jacket for cold weather. Water-resistant outer shell.',
        'imageUrl':
            'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=400',
        'colors': ['Navy', 'Khaki'],
        'sizes': ['S', 'M', 'L', 'XL'],
        'isFeatured': true,
      },
      {
        'name': 'Classic Oxford Shirt',
        'category': 'men',
        'price': 89.99,
        'description':
            'A timeless Oxford shirt suitable for both casual and formal occasions.',
        'imageUrl':
            'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=400',
        'colors': ['White', 'Light Blue'],
        'sizes': ['S', 'M', 'L', 'XL'],
        'isFeatured': false,
      },
      {
        'name': 'Slim Fit Chino Pants',
        'category': 'men',
        'price': 99.99,
        'description':
            'Modern slim fit chino pants. Versatile and comfortable for all day wear.',
        'imageUrl':
            'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=400',
        'colors': ['Beige', 'Olive', 'Navy'],
        'sizes': ['S', 'M', 'L', 'XL'],
        'isFeatured': false,
      },

      // ---- WOMEN ----
      {
        'name': 'Premium Cotton Pant',
        'category': 'women',
        'price': 79.99,
        'description':
            'Lightweight cotton pants perfect for sunny days. Soft and breathable.',
        'imageUrl':
            'https://images.unsplash.com/photo-1594938298603-c8148c4b4e20?w=400',
        'colors': ['Pink', 'White'],
        'sizes': ['XS', 'S', 'M', 'L'],
        'isFeatured': true,
      },
      {
        'name': 'Linen Shirt',
        'category': 'women',
        'price': 99.99,
        'description':
            'Classic linen shirt with a relaxed fit. Perfect for warm weather.',
        'imageUrl':
            'https://images.unsplash.com/photo-1485968579580-b6d095142e6e?w=400',
        'colors': ['Blue', 'Black'],
        'sizes': ['S', 'M', 'L'],
        'isFeatured': true,
      },
      {
        'name': 'Floral Wrap Dress',
        'category': 'women',
        'price': 119.99,
        'description':
            'Elegant floral wrap dress ideal for brunch or casual outings.',
        'imageUrl':
            'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=400',
        'colors': ['Red Floral', 'Blue Floral'],
        'sizes': ['XS', 'S', 'M', 'L'],
        'isFeatured': false,
      },
      {
        'name': 'Knit Cardigan',
        'category': 'women',
        'price': 89.99,
        'description':
            'Soft knit cardigan perfect for layering. Cozy and stylish.',
        'imageUrl':
            'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=400',
        'colors': ['Cream', 'Grey', 'Dusty Pink'],
        'sizes': ['S', 'M', 'L'],
        'isFeatured': false,
      },

      // ---- KIDS ----
      {
        'name': 'Kids Hoodie',
        'category': 'kids',
        'price': 59.99,
        'description':
            'Comfortable hoodie for active kids. Machine washable and durable.',
        'imageUrl':
            'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=400',
        'colors': ['Red', 'Blue'],
        'sizes': ['XS', 'S', 'M'],
        'isFeatured': true,
      },
      {
        'name': 'Baby Girl Occasion Dress',
        'category': 'kids',
        'price': 49.99,
        'description':
            'Beautiful sleeveless dress for special occasions. Soft tulle skirt.',
        'imageUrl':
            'https://images.unsplash.com/photo-1519689680058-324335c77eba?w=400',
        'colors': ['White', 'Pink'],
        'sizes': ['XS', 'S', 'M'],
        'isFeatured': true,
      },
      {
        'name': 'Boys Denim Shorts',
        'category': 'kids',
        'price': 39.99,
        'description':
            'Classic denim shorts for boys. Adjustable waistband for a perfect fit.',
        'imageUrl':
            'https://images.unsplash.com/photo-1543087903-1ac2364bbb7b?w=400',
        'colors': ['Blue', 'Light Blue'],
        'sizes': ['XS', 'S', 'M', 'L'],
        'isFeatured': false,
      },

      // ---- BEAUTY ----
      {
        'name': 'Saffron Face Wash',
        'category': 'beauty',
        'price': 89.99,
        'description':
            'A natural face wash infused with saffron for a radiant complexion.',
        'imageUrl':
            'https://images.unsplash.com/photo-1570194065650-d99fb4bedf0a?w=400',
        'colors': ['Clear'],
        'sizes': ['50ml', '100ml'],
        'isFeatured': true,
      },
      {
        'name': 'Classic Nail Polish',
        'category': 'beauty',
        'price': 29.99,
        'description':
            'Long-lasting nail polish with vibrant color payoff.',
        'imageUrl':
            'https://images.unsplash.com/photo-1604654894610-df63bc536371?w=400',
        'colors': ['Red', 'Nude', 'Pink', 'Black'],
        'sizes': ['10ml'],
        'isFeatured': false,
      },
      {
        'name': 'Hydrating Lip Gloss',
        'category': 'beauty',
        'price': 19.99,
        'description':
            'Non-sticky lip gloss with a beautiful shine and subtle tint.',
        'imageUrl':
            'https://images.unsplash.com/photo-1586495777744-4e6232bf2f6b?w=400',
        'colors': ['Clear', 'Rose', 'Berry'],
        'sizes': ['5ml'],
        'isFeatured': false,
      },
    ];
  }
}
