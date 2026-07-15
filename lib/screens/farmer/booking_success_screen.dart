import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../../config/google_maps_config.dart';
import '../../models/device_location_model.dart';
import '../../services/device_location_service.dart';

class BookingConfirmationArguments {
  final int equipmentId;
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
    required this.equipmentId,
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

class BookingSuccessScreen extends StatefulWidget {
  final BookingConfirmationArguments arguments;

  const BookingSuccessScreen({
    super.key,
    required this.arguments,
  });

  @override
  State<BookingSuccessScreen> createState() => _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends State<BookingSuccessScreen> {
  DeviceLocation? _deviceLocation;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDeviceLocation();
  }

  Future<void> _loadDeviceLocation() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final location = await DeviceLocationService().getLatestEquipmentLocation(widget.arguments.equipmentId);
      setState(() {
        _deviceLocation = location;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String? _buildMapUrl() {
    if (_deviceLocation == null) return null;
    final lat = _deviceLocation!.latitude;
    final lng = _deviceLocation!.longitude;
    final params = {
      'center': '$lat,$lng',
      'zoom': '16',
      'size': '700x300',
      'markers': 'icon:https://maps.google.com/mapfiles/ms/icons/green-dot.png|$lat,$lng',
      'key': GoogleMapsConfig.apiKey,
    };
    return Uri.https('maps.googleapis.com', '/maps/api/staticmap', params).toString();
  }

  Future<void> _openGoogleMaps() async {
    final locationQuery = _deviceLocation != null
        ? '${_deviceLocation!.latitude},${_deviceLocation!.longitude}'
        : widget.arguments.location;

    if (locationQuery.isEmpty) return;
    final encoded = Uri.encodeComponent(locationQuery);
    final url = 'https://www.google.com/maps/search/?api=1&query=$encoded';
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
      return;
    }

    final fallbackUrl = 'https://www.google.com/maps/dir/?api=1&destination=$encoded';
    if (await canLaunchUrlString(fallbackUrl)) {
      await launchUrlString(fallbackUrl);
    }
  }

  String _displayField(String? value) {
    final trimmed = value?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : 'Not available';
  }

  bool _hasValue(String? value) {
    final trimmed = value?.trim();
    return trimmed != null && trimmed.isNotEmpty;
  }

  Future<void> _launchContactUrl(String url) async {
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    }
  }

  String _whatsappUrl(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final message = Uri.encodeComponent('Hello, I would like information about the equipment booking.');
    return 'https://wa.me/$digits?text=$message';
  }

  Future<void> _callPhone(String phone) async {
    final trimmed = phone.trim();
    await _launchContactUrl('tel:$trimmed');
  }

  Future<void> _sendEmail(String email) async {
    final trimmed = email.trim();
    await _launchContactUrl('mailto:$trimmed');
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
                    const Text('Your booking request has been submitted and is waiting for company approval. You can still contact the company using the details below.'),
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
                    Text('Equipment: ${widget.arguments.equipmentName}'),
                    const SizedBox(height: 8),
                    Text('Company: ${widget.arguments.companyName}'),
                    const SizedBox(height: 8),
                    Text('Start: ${widget.arguments.startDate.toLocal().toString().split(' ').first}'),
                    const SizedBox(height: 8),
                    Text('End: ${widget.arguments.endDate.toLocal().toString().split(' ').first}'),
                    const SizedBox(height: 8),
                    Text('Total cost: TSh ${widget.arguments.totalCost.toStringAsFixed(2)}'),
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
                    Text('Company: ${widget.arguments.companyName}'),
                    const SizedBox(height: 8),
                    Text('Phone: ${_displayField(widget.arguments.companyPhone)}'),
                    const SizedBox(height: 8),
                    Text('Email: ${_displayField(widget.arguments.companyEmail)}'),
                    const SizedBox(height: 12),
                    if (_hasValue(widget.arguments.companyPhone) || _hasValue(widget.arguments.companyEmail))
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (_hasValue(widget.arguments.companyPhone))
                            ElevatedButton.icon(
                              icon: const Icon(Icons.call),
                              label: const Text('Call'),
                              onPressed: () => _callPhone(widget.arguments.companyPhone),
                            ),
                          if (_hasValue(widget.arguments.companyPhone))
                            ElevatedButton.icon(
                              icon: const Icon(Icons.chat),
                              label: const Text('WhatsApp'),
                              onPressed: () => _launchContactUrl(_whatsappUrl(widget.arguments.companyPhone)),
                            ),
                          if (_hasValue(widget.arguments.companyEmail))
                            ElevatedButton.icon(
                              icon: const Icon(Icons.email),
                              label: const Text('Email'),
                              onPressed: () => _sendEmail(widget.arguments.companyEmail),
                            ),
                        ],
                      ),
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
                    Text('Name: ${widget.arguments.ownerName}'),
                    const SizedBox(height: 8),
                    Text('Phone: ${_displayField(widget.arguments.ownerPhone)}'),
                    const SizedBox(height: 8),
                    Text('Email: ${_displayField(widget.arguments.ownerEmail)}'),
                    const SizedBox(height: 12),
                    if (_hasValue(widget.arguments.ownerPhone) || _hasValue(widget.arguments.ownerEmail))
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (_hasValue(widget.arguments.ownerPhone))
                            ElevatedButton.icon(
                              icon: const Icon(Icons.call),
                              label: const Text('Call'),
                              onPressed: () => _callPhone(widget.arguments.ownerPhone),
                            ),
                          if (_hasValue(widget.arguments.ownerPhone))
                            ElevatedButton.icon(
                              icon: const Icon(Icons.chat),
                              label: const Text('WhatsApp'),
                              onPressed: () => _launchContactUrl(_whatsappUrl(widget.arguments.ownerPhone)),
                            ),
                          if (_hasValue(widget.arguments.ownerEmail))
                            ElevatedButton.icon(
                              icon: const Icon(Icons.email),
                              label: const Text('Email'),
                              onPressed: () => _sendEmail(widget.arguments.ownerEmail),
                            ),
                        ],
                      ),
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
            Card(
              clipBehavior: Clip.hardEdge,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isLoading)
                    Container(
                      height: 200,
                      color: Colors.grey.shade200,
                      child: const Center(child: CircularProgressIndicator()),
                    )
                  else if (_deviceLocation != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (GoogleMapsConfig.apiKey.isNotEmpty)
                          Image.network(
                            _buildMapUrl()!,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              height: 220,
                              color: Colors.grey.shade200,
                              child: const Center(child: Icon(Icons.map_outlined, size: 48)),
                            ),
                          )
                        else
                          Container(
                            height: 220,
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Text(
                                'Add a Google Maps API key in lib/config/google_maps_config.dart to view the map preview.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Latitude: ${_deviceLocation!.latitude.toStringAsFixed(6)}'),
                              const SizedBox(height: 4),
                              Text('Longitude: ${_deviceLocation!.longitude.toStringAsFixed(6)}'),
                              const SizedBox(height: 8),
                              if (_deviceLocation!.location != null && _deviceLocation!.location!.isNotEmpty)
                                Text('Location: ${_deviceLocation!.location!}'),
                              if (_deviceLocation!.recordedAt != null) ...[
                                const SizedBox(height: 4),
                                Text('Updated: ${_deviceLocation!.recordedAt!.toLocal()}'),
                              ],
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Container(
                      height: 200,
                      color: Colors.grey.shade200,
                      child: Center(
                        child: Text(
                          widget.arguments.location.isNotEmpty
                              ? widget.arguments.location
                              : 'No location data available yet',
                          style: const TextStyle(color: Colors.black54),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: (_deviceLocation != null || widget.arguments.location.isNotEmpty) ? _openGoogleMaps : null,
              icon: const Icon(Icons.map),
              label: const Text('Open Equipment in Google Maps'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 16),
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
