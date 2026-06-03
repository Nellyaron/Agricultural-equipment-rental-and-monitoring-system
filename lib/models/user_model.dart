enum UserRole { farmer, company }

class User {
  final String? id;
  final String name;
  final String email;
  final String phone;
  final String? location;
  final String? businessLicenseNumber;
  final UserRole role;
  final String? token;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.location,
    this.businessLicenseNumber,
    required this.role,
    this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      location: json['location'],
      businessLicenseNumber: json['business_license_number'],
      role: json['role'] == 'farmer' ? UserRole.farmer : UserRole.company,
      token: json['token'],
    );
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? location,
    String? businessLicenseNumber,
    UserRole? role,
    String? token,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      businessLicenseNumber: businessLicenseNumber ?? this.businessLicenseNumber,
      role: role ?? this.role,
      token: token ?? this.token,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'location': location,
      'business_license_number': businessLicenseNumber,
      'role': role == UserRole.farmer ? 'farmer' : 'company',
      'token': token,
    };
  }
}