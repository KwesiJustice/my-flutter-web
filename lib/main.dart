import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pos/features/app/splash_screen/splash_screen.dart';
import 'package:pos/features/user_auth/presentation/pages/login_page.dart';
import 'package:pos/features/user_auth/presentation/pages/sign_up_page.dart';
import 'package:pos/models/inventory_model.dart';
//import 'package:pos/models/payment_model.dart';
import 'package:pos/models/receipt_model.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:pos/screens/cart_screen.dart';
import 'package:pos/screens/paypal_payment_screen.dart';
import 'package:pos/screens/qr_code_display_screen.dart';
import 'package:pos/screens/qr_scanner.dart';
import 'package:pos/screens/register_product.dart';
import 'package:pos/theme/theme_provider.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: "assets/.env");

  const firebaseConfig = FirebaseOptions(
    apiKey: "AIzaSyDOwVUb1jCn53TNxZIuf3x_bvWeE3IjeW4",
    appId: "1:124639401275:web:df618d2e17c2f6d3cbd31e",
    messagingSenderId: "124639401275",
    projectId: "gojo-109b8",
    authDomain: "gojo-109b8.firebaseapp.com",
  );

  try {
    await Firebase.initializeApp(
      options: kIsWeb ? firebaseConfig : null,
    );
  } catch (e) {
    if (kDebugMode) {
      print('Error initializing Firebase: $e');
    }
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Error initializing Firebase: $e')),
      ),
    ));
    return;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => Inventory()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ReceiptModel()),
      ],
      child: kReleaseMode
          ? const MyApp()
          : DevicePreview(builder: (context) => const MyApp()),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          primary: const Color.fromARGB(168, 154, 74, 132),
          seedColor: Colors.purple,
          brightness: Brightness.dark,
        ),
        textTheme: TextTheme(
          displayLarge: TextStyle(
            fontSize: 50,
            fontWeight: FontWeight.bold,
          ),
          titleLarge: GoogleFonts.oswald(
            textStyle: Theme.of(context).textTheme.displayLarge?.copyWith(inherit: true),
            fontSize: 48,
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
          ),
          bodyMedium: GoogleFonts.merriweather(),
          displaySmall: GoogleFonts.pacifico(),
        ),
      ),
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      title: 'POS',
      initialRoute: '/splash',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.purple, brightness: Brightness.light,
            primary: const Color.fromARGB(168, 222, 83, 224),
            ),
        textTheme: TextTheme(
          displayLarge: TextStyle(
            fontSize: 50,
            fontWeight: FontWeight.bold,
          ),
          titleLarge: GoogleFonts.oswald(
            textStyle: Theme.of(context).textTheme.displayLarge,
            fontSize: 48,
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
          ),
          bodyMedium: GoogleFonts.merriweather(),
          displaySmall: GoogleFonts.pacifico(),
        ),
      ),
      getPages: [
        GetPage(name: '/splash' ,page: () => const SplashScreen ()),
        GetPage(name: '/login', page: () => const LoginPage()),
        GetPage(name: '/signUp', page: () => const SignUpPage()),
        GetPage(name: '/home', page: () => const ProductRegistrationScreen()),
        GetPage(name: '/scan_product', page: () => QRScannerScreen()),
        GetPage(
          name: '/cart',
          page: () => CartScreen(cart: [], cartItems: []),
        ),
        GetPage(
          name: '/payment',
          page: () => const PaypalPaymentScreen(paymentUrl: ''),
        ),
        GetPage(
          name: '/qrDisplay',
          page: () => const QRCodeDisplayScreen(scannedQRCodes: []),
        ),
      ],
      unknownRoute: GetPage(
        name: '/notfound',
        page: () => const UnknownRouteScreen(),
      ),
    );
  }
}

class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key});

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Unknown Route")),
      body: const Center(child: Text("404: Route Not Found")),
    );
  }
}
