import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String name;
  final double price;
  final int quantity;
  final String imageUrl;
  final String size;
  final String color;

  OrderItem({
    required this.name,
    required this.price,
    required this.quantity,
    required this.imageUrl,
    required this.size,
    required this.color,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      name: map['name'] ?? '',
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] ?? 1,
      imageUrl: map['imageUrl'] ?? '',
      size: map['size'] ?? '',
      color: map['color'] ?? '',
    );
  }
}

class OrderAddress {
  final String fullName;
  final String phone;
  final String street;
  final String city;
  final String district;
  final String postalCode;

  OrderAddress({
    required this.fullName,
    required this.phone,
    required this.street,
    required this.city,
    required this.district,
    required this.postalCode,
  });

  factory OrderAddress.fromMap(Map<String, dynamic> map) {
    return OrderAddress(
      fullName: map['fullName'] ?? '',
      phone: map['phone'] ?? '',
      street: map['street'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      postalCode: map['postalCode'] ?? '',
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final double total;
  final String status;
  final DateTime createdAt;
  final List<OrderItem> items;
  final OrderAddress? address;

  OrderModel({
    required this.id,
    required this.userId,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.items,
    this.address,
  });

  // PARSE FROM FIRESTORE DOCUMENT
  factory OrderModel.fromFirestore(DocumentSnapshot doc) {

    final data = doc.data() as Map<String, dynamic>;

    // PARSE ITEMS LIST
    final rawItems = data['items'] as List<dynamic>? ?? [];
    final items = rawItems
        .map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
        .toList();

    // PARSE ADDRESS
    OrderAddress? address;
    if (data['address'] != null) {
      address = OrderAddress.fromMap(
        data['address'] as Map<String, dynamic>,
      );
    }

    // PARSE TIMESTAMP
    DateTime createdAt = DateTime.now();
    if (data['createdAt'] != null) {
      createdAt = (data['createdAt'] as Timestamp).toDate();
    }

    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      total: (data['total'] as num).toDouble(),
      status: data['status'] ?? 'Pending',
      createdAt: createdAt,
      items: items,
      address: address,
    );
  }

  // FORMATTED DATE STRING
  String get formattedDate =>
      '${createdAt.day}/${createdAt.month}/${createdAt.year}';

  // FORMATTED TIME STRING
  String get formattedTime {
    final hour = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // TOTAL ITEM COUNT
  int get itemCount => items.fold(0, (acc, item) => acc + item.quantity);
}
