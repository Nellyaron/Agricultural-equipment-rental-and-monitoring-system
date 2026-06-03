# ✅ Supabase Backend - Setup Checklist

Print this page and check off as you complete each step!

---

## 📋 Pre-Setup (5 minutes)

- [ ] Read START_HERE.md completely
- [ ] Read SUPABASE_SETUP.md section 1-3
- [ ] Have this file open for reference
- [ ] Have phone/email ready for Supabase signup

---

## 🚀 Supabase Account Setup (10 minutes)

### Create Supabase Account
- [ ] Go to https://supabase.com
- [ ] Click "Sign Up"
- [ ] Create account with email
- [ ] Verify email
- [ ] Create new organization (or use default)

### Create Supabase Project
- [ ] Click "New Project"
- [ ] Name: `tracktor-app` (or your choice)
- [ ] Region: Select closest to your users
- [ ] Set database password (save it!)
- [ ] Click "Create New Project"
- [ ] Wait for project to initialize (~2 minutes)

### Get Your Credentials
- [ ] Go to Settings → API
- [ ] Copy **Project URL** 
  ```
  https://[project-id].supabase.co
  ```
- [ ] Copy **Anon Public Key**
  ```
  [long alphanumeric string]
  ```
- [ ] Save these somewhere safe (you'll need them)

---

## 💾 Database Setup (10 minutes)

### Create Database Schema
- [ ] In Supabase Dashboard, click "SQL Editor"
- [ ] Click "New Query"
- [ ] Open file: `supabase/migrations/001_initial_schema.sql`
- [ ] Copy **entire contents** (all 350+ lines)
- [ ] Paste into Supabase SQL Editor
- [ ] Click "Run" button
- [ ] Wait for green checkmark
- [ ] Verify success message

### Create Storage Bucket
- [ ] In Supabase Dashboard, click "Storage"
- [ ] Click "New Bucket"
- [ ] Name: `equipment-images`
- [ ] Select "Public" bucket
- [ ] Click "Create Bucket"
- [ ] Verify bucket appears in list

### Verify Database Tables
- [ ] Click "Table Editor"
- [ ] Verify these tables exist:
  - [ ] `users`
  - [ ] `equipment`
  - [ ] `rentals`
  - [ ] `payments`
  - [ ] `reviews`

---

## 📝 Code Configuration (5 minutes)

### Update Configuration File
- [ ] Open `lib/config/supabase_config.dart`
- [ ] Replace `supabaseUrl` with your Project URL
- [ ] Replace `supabaseAnonKey` with your Anon Key
- [ ] **Save file**
- [ ] Verify changes saved (⚠️ Important!)

Example:
```dart
class SupabaseConfig {
  static const String supabaseUrl = 'https://abcdef123.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI...';
}
```

### Update Dependencies
- [ ] Check `pubspec.yaml`
- [ ] Verify these exist:
  - [ ] `supabase_flutter: ^2.6.0`
  - [ ] `flutter_riverpod: ^2.4.0`
- [ ] Run `flutter pub get`
- [ ] Wait for dependencies to install

---

## 🎯 Update main.dart (5 minutes)

### Add Supabase Initialization
- [ ] Open `lib/main.dart`
- [ ] Add import:
  ```dart
  import 'services/supabase_service.dart';
  ```
- [ ] Add to `main()` function (before `runApp`):
  ```dart
  void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await SupabaseService.initialize();
    runApp(const ProviderScope(child: MyApp()));
  }
  ```
- [ ] Wrap app with `ProviderScope`:
  ```dart
  runApp(const ProviderScope(child: MyApp()));
  ```
- [ ] **Save file**

### Update MyApp Widget
- [ ] Add `import 'package:flutter_riverpod/flutter_riverpod.dart';`
- [ ] Change `MyApp` to `ConsumerWidget`:
  ```dart
  class MyApp extends ConsumerWidget {
    @override
    Widget build(BuildContext context, WidgetRef ref) {
      // your existing code
    }
  }
  ```
- [ ] **Save file**

---

## 🧪 First Test (5 minutes)

### Test Build
- [ ] Run `flutter clean`
- [ ] Run `flutter pub get`
- [ ] Build app: `flutter run`
- [ ] Wait for compilation (first time takes 2-3 minutes)
- [ ] **Verify app launches without errors**

### Test Supabase Connection
- [ ] Look at console output
- [ ] Should see: "Supabase initialized successfully"
- [ ] No error messages about credentials
- [ ] App runs without crashing

### If Errors Occur
- [ ] Check `lib/config/supabase_config.dart` values
- [ ] Verify URL format (no trailing slash)
- [ ] Verify Anon Key is complete
- [ ] Check internet connection
- [ ] Restart app: `flutter run`

---

## 🔐 Test Authentication (10 minutes)

### Create Test User in Supabase
- [ ] Go to Supabase Dashboard
- [ ] Click "Authentication"
- [ ] Click "Users"
- [ ] Click "Add User"
- [ ] Email: `test@tracktor.app`
- [ ] Password: `TestPassword123!`
- [ ] Click "Create User"
- [ ] Verify user appears in list

### Test Login Manually
- [ ] Open `lib/services/supabase_service.dart`
- [ ] Note the `signIn()` method
- [ ] In your code, add temporary test:
  ```dart
  // Temporarily test login
  await SupabaseService().signIn(
    email: 'test@tracktor.app',
    password: 'TestPassword123!',
  );
  ```
- [ ] Run app and check console
- [ ] Should see successful login
- [ ] Remove test code after verification

### Verify Database Entry
- [ ] Go to Supabase "Table Editor"
- [ ] Click `users` table
- [ ] Verify test user entry exists
- [ ] Check that name, email, phone stored correctly

---

## 📱 Migrate First Screen (10 minutes)

### Update LoginScreen
- [ ] Read [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md)
- [ ] Open `lib/screens/auth/login_screen.dart`
- [ ] Replace API calls with SupabaseService
- [ ] Example:
  ```dart
  try {
    final user = await SupabaseService().signIn(
      email: emailController.text,
      password: passwordController.text,
    );
    // Navigate to home screen
  } catch (e) {
    // Show error
  }
  ```
- [ ] Test login with test user
- [ ] Verify successful authentication
- [ ] Verify navigation to next screen

---

## 🧩 Migrate Equipment Screen (15 minutes)

### Update EquipmentListingScreen
- [ ] Open `lib/screens/farmer/equipment_listing_screen.dart`
- [ ] Convert to `ConsumerWidget`
- [ ] Replace with `SupabaseEquipmentService`
- [ ] Use `allEquipmentProvider` from Riverpod:
  ```dart
  final equipmentAsync = ref.watch(allEquipmentProvider);
  return equipmentAsync.when(
    data: (equipment) => ListView(...),
    loading: () => CircularProgressIndicator(),
    error: (err, _) => ErrorWidget(),
  );
  ```
- [ ] Test equipment display
- [ ] Verify filtering works
- [ ] Verify search works (if implemented)

---

## 🎫 Migrate Rental Screen (15 minutes)

### Update RentalBookingScreen
- [ ] Open rental booking screen
- [ ] Replace with `SupabaseRentalService`
- [ ] Test creating rental
- [ ] Verify rental appears in database
- [ ] Verify farmer can see their rentals
- [ ] Verify company sees rental requests

---

## 💳 Migrate Payment Screen (10 minutes)

### Update PaymentScreen
- [ ] Replace with `SupabasePaymentService`
- [ ] Test payment creation
- [ ] Test payment status updates
- [ ] Verify payment history displays correctly

---

## 🔍 Quality Assurance (30 minutes)

### Test All Features
- [ ] **Auth**: Signup, login, logout work
- [ ] **Equipment**: List, search, details work
- [ ] **Rentals**: Create, view, update status work
- [ ] **Payments**: Create, view status work
- [ ] **Profiles**: View and edit profiles work
- [ ] **Images**: Upload and display work

### Test on Multiple Screens
- [ ] Test on phone in portrait
- [ ] Test on phone in landscape
- [ ] Test on tablet (if available)
- [ ] Test on both Android and iOS (if possible)

### Test Error Handling
- [ ] Test without internet connection
- [ ] Test with invalid credentials
- [ ] Test with missing required fields
- [ ] Verify error messages display correctly

### Performance Testing
- [ ] Load equipment list (should be <2 seconds)
- [ ] Search equipment (should be instant)
- [ ] Scroll through long lists (should be smooth)
- [ ] Upload images (should complete in <5 seconds)

---

## 🚀 Deployment Prep (30 minutes)

### Code Cleanup
- [ ] Remove any hardcoded test data
- [ ] Remove debug print statements
- [ ] Remove unused imports
- [ ] Run `flutter analyze`
- [ ] Fix any warnings
- [ ] Run `dart format lib/`

### Security Check
- [ ] Verify credentials NOT in code
- [ ] Verify using environment variables
- [ ] Check `.gitignore` includes `.env`
- [ ] Check `.gitignore` includes config files
- [ ] Run `git status` to verify

### Final Testing
- [ ] Test complete user flow: signup → login → use app → logout
- [ ] Test as Farmer user
- [ ] Test as Company user
- [ ] Test rapid operations (no race conditions)
- [ ] Test with real Supabase data

### Documentation
- [ ] Update README with Supabase info
- [ ] Document any custom setup
- [ ] Share credentials with team (securely)
- [ ] Update team wiki/docs

---

## 🎉 Ready for Production!

### Final Checklist
- [ ] All features tested
- [ ] All screens migrated
- [ ] No errors in console
- [ ] Code is clean and formatted
- [ ] Documentation is complete
- [ ] Team is onboarded
- [ ] Backup created

### Go Live!
- [ ] Deploy to test servers
- [ ] Test in production environment
- [ ] Monitor for errors
- [ ] Celebrate! 🎊

---

## 📞 Troubleshooting Quick Reference

| Issue | Solution |
|-------|----------|
| "Supabase not initialized" | Check main.dart has `SupabaseService.initialize()` |
| "Invalid credentials" | Check supabase_config.dart has correct URL and key |
| "RLS policy error" | Ensure user is authenticated |
| "Table not found" | Verify schema was executed in SQL Editor |
| "Storage bucket not found" | Create "equipment-images" bucket |
| "Connection timeout" | Check internet, verify Supabase URL |
| "Build fails" | Run `flutter clean` then `flutter pub get` |
| "Duplicate app instance" | Check you're not initializing Supabase twice |

---

## ✅ Status Tracking

**Today**: 
- [ ] Setup complete
- [ ] Database created
- [ ] Config updated

**This Week**:
- [ ] Auth screens migrated
- [ ] Equipment screens migrated
- [ ] Testing complete

**Next Week**:
- [ ] Rental & payment screens migrated
- [ ] Full integration testing
- [ ] Production ready

**Timeline**: 1-2 weeks from start to production

---

## 📚 Documentation Links

- **Setup Help**: [SUPABASE_SETUP.md](SUPABASE_SETUP.md)
- **Integration Help**: [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md)
- **Quick Reference**: [QUICK_REFERENCE.md](QUICK_REFERENCE.md)
- **Architecture**: [ARCHITECTURE.md](ARCHITECTURE.md)
- **Team Workflow**: [TEAM_WORKFLOW.md](TEAM_WORKFLOW.md)
- **File Index**: [FILE_INDEX.md](FILE_INDEX.md)

---

**Print this page and keep it handy! ✅**

**You've got this! 💪**
