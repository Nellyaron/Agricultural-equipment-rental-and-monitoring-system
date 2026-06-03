import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/payment_model.dart';

class PaymentService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: ApiConfig.timeout,
    receiveTimeout: ApiConfig.timeout,
  ));

  PaymentService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Token will be added by auth interceptor if available
        return handler.next(options);
      },
    ));
  }

  Future<List<Payment>> getPaymentHistory() async {
    try {
      final response = await _dio.get('/payments');
      final data = response.data;
      if (data is List) {
        return data.map((p) {
          if (p is Map<String, dynamic>) return Payment.fromJson(p);
          if (p is Map) return Payment.fromJson(Map<String, dynamic>.from(p));
          return null;
        }).whereType<Payment>().toList();
      }
      return <Payment>[];
    } catch (e) {
      // ignore: avoid_print
      print('Failed to load payment history: $e');
      return <Payment>[];
    }
  }

  Future<Payment> processPayment(int rentalId, double amount) async {
    try {
      final response = await _dio.post('/payments', data: {
        'rental_id': rentalId,
        'amount': amount,
      });
      final data = response.data;
      if (data is Map<String, dynamic>) return Payment.fromJson(data);
      if (data is Map) return Payment.fromJson(Map<String, dynamic>.from(data));
      // ignore: avoid_print
      print('processPayment received unexpected response: ${response.data}');
      return Payment(
        id: null,
        rentalId: rentalId,
        amount: amount,
        status: 'pending',
        paidAt: null,
      );
    } catch (e) {
      // ignore: avoid_print
      print('Failed to process payment: $e');
      return Payment(
        id: null,
        rentalId: rentalId,
        amount: amount,
        status: 'pending',
        paidAt: null,
      );
    }
  }
}