import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

class BookingConfirmationArguments {
  final String equipmentName;
  final String companyName;
  final String ownerName;
  final String companyPhone;
  final String companyEmail;
  final String ownerPhone;
  final String ownerEmail;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final double totalCost;

  BookingConfirmationArguments({
    required this.equipmentName,
    required this.companyName,
    required this.ownerName,
    required this.companyPhone,
    required this.companyEmail,
    required this.ownerPhone,
    required this.ownerEmail,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.totalCost,
  });
}

class BookingSuccessScreen extends StatelessWidget {
  final BookingConfirmationArguments arguments;

  const BookingSuccessScreen({
    super.key,
    required this.arguments,
  });

  Future<void> _openGoogleMaps(String location) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(location)}';
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmed'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Equipment successfully booked!',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Your booking has been confirmed. You can now contact the company owner and view the equipment location.'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rental Summary',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Text('Equipment: ${arguments.equipmentName}'),
                    const SizedBox(height: 8),
                    Text('Company: ${arguments.companyName}'),
                    const SizedBox(height: 8),
                    Text('Start: ${arguments.startDate.toLocal().toString().split(' ').first}'),
                    const SizedBox(height: 8),
                    Text('End: ${arguments.endDate.toLocal().toString().split(' ').first}'),
                    const SizedBox(height: 8),
                    Text('Total cost: TSh ${arguments.totalCost.toStringAsFixed(2)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Contact Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Company Contact',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text('Company: ${arguments.companyName}'),
                    const SizedBox(height: 8),
                    Text('Phone: ${arguments.companyPhone}'),
                    const SizedBox(height: 8),
                    Text('Email: ${arguments.companyEmail}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Owner Contact',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text('Name: ${arguments.ownerName}'),
                    const SizedBox(height: 8),
                    Text('Phone: ${arguments.ownerPhone}'),
                    const SizedBox(height: 8),
                    Text('Email: ${arguments.ownerEmail}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Equipment Location',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: arguments.location.isNotEmpty
                  ? () => _openGoogleMaps(arguments.location)
                  : null,
              child: Card(
                clipBehavior: Clip.hardEdge,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 200,
                      color: Colors.grey.shade200,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.map_outlined,
                              size: 48,
                              color: Colors.black54,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              arguments.location.isNotEmpty
                                  ? 'Tap to view on Google Maps'
                                  : 'Location not available',
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        arguments.location.isNotEmpty
                            ? arguments.location
                            : 'No location data available yet',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
