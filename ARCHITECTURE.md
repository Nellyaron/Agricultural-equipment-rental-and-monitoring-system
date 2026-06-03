# Supabase Architecture for Tracktor App

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         Flutter App (Frontend)              │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │                    UI Layer (Screens)                │  │
│  │  - LoginScreen, EquipmentListScreen, RentalScreen   │  │
│  └──────────┬───────────────────────────────────────────┘  │
│             │                                               │
│  ┌──────────▼───────────────────────────────────────────┐  │
│  │           Provider Layer (Riverpod)                 │  │
│  │  - allEquipmentProvider, farmerRentalsProvider      │  │
│  └──────────┬───────────────────────────────────────────┘  │
│             │                                               │
│  ┌──────────▼───────────────────────────────────────────┐  │
│  │           Service Layer (Business Logic)            │  │
│  │  - SupabaseService                                  │  │
│  │  - SupabaseEquipmentService                         │  │
│  │  - SupabaseRentalService                            │  │
│  │  - SupabasePaymentService                           │  │
│  └──────────┬───────────────────────────────────────────┘  │
│             │                                               │
└─────────────┼───────────────────────────────────────────────┘
              │
              │ HTTPS REST API
              │
┌─────────────▼───────────────────────────────────────────────┐
│                    Supabase Backend                         │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              Supabase Authentication                 │  │
│  │  - Email/Password auth                              │  │
│  │  - JWT Token management                             │  │
│  │  - Session management                               │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │          PostgreSQL Database                        │  │
│  │  ┌─────────────┐                                   │  │
│  │  │   users     │                                   │  │
│  │  ├─────────────┤                                   │  │
│  │  │ equipment   │                                   │  │
│  │  ├─────────────┤                                   │  │
│  │  │  rentals    │                                   │  │
│  │  ├─────────────┤                                   │  │
│  │  │  payments   │                                   │  │
│  │  ├─────────────┤                                   │  │
│  │  │  reviews    │                                   │  │
│  │  └─────────────┘                                   │  │
│  │                                                     │  │
│  │  Row Level Security (RLS) enabled on all tables   │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │           Supabase Storage (CDN)                    │  │
│  │  - equipment-images bucket (public)                 │  │
│  │  - Profile pictures (optional)                      │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │        Supabase Real-time (Subscriptions)           │  │
│  │  - Live rental status updates                       │  │
│  │  - Equipment availability changes                   │  │
│  └──────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────┘
```

## Data Flow Diagram

### Example: Creating a Rental

```
1. User Input
   Farmer fills rental form and taps "Create Rental"
   │
2. Service Layer
   ┌─────────────────────────────────────┐
   │ SupabaseRentalService.createRental()│
   │ - Validates input                   │
   │ - Gets current user ID              │
   │ - Prepares rental data              │
   └────────────┬────────────────────────┘
   │
3. API Call
   ┌─────────────────────────────────────┐
   │ supabaseClient.from('rentals').insert()
   │ - Sends to Supabase REST API        │
   │ - Includes JWT token                │
   │ - HTTPS encrypted                   │
   └────────────┬────────────────────────┘
   │
4. Backend Processing
   ┌─────────────────────────────────────┐
   │ Supabase Server                     │
   │ - Verifies JWT token                │
   │ - Checks RLS policies               │
   │ - Validates constraints             │
   │ - Inserts into rentals table        │
   │ - Returns created rental            │
   └────────────┬────────────────────────┘
   │
5. Client Update
   ┌─────────────────────────────────────┐
   │ Service Layer                       │
   │ - Parses response                   │
   │ - Creates Rental object             │
   │ - Returns to Provider               │
   └────────────┬────────────────────────┘
   │
6. UI Update
   ┌─────────────────────────────────────┐
   │ Riverpod Provider                   │
   │ - Updates state                     │
   │ - Notifies listeners                │
   │ - Widgets rebuild                   │
   └────────────┬────────────────────────┘
   │
7. User Feedback
   ┌─────────────────────────────────────┐
   │ Screen Display                      │
   │ - Shows success message             │
   │ - Navigates to next screen          │
   └─────────────────────────────────────┘
```

## Authentication Flow

```
┌─────────────────────────────────────────────────────────────┐
│                    Login/Sign Up Process                    │
└─────────────────────────────────────────────────────────────┘

1. User Registration
   
   User Input
   └──────────────────────┬─────────────────────┘
                         │
   Email + Password + Role (Farmer/Company)
                         │
                         ▼
   ┌─────────────────────────────────────┐
   │ SupabaseService.signUp()            │
   └─────────────────────┬───────────────┘
                         │
                         ▼
   ┌─────────────────────────────────────┐
   │ supabaseClient.auth.signUp()        │
   │ - Creates auth user                 │
   │ - Generates JWT token               │
   └─────────────────────┬───────────────┘
                         │
                         ▼
   ┌─────────────────────────────────────┐
   │ Insert into users table             │
   │ - Stores user profile               │
   │ - Links to auth user ID             │
   └─────────────────────┬───────────────┘
                         │
                         ▼
   ┌─────────────────────────────────────┐
   │ Return User object to UI            │
   │ - Update current user state         │
   │ - Navigate to home screen           │
   └─────────────────────────────────────┘

2. User Login

   Email + Password
                         │
                         ▼
   ┌─────────────────────────────────────┐
   │ SupabaseService.signIn()            │
   └─────────────────────┬───────────────┘
                         │
                         ▼
   ┌─────────────────────────────────────┐
   │ supabaseClient.auth.signInWithPassword()
   │ - Verifies credentials              │
   │ - Creates JWT token                 │
   │ - Stores session locally            │
   └─────────────────────┬───────────────┘
                         │
                         ▼
   ┌─────────────────────────────────────┐
   │ Fetch user profile from users table │
   │ - Uses auth user ID                 │
   │ - Gets role, location, etc          │
   └─────────────────────┬───────────────┘
                         │
                         ▼
   ┌─────────────────────────────────────┐
   │ Return User object to UI            │
   └─────────────────────────────────────┘

3. Session Management

   ┌─────────────────────────────────────┐
   │ Automatic Token Refresh             │
   │ - JWT expires in 1 hour             │
   │ - Supabase auto-refreshes           │
   │ - No action needed by user          │
   └─────────────────────────────────────┘

4. Logout

   ┌─────────────────────────────────────┐
   │ SupabaseService.signOut()           │
   └─────────────────────┬───────────────┘
                         │
                         ▼
   ┌─────────────────────────────────────┐
   │ supabaseClient.auth.signOut()       │
   │ - Clears session locally            │
   │ - Invalidates JWT token             │
   │ - Clears stored credentials         │
   └─────────────────────┬───────────────┘
                         │
                         ▼
   ┌─────────────────────────────────────┐
   │ Navigate to login screen            │
   └─────────────────────────────────────┘
```

## Row Level Security (RLS) Policy Flow

```
┌─────────────────────────────────────────────────────────────┐
│             User Attempts to Query Equipment                │
└─────────────────────────────────────────────────────────────┘
                         │
                         ▼
            ┌────────────────────────────┐
            │  Check RLS Policy:         │
            │  "Anyone can view          │
            │   available equipment"     │
            └────────────┬───────────────┘
                         │
            ┌────────────▼───────────────┐
            │  Farmer = ✅ ALLOWED       │
            │  Company = ✅ ALLOWED      │
            │  Public = ✅ ALLOWED       │
            └───────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│          Company Attempts to Edit Their Equipment           │
└─────────────────────────────────────────────────────────────┘
                         │
                         ▼
            ┌────────────────────────────┐
            │  Check RLS Policy:         │
            │  "Companies can update     │
            │   their own equipment"     │
            └────────────┬───────────────┘
                         │
            ┌────────────▼───────────────────────────────┐
            │  Is auth.uid() == company_id?              │
            │  Company A edits Company A equipment      │
            │  ✅ ALLOWED                                │
            │                                             │
            │  Company A edits Company B equipment      │
            │  ❌ DENIED                                 │
            │                                             │
            │  Farmer edits any equipment               │
            │  ❌ DENIED                                 │
            └──────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│          Farmer Attempts to Create a Rental                 │
└─────────────────────────────────────────────────────────────┘
                         │
                         ▼
            ┌────────────────────────────┐
            │  Check RLS Policy:         │
            │  "Farmers can create       │
            │   rentals with their ID"   │
            └────────────┬───────────────┘
                         │
            ┌────────────▼───────────────┐
            │  Is auth.uid() == farmer_id?
            │  ✅ YES → ALLOWED          │
            │  ❌ NO → DENIED            │
            └───────────────────────────┘
```

## File Organization

```
tracktor_app/
│
├── lib/
│   ├── main.dart (needs Supabase initialization)
│   │
│   ├── config/
│   │   ├── api_config.dart (existing)
│   │   └── supabase_config.dart ⭐ (new)
│   │
│   ├── models/
│   │   ├── user_model.dart (existing)
│   │   ├── equipment_model.dart (existing)
│   │   ├── rental_model.dart (existing)
│   │   └── payment_model.dart (existing)
│   │
│   ├── services/
│   │   ├── auth_service.dart (existing - consider refactoring)
│   │   ├── equipment_service.dart (existing - consider refactoring)
│   │   ├── rental_service.dart (existing - consider refactoring)
│   │   ├── payment_service.dart (existing - consider refactoring)
│   │   │
│   │   ├── supabase_service.dart ⭐ (new)
│   │   ├── supabase_equipment_service.dart ⭐ (new)
│   │   ├── supabase_rental_service.dart ⭐ (new)
│   │   └── supabase_payment_service.dart ⭐ (new)
│   │
│   ├── providers/
│   │   ├── auth_provider.dart (existing)
│   │   ├── equipment_provider.dart (existing)
│   │   └── supabase_provider.dart ⭐ (new)
│   │
│   ├── screens/
│   │   ├── login_screen.dart (needs updating)
│   │   ├── home_screen.dart (needs updating)
│   │   ├── ...
│   │
│   └── widgets/
│       ├── custom_button.dart
│       └── ...
│
├── supabase/ ⭐ (new directory)
│   └── migrations/
│       ├── 001_initial_schema.sql ⭐ (new)
│       └── useful_queries.sql ⭐ (new)
│
├── test/
│   ├── widget_test.dart
│   └── services/
│       └── supabase_service_test.dart ⭐ (new)
│
├── pubspec.yaml (updated with Supabase dependencies)
│
├── .env.example ⭐ (new - don't commit actual .env)
├── .gitignore (needs updating)
│
├── SUPABASE_SETUP.md ⭐ (new)
├── SUPABASE_BACKEND_SUMMARY.md ⭐ (new)
├── MIGRATION_GUIDE.md ⭐ (new)
├── TEAM_WORKFLOW.md ⭐ (new)
├── lib/SUPABASE_MAIN_EXAMPLE.md ⭐ (new)
│
└── README.md (consider updating with Supabase info)
```

## Integration Points with Existing Code

### Model Updates (Optional)
The models might need small updates to support Supabase auth IDs:

```dart
// User Model - UUID support
class User {
  final String? id;  // Change from int? to String? for UUID
  final String email;
  // ... rest of model
}

// Equipment Model - UUID support
class Equipment {
  final String companyId;  // Change from int to String for UUID
  // ... rest of model
}

// Rental Model - UUID support
class Rental {
  final String farmerId;   // Change from int to String for UUID
  // ... rest of model
}
```

### API Config (Optional Update)
```dart
// lib/config/api_config.dart
class ApiConfig {
  // Keep for compatibility
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  
  // Supabase config is now separate
  // See supabase_config.dart
}
```

## Performance Considerations

1. **Indexes**: ✅ Already created in schema
2. **Query Optimization**: Use `.select()` to fetch only needed columns
3. **Pagination**: Implement for large datasets
4. **Caching**: Riverpod handles automatic caching
5. **Real-time**: Use subscriptions for critical data

## Scaling Strategy

```
Small Scale (0-1000 users)
├─ Single Supabase project
├─ Shared database
└─ Basic backups

Medium Scale (1000-10000 users)
├─ Separate dev/prod projects
├─ Read replicas for analytics
├─ Automated backups
└─ Performance monitoring

Large Scale (10000+ users)
├─ Multiple regions
├─ Connection pooling
├─ CDN for images
├─ Cache layer (Redis)
└─ Advanced monitoring & alerts
```

---

This architecture provides a scalable, secure, and maintainable backend for the Tracktor App!
