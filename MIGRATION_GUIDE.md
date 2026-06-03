# Migration Checklist: From REST API to Supabase

This document guides you through migrating existing services to Supabase.

## Overview

The migration involves:
1. ✅ Database schema creation (DONE)
2. ✅ Supabase service creation (DONE)
3. ✅ Equipment service integration (DONE)
4. ✅ Rental service integration (DONE)
5. ✅ Payment service integration (DONE)
6. ⏳ Updating screens to use new services
7. ⏳ Testing
8. ⏳ Deployment

## Files Created

### Configuration
- `lib/config/supabase_config.dart` - Supabase credentials

### Services
- `lib/services/supabase_service.dart` - Authentication & user management
- `lib/services/supabase_equipment_service.dart` - Equipment CRUD operations
- `lib/services/supabase_rental_service.dart` - Rental management
- `lib/services/supabase_payment_service.dart` - Payment operations

### Providers
- `lib/providers/supabase_provider.dart` - Riverpod providers for Supabase services

### Documentation
- `SUPABASE_SETUP.md` - Complete setup guide
- `lib/SUPABASE_MAIN_EXAMPLE.md` - main.dart integration example
- `.env.example` - Environment variables template

### Database
- `supabase/migrations/001_initial_schema.sql` - Database schema

## Step-by-Step Integration

### 1. Update pubspec.yaml Dependencies
```bash
flutter pub get
```

### 2. Update main.dart
Add Supabase initialization:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  runApp(const ProviderScope(child: MyApp()));
}
```

### 3. Update Auth Services
Replace existing auth service with Supabase:

**OLD** (lib/services/auth_service.dart):
```dart
// Uses REST API at http://127.0.0.1:8000/api
```

**NEW** (Use SupabaseService):
```dart
final supabaseService = SupabaseService();
final user = await supabaseService.signIn(
  email: 'user@example.com',
  password: 'password',
);
```

### 4. Update Equipment Services
Replace equipment service with Supabase:

**OLD** (lib/services/equipment_service.dart):
```dart
// Uses REST API
```

**NEW** (Use SupabaseEquipmentService):
```dart
final equipmentService = SupabaseEquipmentService();
final equipment = await equipmentService.getAllEquipment();
```

### 5. Update Rental Services
Replace rental service with Supabase:

**OLD** (lib/services/rental_service.dart):
```dart
// Uses REST API
```

**NEW** (Use SupabaseRentalService):
```dart
final rentalService = SupabaseRentalService();
final rentals = await rentalService.getFarmerRentals(farmerId);
```

### 6. Update Payment Services
Replace payment service with Supabase:

**OLD** (lib/services/payment_service.dart):
```dart
// Uses REST API
```

**NEW** (Use SupabasePaymentService):
```dart
final paymentService = SupabasePaymentService();
final payment = await paymentService.createPayment(
  rentalId: 1,
  amount: 500.0,
);
```

## Screen Migration Examples

### Login Screen

**Before:**
```dart
class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  Future<void> login() async {
    final response = await AuthService().login(email, password);
    // Handle response
  }
}
```

**After:**
```dart
class LoginScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        try {
          final user = await SupabaseService().signIn(
            email: emailController.text,
            password: passwordController.text,
          );
          ref.read(currentUserProvider.notifier).state = user;
          // Navigate to home
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      },
      child: const Text('Login'),
    );
  }
}
```

### Equipment Listing Screen

**Before:**
```dart
class EquipmentListingScreen extends StatefulWidget {
  @override
  State<EquipmentListingScreen> createState() => _EquipmentListingScreenState();
}

class _EquipmentListingScreenState extends State<EquipmentListingScreen> {
  Future<void> loadEquipment() async {
    final equipment = await EquipmentService().getAll();
    setState(() => this.equipment = equipment);
  }
}
```

**After:**
```dart
class EquipmentListingScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final equipmentAsync = ref.watch(allEquipmentProvider);
    
    return equipmentAsync.when(
      data: (equipment) => ListView.builder(
        itemCount: equipment.length,
        itemBuilder: (context, index) => EquipmentCard(
          equipment: equipment[index],
        ),
      ),
      loading: () => const CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
    );
  }
}
```

### Rental Management Screen

**Before:**
```dart
class RentalRequestsScreen extends StatefulWidget {
  @override
  State<RentalRequestsScreen> createState() => _RentalRequestsScreenState();
}

class _RentalRequestsScreenState extends State<RentalRequestsScreen> {
  Future<void> approveRental(int id) async {
    await RentalService().updateStatus(id, 'approved');
    loadRentals();
  }
}
```

**After:**
```dart
class RentalRequestsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final rentalsAsync = ref.watch(
      companyRentalRequestsProvider(currentUser!.id.toString()),
    );
    
    return rentalsAsync.when(
      data: (rentals) => ListView.builder(
        itemCount: rentals.length,
        itemBuilder: (context, index) => RentalCard(
          rental: rentals[index],
          onApprove: () async {
            await SupabaseRentalService().updateRentalStatus(
              rentals[index].id!,
              'approved',
            );
            // Refresh
            ref.refresh(companyRentalRequestsProvider(currentUser.id.toString()));
          },
        ),
      ),
      loading: () => const CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
    );
  }
}
```

## Real-Time Subscriptions (Optional)

Supabase supports real-time updates using PostgreSQL's replication:

```dart
// Listen for changes to rentals
final supabaseClient = SupabaseService().client;

final subscription = supabaseClient
    .from('rentals')
    .on(RealtimeListenTypes.postgresChanges, ChannelFilter(
      event: '*',
      schema: 'public',
      table: 'rentals',
    ).toFilter(), (payload, [ref]) {
      print('Rental updated: ${payload.newRecord}');
      // Update UI
    })
    .subscribe();

// Cleanup
supabaseClient.removeSubscription(subscription);
```

## Testing

### Unit Tests

```dart
test('Sign in with valid credentials', () async {
  final service = SupabaseService();
  
  final user = await service.signIn(
    email: 'test@example.com',
    password: 'password123',
  );
  
  expect(user.email, 'test@example.com');
  expect(user.role, UserRole.farmer);
});
```

### Integration Tests

```dart
testWidgets('Login screen navigates to home', (WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  
  await tester.enterText(find.byType(TextField).first, 'test@example.com');
  await tester.enterText(find.byType(TextField).last, 'password123');
  
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();
  
  expect(find.byType(HomeScreen), findsOneWidget);
});
```

## Common Issues and Solutions

### Issue: "Invalid RLS Policy"
**Solution**: Check that you're authenticated before accessing tables
```dart
if (!SupabaseService().isAuthenticated) {
  // Show login screen
  return;
}
```

### Issue: "Storage bucket not found"
**Solution**: Ensure bucket is created in Supabase Dashboard > Storage
```bash
# Create via SQL
insert into storage.buckets (id, name, public) values ('equipment-images', 'equipment-images', true);
```

### Issue: "UUID invalid"
**Solution**: User ID from Supabase Auth is already UUID format
```dart
// Don't convert UUID to int
final userId = supabaseClient.auth.currentUser?.id; // Returns UUID string
```

### Issue: "Cross-origin request blocked"
**Solution**: Configure CORS in Supabase settings or use proper headers

## Performance Optimization

1. **Use Indexes**: ✅ Already added in schema
2. **Pagination**: Implement for large datasets
```dart
final response = await client
    .from('equipment')
    .select()
    .limit(10)
    .offset(offset);
```

3. **Caching**: Use flutter_riverpod with caching
```dart
final equipmentProvider = FutureProvider.autoDispose<List>((ref) async {
  return SupabaseEquipmentService().getAllEquipment();
});
```

4. **Selective Fields**: Only fetch needed columns
```dart
final response = await client
    .from('equipment')
    .select('id, name, price_per_acre')
    .limit(10);
```

## Next Steps

1. **Update main.dart** with Supabase initialization
2. **Migrate screens** one by one (start with auth)
3. **Test thoroughly** on both Android and iOS
4. **Configure production** environment variables
5. **Set up backup** and disaster recovery
6. **Monitor logs** and performance
7. **Plan scaling** strategy

## Rollback Plan

If issues arise:

1. Keep old REST API services available
2. Use feature flags to switch between backends
3. Maintain database backups
4. Have staging environment for testing

## Support

- Check Supabase logs: Dashboard > Logs
- View PostgreSQL errors: Logs > Database
- Monitor API usage: Reports > API Usage
- Contact Supabase support for issues
