class ProviderModel {
  final int? id;
  final String businessName;
  final String email;
  final String phone;
  final String category;
  final String address;
  final double latitude;
  final double longitude;
  final bool isActive;

  ProviderModel({
    this.id,
    required this.businessName,
    required this.email,
    required this.phone,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.isActive,
  });

  // convert provider object to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'business_name': businessName,
      'email': email,
      'phone': phone,
      'category': category,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'is_active': isActive ? 1 : 0,
    };
  }

  // create provider object from database map
  factory ProviderModel.fromMap(Map<String, dynamic> map) {
    return ProviderModel(
      id: map['id'] as int?,
      businessName: map['business_name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      category: map['category'] as String? ?? '',
      address: map['address'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      isActive: map['is_active'] == 1,
    );
  }

  // copy provider with updated values
  ProviderModel copyWith({
    int? id,
    String? businessName,
    String? email,
    String? phone,
    String? category,
    String? address,
    double? latitude,
    double? longitude,
    bool? isActive,
  }) {
    return ProviderModel(
      id: id ?? this.id,
      businessName: businessName ?? this.businessName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      category: category ?? this.category,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isActive: isActive ?? this.isActive,
    );
  }
}