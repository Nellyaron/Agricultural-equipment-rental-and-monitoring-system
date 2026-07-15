import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'models/user_model.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/equipment_provider.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_farmer_screen.dart';
import 'screens/auth/register_company_screen.dart';
import 'screens/farmer/farmer_home_screen.dart';
import 'screens/farmer/equipment_listing_screen.dart';
import 'screens/farmer/equipment_detail_screen.dart';
import 'screens/farmer/booking_screen.dart';
import 'screens/farmer/booking_success_screen.dart';
import 'screens/farmer/my_rentals_screen.dart';
import 'screens/farmer/rental_detail_screen.dart';
import 'screens/farmer/profile_screen.dart';
import 'screens/company/company_dashboard_screen.dart';
import 'screens/company/my_equipment_screen.dart';
import 'screens/company/add_equipment_screen.dart';
import 'screens/company/edit_equipment_screen.dart';
import 'screens/company/rental_requests_screen.dart';
import 'screens/company/earnings_screen.dart';
import 'screens/company/profile_screen.dart';
import 'screens/shared/equipment_location_screen.dart';
import 'screens/shared/notifications_screen.dart';
import 'screens/shared/settings_screen.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.dumpErrorToConsole(details);
      // ignore: avoid_print
      print('FlutterError caught: ${details.exceptionAsString()}');
      // ignore: avoid_print
      print(details.stack);
    };

    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );

    ErrorWidget.builder = (FlutterErrorDetails details) {
      final stack = details.stack?.toString() ?? 'No stack trace available';
      final message = details.exceptionAsString();
      return Material(
        color: Colors.red.shade700,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  stack,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      );
    };

    runApp(const MyApp());
  }, (error, stackTrace) {
    // ignore: avoid_print
    print('Uncaught app error: $error');
    // ignore: avoid_print
    print(stackTrace);
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => EquipmentProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Agricultural Equipment Rental',
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2E7D32), // Green
                secondary: const Color(0xFFFFB300), // Amber
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            locale: localeProvider.locale,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register/farmer',
      builder: (context, state) => const RegisterFarmerScreen(),
    ),
    GoRoute(
      path: '/register/company',
      builder: (context, state) => const RegisterCompanyScreen(),
    ),
    // Farmer routes
    GoRoute(
      path: '/farmer/home',
      builder: (context, state) => const FarmerHomeScreen(),
    ),
    GoRoute(
      path: '/farmer/equipment',
      builder: (context, state) => const EquipmentListingScreen(),
    ),
    GoRoute(
      path: '/farmer/equipment/:id',
      builder: (context, state) => EquipmentDetailScreen(
        equipmentId: int.parse(state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/farmer/booking/success',
      builder: (context, state) {
        final args = state.extra as BookingConfirmationArguments;
        return BookingSuccessScreen(arguments: args);
      },
    ),
    GoRoute(
      path: '/farmer/booking/:equipmentId',
      builder: (context, state) => BookingScreen(
        equipmentId: int.parse(state.pathParameters['equipmentId']!),
      ),
    ),
    GoRoute(
      path: '/farmer/rentals',
      builder: (context, state) => const MyRentalsScreen(),
    ),
    GoRoute(
      path: '/farmer/rentals/:id',
      builder: (context, state) => RentalDetailScreen(
        rentalId: int.parse(state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/farmer/profile',
      builder: (context, state) => const FarmerProfileScreen(),
    ),
    // Company routes
    GoRoute(
      path: '/company/dashboard',
      builder: (context, state) => const CompanyDashboardScreen(),
    ),
    GoRoute(
      path: '/company/equipment',
      builder: (context, state) => const MyEquipmentScreen(),
    ),
    GoRoute(
      path: '/company/equipment/add',
      builder: (context, state) => const AddEquipmentScreen(),
    ),
    GoRoute(
      path: '/company/equipment/:id/edit',
      builder: (context, state) => EditEquipmentScreen(
        equipmentId: int.parse(state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/company/requests',
      builder: (context, state) => const RentalRequestsScreen(),
    ),
    GoRoute(
      path: '/company/earnings',
      builder: (context, state) => const EarningsScreen(),
    ),
    GoRoute(
      path: '/company/profile',
      builder: (context, state) => const CompanyProfileScreen(),
    ),
    GoRoute(
      path: '/equipment/:id/location',
      builder: (context, state) {
        final equipmentId = int.parse(state.pathParameters['id']!);
        final equipmentName = state.uri.queryParameters['name'] ?? 'Equipment Location';
        return EquipmentLocationScreen(
          equipmentId: equipmentId,
          equipmentName: equipmentName,
        );
      },
    ),
    // Shared routes
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
  redirect: (context, state) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isLoggedIn = authProvider.isLoggedIn;
    final user = authProvider.user;

    // If not logged in and not on auth routes, redirect to splash
    if (!isLoggedIn && !state.matchedLocation.startsWith('/splash') &&
        !state.matchedLocation.startsWith('/login') &&
        !state.matchedLocation.startsWith('/register')) {
      return '/splash';
    }

    // If logged in and on auth routes, redirect to appropriate home
    if (isLoggedIn && (state.matchedLocation == '/splash' ||
        state.matchedLocation == '/login' ||
        state.matchedLocation.startsWith('/register'))) {
      if (user?.role == UserRole.farmer) {
        return '/farmer/home';
      } else {
        return '/company/dashboard';
      }
    }

    return null;
  },
);