class StoreModel {
  final int? id;
  final int providerId;
  final String storeName;
  final String description;
  final String category;
  final String locationName;
  final double latitude;
  final double longitude;
  final String phone;
  final String? imagePath;

  StoreModel({
    this.id,
    required this.providerId,
    required this.storeName,
    required this.description,
    required this.category,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.phone,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'provider_id': providerId,
      'store_name': storeName,
      'description': description,
      'category': category,
      'location_name': locationName,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'image_path': imagePath,
    };
  }

  factory StoreModel.fromMap(Map<String, dynamic> map) {
    return StoreModel(
      id: map['id'],
      providerId: map['provider_id'],
      storeName: map['store_name'],
      description: map['description'],
      category: map['category'],
      locationName: map['location_name'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      phone: map['phone'],
      imagePath: map['image_path'],
    );
  }

  StoreModel copyWith({
    int? id,
    int? providerId,
    String? storeName,
    String? description,
    String? category,
    String? locationName,
    double? latitude,
    double? longitude,
    String? phone,
    String? imagePath,
  }) {
    return StoreModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      storeName: storeName ?? this.storeName,
      description: description ?? this.description,
      category: category ?? this.category,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phone: phone ?? this.phone,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}