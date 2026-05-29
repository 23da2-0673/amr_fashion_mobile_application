class Address {

  final String fullName;
  final String phone;
  final String city;
  final String district;
  final String postalCode;
  final String street;

  Address({
    required this.fullName,
    required this.phone,
    required this.city,
    required this.district,
    required this.postalCode,
    required this.street,
  });

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'phone': phone,
      'city': city,
      'district': district,
      'postalCode': postalCode,
      'street': street,
    };
  }

  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      fullName: map['fullName'] ?? '',
      phone: map['phone'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      postalCode: map['postalCode'] ?? '',
      street: map['street'] ?? '',
    );
  }
}