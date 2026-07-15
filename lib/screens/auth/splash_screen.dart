import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../models/user_model.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.checkAuthStatus();

    if (mounted && authProvider.isLoggedIn) {
      final user = authProvider.user;
      if (user?.role == UserRole.farmer) {
        context.go('/farmer/home');
      } else {
        context.go('/company/dashboard');
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF2E7D32);
    const Color darkGreen = Color(0xFF1B5E20);
    const Color white = Color(0xFFFFFFFF);

    final localeProvider = Provider.of<LocaleProvider>(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B3D02), Color(0xFF196F0F), Color(0xFF6FBF55)],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.5, -0.8),
                    radius: 1.4,
                    colors: [Colors.white.withOpacity(0.08), Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 56,
              right: 24,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    localeProvider.text('select_language') + ':',
                    style: const TextStyle(color: white, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: localeProvider.locale.languageCode,
                    dropdownColor: darkGreen,
                    style: const TextStyle(color: white),
                    underline: Container(
                      height: 2,
                      color: white,
                    ),
                    items: LocaleProvider.supportedLanguages.entries
                        .map(
                          (entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        localeProvider.setLocale(Locale(value));
                      }
                    },
                  ),
                ],
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: white.withOpacity(0.96),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.agriculture_rounded,
                            size: 86,
                            color: primaryGreen,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            localeProvider.text('welcome_title'),
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: darkGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            localeProvider.text('welcome_description'),
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.grey.shade800,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  context.go('/register/farmer');
                                },
                                child: Text(localeProvider.text('im_farmer')),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  context.go('/register/company');
                                },
                                child: Text(localeProvider.text('im_company')),
                              ),
                              TextButton(
                                onPressed: () {
                                  context.go('/login');
                                },
                                child: Text(
                                  localeProvider.text('already_have_account'),
                                  style: TextStyle(color: primaryGreen),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
