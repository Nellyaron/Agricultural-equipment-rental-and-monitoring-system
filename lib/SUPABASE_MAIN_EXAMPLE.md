# Example main.dart with Supabase Integration

Here's how to integrate Supabase initialization into your main.dart:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/supabase_service.dart';
import 'config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  try {
    await SupabaseService.initialize();
    print('Supabase initialized successfully');
  } catch (e) {
    print('Failed to initialize Supabase: $e');
  }
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    
    return MaterialApp(
      title: 'Tracktor App',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: isAuthenticated ? const HomeScreen() : const LoginScreen(),
    );
  }
}
```

## Key Points

1. **Call `SupabaseService.initialize()`** in main() before runApp()
2. **Wrap your app with `ProviderScope`** to use Riverpod
3. **Check `isAuthenticatedProvider`** to determine initial screen
4. **Handle errors** during initialization gracefully

## Alternative: Using GoRouter with Auth

```dart
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  
  return GoRouter(
    redirect: (context, state) {
      if (!isAuthenticated && state.location != '/login') {
        return '/login';
      }
      if (isAuthenticated && state.location == '/login') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      // Add more routes...
    ],
  );
});

class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    
    return MaterialApp.router(
      title: 'Tracktor App',
      theme: ThemeData(primarySwatch: Colors.green),
      routerConfig: router,
    );
  }
}
```

## Environment Setup

For production, use environment variables:

1. Create `.env` file in project root:
```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

2. Install flutter_dotenv:
```bash
flutter pub add flutter_dotenv
```

3. Update pubspec.yaml:
```yaml
flutter:
  assets:
    - .env
```

4. Update supabase_config.dart:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  static final String supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  static final String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
}
```

5. Load .env in main():
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await SupabaseService.initialize();
  runApp(const ProviderScope(child: MyApp()));
}
```
