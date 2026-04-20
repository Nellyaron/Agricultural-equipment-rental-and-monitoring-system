import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/equipment_model.dart';

class EquipmentService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: ApiConfig.timeout,
    receiveTimeout: ApiConfig.timeout,
  ));

  EquipmentService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Token will be added by auth interceptor if available
        return handler.next(options);
      },
    ));
  }

  Future<List<Equipment>> getAllEquipment({
    String? type,
    String? location,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (type != null) queryParams['type'] = type;
      if (location != null) queryParams['location'] = location;
      if (minPrice != null) queryParams['min_price'] = minPrice;
      if (maxPrice != null) queryParams['max_price'] = maxPrice;

      final response = await _dio.get('/equipment', queryParameters: queryParams);
      return (response.data as List).map((e) => Equipment.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load equipment: ${e.toString()}');
    }
  }

  Future<Equipment> getEquipmentById(int id) async {
    try {
      final response = await _dio.get('/equipment/$id');
      return Equipment.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load equipment: ${e.toString()}');
    }
  }

  Future<List<Equipment>> getMyEquipment() async {
    try {
      final response = await _dio.get('/equipment/my');
      return (response.data as List).map((e) => Equipment.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load my equipment: ${e.toString()}');
    }
  }

  Future<Equipment> addEquipment({
    required String name,
    required String type,
    required String description,
    required double pricePerAcre,
    String? imageUrl,
    required String location,
  }) async {
    try {
      final response = await _dio.post('/equipment', data: {
        'name': name,
        'type': type,
        'description': description,
        'price_per_acre': pricePerAcre,
        'image_url': imageUrl,
        'location': location,
      });
      return Equipment.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to add equipment: ${e.toString()}');
    }
  }

  Future<Equipment> updateEquipment(int id, {
    required String name,
    required String type,
    required String description,
    required double pricePerAcre,
    String? imageUrl,
    required String location,
    required bool isAvailable,
  }) async {
    try {
      final response = await _dio.put('/equipment/$id', data: {
        'name': name,
        'type': type,
        'description': description,
        'price_per_acre': pricePerAcre,
        'image_url': imageUrl,
        'location': location,
        'is_available': isAvailable,
      });
      return Equipment.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update equipment: ${e.toString()}');
    }
  }

  Future<void> deleteEquipment(int id) async {
    try {
      await _dio.delete('/equipment/$id');
    } catch (e) {
      throw Exception('Failed to delete equipment: ${e.toString()}');
    }
  }
}