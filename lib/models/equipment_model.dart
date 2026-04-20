class Equipment {
  final int? id;
  final String name;
  final String type;
  final String description;
  final String? imageUrl;
  final double pricePerAcre;
  final bool isAvailable;
  final int companyId;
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
    return Equipment(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      description: json['description'],
      imageUrl: json['image_url'],
      pricePerAcre: json['price_per_acre'].toDouble(),
      isAvailable: json['is_available'],
      companyId: json['company_id'],
      companyName: json['company_name'],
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
}