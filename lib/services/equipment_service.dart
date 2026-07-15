import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/equipment_model.dart';

class EquipmentService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Equipment>> getAllEquipment({
    String? type,
    String? location,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      var query = _supabase
          .from('equipment')
          .select('*, users!company_id(name, email, phone)')
          .eq('is_available', true);

      if (type != null) {
        query = query.eq('type', type);
      }
      if (location != null) {
        query = query.eq('location', location);
      }

      final response = await query;
      
      List<Equipment> equipment = (response as List)
          .map((e) => Equipment.fromJson(e))
          .toList();

      // Filter by price on client side
      if (minPrice != null || maxPrice != null) {
        equipment = equipment.where((e) {
          if (minPrice != null && e.pricePerAcre < minPrice) return false;
          if (maxPrice != null && e.pricePerAcre > maxPrice) return false;
          return true;
        }).toList();
      }

      return equipment;
    } catch (e) {
      throw Exception('Failed to load equipment: ${e.toString()}');
    }
  }

  Future<Equipment> getEquipmentById(int id) async {
    try {
      final response = await _supabase
          .from('equipment')
          .select('*, users!company_id(name, email, phone)')
          .eq('id', id)
          .single();

      // Debug: print raw response to detect unexpected plain-text replies
      // ignore: avoid_print
      print('getEquipmentById - raw response: $response');

      return Equipment.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load equipment: ${e.toString()}');
    }
  }

  Future<List<Equipment>> getMyEquipment() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final response = await _supabase
          .from('equipment')
          .select('*, users!company_id(name, email, phone)')
          .eq('company_id', userId);

      return (response as List)
          .map((e) => Equipment.fromJson(e))
          .toList();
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
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final response = await _supabase
          .from('equipment')
          .insert({
            'name': name,
            'type': type,
            'description': description,
            'price_per_acre': pricePerAcre,
            'image_url': imageUrl,
            'location': location,
            'company_id': userId,
            'is_available': true,
          })
          .select()
          .single();

      return Equipment.fromJson(response);
    } catch (e) {
      throw Exception('Failed to add equipment: ${e.toString()}');
    }
  }

  Future<String> uploadEquipmentImage(int equipmentId, Uint8List fileBytes) async {
    try {
      final fileName = 'equipment_${equipmentId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await _supabase.storage
          .from(SupabaseConfig.storageBucket)
          .uploadBinary(fileName, fileBytes);

      final imageUrl = _supabase.storage
          .from(SupabaseConfig.storageBucket)
          .getPublicUrl(fileName);

      await _supabase
          .from('equipment')
          .update({'image_url': imageUrl})
          .eq('id', equipmentId);

      return imageUrl;
    } catch (e) {
      throw Exception(
        'Failed to upload equipment image to bucket "${SupabaseConfig.storageBucket}": ${e.toString()}. '
        'Ensure the bucket exists in Supabase Storage and is accessible from your anon key.',
      );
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
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final response = await _supabase
          .from('equipment')
          .update({
            'name': name,
            'type': type,
            'description': description,
            'price_per_acre': pricePerAcre,
            'image_url': imageUrl,
            'location': location,
            'is_available': isAvailable,
          })
          .eq('id', id)
          .eq('company_id', userId)
          .select()
          .single();

      return Equipment.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update equipment: ${e.toString()}');
    }
  }

  Future<void> deleteEquipment(int id) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      await _supabase
          .from('equipment')
          .delete()
          .eq('id', id)
          .eq('company_id', userId);
    } catch (e) {
      throw Exception('Failed to delete equipment: ${e.toString()}');
    }
  }
}