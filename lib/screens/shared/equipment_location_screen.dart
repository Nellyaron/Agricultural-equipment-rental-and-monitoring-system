import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../../config/google_maps_config.dart';
import '../../models/device_location_model.dart';
import '../../services/device_location_service.dart';

class EquipmentLocationScreen extends StatefulWidget {
  final int equipmentId;
  final String equipmentName;

  const EquipmentLocationScreen({
    super.key,
    required this.equipmentId,
    required this.equipmentName,
  });

  @override
  State<EquipmentLocationScreen> createState() => _EquipmentLocationScreenState();
}

class _EquipmentLocationScreenState extends State<EquipmentLocationScreen> {
  DeviceLocation? _deviceLocation;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final location = await DeviceLocationService().getLatestEquipmentLocation(widget.equipmentId);
      setState(() {
        _deviceLocation = location;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _buildMapUrl(DeviceLocation location) {
    if (GoogleMapsConfig.apiKey.isEmpty) {
      return '';
    }

    final lat = location.latitude;
    final lng = location.longitude;
    final params = {
      'center': '$lat,$lng',
      'zoom': '16',
      'size': '700x350',
      'markers': 'icon:https://maps.google.com/mapfiles/ms/icons/green-dot.png|$lat,$lng',
      'key': GoogleMapsConfig.apiKey,
    };
    return Uri.https('maps.googleapis.com', '/maps/api/staticmap', params).toString();
  }

  Future<void> _openGoogleMaps() async {
    if (_deviceLocation == null) return;
    final lat = _deviceLocation!.latitude;
    final lng = _deviceLocation!.longitude;
    final encoded = Uri.encodeComponent('$lat,$lng');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Equipment Location'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadLocation,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: _isLoading
              ? SizedBox(
                  height: MediaQuery.of(context).size.height - kToolbarHeight - 100,
                  child: const Center(child: CircularProgressIndicator()),
                )
              : _errorMessage != null
                  ? SizedBox(
                      height: MediaQuery.of(context).size.height - kToolbarHeight - 100,
                      child: Center(child: Text(_errorMessage!)),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.equipmentName,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Latest GPS Location',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                if (_deviceLocation == null) ...[
                                  const Text('No location data has been received for this equipment yet.'),
                                ] else ...[
                                  Text('Latitude: ${_deviceLocation!.latitude.toStringAsFixed(6)}'),
                                  const SizedBox(height: 4),
                                  Text('Longitude: ${_deviceLocation!.longitude.toStringAsFixed(6)}'),
                                  const SizedBox(height: 4),
                                  if (_deviceLocation!.location != null && _deviceLocation!.location!.isNotEmpty)
                                    Text('Location: ${_deviceLocation!.location!}'),
                                  if (_deviceLocation!.recordedAt != null) ...[
                                    const SizedBox(height: 4),
                                    Text('Updated: ${_deviceLocation!.recordedAt!.toLocal()}'),
                                  ],
                                ],
                                const SizedBox(height: 16),
                                if (_deviceLocation != null)
                                  Column(
                                    children: [
                                      if (GoogleMapsConfig.apiKey.isNotEmpty)
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: Image.network(
                                            _buildMapUrl(_deviceLocation!),
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: 200,
                                            errorBuilder: (context, error, stackTrace) => Container(
                                              height: 200,
                                              color: Colors.grey.shade200,
                                              child: const Center(child: Icon(Icons.map_outlined, size: 48)),
                                            ),
                                          ),
                                        )
                                      else
                                        Container(
                                          height: 200,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(12),
                                            color: Colors.grey.shade200,
                                          ),
                                          child: const Center(
                                            child: Text(
                                              'Add a Google Maps API key in lib/config/google_maps_config.dart to view the map preview.',
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                      const SizedBox(height: 16),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          onPressed: _openGoogleMaps,
                                          icon: const Icon(Icons.map),
                                          label: const Text('Open in Google Maps'),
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
      ),
    );
  }
}
