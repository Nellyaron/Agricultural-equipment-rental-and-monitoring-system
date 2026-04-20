import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/rental_model.dart';

class RentalService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: ApiConfig.timeout,
    receiveTimeout: ApiConfig.timeout,
  ));

  RentalService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Token will be added by auth interceptor if available
        return handler.next(options);
      },
    ));
  }

  Future<Rental> createRental({
    required int equipmentId,
    required DateTime startDate,
    required DateTime endDate,
    required double areaInAcres,
  }) async {
    try {
      final response = await _dio.post('/rentals', data: {
        'equipment_id': equipmentId,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'area_in_acres': areaInAcres,
      });
      return Rental.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create rental: ${e.toString()}');
    }
  }

  Future<List<Rental>> getMyRentals() async {
    try {
      final response = await _dio.get('/rentals/my');
      return (response.data as List).map((r) => Rental.fromJson(r)).toList();
    } catch (e) {
      throw Exception('Failed to load rentals: ${e.toString()}');
    }
  }

  Future<List<Rental>> getRentalRequests() async {
    try {
      final response = await _dio.get('/rentals/requests');
      return (response.data as List).map((r) => Rental.fromJson(r)).toList();
    } catch (e) {
      throw Exception('Failed to load rental requests: ${e.toString()}');
    }
  }

  Future<Rental> updateRentalStatus(int id, RentalStatus status) async {
    try {
      final response = await _dio.put('/rentals/$id/status', data: {
        'status': status.toString().split('.').last,
      });
      return Rental.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update rental status: ${e.toString()}');
    }
  }

  Future<Rental> getRentalById(int id) async {
    try {
      final response = await _dio.get('/rentals/$id');
      return Rental.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load rental: ${e.toString()}');
    }
  }
}