import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Welcome ${user['name']}'),
            if (user['role'] == 'owner')
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/add_equipment', arguments: user),
                child: const Text('Add Equipment'),
              ),
            if (user['role'] == 'farmer')
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/equipment_list', arguments: user),
                child: const Text('View Equipment'),
              ),
          ],
        ),
      ),
    );
  }
}