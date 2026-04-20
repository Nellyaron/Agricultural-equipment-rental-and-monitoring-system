enum RentalStatus { pending, approved, active, completed, cancelled }

class Rental {
  final int? id;
  final int farmerId;
  final int equipmentId;
  final String equipmentName;
  final String companyName;
  final DateTime startDate;
  final DateTime endDate;
  final double areaInAcres;
  final double totalCost;
  final RentalStatus status;
  final String? paymentStatus;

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
  });

  factory Rental.fromJson(Map<String, dynamic> json) {
    return Rental(
      id: json['id'],
      farmerId: json['farmer_id'],
      equipmentId: json['equipment_id'],
      equipmentName: json['equipment_name'],
      companyName: json['company_name'],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      areaInAcres: json['area_in_acres'].toDouble(),
      totalCost: json['total_cost'].toDouble(),
      status: _parseStatus(json['status']),
      paymentStatus: json['payment_status'],
    );
  }

  static RentalStatus _parseStatus(String status) {
    switch (status) {
      case 'pending':
        return RentalStatus.pending;
      case 'approved':
        return RentalStatus.approved;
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
    int? farmerId,
    int? equipmentId,
    String? equipmentName,
    String? companyName,
    DateTime? startDate,
    DateTime? endDate,
    double? areaInAcres,
    double? totalCost,
    RentalStatus? status,
    String? paymentStatus,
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
    );
  }
}