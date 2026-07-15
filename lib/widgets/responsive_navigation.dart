import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AppNavigationItem {
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final String route;

  const AppNavigationItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
    required this.route,
  });
}

class ResponsiveNavigationLayout extends StatelessWidget {
  final String title;
  final Widget body;
  final List<AppNavigationItem> items;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showDrawer;

  const ResponsiveNavigationLayout({
    super.key,
    required this.title,
    required this.body,
    required this.items,
    this.actions,
    this.floatingActionButton,
    this.showDrawer = true,
  });

  @override
  Widget build(BuildContext context) {
    final currentLocation = GoRouterState.of(context).matchedLocation;
    final selectedIndex = items.indexWhere((item) => currentLocation.startsWith(item.route));
    final isWideScreen = MediaQuery.of(context).size.width >= 840;

    final navigationBar = NavigationBar(
      selectedIndex: selectedIndex >= 0 ? selectedIndex : 0,
      onDestinationSelected: (index) => context.go(items[index].route),
      destinations: items
          .map((item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon ?? item.icon),
                label: item.label,
              ))
          .toList(),
    );

    final navigationRail = NavigationRail(
      selectedIndex: selectedIndex >= 0 ? selectedIndex : 0,
      onDestinationSelected: (index) => context.go(items[index].route),
      labelType: NavigationRailLabelType.all,
      destinations: items
          .map((item) => NavigationRailDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon ?? item.icon),
                label: Text(item.label),
              ))
          .toList(),
      trailing: Expanded(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () async {
                try {
                  await Provider.of<AuthProvider>(context, listen: false).logout();
                } catch (_) {}
                if (context.mounted) {
                  context.go('/splash');
                }
              },
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
      ),
      drawer: showDrawer && !isWideScreen
          ? Drawer(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 24),
                  ...items.map((item) => ListTile(
                        leading: Icon(item.icon),
                        title: Text(item.label),
                        selected: currentLocation.startsWith(item.route),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go(item.route);
                        },
                      )),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Logout'),
                    onTap: () async {
                      Navigator.of(context).pop();
                      try {
                        await Provider.of<AuthProvider>(context, listen: false).logout();
                      } catch (_) {}
                      context.go('/splash');
                    },
                  ),
                ],
              ),
            )
          : null,
      body: isWideScreen
          ? Row(
              children: [
                navigationRail,
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: isWideScreen ? null : navigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}
