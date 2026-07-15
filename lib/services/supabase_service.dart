import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/user_model.dart' as models;

/// Supabase service for backend operations
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  
  SupabaseService._internal();
  
  factory SupabaseService() {
    return _instance;
  }
  
  /// Initialize Supabase
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );
  }
  
  /// Get Supabase client instance
  SupabaseClient get client => Supabase.instance.client;
  
  /// Get current user
  models.User? get currentUser {
    final session = client.auth.currentSession;
    if (session == null) return null;
    
    return models.User(
      id: session.user.id,
      name: session.user.userMetadata?['name'] ?? '',
      email: session.user.email ?? '',
      phone: session.user.phone ?? '',
      role: session.user.userMetadata?['role'] == 'farmer' 
        ? models.UserRole.farmer 
        : models.UserRole.company,
    );
  }
  
  /// Check if user is authenticated
  bool get isAuthenticated => client.auth.currentSession != null;
  
  /// Sign up user
  Future<models.User> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    required models.UserRole role,
    String? businessLicenseNumber,
    String? location,
  }) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'phone': phone,
          'role': role.toString().split('.').last,
          'business_license_number': businessLicenseNumber,
          'location': location,
        },
      );
      
      if (response.user == null) {
        throw Exception('Sign up failed');
      }
      
      // Insert user into users table
      await client.from('users').insert({
        'id': response.user!.id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.toString().split('.').last,
        'business_license_number': businessLicenseNumber,
        'location': location,
      });
      
      return models.User(
        id: response.user!.id,
        name: name,
        email: email,
        phone: phone,
        role: role,
        businessLicenseNumber: businessLicenseNumber,
        location: location,
      );
    } catch (e) {
      throw Exception('Sign up failed: $e');
    }
  }
  
  /// Sign in user
  Future<models.User> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw Exception('Sign in failed');
      }
      
      // Fetch user data from users table
      final userData = await client
          .from('users')
          .select()
          .eq('id', response.user!.id)
          .single();
      
      return models.User.fromJson(userData);
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }
  
  /// Sign out user
  Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }
  
  /// Get user by ID
  Future<models.User> getUserById(String userId) async {
    try {
      final response = await client
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      
      if (response == null) {
        throw Exception('User not found for id $userId');
      }
      return models.User.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch user: $e');
    }
  }
  
  /// Update user profile
  Future<models.User> updateUserProfile({
    required String userId,
    String? name,
    String? phone,
    String? location,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (phone != null) updateData['phone'] = phone;
      if (location != null) updateData['location'] = location;
      
      final response = await client
          .from('users')
          .update(updateData)
          .eq('id', userId)
          .select()
          .single();
      
      return models.User.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }
  
  /// Refresh session
  Future<void> refreshSession() async {
    try {
      await client.auth.refreshSession();
    } catch (e) {
      throw Exception('Failed to refresh session: $e');
    }
  }
  
  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await client.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw Exception('Failed to reset password: $e');
    }
  }
  
  /// Update password
  Future<void> updatePassword(String newPassword) async {
    try {
      await client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      throw Exception('Failed to update password: $e');
    }
  }
}
