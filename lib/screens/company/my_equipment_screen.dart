import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../../config/google_maps_config.dart';
import '../../models/device_location_model.dart';
import '../../providers/equipment_provider.dart';
import '../../services/device_location_service.dart';
import '../../widgets/equipment_card.dart';
import '../../widgets/responsive_navigation.dart';

class MyEquipmentScreen extends StatefulWidget {
  const MyEquipmentScreen({super.key});

  @override
  State<MyEquipmentScreen> createState() => _MyEquipmentScreenState();
}

class _MyEquipmentScreenState extends State<MyEquipmentScreen> {
  @override
  void initState() {
    super.initState();
    _loadEquipment();
  }

  Future<void> _loadEquipment() async {
    final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);
    await equipmentProvider.loadMyEquipment();
  }

  String _buildMapUrl(DeviceLocation location) {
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

  Future<void> _openGoogleMaps(DeviceLocation location) async {
    final lat = location.latitude;
    final lng = location.longitude;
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
    final equipmentProvider = Provider.of<EquipmentProvider>(context);

    return ResponsiveNavigationLayout(
      title: 'My Equipment',
      items: const [
        AppNavigationItem(label: 'Dashboard', icon: Icons.dashboard, route: '/company/dashboard'),
        AppNavigationItem(label: 'Equipment', icon: Icons.agriculture, route: '/company/equipment'),
        AppNavigationItem(label: 'Requests', icon: Icons.list, route: '/company/requests'),
        AppNavigationItem(label: 'Profile', icon: Icons.person, route: '/company/profile'),
      ],
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () => context.go('/company/equipment/add'),
        ),
      ],
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            Container(
              color: Theme.of(context).colorScheme.surfaceVariant,
              child: TabBar(
                labelColor: Theme.of(context).colorScheme.onSurface,
                indicatorColor: Theme.of(context).colorScheme.primary,
                tabs: const [
                  Tab(text: 'Equipment'),
                  Tab(text: 'Location'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  RefreshIndicator(
                    onRefresh: _loadEquipment,
                    child: equipmentProvider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : equipmentProvider.equipment.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(16),
                                children: [
                                  const SizedBox(height: 80),
                                  const Icon(
                                    Icons.agriculture,
                                    size: 64,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'No equipment added yet',
                                    style: TextStyle(fontSize: 18),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  Center(
                                    child: ElevatedButton(
                                      onPressed: () => context.go('/company/equipment/add'),
                                      child: const Text('Add Your First Equipment'),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: equipmentProvider.equipment.length,
                                itemBuilder: (context, index) {
                                  final equipment = equipmentProvider.equipment[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: EquipmentCard(
                                      equipment: equipment,
                                      onTap: () => context.go('/company/equipment/${equipment.id}/edit'),
                                    ),
                                  );
                                },
                              ),
                  ),
                  RefreshIndicator(
                    onRefresh: _loadEquipment,
                    child: equipmentProvider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : equipmentProvider.equipment.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(16),
                                children: const [
                                  SizedBox(height: 80),
                                  Icon(
                                    Icons.location_on,
                                    size: 64,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'No equipment available to display locations.',
                                    style: TextStyle(fontSize: 18),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: equipmentProvider.equipment.length,
                                itemBuilder: (context, index) {
                                  final equipment = equipmentProvider.equipment[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Card(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              equipment.name,
                                              style: Theme.of(context).textTheme.titleMedium,
                                            ),
                                            const SizedBox(height: 8),
                                            Text('Equipment ID: ${equipment.id ?? '-'}'),
                                            const SizedBox(height: 16),
                                            FutureBuilder(
                                              future: equipment.id != null
                                                  ? DeviceLocationService().getLatestEquipmentLocation(equipment.id!)
                                                  : Future.value(null),
                                              builder: (context, snapshot) {
                                                if (snapshot.connectionState == ConnectionState.waiting) {
                                                  return const SizedBox(
                                                    height: 120,
                                                    child: Center(child: CircularProgressIndicator()),
                                                  );
                                                }

                                                if (snapshot.hasError) {
                                                  return Text('Failed to load location: ${snapshot.error}');
                                                }

                                                final deviceLocation = snapshot.data as DeviceLocation?;
                                                if (deviceLocation == null) {
                                                  return const Text(
                                                    'No GPS location received yet, or this equipment is not linked to a tracker.',
                                                  );
                                                }

                                                return Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text('Latitude: ${deviceLocation.latitude.toStringAsFixed(6)}'),
                                                    const SizedBox(height: 4),
                                                    Text('Longitude: ${deviceLocation.longitude.toStringAsFixed(6)}'),
                                                    const SizedBox(height: 12),
                                                    if (GoogleMapsConfig.apiKey.isNotEmpty)
                                                      ClipRRect(
                                                        borderRadius: BorderRadius.circular(12),
                                                        child: Image.network(
                                                          _buildMapUrl(deviceLocation),
                                                          width: double.infinity,
                                                          height: 180,
                                                          fit: BoxFit.cover,
                                                          errorBuilder: (context, error, stackTrace) => Container(
                                                            height: 180,
                                                            color: Colors.grey.shade200,
                                                            child: const Center(child: Icon(Icons.map_outlined, size: 48)),
                                                          ),
                                                        ),
                                                      )
                                                    else
                                                      Container(
                                                        height: 180,
                                                        decoration: BoxDecoration(
                                                          borderRadius: BorderRadius.circular(12),
                                                          color: Colors.grey.shade200,
                                                        ),
                                                        child: const Center(
                                                          child: Text(
                                                            'Add Google Maps API key in lib/config/google_maps_config.dart to display the map preview.',
                                                            textAlign: TextAlign.center,
                                                          ),
                                                        ),
                                                      ),
                                                    const SizedBox(height: 12),
                                                    SizedBox(
                                                      width: double.infinity,
                                                      child: ElevatedButton.icon(
                                                        onPressed: () => _openGoogleMaps(deviceLocation),
                                                        icon: const Icon(Icons.map),
                                                        label: const Text('Open in Google Maps'),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/company/equipment/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}