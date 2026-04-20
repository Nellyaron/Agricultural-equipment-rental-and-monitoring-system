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
    return Payment(
      id: json['id'],
      rentalId: json['rental_id'],
      amount: json['amount'].toDouble(),
      status: json['status'],
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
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