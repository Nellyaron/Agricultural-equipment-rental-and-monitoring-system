class DeviceLocation {
  final int? id;
  final int equipmentId;
  final double latitude;
  final double longitude;
  final String? location;
  final DateTime? recordedAt;
  final DateTime? createdAt;

  DeviceLocation({
    this.id,
    required this.equipmentId,
    required this.latitude,
    required this.longitude,
    this.location,
    this.recordedAt,
    this.createdAt,
  });

  factory DeviceLocation.fromJson(Map<String, dynamic> json) {
    final latitudeValue = json['latitude'] ?? json['lat'] ?? json['Latitude'];
    final longitudeValue = json['longitude'] ?? json['lng'] ?? json['Longitude'] ?? json['lon'];
    final equipmentIdValue = json['equipment_id'] ?? json['equipmentid'] ?? json['equipmentId'] ?? json['device_id'] ?? json['deviceid'] ?? json['deviceId'];

    return DeviceLocation(
      id: _parseInt(json['id']),
      equipmentId: _parseInt(equipmentIdValue) ?? _parseIntFromString(equipmentIdValue?.toString()) ?? (throw Exception('Missing equipment or device identifier in location row.')),
      latitude: _parseDouble(latitudeValue) ?? (throw Exception('Missing latitude value in location row.')),
      longitude: _parseDouble(longitudeValue) ?? (throw Exception('Missing longitude value in location row.')),
      location: json['location'] as String?,
      recordedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : (json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    final stringValue = value.toString().trim();
    return int.tryParse(stringValue);
  }

  static int? _parseIntFromString(String? value) {
    if (value == null || value.isEmpty) return null;
    final digits = RegExp(r'-?\d+').stringMatch(value);
    if (digits == null) return null;
    return int.tryParse(digits);
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    final stringValue = value.toString().trim();
    return double.tryParse(stringValue);
  }

  static DeviceLocation? tryFromJson(Map json) {
    try {
      return DeviceLocation.fromJson(json.cast<String, dynamic>());
    } catch (_) {
      return null;
    }
  }
}
