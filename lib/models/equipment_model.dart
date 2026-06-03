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
  final String? location;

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
    this.location,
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
      location: json['location'],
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
      'location': location,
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
    String? location,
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
      location: location ?? this.location,
    );
  }
}