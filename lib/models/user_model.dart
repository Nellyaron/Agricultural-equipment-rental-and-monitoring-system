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
    String? parseStringField(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null) return value.toString();
      }
      return null;
    }

    return User(
      id: json['id'],
      name: parseStringField(['name', 'full_name', 'company_name']) ?? '',
      email: parseStringField(['email', 'email_address', 'Email']) ?? '',
      phone: parseStringField(['phone', 'phone_number', 'contact_phone']) ?? '',
      location: parseStringField(['location', 'city', 'address']),
      businessLicenseNumber: parseStringField(['business_license_number', 'businessLicenseNumber']),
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