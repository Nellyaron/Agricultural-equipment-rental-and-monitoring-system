enum RentalStatus { pending, approved, disapproved, active, completed, cancelled }

class Rental {
  final int? id;
  final String farmerId;
  final int equipmentId;
  final String equipmentName;
  final String companyName;
  final DateTime startDate;
  final DateTime endDate;
  final double areaInAcres;
  final double totalCost;
  final RentalStatus status;
  final String? paymentStatus;
  final String? farmerPhone;
  final String? farmerEmail;
  final String? companyPhone;
  final String? companyEmail;

  Rental({
    this.id,
    required this.farmerId,
    required this.equipmentId,
    required this.equipmentName,
    required this.companyName,
    required this.startDate,
    required this.endDate,
    required this.areaInAcres,
    required this.totalCost,
    required this.status,
    this.paymentStatus,
    this.farmerPhone,
    this.farmerEmail,
    this.companyPhone,
    this.companyEmail,
  });

  factory Rental.fromJson(Map<String, dynamic> json) {
    DateTime parseDateSafe(dynamic value, DateTime fallback) {
      if (value == null) return fallback;
      try {
        final s = value.toString();
        final dt = DateTime.tryParse(s);
        return dt ?? fallback;
      } catch (_) {
        return fallback;
      }
    }

    final rawStart = json['start_date'];
    final rawEnd = json['end_date'];
    final start = parseDateSafe(rawStart, DateTime.now());
    final end = parseDateSafe(rawEnd, start.add(const Duration(days: 1)));

    if (rawStart != null && start == DateTime.now()) {
      // likely parsing failed — log for debugging
      // ignore: avoid_print
      print('Warning: Rental.fromJson could not parse start_date: $rawStart');
    }
    if (rawEnd != null && end == start.add(const Duration(days: 1))) {
      // likely parsing failed — log for debugging
      // ignore: avoid_print
      print('Warning: Rental.fromJson could not parse end_date: $rawEnd');
    }

    double parseDoubleSafe(dynamic v) {
      if (v == null) return 0.0;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      try {
        return double.parse(v.toString());
      } catch (_) {
        return 0.0;
      }
    }

    return Rental(
      id: json['id'],
      farmerId: json['farmer_id'] ?? '',
      equipmentId: json['equipment_id'] ?? 0,
      equipmentName: json['equipment_name'] ?? 'Unknown',
      companyName: json['company_name'] ?? 'Unknown Company',
      startDate: start,
      endDate: end,
      areaInAcres: parseDoubleSafe(json['area_in_acres']),
      totalCost: parseDoubleSafe(json['total_cost']),
      status: _parseStatus(json['status'] ?? 'pending'),
      paymentStatus: json['payment_status'],
      farmerPhone: json['farmer_phone'],
      farmerEmail: json['farmer_email'],
      companyPhone: json['company_phone'],
      companyEmail: json['company_email'],
    );
  }

  static RentalStatus _parseStatus(String status) {
    switch (status) {
      case 'pending':
        return RentalStatus.pending;
      case 'approved':
        return RentalStatus.approved;
      case 'disapproved':
        return RentalStatus.disapproved;
      case 'active':
        return RentalStatus.active;
      case 'completed':
        return RentalStatus.completed;
      case 'cancelled':
        return RentalStatus.cancelled;
      default:
        return RentalStatus.pending;
    }
  }

  Rental copyWith({
    int? id,
    String? farmerId,
    int? equipmentId,
    String? equipmentName,
    String? companyName,
    DateTime? startDate,
    DateTime? endDate,
    double? areaInAcres,
    double? totalCost,
    RentalStatus? status,
    String? paymentStatus,
    String? farmerPhone,
    String? farmerEmail,
    String? companyPhone,
    String? companyEmail,
  }) {
    return Rental(
      id: id ?? this.id,
      farmerId: farmerId ?? this.farmerId,
      equipmentId: equipmentId ?? this.equipmentId,
      equipmentName: equipmentName ?? this.equipmentName,
      companyName: companyName ?? this.companyName,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      areaInAcres: areaInAcres ?? this.areaInAcres,
      totalCost: totalCost ?? this.totalCost,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      farmerPhone: farmerPhone ?? this.farmerPhone,
      farmerEmail: farmerEmail ?? this.farmerEmail,
      companyPhone: companyPhone ?? this.companyPhone,
      companyEmail: companyEmail ?? this.companyEmail,
    );
  }
}