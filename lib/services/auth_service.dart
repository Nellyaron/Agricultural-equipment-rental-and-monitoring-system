import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user_model.dart';

class AuthService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: ApiConfig.timeout,
    receiveTimeout: ApiConfig.timeout,
  ));

  AuthService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ));
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> _saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', user.toJson().toString());
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    if (userData != null) {
      // Assuming we store as JSON string, but for simplicity, we'll need to parse properly
      // For now, return null, implement proper parsing if needed
      return null;
    }
    return null;
  }

  Future<User> login(String email, String password, UserRole role) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
        'role': role == UserRole.farmer ? 'farmer' : 'company',
      });

      final user = User.fromJson(response.data['user']);
      final token = response.data['token'];

      await _saveToken(token);
      await _saveUser(user);

      return user.copyWith(token: token);
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  Future<User> registerFarmer({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String location,
  }) async {
    try {
      final response = await _dio.post('/auth/register/farmer', data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'location': location,
      });

      final user = User.fromJson(response.data['user']);
      final token = response.data['token'];

      await _saveToken(token);
      await _saveUser(user);

      return user.copyWith(token: token);
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  Future<User> registerCompany({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String businessLicenseNumber,
    required String location,
  }) async {
    try {
      final response = await _dio.post('/auth/register/company', data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'business_license_number': businessLicenseNumber,
        'location': location,
      });

      final user = User.fromJson(response.data['user']);
      final token = response.data['token'];

      await _saveToken(token);
      await _saveUser(user);

      return user.copyWith(token: token);
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  Future<bool> isLoggedIn() async {
    final token = await _getToken();
    return token != null;
  }
}