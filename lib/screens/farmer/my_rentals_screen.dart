import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/rental_model.dart';
import '../../services/rental_service.dart';
import '../../widgets/rental_card.dart';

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
      final rentalService = RentalService();
      final rentals = await rentalService.getMyRentals();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Rentals'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _rentals.isEmpty
              ? const Center(
                  child: Text('No rentals found'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _rentals.length,
                  itemBuilder: (context, index) {
                    final rental = _rentals[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: RentalCard(
                        rental: rental,
                        onTap: () => context.go('/farmer/rentals/${rental.id}'),
                      ),
                    );
                  },
                ),
    );
  }
}