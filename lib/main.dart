import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:pos/di/locator.dart';
import 'package:pos/features/app/splash_screen/splash_screen.dart';
import 'package:pos/features/user_auth/presentation/pages/login_page.dart';
import 'package:pos/features/user_auth/presentation/pages/sign_up_page.dart';
import 'package:pos/global/app_routes.dart';
import 'package:pos/models/inventory_model.dart';
import 'package:pos/models/receipt_model.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:pos/screens/add_edit_item_screen.dart';
import 'package:pos/screens/admin_home_screen.dart';
import 'package:pos/screens/cart_screen.dart';
import 'package:pos/screens/cashier_home_screen.dart';
import 'package:pos/screens/checkout_screen.dart';
import 'package:pos/screens/customer_home_screen.dart';
import 'package:pos/screens/customer_profile_screen.dart';
import 'package:pos/screens/inventory_screen.dart';
import 'package:pos/screens/paypal_payment_screen.dart';
import 'package:pos/screens/product_edit_screen.dart';
import 'package:pos/screens/product_list_screen.dart';
import 'package:pos/screens/product_registration_screen.dart';
import 'package:pos/screens/purchase_history_screen.dart';
import 'package:pos/screens/qr_code_display_screen.dart';
import 'package:pos/screens/qr_scanner.dart';
import 'package:pos/screens/receipt_screen.dart';
import 'package:pos/screens/unique_code_display_screen.dart';
import 'package:pos/screens/user_management_screen.dart';
// Removed unused import 'package:pos/screens/register_product_temp.dart';
import 'package:pos/screens/user_stats_screen.dart';
import 'package:pos/theme/app_theme.dart';
import 'package:pos/theme/theme_provider.dart';
import 'package:provider/provider.dart';

/// Entry point of the application. Initializes Firebase and environment variables, then runs the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: 'assets/.env');
  setupLocator();

  final firebaseConfig = kIsWeb
      ? FirebaseOptions(
          apiKey: dotenv.env['FIREBASE_API_KEY'] ?? '',
          appId: dotenv.env['FIREBASE_APP_ID'] ?? '',
          messagingSenderId: dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '',
          projectId: dotenv.env['FIREBASE_PROJECT_ID'] ?? '',
          authDomain: dotenv.env['FIREBASE_AUTH_DOMAIN'] ?? '',
      )
      : FirebaseOptions(
          apiKey: dotenv.env['FIREBASE_API_KEY'] ?? '',
          appId: dotenv.env['FIREBASE_APP_ID'] ?? '',
          messagingSenderId: dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '',
          projectId: dotenv.env['FIREBASE_PROJECT_ID'] ?? '',
          authDomain: dotenv.env['FIREBASE_AUTH_DOMAIN'] ?? '',
        );

  try {
    // Use the same firebaseConfig for both web and mobile for consistency
    await Firebase.initializeApp(options: firebaseConfig);
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    // Global error handling for uncaught errors
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (e, stack) {
    if (kDebugMode) {
      print('Error initializing Firebase: $e');
    }
    await FirebaseCrashlytics.instance.recordError(e, stack, reason: 'Firebase init failed');
    runApp(const FirebaseErrorApp());
    return;
  }

  // Wrap MyApp with ErrorWidget.builder to catch build errors and show them
  ErrorWidget.builder = (FlutterErrorDetails details) {
    if (kDebugMode) {
      // Print error details to console
      print('Flutter Error: ${details.exceptionAsString()}');
    }
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Text(
            'An error occurred:\n${details.exceptionAsString()}',
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => Inventory()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ReceiptModel()),
        ChangeNotifierProvider(create: (_) => UserProvider()..loadUserRoles()),
      ],
    child: kReleaseMode
      ? const MyApp()
      : const MyApp(),
    ),
  );
}

/// Dedicated error widget for Firebase initialization errors.
class FirebaseErrorApp extends StatelessWidget {
  const FirebaseErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Error initializing Firebase. Please try again later.')),
      ),
    );
  }
}

/// The root widget of the application, sets up theming and navigation.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      darkTheme: AppTheme.darkTheme(context),
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      title: 'POS',
      theme: AppTheme.lightTheme(context),
      // Use an auth-state driven home widget. Routes remain available for
      // named navigation throughout the app.
      home: const AuthStateHandler(),
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginPage(),
        AppRoutes.signUp: (context) => const SignUpPage(),
        // The home route will redirect based on user role
        AppRoutes.home: (context) {
          // Return the appropriate home screen directly based on the
          // user's roles provided by UserProvider. This avoids an
          // extra navigation and ensures the correct screen is shown
          // immediately when AppRoutes.home is requested.
          final route = userProvider.getHomeRoute();
          if (route == AppRoutes.adminHome) {
            return const AdminHomeScreen();
          } else if (route == AppRoutes.cashierHome) {
            return const CashierHomeScreen();
          } else if (route == AppRoutes.customerHome) {
            return const CustomerHomeScreen();
          }

          // Fallback: show a small loading indicator while resolving.
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
        AppRoutes.adminHome: (context) => const AdminHomeScreen(),
        AppRoutes.cashierHome: (context) => const CashierHomeScreen(),
        AppRoutes.customerHome: (context) => const CustomerHomeScreen(),
        AppRoutes.scanProduct: (context) => const QRScannerScreen(),
        AppRoutes.cart: (context) => const CartScreen(),
        AppRoutes.payment: (context) => const PaypalPaymentScreen(paymentUrl: ''),
        AppRoutes.qrDisplay: (context) => const QRCodeDisplayScreen(scannedQRCodes: []),
        AppRoutes.userStats: (context) => const UserStatsScreen(),
        AppRoutes.addEditItem: (context) => const AddItemPage(),
        AppRoutes.inventory: (context) => const InventoryScreen(),
        '/registerProduct': (context) => const ProductRegistrationScreen(),
        AppRoutes.productList: (context) => const ProductListScreen(),
        AppRoutes.productEdit: (context) => const EditProductScreen(productId: ''),
        AppRoutes.receipt: (context) => const ReceiptScreen(),
        AppRoutes.userManagement: (context) => const UserManagementScreen(),
        AppRoutes.checkout: (context) => const CheckoutScreen(),
        AppRoutes.uniqueCodeDisplay: (context) => const UniqueNumberDisplayScreen(),
        '/customer_profile': (context) => const CustomerProfileScreen(),
        '/purchase_history': (context) => const PurchaseHistoryScreen(),
      },
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (context) => const UnknownRouteScreen(),
      ),
    );
  }
}

/// Listens to Firebase auth state and shows the appropriate initial page.
class AuthStateHandler extends StatelessWidget {
  const AuthStateHandler({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // While waiting for the auth state, show the splash screen.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // Not signed in -> show login page.
        if (!snapshot.hasData || snapshot.data == null) {
          return const LoginPage();
        }

        // Signed in -> navigate to the home route which will redirect by role.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (ModalRoute.of(context)?.settings.name != AppRoutes.home) {
            Navigator.of(context).pushReplacementNamed(AppRoutes.home);
          }
        });

        // While navigation occurs, show a small loading scaffold.
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

/// A simple screen to display when an unknown route is accessed.
class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unknown Route')),
      body: const Center(child: Text('404: Route Not Found')),
    );
  }
}
