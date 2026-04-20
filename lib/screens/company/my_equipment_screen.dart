import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/equipment_provider.dart';
import '../../widgets/equipment_card.dart';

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

  @override
  Widget build(BuildContext context) {
    final equipmentProvider = Provider.of<EquipmentProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Equipment'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/company/equipment/add'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadEquipment,
        child: equipmentProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : equipmentProvider.equipment.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.agriculture,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No equipment added yet',
                          style: TextStyle(fontSize: 18),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => context.go('/company/equipment/add'),
                          child: const Text('Add Your First Equipment'),
                        ),
                      ],
                    ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/company/equipment/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}