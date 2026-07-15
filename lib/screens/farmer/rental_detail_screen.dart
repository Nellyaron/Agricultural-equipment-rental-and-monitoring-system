import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/rental_model.dart';
import '../../services/supabase_rental_service.dart';
import '../../services/supabase_service.dart';

class RentalDetailScreen extends StatefulWidget {
  final int rentalId;

  const RentalDetailScreen({
    super.key,
    required this.rentalId,
  });

  @override
  State<RentalDetailScreen> createState() => _RentalDetailScreenState();
}

class _RentalDetailScreenState extends State<RentalDetailScreen> {
  Rental? _rental;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRental();
  }

  Future<void> _loadRental() async {
    try {
      final rentalService = SupabaseRentalService();
      final rental = await rentalService.getRentalById(widget.rentalId);
      // If company contact info is missing in the rental row, try fetching from the company user record
      if ((rental.companyPhone == null || rental.companyEmail == null) || rental.companyPhone == '' && rental.companyEmail == '') {
        try {
          final equipmentResp = await SupabaseService().client
              .from('equipment')
              .select('company_id, company_name')
              .eq('id', rental.equipmentId)
              .maybeSingle();

          if (equipmentResp != null && equipmentResp['company_id'] != null) {
            final companyId = equipmentResp['company_id'];
            final owner = await SupabaseService().getUserById(companyId);
            final updatedRental = rental.copyWith(
              companyPhone: owner.phone,
              companyEmail: owner.email,
              companyName: owner.name ?? rental.companyName,
            );
            setState(() {
              _rental = updatedRental;
              _isLoading = false;
            });
            return;
          }
        } catch (_) {
          // ignore and fall back to showing rental as-is
        }
      }

      setState(() {
        _rental = rental;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load rental: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rental Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_rental == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rental Details')),
        body: const Center(child: Text('Rental not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rental Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Equipment Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Equipment',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _rental!.equipmentName,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text('Company: ${_rental!.companyName}'),
                    if (_rental!.companyPhone != null || _rental!.companyEmail != null) ...[
                      const SizedBox(height: 8),
                      Text('Company Phone: ${_rental!.companyPhone ?? "Not provided"}'),
                      const SizedBox(height: 4),
                      Text('Company Email: ${_rental!.companyEmail ?? "Not provided"}'),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Rental Period
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rental Period',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today),
                        const SizedBox(width: 8),
                        Text(
                          '${DateFormat('MMM dd, yyyy').format(_rental!.startDate)} - ${DateFormat('MMM dd, yyyy').format(_rental!.endDate)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Area and Cost
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Details',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Area Covered:'),
                        Text('${_rental!.areaInAcres.toStringAsFixed(2)} acres'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Cost:'),
                        Text(
                          'TSh ${_rental!.totalCost.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Status:'),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(_rental!.status),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _getStatusLabel(_rental!.status),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_rental!.paymentStatus != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Payment Status:'),
                          Text(_rental!.paymentStatus!),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.go(
                  '/equipment/${_rental!.equipmentId}/location?name=${Uri.encodeComponent(_rental!.equipmentName)}',
                ),
                icon: const Icon(Icons.location_on),
                label: const Text('View Current Equipment Location'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusLabel(RentalStatus status) {
    switch (status) {
      case RentalStatus.pending:
        return 'WAITING FOR APPROVAL';
      case RentalStatus.approved:
        return 'APPROVED';
      case RentalStatus.disapproved:
        return 'DISAPPROVED';
      case RentalStatus.active:
        return 'ACTIVE';
      case RentalStatus.completed:
        return 'COMPLETED';
      case RentalStatus.cancelled:
        return 'CANCELLED';
    }
  }

  Color _getStatusColor(RentalStatus status) {
    switch (status) {
      case RentalStatus.pending:
        return Colors.orange;
      case RentalStatus.approved:
        return Colors.blue;
      case RentalStatus.disapproved:
        return Colors.red;
      case RentalStatus.active:
        return Colors.green;
      case RentalStatus.completed:
        return Colors.grey;
      case RentalStatus.cancelled:
        return Colors.red;
    }
  }
}