import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/global/app_routes.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:pos/screens/admin_home_screen.dart';
import 'package:pos/screens/cashier_home_screen.dart';
import 'package:pos/screens/customer_home_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('AppRoutes.home returns AdminHomeScreen for admin role', (tester) async {
    final userProvider = UserProvider();
    userProvider.setRoles(['admin']);

    await tester.pumpWidget(
      ChangeNotifierProvider<UserProvider>.value(
        value: userProvider,
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              final route = userProvider.getHomeRoute();
              if (route == AppRoutes.adminHome) return const AdminHomeScreen();
              if (route == AppRoutes.cashierHome) return const CashierHomeScreen();
              return const CustomerHomeScreen();
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(AdminHomeScreen), findsOneWidget);
  });

  testWidgets('AppRoutes.home returns CashierHomeScreen for cashier role', (tester) async {
    final userProvider = UserProvider();
    userProvider.setRoles(['cashier']);

    await tester.pumpWidget(
      ChangeNotifierProvider<UserProvider>.value(
        value: userProvider,
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              final route = userProvider.getHomeRoute();
              if (route == AppRoutes.adminHome) return const AdminHomeScreen();
              if (route == AppRoutes.cashierHome) return const CashierHomeScreen();
              return const CustomerHomeScreen();
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(CashierHomeScreen), findsOneWidget);
  });

  testWidgets('AppRoutes.home returns CustomerHomeScreen for customer role', (tester) async {
    final userProvider = UserProvider();
    userProvider.setRoles(['customer']);

    await tester.pumpWidget(
      ChangeNotifierProvider<UserProvider>.value(
        value: userProvider,
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              final route = userProvider.getHomeRoute();
              if (route == AppRoutes.adminHome) return const AdminHomeScreen();
              if (route == AppRoutes.cashierHome) return const CashierHomeScreen();
              return const CustomerHomeScreen();
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(CustomerHomeScreen), findsOneWidget);
  });
}
