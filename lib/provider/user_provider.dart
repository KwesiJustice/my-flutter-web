import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class UserProvider extends ChangeNotifier {
  List<String> _roles = ['customer'];
  // Removed _userId as it was unused, also removing all references to it below
  List<String> get roles => _roles;

  bool get isAdmin => _roles.contains('admin');
  bool get isCashier => _roles.contains('cashier');
  bool get isCustomer => _roles.contains('customer');

  Future<void> loadUserRoles() async {
    final prefs = await SharedPreferences.getInstance();
    final rolesString = prefs.getStringList('user_roles');
    _roles = rolesString ?? ['customer'];
    // _userId = prefs.getString('user_id');
    notifyListeners();
  }

  void setRoles(List<String> roles) {
    _roles = roles;
    notifyListeners();
  }

  void setUserId(String? userId) {
    // _userId = userId;
    notifyListeners();
  }

  void logout() {
    _roles = ['customer'];
    // _userId = null;
    notifyListeners();
  }
}
