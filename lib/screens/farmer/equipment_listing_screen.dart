import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/equipment_provider.dart';
import '../../widgets/equipment_card.dart';
import '../../widgets/responsive_navigation.dart';

class EquipmentListingScreen extends StatefulWidget {
  const EquipmentListingScreen({super.key});

  @override
  State<EquipmentListingScreen> createState() => _EquipmentListingScreenState();
}

class _EquipmentListingScreenState extends State<EquipmentListingScreen> {
  final _searchController = TextEditingController();
  String? _selectedType;
  String? _selectedLocation;
  RangeValues _priceRange = const RangeValues(0, 100000);

  final List<String> _equipmentTypes = [
    'Tractor',
    'Harvester',
    'Seeder',
    'Sprayer',
    'Plow',
    'Cultivator',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEquipment();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEquipment() async {
    final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);
    await equipmentProvider.loadEquipment(
      type: _selectedType,
      location: _selectedLocation,
      minPrice: _priceRange.start,
      maxPrice: _priceRange.end,
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filters',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              // Equipment Type
              Text(
                'Equipment Type',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _equipmentTypes.map((type) {
                  return FilterChip(
                    label: Text(type),
                    selected: _selectedType == type,
                    onSelected: (selected) {
                      setState(() {
                        _selectedType = selected ? type : null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              // Price Range
              Text(
                'Price Range (TSh/acre): ${_priceRange.start.round()} - ${_priceRange.end.round()}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              RangeSlider(
                values: _priceRange,
                min: 0,
                max: 100000,
                divisions: 20,
                labels: RangeLabels(
                  _priceRange.start.round().toString(),
                  _priceRange.end.round().toString(),
                ),
                onChanged: (values) {
                  setState(() {
                    _priceRange = values;
                  });
                },
              ),
              const SizedBox(height: 16),
              // Location
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Location',
                  prefixIcon: Icon(Icons.location_on),
                ),
                initialValue: _selectedLocation,
                onChanged: (value) {
                  _selectedLocation = value.isEmpty ? null : value;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _selectedType = null;
                          _selectedLocation = null;
                          _priceRange = const RangeValues(0, 1000);
                        });
                      },
                      child: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _loadEquipment();
                      },
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final equipmentProvider = Provider.of<EquipmentProvider>(context);

    return ResponsiveNavigationLayout(
      title: 'Browse Equipment',
      items: const [
        AppNavigationItem(label: 'Home', icon: Icons.home, route: '/farmer/home'),
        AppNavigationItem(label: 'Equipment', icon: Icons.agriculture, route: '/farmer/equipment'),
        AppNavigationItem(label: 'Bookings', icon: Icons.list, route: '/farmer/rentals'),
        AppNavigationItem(label: 'Profile', icon: Icons.person, route: '/farmer/profile'),
      ],
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: _showFilters,
        ),
      ],
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search equipment...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                // Implement search logic
              },
            ),
          ),
          // Equipment List
          Expanded(
            child: equipmentProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : equipmentProvider.equipment.isEmpty
                    ? const Center(
                        child: Text('No equipment found'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: equipmentProvider.equipment.length,
                        itemBuilder: (context, index) {
                          final equipment = equipmentProvider.equipment[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: EquipmentCard(
                              equipment: equipment,
                              onTap: () => context.go('/farmer/equipment/${equipment.id}'),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}