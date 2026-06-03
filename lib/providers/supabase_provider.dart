import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/supabase_service.dart';
import '../services/supabase_equipment_service.dart';
import '../services/supabase_rental_service.dart';
import '../services/supabase_payment_service.dart';

// Supabase Service Providers
final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

final supabaseEquipmentServiceProvider = Provider<SupabaseEquipmentService>((ref) {
  return SupabaseEquipmentService();
});

final supabaseRentalServiceProvider = Provider<SupabaseRentalService>((ref) {
  return SupabaseRentalService();
});

final supabasePaymentServiceProvider = Provider<SupabasePaymentService>((ref) {
  return SupabasePaymentService();
});

// Auth Providers
final currentUserProvider = StateProvider<User?>((ref) {
  return SupabaseService().currentUser;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return SupabaseService().isAuthenticated;
});

// User Authentication
final userLoginProvider = FutureProvider.family<User, (String, String)>(
  (ref, args) async {
    final (email, password) = args;
    final service = ref.watch(supabaseServiceProvider);
    final result = await service.signIn(email: email, password: password);
    return result;
  },
);

final userSignUpProvider = FutureProvider.family<User, ({
  String email,
  String password,
  String name,
  String phone,
  UserRole role,
  String? businessLicenseNumber,
  String? location,
})>(
  (ref, args) async {
    final service = ref.watch(supabaseServiceProvider);
    final result = await service.signUp(
      email: args.email,
      password: args.password,
      name: args.name,
      phone: args.phone,
      role: args.role,
      businessLicenseNumber: args.businessLicenseNumber,
      location: args.location,
    );
    return result;
  },
);

// Equipment Providers
final allEquipmentProvider = FutureProvider<List>((ref) async {
  final service = ref.watch(supabaseEquipmentServiceProvider);
  return service.getAllEquipment();
});

final equipmentByTypeProvider = FutureProvider.family<List, String>(
  (ref, type) async {
    final service = ref.watch(supabaseEquipmentServiceProvider);
    return service.searchEquipmentByType(type);
  },
);

final equipmentByLocationProvider = FutureProvider.family<List, String>(
  (ref, location) async {
    final service = ref.watch(supabaseEquipmentServiceProvider);
    return service.getEquipmentByLocation(location);
  },
);

final companyEquipmentProvider = FutureProvider.family<List, String>(
  (ref, companyId) async {
    final service = ref.watch(supabaseEquipmentServiceProvider);
    return service.getEquipmentByCompany(companyId);
  },
);

// Rental Providers
final farmerRentalsProvider = FutureProvider.family<List, String>(
  (ref, farmerId) async {
    final service = ref.watch(supabaseRentalServiceProvider);
    return service.getFarmerRentals(farmerId);
  },
);

final companyRentalRequestsProvider = FutureProvider.family<List, String>(
  (ref, companyId) async {
    final service = ref.watch(supabaseRentalServiceProvider);
    return service.getCompanyRentalRequests(companyId);
  },
);

final rentalsByStatusProvider = FutureProvider.family<List, String>(
  (ref, status) async {
    final service = ref.watch(supabaseRentalServiceProvider);
    return service.getRentalsByStatus(status);
  },
);

// Payment Providers
final userPaymentsProvider = FutureProvider.family<List, String>(
  (ref, userId) async {
    final service = ref.watch(supabasePaymentServiceProvider);
    return service.getUserPayments(userId);
  },
);

final paymentStatisticsProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, userId) async {
    final service = ref.watch(supabasePaymentServiceProvider);
    return service.getPaymentStatistics(userId);
  },
);
