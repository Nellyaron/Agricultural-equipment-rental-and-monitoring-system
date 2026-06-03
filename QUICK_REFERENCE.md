# Supabase Quick Reference Card

## 🚀 Quick Start (First 5 Minutes)

```bash
# 1. Copy env template
cp .env.example .env

# 2. Edit .env with your Supabase credentials
# SUPABASE_URL=https://your-project.supabase.co
# SUPABASE_ANON_KEY=your-anon-key

# 3. Get dependencies
flutter pub get

# 4. Run app
flutter run
```

## 🔐 Authentication

### Sign Up
```dart
final user = await SupabaseService().signUp(
  email: 'farmer@example.com',
  password: 'password123',
  name: 'John Farmer',
  phone: '+1234567890',
  role: UserRole.farmer,
  location: 'Kansas',
);
```

### Sign In
```dart
final user = await SupabaseService().signIn(
  email: 'farmer@example.com',
  password: 'password123',
);
```

### Sign Out
```dart
await SupabaseService().signOut();
```

### Get Current User
```dart
final user = SupabaseService().currentUser;
final isAuthenticated = SupabaseService().isAuthenticated;
```

## 🏠 Equipment Management

### Get All Equipment
```dart
final equipment = await SupabaseEquipmentService().getAllEquipment();
```

### Search Equipment
```dart
// By type
final tractors = await service.searchEquipmentByType('tractor');

// By location
final localEquipment = await service.getEquipmentByLocation('Kansas');

// By company
final companyEquipment = await service.getEquipmentByCompany(companyId);
```

### Add Equipment
```dart
final newEquipment = await service.addEquipment(
  name: 'John Deere Tractor',
  type: 'tractor',
  description: '50 HP Diesel Tractor',
  pricePerAcre: 100.0,
  location: 'Kansas',
);
```

### Update Equipment
```dart
await service.updateEquipment(
  equipmentId,
  name: 'Updated Name',
  isAvailable: false,
  pricePerAcre: 120.0,
);
```

### Upload Equipment Image
```dart
final imageUrl = await service.uploadEquipmentImage(
  equipmentId,
  '/path/to/image.jpg',
  imageBytes,
);
```

### Delete Equipment
```dart
await service.deleteEquipment(equipmentId);
```

## 📅 Rental Management

### Create Rental
```dart
final rental = await SupabaseRentalService().createRental(
  equipmentId: 1,
  startDate: DateTime(2024, 5, 1),
  endDate: DateTime(2024, 5, 5),
  areaInAcres: 50.0,
  totalCost: 500.0,
  notes: 'Prepare field before arrival',
);
```

### Get Rentals
```dart
// Farmer's rentals
final rentals = await service.getFarmerRentals(farmerId);

// Company rental requests
final requests = await service.getCompanyRentalRequests(companyId);

// By status
final pending = await service.getRentalsByStatus('pending');
final active = await service.getRentalsByStatus('active');

// Rental history
final history = await service.getRentalHistory();
```

### Update Rental Status
```dart
// Status options: pending, approved, active, completed, cancelled
await service.updateRentalStatus(rentalId, 'approved');
await service.updatePaymentStatus(rentalId, 'completed');
```

### Cancel Rental
```dart
await service.cancelRental(rentalId);
```

## 💳 Payment Management

### Create Payment
```dart
final payment = await SupabasePaymentService().createPayment(
  rentalId: 1,
  amount: 500.0,
  paymentMethod: 'stripe',
  transactionId: 'txn_123456',
);
```

### Update Payment Status
```dart
// Status: pending, completed, failed, refunded
await service.updatePaymentStatus(paymentId, 'completed');
```

### Get Payments
```dart
// Get user's payments
final payments = await service.getUserPayments(userId);

// Get specific payment
final payment = await service.getPaymentByRentalId(rentalId);

// Get statistics
final stats = await service.getPaymentStatistics(userId);
// Returns: total_amount, pending_amount, completed_count, pending_count
```

## 🎯 Using Riverpod Providers

### In Widgets
```dart
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch provider
    final equipmentAsync = ref.watch(allEquipmentProvider);
    
    return equipmentAsync.when(
      data: (equipment) => ListView(...),
      loading: () => CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
    );
  }
}
```

### Available Providers
```dart
// Auth
ref.watch(currentUserProvider);
ref.watch(isAuthenticatedProvider);

// Equipment
ref.watch(allEquipmentProvider);
ref.watch(equipmentByTypeProvider('tractor'));
ref.watch(equipmentByLocationProvider('Kansas'));
ref.watch(companyEquipmentProvider(companyId));

// Rentals
ref.watch(farmerRentalsProvider(farmerId));
ref.watch(companyRentalRequestsProvider(companyId));
ref.watch(rentalsByStatusProvider('pending'));

// Payments
ref.watch(userPaymentsProvider(userId));
ref.watch(paymentStatisticsProvider(userId));
```

### Refresh Data
```dart
// Refresh a provider
ref.refresh(allEquipmentProvider);
ref.refresh(farmerRentalsProvider(farmerId));
```

## 🔍 Useful SQL Queries

### Check RLS Policies
```sql
SELECT * FROM pg_policies WHERE schemaname = 'public';
```

### Get Equipment with Rental History
```sql
SELECT e.*, COUNT(r.id) as total_rentals, 
  AVG(EXTRACT(EPOCH FROM (r.end_date - r.start_date))/86400) as avg_rental_days
FROM equipment e
LEFT JOIN rentals r ON e.id = r.equipment_id
GROUP BY e.id;
```

### Get User Revenue
```sql
SELECT SUM(total_cost) as total_revenue
FROM rentals
WHERE status = 'completed' AND 
  equipment_id IN (SELECT id FROM equipment WHERE company_id = $1);
```

### Find Active Rentals
```sql
SELECT * FROM rentals
WHERE status IN ('approved', 'active')
AND start_date <= NOW() AND end_date >= NOW();
```

## 🐛 Debugging Tips

### Enable Logging
```dart
// Add to service calls
developer.log('Action: $description', name: 'supabase');
```

### Check Authentication Status
```dart
final session = SupabaseService().client.auth.currentSession;
print('Auth ID: ${session?.user.id}');
print('Email: ${session?.user.email}');
```

### View RLS Errors
In Supabase Dashboard → Logs → PostgreSQL
Look for "Row level security violates"

### Test Queries Locally
In Supabase Dashboard → SQL Editor
Run queries before using in code

## 📱 Common UI Patterns

### Loading State
```dart
if (data.isLoading) return CircularProgressIndicator();
if (data.hasError) return ErrorWidget(error: data.error);
if (data.isEmpty) return EmptyStateWidget();
```

### Infinite Scroll
```dart
// Pagination with limit and offset
final response = await client
    .from('equipment')
    .select()
    .range(offset, offset + 10);
```

### Search with Debounce
```dart
import 'package:debounce/debounce.dart';

_searchDebounce = debounce(
  Duration(milliseconds: 500),
  () async {
    final results = await service.searchEquipmentByType(query);
  },
);
```

## 🚨 Error Handling

```dart
try {
  final user = await SupabaseService().signIn(
    email: email,
    password: password,
  );
} on AuthException catch (e) {
  // Authentication error
  print('Auth error: ${e.message}');
} on PostgrestException catch (e) {
  // Database error
  print('DB error: ${e.message}');
} catch (e) {
  // Unknown error
  print('Error: $e');
}
```

## 🔒 Security Checklist

- [ ] Never hardcode credentials
- [ ] Use `.env` for local development
- [ ] Use GitHub Secrets for CI/CD
- [ ] Check RLS policies regularly
- [ ] Verify user authentication before operations
- [ ] Use HTTPS for all connections
- [ ] Validate input on client AND server
- [ ] Sanitize user input
- [ ] Use rate limiting
- [ ] Enable 2FA on Supabase account

## 📊 Performance Tips

1. **Select only needed columns**
   ```dart
   .select('id, name, price_per_acre')
   ```

2. **Use indexes** (✅ already done in schema)

3. **Limit query results**
   ```dart
   .limit(10)
   .offset(offset)
   ```

4. **Cache with Riverpod** (automatic)

5. **Batch operations**
   ```dart
   await client.from('table').insert([item1, item2, item3]);
   ```

## 🆘 Getting Help

```
Documentation: SUPABASE_SETUP.md
Migration Help: MIGRATION_GUIDE.md
Architecture: ARCHITECTURE.md
Workflow: TEAM_WORKFLOW.md
Examples: lib/SUPABASE_MAIN_EXAMPLE.md
```

Supabase Resources:
- Docs: https://supabase.com/docs
- Discord: https://discord.supabase.com
- GitHub: https://github.com/supabase/supabase

## 📝 Common Commands

```bash
# Install packages
flutter pub get

# Run app
flutter run

# Run tests
flutter test

# Format code
dart format lib/

# Analyze code
flutter analyze

# Build APK
flutter build apk --release

# Build iOS
flutter build ios --release
```

## 🎓 Learning Path

1. **Day 1**: Read SUPABASE_SETUP.md
2. **Day 2**: Update main.dart with Supabase initialization
3. **Day 3**: Migrate LoginScreen to use SupabaseService
4. **Day 4**: Migrate EquipmentListScreen to use SupabaseEquipmentService
5. **Day 5**: Migrate RentalScreen to use SupabaseRentalService
6. **Day 6**: Test everything thoroughly
7. **Day 7**: Deploy to production

---

**Pro Tip**: Bookmark this page and keep it open while developing! 📌
