import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: ListView(
        children: [
          // Placeholder notifications
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('New rental request'),
            subtitle: const Text('You have a new rental request for your tractor'),
            trailing: const Text('2h ago'),
            onTap: () {
              // Navigate to request details
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.check_circle, color: Colors.green),
            title: const Text('Rental approved'),
            subtitle: const Text('Your rental request has been approved'),
            trailing: const Text('1d ago'),
            onTap: () {
              // Navigate to rental details
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.payment),
            title: const Text('Payment received'),
            subtitle: const Text('Payment of \$150 has been received'),
            trailing: const Text('2d ago'),
            onTap: () {
              // Navigate to payment details
            },
          ),
        ],
      ),
    );
  }
}