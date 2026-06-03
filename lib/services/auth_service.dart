import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart' as models;

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> _saveUser(models.User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user.toJson()));
  }

  Future<models.User?> getCurrentUser() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      // Fetch user profile from database
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .single();

      return models.User.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<models.User> login(String email, String password, models.UserRole role) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final authUser = response.user;
      if (authUser == null) {
        throw Exception('Login failed: No user returned');
      }

      // Fetch user profile from database with error handling
      try {
        final userResponse = await _supabase
            .from('users')
            .select()
            .eq('id', authUser.id)
            .single();

        final user = models.User.fromJson(userResponse);
        
        // Verify role matches
        if (user.role != role) {
          await _supabase.auth.signOut();
          throw Exception('User role does not match selected role');
        }

        await _saveUser(user);
        return user.copyWith(token: authUser.id);
      } catch (dbError) {
        // If user profile doesn't exist in database, create it
        if (dbError.toString().contains('0 rows') || dbError.toString().contains('single')) {
          print('User profile not found, attempting to create...');
          
          try {
            // Create user profile in database
            await _supabase.from('users').insert({
              'id': authUser.id,
              'email': email,
              'name': email.split('@')[0], // Use email prefix as default name
              'phone': '', // Empty phone, user can update later
              'location': '',
              'role': role == models.UserRole.farmer ? 'farmer' : 'company',
              'created_at': DateTime.now().toIso8601String(),
            });

            // Fetch the created user
            final userResponse = await _supabase
                .from('users')
                .select()
                .eq('id', authUser.id)
                .single();

            final user = models.User.fromJson(userResponse);
            await _saveUser(user);
            return user.copyWith(token: authUser.id);
          } catch (createError) {
            await _supabase.auth.signOut();
            throw Exception('Login failed: User profile could not be created: ${createError.toString()}');
          }
        } else {
          await _supabase.auth.signOut();
          throw Exception('Login failed: ${dbError.toString()}');
        }
      }
    } on AuthException catch (e) {
      throw Exception('Login failed: ${e.message}');
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  Future<models.User> registerFarmer({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String location,
  }) async {
    try {
      // Check if user already exists
      final existingUser = await _supabase
          .from('users')
          .select()
          .eq('email', email)
          .maybeSingle();
      if (existingUser != null) {
        throw Exception('Registration failed: Email already registered');
      }

      // Sign up with Supabase Auth
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      final authUser = response.user;
      if (authUser == null) {
        throw Exception('Registration failed: No user returned');
      }

      // Get the session token if available
      final sessionToken = response.session?.accessToken ?? authUser.id;

      // Create user profile in database
      await _supabase.from('users').insert({
        'id': authUser.id,
        'email': email,
        'name': name,
        'phone': phone,
        'location': location,
        'role': 'farmer',
        'created_at': DateTime.now().toIso8601String(),
      });

      final user = models.User(
        name: name,
        email: email,
        phone: phone,
        location: location,
        role: models.UserRole.farmer,
        token: sessionToken,
      );

      await _saveUser(user);
      return user;
    } on AuthException catch (e) {
      // Handle specific Supabase errors
      if (e.message.contains('rate limit')) {
        throw Exception('Registration failed: Too many attempts. Please wait a moment before trying again.');
      } else if (e.message.contains('already exists')) {
        throw Exception('Registration failed: Email already registered');
      }
      throw Exception('Registration failed: ${e.message}');
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  Future<models.User> registerCompany({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String businessLicenseNumber,
    required String location,
  }) async {
    try {
      // Check if user already exists
      final existingUser = await _supabase
          .from('users')
          .select()
          .eq('email', email)
          .maybeSingle();
      if (existingUser != null) {
        throw Exception('Registration failed: Email already registered');
      }

      // Sign up with Supabase Auth
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      final authUser = response.user;
      if (authUser == null) {
        throw Exception('Registration failed: No user returned');
      }

      // Get the session token if available
      final sessionToken = response.session?.accessToken ?? authUser.id;

      // Create user profile in database
      await _supabase.from('users').insert({
        'id': authUser.id,
        'email': email,
        'name': name,
        'phone': phone,
        'location': location,
        'business_license_number': businessLicenseNumber,
        'role': 'company',
        'created_at': DateTime.now().toIso8601String(),
      });

      final user = models.User(
        name: name,
        email: email,
        phone: phone,
        location: location,
        businessLicenseNumber: businessLicenseNumber,
        role: models.UserRole.company,
        token: sessionToken,
      );

      await _saveUser(user);
      return user;
    } on AuthException catch (e) {
      // Handle specific Supabase errors
      if (e.message.contains('rate limit')) {
        throw Exception('Registration failed: Too many attempts. Please wait a moment before trying again.');
      } else if (e.message.contains('already exists')) {
        throw Exception('Registration failed: Email already registered');
      }
      throw Exception('Registration failed: ${e.message}');
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_data');
    } catch (e) {
      throw Exception('Logout failed: ${e.toString()}');
    }
  }

  Future<bool> isLoggedIn() async {
    return _supabase.auth.currentUser != null;
  }
}