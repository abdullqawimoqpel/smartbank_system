//import 'package:flutter/material.dart';
//import 'package:provider/provider.dart';
//import '../../providers/user_provider.dart';
//
//class SplashScreen extends StatefulWidget {
//  const SplashScreen({super.key});
//
//  @override
//  State<SplashScreen> createState() => _SplashScreenState();
//}
//
//class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
//  late AnimationController _controller;
//  late Animation<double> _fadeAnimation;
//  late Animation<double> _scaleAnimation;
//
//  @override
//  void initState() {
//    super.initState();
//    _controller = AnimationController(
//      vsync: this,
//      duration: const Duration(milliseconds: 1500),
//    );
//
//    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
//    );
//
//    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
//      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
//    );
//
//    _controller.forward();
//    _navigateToNext();
//  }
//
//  Future<void> _navigateToNext() async {
//    // Wait for the animation and a bit more for a premium feel
//    await Future.delayed(const Duration(milliseconds: 3000));
//
//    if (!mounted) return;
//
//    final userProvider = context.read<UserProvider>();
//    final isLoggedIn = await userProvider.tryAutoLogin();
//
//    if (!mounted) return;
//
//    if (isLoggedIn) {
//      Navigator.of(context).pushReplacementNamed('/dashboard');
//    } else {
//      Navigator.of(context).pushReplacementNamed('/login');
//    }
//  }
//
//  @override
//  void dispose() {
//    _controller.dispose();
//    super.dispose();
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    return Scaffold(
//      body: Container(
//        width: double.infinity,
//        height: double.infinity,
//        decoration: const BoxDecoration(
//          gradient: LinearGradient(
//            begin: Alignment.topLeft,
//            end: Alignment.bottomRight,
//            colors: [
//              Color(0xFF1A237E), // Deep Indigo
//              Color(0xFF0D47A1), // Blue
//              Color(0xFF01579B), // Light Blue
//            ],
//          ),
//        ),
//        child: Column(
//          mainAxisAlignment: MainAxisAlignment.center,
//          children: [
//            FadeTransition(
//              opacity: _fadeAnimation,
//              child: ScaleTransition(
//                scale: _scaleAnimation,
//                child: Container(
//                  width: 150,
//                  height: 150,
//                  decoration: BoxDecoration(
//                    shape: BoxShape.circle,
//                    boxShadow: [
//                      BoxShadow(
//                        color: Colors.black.withOpacity(0.3),
//                        blurRadius: 20,
//                        offset: const Offset(0, 10),
//                      ),
//                    ],
//                  ),
//                  child: ClipOval(
//                    child: Image.asset(
//                      'assets/images/WhatsApp Image 2026-03-15 at 5.00.32 PM.jpeg',
//                      fit: BoxFit.cover,
//                    ),
//                  ),
//                ),
//              ),
//            ),
//            const SizedBox(height: 30),
//            FadeTransition(
//              opacity: _fadeAnimation,
//              child: const Text(
//                'SMART BANK',
//                style: TextStyle(
//                  color: Colors.white,
//                  fontSize: 28,
//                  fontWeight: FontWeight.bold,
//                  letterSpacing: 4,
//                ),
//              ),
//            ),
//            const SizedBox(height: 10),
//            FadeTransition(
//              opacity: _fadeAnimation,
//              child: Text(
//                'Secure . Fast . Reliable',
//                style: TextStyle(
//                  color: Colors.white.withOpacity(0.7),
//                  fontSize: 14,
//                  letterSpacing: 2,
//                ),
//              ),
//            ),
//            const SizedBox(height: 60),
//            const CircularProgressIndicator(
//              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//              strokeWidth: 2,
//            ),
//          ],
//        ),
//      ),
//    );
//  }
//}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';

/// شاشة البداية، تهيئ التطبيق وتوجه إلى الشاشة المناسبة
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // تحميل الإعدادات
    await Provider.of<SettingsProvider>(context, listen: false).loadSettings();
    // تهيئة مزود المصادقة
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.init();
    // انتظار ثانيتين لعرض الشاشة
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    // التوجيه حسب حالة المصادقة
    if (authProvider.isAuthenticated) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withOpacity(0.7),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(Icons.account_balance,
                    size: 60, color: Colors.blue),
              ),
              const SizedBox(height: 24),
              Text(
                'Smart Bank',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your Digital Banking Solution',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white70,
                    ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}
