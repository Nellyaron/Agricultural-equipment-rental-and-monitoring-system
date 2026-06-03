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
    try {
      final currentUser = _supabaseService.client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      // Fetch equipment details
      final equipmentData = await _supabaseService.client
          .from('equipment')
          .select()
          .eq('id', equipmentId)
          .single();
      
      final response = await _supabaseService.client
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
          })
          .select()
          .single();
      
      response['equipment_name'] = equipmentData['name'];
      response['company_name'] = equipmentData['company_name'] ?? 'Unknown';
      
      return Rental.fromJson(response);
    } catch (e) {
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
      final response = await _supabaseService.client
          .from('rentals')
          .select()
          .eq('farmer_id', farmerId);
      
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
      final response = await _supabaseService.client
          .from('rentals')
          .update({'status': status})
          .eq('id', id)
          .select()
          .single();
      
      return Rental.fromJson(response);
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
