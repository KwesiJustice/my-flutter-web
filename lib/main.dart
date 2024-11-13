
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos/features/app/splash_screen/splash_screen.dart';
import 'package:pos/features/user_auth/presentation/pages/home_page.dart';
import 'package:pos/features/user_auth/presentation/pages/login_page.dart';
// import 'package:pos/features/user_auth/presentation/pages/payment_page.dart';
import 'package:pos/features/user_auth/presentation/pages/sign_up_page.dart';
import 'package:pos/models/inventory_model.dart';
import 'package:pos/models/payment_model.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:pos/screens/cart_screen.dart';
import 'package:pos/screens/qr_code_display_screen.dart';
import 'package:pos/screens/qr_scanner.dart';
import 'package:pos/screens/register_product.dart';
import 'package:provider/provider.dart';


Future<void> main()     async { 
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (kIsWeb) {
     await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDOwVUb1jCn53TNxZIuf3x_bvWeE3IjeW4",
       appId: "1:124639401275:web:df618d2e17c2f6d3cbd31e",
        messagingSenderId: "124639401275",
         projectId: "gojo-109b8",
         ),
    );

  }else{
   await Firebase.initializeApp();
  }
  }catch (e) {
    print('Error initializing Firebase: $e');
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Error initializing Firebase: $e')),
      ),
    ));
    return;  
  }
  
  runApp( 
    MultiProvider(
      providers:  [
      ChangeNotifierProvider(create: (_) => Inventory()),
      ChangeNotifierProvider<PaymentModel>(create: (_) => PaymentModel(
      paymentMethod: '', 
      cardNumber: '', 
      expirationDate: '',
       cvv: '',
        amount: 10.00)),

        
      ChangeNotifierProvider(create: (_) => CartProvider()),

      ],
    child : const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'POS',
     // home: LoginPage(),
      initialRoute: '/login',

     getPages: [
        
         GetPage(name:  '/login', page: () => const LoginPage()),
        GetPage(name:  '/signUp', page: () => const SignUpPage()),
       // '/home': (context) => const InventoryManagementaPage(),
         GetPage(name:  '/home', page: ( ) => const ProductRegistrationScreen()),
       GetPage(name:  '/scan_product', page: ( ) => QRScannerScreen()),
       GetPage(name:  '/cart', page: ( ) => CartScreen(cart: [], cartItems: [],)),
       GetPage(name: '/payment', page: () => const PaymentScreen()),
        GetPage(name: '/qrDisplay', page: () => const QRCodeDisplayScreen(scannedQRCodes: [],)),
       // '/home': (context) => const PaymentPage(),
       // '/counter': (context) => const CounterPage()
     ],
      unknownRoute: GetPage(name: '/notfound', page: () => UnknownRouteScreen()),
    );
  }
}

class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Unknown Route")),
      body: Center(child: Text("404: Route Not Found")),
    );
  }
}
/*
class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _CounterPageState createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  } 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              '$_counter', // This is the Text widget that displays the counter value
            ),
            FloatingActionButton(
              onPressed: _incrementCounter,
              child: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
} */
