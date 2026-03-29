import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/di/injection.dart' as di;
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/account_provider.dart';
import 'presentation/providers/card_provider.dart';
import 'presentation/providers/admin_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/auth/two_factor_screen.dart';
import 'presentation/screens/main/dashboard_screen.dart';
import 'presentation/screens/main/new_services_screen.dart';
import 'presentation/screens/main/transaction_history_screen.dart';
import 'presentation/screens/transfer/transfer_screen.dart';
import 'presentation/screens/transfer/network_transfer_screen.dart';
import 'presentation/screens/qr/my_qr_code_screen.dart';
import 'presentation/screens/qr/scan_qr_screen.dart';
import 'presentation/screens/qr/payment_confirmation_screen.dart';
import 'presentation/screens/store/digital_store_screen.dart';
import 'presentation/screens/store/product_details_screen.dart';
import 'presentation/screens/store/purchase_history_screen.dart';
import 'presentation/screens/agents/agents_map_screen.dart';
import 'presentation/screens/cards/cards_screen.dart';
import 'presentation/screens/cards/add_card_screen.dart';
import 'presentation/screens/user/profile_screen.dart';
import 'presentation/screens/user/settings_screen.dart';
import 'presentation/screens/payment/recharge_screen.dart';
import 'presentation/screens/payment/bill_payment_screen.dart';
import 'presentation/screens/admin/admin_dashboard_screen.dart';
import 'presentation/screens/admin/admin_users_screen.dart';
import 'presentation/screens/admin/admin_reports_screen.dart';
import 'presentation/screens/admin/admin_settings_screen.dart';
import 'generated/l10n.dart';
import 'domain/entities/digital_product.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // تهيئة حقن التبعيات
  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.getIt<AuthProvider>()),
        ChangeNotifierProvider(create: (_) => di.getIt<AccountProvider>()),
        ChangeNotifierProvider(create: (_) => di.getIt<CardProvider>()),
        ChangeNotifierProvider(create: (_) => di.getIt<AdminProvider>()),
        ChangeNotifierProvider(create: (_) => di.getIt<SettingsProvider>()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return MaterialApp(
            title: 'Smart Bank',
            debugShowCheckedModeBanner: false,
            theme: settings.isDarkMode ? ThemeData.dark() : ThemeData.light(),
            locale: settings.locale,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/two-factor': (context) => const TwoFactorScreen(verificationId: '', onVerified: _dummyOnVerified),
              '/dashboard': (context) => const DashboardScreen(),
              '/services': (context) => const NewServicesScreen(),
              '/transaction-history': (context) => const TransactionHistoryScreen(),
              '/transfer': (context) => const TransferScreen(),
              '/network-transfer': (context) => const NetworkTransferScreen(),

              '/my-qr': (context) => const MyQRCodeScreen(),
              '/scan-qr': (context) => const ScanQRScreen(),
              '/payment-confirmation': (context) => const PaymentConfirmationScreen(accountId: '', accountName: ''),
              '/digital-store': (context) => const DigitalStoreScreen(),
              '/purchase-history': (context) => const PurchaseHistoryScreen(),
              '/agents-map': (context) => const AgentsMapScreen(),
              '/cards': (context) => const CardsScreen(),
              '/add-card': (context) => const AddCardScreen(),
              '/profile': (context) => const ProfileScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/recharge': (context) => const RechargeScreen(),
              '/bill-payment': (context) => const BillPaymentScreen(),
              '/admin': (context) => const AdminDashboardScreen(),
              '/admin-users': (context) => const AdminUsersScreen(),
              '/admin-reports': (context) => const AdminReportsScreen(),
              '/admin-settings': (context) => const AdminSettingsScreen(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == '/product-details') {
                final product = settings.arguments as DigitalProduct;
                return MaterialPageRoute(
                  builder: (context) => ProductDetailsScreen(product: product),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }

  static void _dummyOnVerified() {}
}
