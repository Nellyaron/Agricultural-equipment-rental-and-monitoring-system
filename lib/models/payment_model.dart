class Payment {
  final int? id;
  final int rentalId;
  final double amount;
  final String status;
  final DateTime? paidAt;

  Payment({
    this.id,
    required this.rentalId,
    required this.amount,
    required this.status,
    this.paidAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    DateTime? parseDateNullable(dynamic v) {
      if (v == null) return null;
      try {
        return DateTime.tryParse(v.toString());
      } catch (_) {
        return null;
      }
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

    return Payment(
      id: json['id'],
      rentalId: json['rental_id'] ?? 0,
      amount: parseDoubleSafe(json['amount']),
      status: json['status'] ?? 'unknown',
      paidAt: parseDateNullable(json['paid_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rental_id': rentalId,
      'amount': amount,
      'status': status,
      'paid_at': paidAt?.toIso8601String(),
    };
  }
}