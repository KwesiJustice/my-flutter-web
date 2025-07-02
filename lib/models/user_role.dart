enum UserRole { admin, cashier, customer }

extension UserRoleExtension on UserRole {
  String get name => toString().split('.').last;

  static UserRole fromString(String? role) {
    switch (role) {
      case 'admin':
        return UserRole.admin;
      case 'cashier':
        return UserRole.cashier;
      case 'customer':
      default:
        return UserRole.customer;
    }
  }
}
