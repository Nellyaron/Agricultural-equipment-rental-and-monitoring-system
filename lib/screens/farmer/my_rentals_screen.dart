import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/rental_model.dart';
import '../../services/supabase_rental_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/rental_card.dart';
import '../../widgets/responsive_navigation.dart';

class MyRentalsScreen extends StatefulWidget {
  const MyRentalsScreen({super.key});

  @override
  State<MyRentalsScreen> createState() => _MyRentalsScreenState();
}

class _MyRentalsScreenState extends State<MyRentalsScreen> {
  List<Rental> _rentals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRentals();
  }

  Future<void> _loadRentals() async {
    try {
      final rentalService = SupabaseRentalService();
      final currentUser = SupabaseService().currentUser;
      if (currentUser?.id == null) {
        throw Exception('User not authenticated');
      }
      final rentals = await rentalService.getFarmerRentals(currentUser!.id!);
      setState(() {
        _rentals = rentals;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load rentals: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveNavigationLayout(
      title: 'My Rentals',
      items: const [
        AppNavigationItem(label: 'Home', icon: Icons.home, route: '/farmer/home'),
        AppNavigationItem(label: 'Equipment', icon: Icons.agriculture, route: '/farmer/equipment'),
        AppNavigationItem(label: 'Bookings', icon: Icons.list, route: '/farmer/rentals'),
        AppNavigationItem(label: 'Profile', icon: Icons.person, route: '/farmer/profile'),
      ],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _rentals.isEmpty
              ? const Center(
                  child: Text('No rentals found'),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_rentals.where((r) => r.status == RentalStatus.approved).isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Text(
                            'Approved rentals',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        ..._rentals.where((r) => r.status == RentalStatus.approved).map((rental) => Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: RentalCard(
                                rental: rental,
                                onTap: () => context.go('/farmer/rentals/${rental.id}'),
                              ),
                            )),
                      ],
                      if (_rentals.where((r) => r.status != RentalStatus.approved).isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          child: Text(
                            'Pending or disapproved rentals',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        ..._rentals.where((r) => r.status != RentalStatus.approved).map((rental) => Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: RentalCard(
                                rental: rental,
                                onTap: () => context.go('/farmer/rentals/${rental.id}'),
                              ),
                            )),
                      ],
                    ],
                  ),
                ),
    );
  }
}