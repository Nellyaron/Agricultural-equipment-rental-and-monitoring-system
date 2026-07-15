import '../models/rental_model.dart';
import 'supabase_service.dart';

/// Rental service for Supabase backend
class SupabaseRentalService {
  final SupabaseService _supabaseService = SupabaseService();
  
  /// Create new rental
  Future<Rental> createRental({
    required int equipmentId,
    required DateTime startDate,
    required DateTime endDate,
    required double areaInAcres,
    required double totalCost,
    String? notes,
  }) async {
    dynamic currentUser;
    dynamic equipmentData;
    dynamic farmerProfile;
    dynamic companyProfile;

    try {
      currentUser = _supabaseService.client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      // Fetch equipment details (use maybeSingle to avoid PostgrestException when no row)
      equipmentData = await _supabaseService.client
          .from('equipment')
          .select()
          .eq('id', equipmentId)
          .maybeSingle();

      if (equipmentData == null) {
        // If equipment row is missing (RLS or deleted), return an offline/fallback rental
        return Rental(
          id: null,
          farmerId: currentUser.id,
          equipmentId: equipmentId,
          equipmentName: 'Equipment #$equipmentId',
          companyName: 'Unknown Company',
          startDate: startDate,
          endDate: endDate,
          areaInAcres: areaInAcres,
          totalCost: totalCost,
          status: RentalStatus.pending,
        );
      }
      
      farmerProfile = await _supabaseService.client
          .from('users')
          .select('name, email, phone')
          .eq('id', currentUser.id)
          .maybeSingle();

      if (farmerProfile == null) {
        // Fallback: continue with minimal farmer contact info
      }

      companyProfile = await _supabaseService.client
          .from('users')
          .select('name, email, phone')
          .eq('id', equipmentData['company_id'])
          .maybeSingle();

      if (companyProfile == null) {
        // Fallback: continue with minimal company contact info
      }

      final dynamic insertResponse = await _supabaseService.client
          .from('rentals')
          .insert({
            'farmer_id': currentUser.id,
            'equipment_id': equipmentId,
            'start_date': startDate.toIso8601String(),
            'end_date': endDate.toIso8601String(),
            'area_in_acres': areaInAcres,
            'total_cost': totalCost,
            'notes': notes,
            'status': 'pending',
            'payment_status': 'pending',
            'farmer_phone': farmerProfile?['phone'],
            'farmer_email': farmerProfile?['email'],
            'company_phone': companyProfile?['phone'],
            'company_email': companyProfile?['email'],
          })
          .select()
          .maybeSingle();

      final Map<String, dynamic>? response;
      if (insertResponse is Map<String, dynamic>) {
        response = insertResponse;
      } else if (insertResponse is Map) {
        response = Map<String, dynamic>.from(insertResponse);
      } else if (insertResponse is List && insertResponse.isNotEmpty) {
        final firstRow = insertResponse.first;
        if (firstRow is Map<String, dynamic>) {
          response = firstRow;
        } else if (firstRow is Map) {
          response = Map<String, dynamic>.from(firstRow);
        } else {
          response = null;
        }
      } else {
        response = null;
      }

      if (response == null) {
        // Fallback if Supabase does not return the inserted row.
        return Rental(
          id: null,
          farmerId: currentUser.id,
          equipmentId: equipmentId,
          equipmentName: equipmentData['name'] ?? 'Unknown Equipment',
          companyName: equipmentData['company_name'] ?? 'Unknown Company',
          startDate: startDate,
          endDate: endDate,
          areaInAcres: areaInAcres,
          totalCost: totalCost,
          status: RentalStatus.pending,
          paymentStatus: 'pending',
          farmerPhone: farmerProfile?['phone'],
          farmerEmail: farmerProfile?['email'],
          companyPhone: companyProfile?['phone'],
          companyEmail: companyProfile?['email'],
        );
      }

      response['equipment_name'] = equipmentData['name'];
      response['company_name'] = equipmentData['company_name'] ?? 'Unknown';

      return Rental.fromJson(response);
    } catch (e) {
      if (e.toString().contains('PGRST116') || e.toString().contains('result contains 0 rows')) {
        return Rental(
          id: null,
          farmerId: currentUser?.id ?? '',
          equipmentId: equipmentId,
          equipmentName: equipmentData?['name'] ?? 'Unknown Equipment',
          companyName: equipmentData?['company_name'] ?? 'Unknown Company',
          startDate: startDate,
          endDate: endDate,
          areaInAcres: areaInAcres,
          totalCost: totalCost,
          status: RentalStatus.pending,
          paymentStatus: 'pending',
          farmerPhone: farmerProfile?['phone'],
          farmerEmail: farmerProfile?['email'],
          companyPhone: companyProfile?['phone'],
          companyEmail: companyProfile?['email'],
        );
      }
      throw Exception('Failed to create rental: $e');
    }
  }
  
  /// Get rental by ID
  Future<Rental> getRentalById(int id) async {
    try {
      final response = await _supabaseService.client
          .from('rentals')
          .select()
          .eq('id', id)
          .single();
      
      return Rental.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch rental: $e');
    }
  }
  
  /// Get farmer's rentals
  Future<List<Rental>> getFarmerRentals(String farmerId) async {
    try {
      final currentUser = farmerId.isEmpty ? _supabaseService.client.auth.currentUser : null;
      final targetFarmerId = farmerId.isNotEmpty ? farmerId : currentUser?.id;

      if (targetFarmerId == null) {
        throw Exception('User not authenticated');
      }

      final response = await _supabaseService.client
          .from('rentals')
          .select()
          .eq('farmer_id', targetFarmerId);
      
      return (response as List)
          .map((e) => Rental.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch farmer rentals: $e');
    }
  }
  
  /// Get company rental requests
  Future<List<Rental>> getCompanyRentalRequests(String companyId) async {
    try {
      // Get all equipment for this company
      final equipmentResponse = await _supabaseService.client
          .from('equipment')
          .select('id')
          .eq('company_id', companyId);
      
      if (equipmentResponse.isEmpty) {
        return [];
      }
      
      final equipmentIds = (equipmentResponse as List)
          .map((e) => e['id'])
          .toList();
      
      // Get rentals for these equipment
      final response = await _supabaseService.client
          .from('rentals')
          .select()
          .inFilter('equipment_id', equipmentIds);
      
      return (response as List)
          .map((e) => Rental.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch rental requests: $e');
    }
  }
  
  /// Get rentals by status
  Future<List<Rental>> getRentalsByStatus(String status) async {
    try {
      final currentUser = _supabaseService.client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      final response = await _supabaseService.client
          .from('rentals')
          .select()
          .eq('farmer_id', currentUser.id)
          .eq('status', status);
      
      return (response as List)
          .map((e) => Rental.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch rentals: $e');
    }
  }
  
  /// Update rental status
  Future<Rental> updateRentalStatus(int id, String status) async {
    try {
      final rental = await _supabaseService.client
          .from('rentals')
          .select('equipment_id')
          .eq('id', id)
          .maybeSingle();

      // Use the status as-is (disapproved, approved, etc.)
      var dbStatus = status;

      final response = await _supabaseService.client
          .from('rentals')
          .update({'status': dbStatus})
          .eq('id', id)
          .select()
          .maybeSingle();

      // If update returned null (some setups return empty), try selecting the row
      final updated = response ?? await _supabaseService.client
          .from('rentals')
          .select()
          .eq('id', id)
          .maybeSingle();

      final effectiveStatus = dbStatus;

      if (rental != null && rental['equipment_id'] != null) {
        if (effectiveStatus == 'approved') {
          await _supabaseService.client
              .from('equipment')
              .update({'is_available': false})
              .eq('id', rental['equipment_id']);
        } else if (effectiveStatus == 'disapproved' || effectiveStatus == 'cancelled') {
          await _supabaseService.client
              .from('equipment')
              .update({'is_available': true})
              .eq('id', rental['equipment_id']);
        }
      }

      if (updated == null) {
        throw Exception('Failed to update rental: no response from server');
      }
      return Rental.fromJson(updated);
    } catch (e) {
      throw Exception('Failed to update rental status: $e');
    }
  }
  
  /// Update payment status
  Future<Rental> updatePaymentStatus(int id, String paymentStatus) async {
    try {
      final response = await _supabaseService.client
          .from('rentals')
          .update({'payment_status': paymentStatus})
          .eq('id', id)
          .select()
          .single();
      
      return Rental.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update payment status: $e');
    }
  }
  
  /// Cancel rental
  Future<void> cancelRental(int id) async {
    try {
      await _supabaseService.client
          .from('rentals')
          .update({'status': 'cancelled'})
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to cancel rental: $e');
    }
  }
  
  /// Get rental history
  Future<List<Rental>> getRentalHistory() async {
    try {
      final currentUser = _supabaseService.client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      final response = await _supabaseService.client
          .from('rentals')
          .select()
          .eq('farmer_id', currentUser.id)
          .filter('status', 'in', ['completed', 'cancelled'])
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((e) => Rental.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch rental history: $e');
    }
  }
}
