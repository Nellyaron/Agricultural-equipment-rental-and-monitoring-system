import 'dart:typed_data';
import '../config/supabase_config.dart';
import '../models/equipment_model.dart';
import 'supabase_service.dart';

/// Equipment service for Supabase backend
class SupabaseEquipmentService {
  final SupabaseService _supabaseService = SupabaseService();
  
  /// Get all available equipment
  Future<List<Equipment>> getAllEquipment() async {
    try {
      final response = await _supabaseService.client
          .from('equipment')
          .select()
          .eq('is_available', true);
      
      return (response as List)
          .map((e) => Equipment.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch equipment: $e');
    }
  }
  
  /// Search equipment by type
  Future<List<Equipment>> searchEquipmentByType(String type) async {
    try {
      final response = await _supabaseService.client
          .from('equipment')
          .select()
          .eq('is_available', true)
          .ilike('type', '%$type%');
      
      return (response as List)
          .map((e) => Equipment.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to search equipment: $e');
    }
  }
  
  /// Get equipment by location
  Future<List<Equipment>> getEquipmentByLocation(String location) async {
    try {
      final response = await _supabaseService.client
          .from('equipment')
          .select()
          .eq('is_available', true)
          .ilike('location', '%$location%');
      
      return (response as List)
          .map((e) => Equipment.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch equipment by location: $e');
    }
  }
  
  /// Get equipment by company
  Future<List<Equipment>> getEquipmentByCompany(String companyId) async {
    try {
      final response = await _supabaseService.client
          .from('equipment')
          .select()
          .eq('company_id', companyId);
      
      return (response as List)
          .map((e) => Equipment.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch company equipment: $e');
    }
  }
  
  /// Get equipment by ID
  Future<Equipment> getEquipmentById(int id) async {
    try {
      final response = await _supabaseService.client
          .from('equipment')
          .select()
          .eq('id', id)
          .single();
      
      return Equipment.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch equipment: $e');
    }
  }
  
  /// Add new equipment
  Future<Equipment> addEquipment({
    required String name,
    required String type,
    required String description,
    required double pricePerAcre,
    String? imageUrl,
    String? location,
  }) async {
    try {
      final currentUser = _supabaseService.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      final response = await _supabaseService.client
          .from('equipment')
          .insert({
            'name': name,
            'type': type,
            'description': description,
            'price_per_acre': pricePerAcre,
            'image_url': imageUrl,
            'location': location,
            'company_id': _supabaseService.client.auth.currentUser?.id,
            'is_available': true,
          })
          .select()
          .single();
      
      return Equipment.fromJson(response);
    } catch (e) {
      throw Exception('Failed to add equipment: $e');
    }
  }
  
  /// Update equipment
  Future<Equipment> updateEquipment(
    int id, {
    String? name,
    String? type,
    String? description,
    double? pricePerAcre,
    String? imageUrl,
    String? location,
    bool? isAvailable,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (type != null) updateData['type'] = type;
      if (description != null) updateData['description'] = description;
      if (pricePerAcre != null) updateData['price_per_acre'] = pricePerAcre;
      if (imageUrl != null) updateData['image_url'] = imageUrl;
      if (location != null) updateData['location'] = location;
      if (isAvailable != null) updateData['is_available'] = isAvailable;
      
      final response = await _supabaseService.client
          .from('equipment')
          .update(updateData)
          .eq('id', id)
          .select()
          .single();
      
      return Equipment.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update equipment: $e');
    }
  }
  
  /// Delete equipment
  Future<void> deleteEquipment(int id) async {
    try {
      await _supabaseService.client
          .from('equipment')
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete equipment: $e');
    }
  }
  
  /// Upload equipment image
  Future<String> uploadEquipmentImage(
    int equipmentId,
    String filePath,
    Uint8List fileBytes,
  ) async {
    try {
      final fileName = 'equipment_${equipmentId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      await _supabaseService.client.storage
          .from(SupabaseConfig.storageBucket)
          .uploadBinary(
            fileName,
            fileBytes,
          );
      
      final imageUrl = _supabaseService.client.storage
          .from(SupabaseConfig.storageBucket)
          .getPublicUrl(fileName);
      
      // Update equipment with image URL
      await updateEquipment(equipmentId, imageUrl: imageUrl);
      
      return imageUrl;
    } catch (e) {
      throw Exception(
        'Failed to upload equipment image to bucket "${SupabaseConfig.storageBucket}": $e. '
        'Ensure the bucket exists in Supabase Storage and is accessible from your anon key.',
      );
    }
  }
}
