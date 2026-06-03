# Supabase Backend Setup Guide

This project uses Supabase as the backend for authentication, database, and file storage.

## Initial Setup

### 1. Create a Supabase Account
1. Go to [https://supabase.com](https://supabase.com)
2. Click "Sign Up" and create a new account
3. Create a new project

### 2. Get Your Credentials
1. Once your project is created, go to **Settings** > **API**
2. Copy your:
   - **Project URL** (SUPABASE_URL)
   - **anon public key** (SUPABASE_ANON_KEY)

### 3. Update Configuration
1. Open `lib/config/supabase_config.dart`
2. Replace `your-project.supabase.co` with your Project URL
3. Replace `your-anon-key-here` with your anon key

```dart
class SupabaseConfig {
  static const String supabaseUrl = 'https://your-project.supabase.co';
  static const String supabaseAnonKey = 'your-anon-key-here';
}
```

### 4. Set Up Database Schema
1. In Supabase dashboard, go to **SQL Editor**
2. Click **New Query**
3. Copy and paste the contents of `supabase/migrations/001_initial_schema.sql`
4. Click **Run** to execute the schema

### 5. Configure Storage Buckets
1. Go to **Storage** in Supabase dashboard
2. Create a new bucket named `equipment-images`
3. Set it to **Public** for public access
4. Click **Create bucket**

### 6. Set Up Authentication
1. Go to **Authentication** > **Providers**
2. Enable **Email** provider
3. Configure email templates under **Email Templates** if needed

## Project Dependencies

Add Supabase to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  supabase_flutter: ^2.6.0
  flutter_riverpod: ^2.4.0
```

Install dependencies:
```bash
flutter pub get
```

## File Structure

```
lib/
├── config/
│   ├── api_config.dart
│   └── supabase_config.dart       # Supabase credentials
├── services/
│   ├── supabase_service.dart      # Authentication & user management
│   ├── supabase_equipment_service.dart  # Equipment operations
│   ├── supabase_rental_service.dart     # Rental management
│   └── supabase_payment_service.dart    # Payment operations
├── providers/
│   └── supabase_provider.dart     # Riverpod providers
└── models/
    ├── user_model.dart
    ├── equipment_model.dart
    ├── rental_model.dart
    └── payment_model.dart

supabase/
└── migrations/
    └── 001_initial_schema.sql    # Database schema
```

## Database Schema

### Users Table
- `id` (UUID) - Primary key from Supabase Auth
- `name` (Text) - User name
- `email` (Text) - Email address (unique)
- `phone` (Text) - Phone number
- `location` (Text) - User location
- `business_license_number` (Text) - For companies
- `role` (user_role enum) - 'farmer' or 'company'
- `created_at`, `updated_at` - Timestamps

### Equipment Table
- `id` (BigSerial) - Primary key
- `name`, `type`, `description` - Equipment details
- `image_url` (Text) - URL to equipment image
- `price_per_acre` (Decimal) - Hourly or daily rate
- `is_available` (Boolean) - Availability status
- `company_id` (UUID) - Reference to company user
- `location` (Text) - Equipment location
- `created_at`, `updated_at` - Timestamps

### Rentals Table
- `id` (BigSerial) - Primary key
- `farmer_id` (UUID) - Reference to farmer user
- `equipment_id` (BigSerial) - Reference to equipment
- `start_date`, `end_date` (Timestamp) - Rental period
- `area_in_acres` (Decimal) - Area to be covered
- `total_cost` (Decimal) - Total rental cost
- `status` (rental_status enum) - pending, approved, active, completed, cancelled
- `payment_status` (payment_status enum) - pending, completed, failed, refunded
- `notes` (Text) - Additional notes
- `created_at`, `updated_at` - Timestamps

### Payments Table
- `id` (BigSerial) - Primary key
- `rental_id` (BigSerial) - Reference to rental
- `amount` (Decimal) - Payment amount
- `status` (payment_status enum) - pending, completed, failed, refunded
- `payment_method` (Text) - Payment method used
- `transaction_id` (Text) - Transaction ID from payment gateway
- `paid_at` (Timestamp) - Payment completion time
- `created_at`, `updated_at` - Timestamps

### Reviews Table
- `id` (BigSerial) - Primary key
- `rental_id` (BigSerial) - Reference to rental
- `reviewer_id` (UUID) - Reference to reviewer
- `rating` (Integer) - 1-5 stars
- `comment` (Text) - Review comment
- `created_at`, `updated_at` - Timestamps

## Usage Examples

### Authentication

```dart
// Sign Up
final user = await supabaseService.signUp(
  email: 'farmer@example.com',
  password: 'password123',
  name: 'John Farmer',
  phone: '+1234567890',
  role: UserRole.farmer,
  location: 'Kansas',
);

// Sign In
final user = await supabaseService.signIn(
  email: 'farmer@example.com',
  password: 'password123',
);

// Sign Out
await supabaseService.signOut();
```

### Equipment Management

```dart
// Get all available equipment
final equipment = await equipmentService.getAllEquipment();

// Search by type
final tractors = await equipmentService.searchEquipmentByType('tractor');

// Get company's equipment
final companyEquipment = await equipmentService.getEquipmentByCompany(companyId);

// Add new equipment
final newEquipment = await equipmentService.addEquipment(
  name: 'Tractor XYZ',
  type: 'tractor',
  description: '50 HP Diesel Tractor',
  pricePerAcre: 100.0,
  location: 'Kansas',
);

// Upload image
final imageUrl = await equipmentService.uploadEquipmentImage(
  equipmentId,
  filePath,
  fileBytes,
);
```

### Rental Management

```dart
// Create rental
final rental = await rentalService.createRental(
  equipmentId: 1,
  startDate: DateTime(2024, 5, 1),
  endDate: DateTime(2024, 5, 5),
  areaInAcres: 50.0,
  totalCost: 500.0,
);

// Get farmer's rentals
final rentals = await rentalService.getFarmerRentals(farmerId);

// Update status
await rentalService.updateRentalStatus(rentalId, 'approved');

// Cancel rental
await rentalService.cancelRental(rentalId);
```

### Payment Management

```dart
// Create payment
final payment = await paymentService.createPayment(
  rentalId: 1,
  amount: 500.0,
  paymentMethod: 'stripe',
  transactionId: 'txn_123456',
);

// Update payment status
await paymentService.updatePaymentStatus(paymentId, 'completed');

// Get payment statistics
final stats = await paymentService.getPaymentStatistics(userId);
```

## Row Level Security (RLS)

The schema includes RLS policies to ensure data security:

- **Users**: Can only view and update their own profile
- **Equipment**: Public read access, only companies can create/edit/delete their own
- **Rentals**: Users can only view their own rentals
- **Payments**: Users can only view and create their own payments
- **Reviews**: Public read, only after rental completion

## Integration with Flutter

### 1. Initialize Supabase in main.dart

```dart
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  runApp(const MyApp());
}
```

### 2. Use Riverpod Providers

```dart
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final equipmentAsync = ref.watch(allEquipmentProvider);
    
    return equipmentAsync.when(
      data: (equipment) => ListView(...),
      loading: () => CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
    );
  }
}
```

### 3. Handle Authentication

```dart
class LoginScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        final user = await SupabaseService().signIn(
          email: emailController.text,
          password: passwordController.text,
        );
        ref.read(currentUserProvider.notifier).state = user;
      },
      child: Text('Login'),
    );
  }
}
```

## Environment Variables (Optional)

For production, use environment variables instead of hardcoding credentials:

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
}
```

Create a `.env` file:
```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

## Troubleshooting

### Connection Issues
- Verify your Supabase URL and key are correct
- Check that your Flutter app has internet permissions
- Ensure Supabase project is active

### RLS Errors
- Make sure you're authenticated before accessing protected tables
- Check RLS policies in Supabase dashboard
- View logs: Auth > Logs

### Storage Issues
- Verify storage bucket exists and is public
- Check file permissions
- Ensure file size is within limits

## Next Steps

1. ✅ Update auth_service.dart to use Supabase
2. ✅ Update equipment_service.dart to use Supabase
3. ✅ Update rental_service.dart to use Supabase
4. ✅ Update payment_service.dart to use Supabase
5. Integrate payment gateway (Stripe/Razorpay)
6. Set up push notifications
7. Add real-time subscriptions for updates

## Security Best Practices

1. **Never commit credentials**: Add `supabase_config.dart` to `.gitignore`
2. **Use environment variables** for production
3. **Enable HTTPS** everywhere
4. **Rotate keys** periodically
5. **Use strong passwords** for authentication
6. **Enable 2FA** for Supabase account
7. **Monitor logs** regularly

## Support

- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Flutter SDK](https://supabase.com/docs/reference/dart)
- [Supabase Community](https://github.com/supabase/supabase)
