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
      return (response.data as List).map((p) => Payment.fromJson(p)).toList();
    } catch (e) {
      throw Exception('Failed to load payment history: ${e.toString()}');
    }
  }

  Future<Payment> processPayment(int rentalId, double amount) async {
    try {
      final response = await _dio.post('/payments', data: {
        'rental_id': rentalId,
        'amount': amount,
      });
      return Payment.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to process payment: ${e.toString()}');
    }
  }
}