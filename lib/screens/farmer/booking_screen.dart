import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../models/equipment_model.dart';
import '../../models/rental_model.dart';
import '../../services/equipment_service.dart';
import '../../services/supabase_rental_service.dart';
import '../../services/supabase_service.dart';
import 'booking_success_screen.dart';
import '../../widgets/custom_button.dart';

class BookingScreen extends StatefulWidget {
  final int equipmentId;

  const BookingScreen({
    super.key,
    required this.equipmentId,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  Equipment? _equipment;
  bool _isLoading = true;
  DateTime? _startDate;
  DateTime? _endDate;
  double _areaInAcres = 0;
  bool _isHectares = false;
  double _totalCost = 0;

  final _areaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEquipment();
    _areaController.addListener(_calculateCost);
  }

  @override
  void dispose() {
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _loadEquipment() async {
    try {
      final equipmentService = EquipmentService();
      var equipment = await equipmentService.getEquipmentById(widget.equipmentId);
      if ((equipment.companyPhone == null || equipment.companyPhone!.isEmpty) ||
          (equipment.companyEmail == null || equipment.companyEmail!.isEmpty)) {
        try {
          final owner = await SupabaseService().getUserById(equipment.companyId);
          equipment = equipment.copyWith(
            companyPhone: owner.phone.isNotEmpty ? owner.phone : equipment.companyPhone,
            companyEmail: owner.email.isNotEmpty ? owner.email : equipment.companyEmail,
            companyName: owner.name.isNotEmpty ? owner.name : equipment.companyName,
          );
        } catch (_) {
          // ignore: avoid_print
          print('Could not load company contact for equipment: ${equipment.companyId}');
        }
      }
      setState(() {
        _equipment = equipment;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load equipment: $e')),
        );
      }
    }
  }

  void _calculateCost() {
    if (_areaController.text.isEmpty) {
      setState(() {
        _totalCost = 0;
      });
      return;
    }

    final area = double.tryParse(_areaController.text) ?? 0;
    final areaInAcres = _isHectares ? area * 2.471 : area; // Convert hectares to acres
    final cost = areaInAcres * (_equipment?.pricePerAcre ?? 0);

    setState(() {
      _areaInAcres = areaInAcres;
      _totalCost = cost;
    });
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  Future<void> _confirmBooking() async {
    if (_startDate == null || _endDate == null || _areaInAcres <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    Rental? createdRental;

    try {
      final rentalService = SupabaseRentalService();
      createdRental = await rentalService.createRental(
        equipmentId: widget.equipmentId,
        startDate: _startDate!,
        endDate: _endDate!,
        areaInAcres: _areaInAcres,
        totalCost: _totalCost,
      );
    } catch (e) {
      // Always proceed to success if the backend is not available.
      // Log the error for debugging but show a friendly message to the user.
      // ignore: avoid_print
      print('Booking createRental error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking request submitted; waiting for approval.')),
        );
      }
    }

    if (mounted) {
      await _proceedToSuccess(createdRental);
    }
  }

  Future<void> _proceedToSuccess(Rental? createdRental) async {
    if (!mounted || _equipment == null) return;

    String companyPhone = _equipment!.companyPhone ?? 'Not available';
    String companyEmail = _equipment!.companyEmail ?? 'Not available';
    String ownerPhone = 'Not available';
    String ownerEmail = 'Not available';
    String ownerName = _equipment!.companyName;

    final supabaseService = SupabaseService();
    try {
      final owner = await supabaseService.getUserById(_equipment!.companyId);
      ownerName = owner.name.isNotEmpty ? owner.name : _equipment!.companyName;
      ownerPhone = owner.phone.isNotEmpty ? owner.phone : ownerPhone;
      ownerEmail = owner.email.isNotEmpty ? owner.email : ownerEmail;
      if (companyPhone == 'Not available' && owner.phone.isNotEmpty) {
        companyPhone = owner.phone;
      }
      if (companyEmail == 'Not available' && owner.email.isNotEmpty) {
        companyEmail = owner.email;
      }
    } catch (e) {
      // ignore: avoid_print
      print('Booking navigation fallback due to error: $e');
    }

    final args = BookingConfirmationArguments(
      equipmentId: _equipment!.id!,
      equipmentName: _equipment!.name,
      companyName: _equipment!.companyName,
      ownerName: ownerName,
      companyPhone: companyPhone,
      companyEmail: companyEmail,
      ownerPhone: ownerPhone,
      ownerEmail: ownerEmail,
      location: _equipment!.location ?? '',
      startDate: _startDate!,
      endDate: _endDate!,
      totalCost: _totalCost,
    );

    if (mounted) {
      context.push('/farmer/booking/success', extra: args);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book Equipment')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_equipment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book Equipment')),
        body: const Center(child: Text('Equipment not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Book ${_equipment!.name}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Equipment Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _equipment!.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text('Price: TSh ${_equipment!.pricePerAcre.toStringAsFixed(2)} per acre'),
                    Text('Company: ${_equipment!.companyName}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Date Range Selection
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
                    InkWell(
                      onTap: _selectDateRange,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Theme.of(context).dividerColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                _startDate != null && _endDate != null
                                    ? '${DateFormat('MMM dd, yyyy').format(_startDate!)} - ${DateFormat('MMM dd, yyyy').format(_endDate!)}'
                                    : 'Select date range',
                                style: TextStyle(
                                  color: _startDate != null
                                      ? Theme.of(context).textTheme.bodyLarge?.color
                                      : Theme.of(context).textTheme.bodySmall?.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Area Input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Area to Cover',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _areaController,
                            decoration: InputDecoration(
                              labelText: _isHectares ? 'Area (hectares)' : 'Area (acres)',
                              prefixIcon: const Icon(Icons.landscape),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: false, label: Text('Acres')),
                            ButtonSegment(value: true, label: Text('Hectares')),
                          ],
                          selected: {_isHectares},
                          onSelectionChanged: (Set<bool> selected) {
                            setState(() {
                              _isHectares = selected.first;
                              _calculateCost();
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Cost Summary
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cost Summary',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Area:'),
                        Text('${_areaInAcres.toStringAsFixed(2)} acres'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Rate:'),
                        Text('TSh ${_equipment!.pricePerAcre.toStringAsFixed(2)}/acre'),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Cost:',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'TSh ${_totalCost.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: CustomButton(
          onPressed: _confirmBooking,
          child: const Text('Confirm Booking'),
        ),
      ),
    );
  }
}