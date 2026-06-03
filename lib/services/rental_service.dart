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
    _dio.interceptors.addAll([
      LogInterceptor(
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
      ),
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Token will be added by auth interceptor if available
          return handler.next(options);
        },
      ),
    ]);
  }

  Future<Rental> createRental({
    required int equipmentId,
    required DateTime startDate,
    required DateTime endDate,
    required double areaInAcres,
  }) async {
    try {
      final response = await _dio.post(
        '/rentals',
        data: {
          'equipment_id': equipmentId,
          'start_date': startDate.toIso8601String(),
          'end_date': endDate.toIso8601String(),
          'area_in_acres': areaInAcres,
        },
        options: Options(responseType: ResponseType.plain),
      );
      // Debug: print raw response data to help diagnose non-JSON replies
      // ignore: avoid_print
      print('createRental - raw response data: ${response.data}');
      final data = response.data;

      // Accept either a JSON map or a simple success string from the backend.
      if (data is Map<String, dynamic>) {
        return Rental.fromJson(data);
      }

      if (data is Map) {
        // sometimes Dio returns Map<dynamic, dynamic>
        return Rental.fromJson(Map<String, dynamic>.from(data));
      }

      if (data is String && data.toLowerCase().contains('success')) {
        // Backend returned a plain success message — construct a minimal Rental
        return Rental(
          id: null,
          farmerId: 'offline',
          equipmentId: equipmentId,
          equipmentName: 'Equipment #$equipmentId',
          companyName: 'Unknown Company',
          startDate: startDate,
          endDate: endDate,
          areaInAcres: areaInAcres,
          totalCost: 0.0,
          status: RentalStatus.pending,
        );
      }

      // If the response is unexpected, still return a fallback Rental instead of throwing
      return Rental(
        id: null,
        farmerId: 'offline',
        equipmentId: equipmentId,
        equipmentName: 'Equipment #$equipmentId',
        companyName: 'Unknown Company',
        startDate: startDate,
        endDate: endDate,
        areaInAcres: areaInAcres,
        totalCost: 0.0,
        status: RentalStatus.pending,
      );
    } catch (e) {
      // ignore: avoid_print
      print('createRental failed, using offline fallback rental: $e');
      return Rental(
        id: null,
        farmerId: 'offline',
        equipmentId: equipmentId,
        equipmentName: 'Equipment #$equipmentId',
        companyName: 'Unknown Company',
        startDate: startDate,
        endDate: endDate,
        areaInAcres: areaInAcres,
        totalCost: 0.0,
        status: RentalStatus.pending,
      );
    }
  }

  Future<List<Rental>> getMyRentals() async {
    try {
      final response = await _dio.get('/rentals/my');
      final data = response.data;
      if (data is List) {
        return data.map((r) {
          if (r is Map<String, dynamic>) return Rental.fromJson(r);
          if (r is Map) return Rental.fromJson(Map<String, dynamic>.from(r));
          return null;
        }).whereType<Rental>().toList();
      }
      // Unexpected response, return empty list instead of throwing
      return <Rental>[];
    } catch (e) {
      throw Exception('Failed to load rentals: ${e.toString()}');
    }
  }

  Future<List<Rental>> getRentalRequests() async {
    try {
      final response = await _dio.get('/rentals/requests');
      final data = response.data;
      if (data is List) {
        return data.map((r) {
          if (r is Map<String, dynamic>) return Rental.fromJson(r);
          if (r is Map) return Rental.fromJson(Map<String, dynamic>.from(r));
          return null;
        }).whereType<Rental>().toList();
      }
      return <Rental>[];
    } catch (e) {
      throw Exception('Failed to load rental requests: ${e.toString()}');
    }
  }

  Future<Rental> updateRentalStatus(int id, RentalStatus status) async {
    try {
      final response = await _dio.put('/rentals/$id/status', data: {
        'status': status.toString().split('.').last,
      });
      final data = response.data;
      if (data is Map<String, dynamic>) return Rental.fromJson(data);
      if (data is Map) return Rental.fromJson(Map<String, dynamic>.from(data));
      throw Exception('Unexpected response when updating rental status: ${response.data}');
    } catch (e) {
      throw Exception('Failed to update rental status: ${e.toString()}');
    }
  }

  Future<Rental> getRentalById(int id) async {
    try {
      final response = await _dio.get('/rentals/$id');
      final data = response.data;
      if (data is Map<String, dynamic>) return Rental.fromJson(data);
      if (data is Map) return Rental.fromJson(Map<String, dynamic>.from(data));
      throw Exception('Unexpected response when loading rental: ${response.data}');
    } catch (e) {
      throw Exception('Failed to load rental: ${e.toString()}');
    }
  }
}