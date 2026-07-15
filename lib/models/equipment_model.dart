class Equipment {
  final int? id;
  final String name;
  final String type;
  final String description;
  final String? imageUrl;
  final double pricePerAcre;
  final bool isAvailable;
  final String companyId;
  final String companyName;
  final String? companyPhone;
  final String? companyEmail;
  final String? location;
  final String? deviceId;

  Equipment({
    this.id,
    required this.name,
    required this.type,
    required this.description,
    this.imageUrl,
    required this.pricePerAcre,
    required this.isAvailable,
    required this.companyId,
    required this.companyName,
    this.companyPhone,
    this.companyEmail,
    this.location,
    this.deviceId,
  });

  factory Equipment.fromJson(Map<String, dynamic> json) {
    String companyName = 'Unknown Company';

    if (json['users'] != null) {
      if (json['users'] is Map) {
        companyName = json['users']['name'] ?? companyName;
      } else if (json['users'] is List && json['users'].isNotEmpty) {
        final firstUser = json['users'][0];
        if (firstUser is Map) {
          companyName = firstUser['name'] ?? companyName;
        }
      }
    }

    companyName = json['company_name'] ?? companyName;

    String? companyPhone;
    String? companyEmail;
    if (json['users'] != null) {
      if (json['users'] is Map<String, dynamic>) {
        companyPhone = json['users']['phone']?.toString();
        companyEmail = json['users']['email']?.toString();
      } else if (json['users'] is List && json['users'].isNotEmpty) {
        final firstUser = json['users'][0];
        if (firstUser is Map<String, dynamic>) {
          companyPhone = firstUser['phone']?.toString();
          companyEmail = firstUser['email']?.toString();
        }
      }
    }

    companyPhone = json['company_phone']?.toString() ?? companyPhone;
    companyEmail = json['company_email']?.toString() ?? companyEmail;

    return Equipment(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      description: json['description'],
      imageUrl: json['image_url'],
      pricePerAcre: json['price_per_acre'].toDouble(),
      isAvailable: json['is_available'],
      companyId: json['company_id'],
      companyName: companyName,
      companyPhone: companyPhone,
      companyEmail: companyEmail,
      location: json['location'],
      deviceId: json['device_id'] ?? json['deviceId'] ?? json['tracker_id'] ?? json['trackerId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'description': description,
      'image_url': imageUrl,
      'price_per_acre': pricePerAcre,
      'is_available': isAvailable,
      'company_id': companyId,
      'company_name': companyName,
      'company_phone': companyPhone,
      'company_email': companyEmail,
      'location': location,
      'device_id': deviceId,
    };
  }

  Equipment copyWith({
    int? id,
    String? name,
    String? type,
    String? description,
    String? imageUrl,
    double? pricePerAcre,
    bool? isAvailable,
    String? companyId,
    String? companyName,
    String? companyPhone,
    String? companyEmail,
    String? location,
    String? deviceId,
  }) {
    return Equipment(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      pricePerAcre: pricePerAcre ?? this.pricePerAcre,
      isAvailable: isAvailable ?? this.isAvailable,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      companyPhone: companyPhone ?? this.companyPhone,
      companyEmail: companyEmail ?? this.companyEmail,
      location: location ?? this.location,
      deviceId: deviceId ?? this.deviceId,
    );
  }
}