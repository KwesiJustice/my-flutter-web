import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class UserProvider extends ChangeNotifier {
  List<String> _roles = ['customer'];
  List<String> get roles => _roles;

  bool get isAdmin => _roles.contains('admin');
  bool get isCashier => _roles.contains('cashier');
  bool get isCustomer => _roles.contains('customer');

  /// Helper for role-based access
  bool hasRole(String role) => _roles.contains(role);
  bool hasAnyRole(List<String> roles) => _roles.any((r) => roles.contains(r));

  /// Loads user roles from shared preferences
  Future<void> loadUserRoles() async {
    final prefs = await SharedPreferences.getInstance();
    final rolesString = prefs.getStringList('user_roles');
    _roles = rolesString ?? ['customer'];
    notifyListeners();
  }

  void setRoles(List<String> roles) {
    _roles = roles;
    notifyListeners();
  }

  void logout() {
    _roles = ['customer'];
    notifyListeners();
  }

  /// Role-based navigation helper
  String getHomeRoute() {
    if (isAdmin) return '/admin_home';
    if (isCashier) return '/cashier_home';
    return '/customer_home';
  }

  /// Role-based feature access
  bool canRegisterProduct() => isAdmin;
  bool canEditProduct() => isAdmin;
  bool canViewInventory() => isAdmin || isCashier;
  bool canProcessSales() => isAdmin || isCashier;
  bool canViewTransactions() => isAdmin || isCashier;
  bool canManageUsers() => isAdmin;
  bool canViewStats() => isAdmin || isCashier;
  bool canMakePurchases() => isCashier || isCustomer;
  bool canViewOwnPurchases() => true;
}
