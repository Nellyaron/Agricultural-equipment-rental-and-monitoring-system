import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../models/rental_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_rental_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/responsive_navigation.dart';

class CompanyDashboardScreen extends StatefulWidget {
  const CompanyDashboardScreen({super.key});

  @override
  State<CompanyDashboardScreen> createState() => _CompanyDashboardScreenState();
}

class _CompanyDashboardScreenState extends State<CompanyDashboardScreen> {
  // Modern green color scheme
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFF4CAF50);
  static const Color accentGreen = Color(0xFF66BB6A);
  static const Color darkGreen = Color(0xFF1B5E20);
  static const Color white = Color(0xFFFFFFFF);

  int _activeRentals = 0;
  double _totalEarnings = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final currentUser = SupabaseService().currentUser;
      if (currentUser?.id == null) {
        return;
      }
      final rentalService = SupabaseRentalService();
      final requests = await rentalService.getCompanyRentalRequests(currentUser!.id!);
      final activeRentals = requests.where((r) => r.status == RentalStatus.approved || r.status == RentalStatus.active).length;
      final totalEarnings = requests
          .where((r) => r.status == RentalStatus.approved || r.status == RentalStatus.active || r.status == RentalStatus.completed)
          .fold<double>(0, (sum, rental) => sum + rental.totalCost);
      if (mounted) {
        setState(() {
          _activeRentals = activeRentals;
          _totalEarnings = totalEarnings;
          _isLoadingStats = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return ResponsiveNavigationLayout(
      title: 'Company Dashboard',
      items: const [
        AppNavigationItem(label: 'Dashboard', icon: Icons.dashboard, route: '/company/dashboard'),
        AppNavigationItem(label: 'Equipment', icon: Icons.agriculture, route: '/company/equipment'),
        AppNavigationItem(label: 'Requests', icon: Icons.list, route: '/company/requests'),
        AppNavigationItem(label: 'Profile', icon: Icons.person, route: '/company/profile'),
      ],
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: () => context.go('/notifications'),
        ),
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () => context.go('/settings'),
        ),
        IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Logout',
          onPressed: () async {
            await authProvider.logout();
            if (mounted) {
              context.go('/splash');
            }
          },
        ),
      ],
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [white, Color(0xFFF1F8F6)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Banner with Modern Design
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [primaryGreen, lightGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: primaryGreen.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, ${user?.name ?? 'Company'}!',
                      style: const TextStyle(
                        color: white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Manage your equipment and track your earnings.',
                      style: TextStyle(
                        color: Color(0xFFE8F5E9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Overview Section Title
              const Text(
                'Overview',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 16),
              // Stats Cards Row 1
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.agriculture,
                      label: 'Total Equipment',
                      value: '5',
                      backgroundColor: const Color(0xFFE8F5E9),
                      iconColor: lightGreen,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.pending,
                      label: 'Active Rentals',
                      value: _isLoadingStats ? 'Loading...' : '$_activeRentals',
                      backgroundColor: const Color(0xFFF0F4F0),
                      iconColor: accentGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Stats Cards Row 2
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.attach_money,
                      label: 'Total Earnings',
                      value: _isLoadingStats ? 'Loading...' : '\$${_totalEarnings.toStringAsFixed(2)}',
                      backgroundColor: const Color(0xFFE8F5E9),
                      iconColor: primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.star,
                      label: 'Rating',
                      value: '4.8',
                      backgroundColor: const Color(0xFFF0F4F0),
                      iconColor: const Color(0xFFFBC02D),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // Quick Actions Section Title
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: primaryGreen.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () => context.go('/company/equipment/add'),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Equipment', style: TextStyle(fontWeight: FontWeight.w600)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: accentGreen.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/company/requests'),
                        icon: const Icon(Icons.list),
                        label: const Text('View Requests', style: TextStyle(fontWeight: FontWeight.w600)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryGreen,
                          side: const BorderSide(color: primaryGreen, width: 2),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color backgroundColor,
    required Color iconColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lightGreen.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 32, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF757575),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
        ],
      ),
    );
  }
}