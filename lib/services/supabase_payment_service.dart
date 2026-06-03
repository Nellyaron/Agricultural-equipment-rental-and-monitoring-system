import '../models/payment_model.dart';
import 'supabase_service.dart';

/// Payment service for Supabase backend
class SupabasePaymentService {
  final SupabaseService _supabaseService = SupabaseService();
  
  /// Create payment
  Future<Payment> createPayment({
    required int rentalId,
    required double amount,
    String? paymentMethod,
    String? transactionId,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('payments')
          .insert({
            'rental_id': rentalId,
            'amount': amount,
            'status': 'pending',
            'payment_method': paymentMethod,
            'transaction_id': transactionId,
          })
          .select()
          .single();
      
      return Payment.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create payment: $e');
    }
  }
  
  /// Get payment by ID
  Future<Payment> getPaymentById(int id) async {
    try {
      final response = await _supabaseService.client
          .from('payments')
          .select()
          .eq('id', id)
          .single();
      
      return Payment.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch payment: $e');
    }
  }
  
  /// Get payment by rental ID
  Future<Payment?> getPaymentByRentalId(int rentalId) async {
    try {
      final response = await _supabaseService.client
          .from('payments')
          .select()
          .eq('rental_id', rentalId)
          .order('created_at', ascending: false)
          .limit(1);
      
      if (response.isEmpty) {
        return null;
      }
      
      return Payment.fromJson(response.first);
    } catch (e) {
      throw Exception('Failed to fetch payment: $e');
    }
  }
  
  /// Get user payments
  Future<List<Payment>> getUserPayments(String userId) async {
    try {
      // Get all rentals for this user
      final rentalsResponse = await _supabaseService.client
          .from('rentals')
          .select('id')
          .eq('farmer_id', userId);
      
      if (rentalsResponse.isEmpty) {
        return [];
      }
      
      final rentalIds = (rentalsResponse as List)
          .map((e) => e['id'])
          .toList();
      
      // Get payments for these rentals
      final response = await _supabaseService.client
          .from('payments')
          .select()
          .inFilter('rental_id', rentalIds)
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((e) => Payment.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch user payments: $e');
    }
  }
  
  /// Update payment status
  Future<Payment> updatePaymentStatus(int id, String status) async {
    try {
      final updateData = {'status': status};
      if (status == 'completed') {
        updateData['paid_at'] = DateTime.now().toIso8601String();
      }
      
      final response = await _supabaseService.client
          .from('payments')
          .update(updateData)
          .eq('id', id)
          .select()
          .single();
      
      // Update rental payment status
      final payment = Payment.fromJson(response);
      await _supabaseService.client
          .from('rentals')
          .update({'payment_status': status})
          .eq('id', payment.rentalId);
      
      return payment;
    } catch (e) {
      throw Exception('Failed to update payment status: $e');
    }
  }
  
  /// Get payment statistics
  Future<Map<String, dynamic>> getPaymentStatistics(String userId) async {
    try {
      // Get all payments for the user
      final payments = await getUserPayments(userId);
      
      final totalAmount = payments.fold<double>(
        0.0,
        (sum, payment) => sum + (payment.status == 'completed' ? payment.amount : 0),
      );
      
      final pendingAmount = payments.fold<double>(
        0.0,
        (sum, payment) => sum + (payment.status == 'pending' ? payment.amount : 0),
      );
      
      final completedCount = payments.where((p) => p.status == 'completed').length;
      final pendingCount = payments.where((p) => p.status == 'pending').length;
      
      return {
        'total_amount': totalAmount,
        'pending_amount': pendingAmount,
        'completed_count': completedCount,
        'pending_count': pendingCount,
        'total_count': payments.length,
      };
    } catch (e) {
      throw Exception('Failed to get payment statistics: $e');
    }
  }
}
