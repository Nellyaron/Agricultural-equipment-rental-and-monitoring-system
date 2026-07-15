import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/rental_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_rental_service.dart';
import '../../widgets/responsive_navigation.dart';

class RentalRequestsScreen extends StatefulWidget {
  const RentalRequestsScreen({super.key});

  @override
  State<RentalRequestsScreen> createState() => _RentalRequestsScreenState();
}

class _RentalRequestsScreenState extends State<RentalRequestsScreen> {
  List<Rental> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    try {
      final rentalService = SupabaseRentalService();
      final requests = await rentalService.getCompanyRentalRequests(
        Provider.of<AuthProvider>(context, listen: false).user?.id ?? '',
      );
      setState(() {
        _requests = requests;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load requests: $e')),
        );
      }
    }
  }

  Future<void> _updateRequestStatus(int id, RentalStatus status) async {
    try {
      final rentalService = SupabaseRentalService();
      await rentalService.updateRentalStatus(id, status.toString().split('.').last);
      setState(() {
        final index = _requests.indexWhere((r) => r.id == id);
        if (index != -1) {
          _requests[index] = _requests[index].copyWith(status: status);
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(status == RentalStatus.approved ? 'Booking approved' : 'Booking rejected')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update request: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveNavigationLayout(
      title: 'Rental Requests',
      items: const [
        AppNavigationItem(label: 'Dashboard', icon: Icons.dashboard, route: '/company/dashboard'),
        AppNavigationItem(label: 'Equipment', icon: Icons.agriculture, route: '/company/equipment'),
        AppNavigationItem(label: 'Requests', icon: Icons.list, route: '/company/requests'),
        AppNavigationItem(label: 'Profile', icon: Icons.person, route: '/company/profile'),
      ],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _requests.isEmpty
              ? const Center(
                  child: Text('No rental requests'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _requests.length,
                  itemBuilder: (context, index) {
                    final request = _requests[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      request.equipmentName,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(request.status),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      request.status.toString().split('.').last.toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Farmer: ${request.farmerId}'),
                              if (request.farmerPhone != null || request.farmerEmail != null) ...[
                                const SizedBox(height: 4),
                                Text('Farmer Phone: ${request.farmerPhone ?? "Not provided"}'),
                                const SizedBox(height: 2),
                                Text('Farmer Email: ${request.farmerEmail ?? "Not provided"}'),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                'Period: ${request.startDate.toString().split(' ')[0]} - ${request.endDate.toString().split(' ')[0]}',
                              ),
                              const SizedBox(height: 4),
                              Text('Area: ${request.areaInAcres.toStringAsFixed(2)} acres'),
                              const SizedBox(height: 4),
                              Text(
                                'Total: \$${request.totalCost.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (request.status == RentalStatus.pending)
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => _updateRequestStatus(request.id!, RentalStatus.approved),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.green,
                                        ),
                                        child: const Text('Approve'),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => _updateRequestStatus(request.id!, RentalStatus.disapproved),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.red,
                                        ),
                                        child: const Text('Disapprove'),
                                      ),
                                    ),
                                  ],
                                ),
                              if (request.status != RentalStatus.pending) ...[
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () => context.go(
                                      '/equipment/${request.equipmentId}/location?name=${Uri.encodeComponent(request.equipmentName)}',
                                    ),
                                    icon: const Icon(Icons.location_on),
                                    label: const Text('Track Equipment Location'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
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